import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:terapia_app/core/services/api_client.dart';
import 'package:terapia_app/core/services/local_storage_service.dart';
import 'package:terapia_app/core/constants/api_endpoints.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final ApiClient _apiClient = ApiClient();
  
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool _isPremium = false;
  bool get isPremium => _isPremium;

  AuthProvider() {
    _firebaseAuth.idTokenChanges().listen((user) async {
      _user = user;
      if (user != null) {
        await _syncUserWithLocal(user);
      } else {
        _isPremium = false;
        await LocalStorageService().clearUser();
      }
      notifyListeners();
    });
  }

  Future<void> _syncUserWithLocal(User user) async {
    try {
      // 1. Get Token Result to find custom claims like 'premium' or 'stripeRole'
      final idTokenResult = await user.getIdTokenResult(true); // Force refresh
      final claims = idTokenResult.claims ?? {};
      
      print('>>> DEBUG: User Claims (Start)');
      claims.forEach((key, value) {
        print('   Claim: $key = $value');
      });
      print('>>> DEBUG: User Claims (End)');

      // Check for premium status in claims - adapt key 'stripeRole' or 'premium' as needed
      // We look for 'stripeRole' (standard Firebase Stripe extension) or a generic 'premium' boolean
      bool isPremiumUser = false;
      
      if (claims.containsKey('stripeRole')) {
         final role = claims['stripeRole'];
         isPremiumUser = role == 'premium' || role == 'subscriber'; 
         print('>>> DEBUG: Found stripeRole: $role');
      } else if (claims.containsKey('premium')) {
         isPremiumUser = claims['premium'] == true;
         print('>>> DEBUG: Found premium claim: $isPremiumUser');
      } else if (claims.containsKey('role')) { // Match your script: { role: "premium" }
         final role = claims['role'];
         isPremiumUser = role == 'premium';
         print('>>> DEBUG: Found role claim: $role');
      }

      _isPremium = isPremiumUser;
      
      print('>>> DEBUG: Detected Premium Status: $_isPremium'); // DEBUG LOG

      // 2. Save to Local Storage
      final localUser = LocalUser()
        ..uid = user.uid
        ..email = user.email!
        ..displayName = user.displayName
        ..photoURL = user.photoURL
        ..role = isPremiumUser ? 'premium' : 'user'
        ..isPremium = isPremiumUser;
        
      await LocalStorageService().saveUser(localUser);
      
    } catch (e) {
      print('Error syncing user: $e');
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
    } on FirebaseAuthException catch (e) {
      _error = _mapFirebaseError(e);
    } catch (e) {
      _error = 'Ocurrió un error inesperado al iniciar sesión.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // User canceled
        _isLoading = false;
        notifyListeners();
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase
      final UserCredential userCredential = await _firebaseAuth.signInWithCredential(credential);

      // Verify/Create profile on backend
      // We send the token to optional backend endpoint if exists, but for now 
      // the docs say POST /auth/google is for Token exchange.
      // If we use Firebase Auth directly (which creates the user), we might need to 
      // ensure the profile exists in Firestore.
      // Docs: "POST /auth/google: Exchange Google ID token for Firebase session or validate ID token."
      // Since we already have a session, we can just let ID token sync happen or call backend to sync.
      
    } on FirebaseAuthException catch (e) {
      _error = _mapFirebaseError(e);
    } catch (e) {
      _error = 'Error con Google Sign In: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> register(String email, String password, String displayName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Try Backend Registration
      try {
        await _apiClient.post(ApiEndpoints.authRegister, data: {
          'email': email,
          'password': password,
          'displayName': displayName,
        });
      } catch (backendError) {
        print('Backend registration failed: $backendError');
        // If backend fails (e.g. network), we can optionally try direct Firebase Auth 
        // IF the error isn't "User already exists".
        // For now, let's propagate the error if it looks like a validation error,
        // or fail gracefully.
        if (backendError.toString().contains('400') || backendError.toString().contains('409')) {
             throw 'El usuario ya existe o los datos son inválidos.';
        }
        // If network error, maybe throw to alert user to check connection
        throw 'No se pudo conectar con el servidor. Verifica tu internet.';
      }
      
      // 2. Auto Login (Backend usually creates the Auth user, so we just sign in)
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password
      );
      
      // 3. Update Profile Display Name locally just in case
      if (_firebaseAuth.currentUser != null) {
        await _firebaseAuth.currentUser!.updateDisplayName(displayName);
      }
      
    } on FirebaseAuthException catch (e) {
      _error = _mapFirebaseError(e);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No existe cuenta con este correo.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'email-already-in-use':
        return 'El correo ya está registrado.';
      case 'invalid-email':
        return 'Correo inválido.';
      default:
        return 'Error de autenticación: ${e.message}';
    }
  }
}
