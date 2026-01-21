import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../constants/api_endpoints.dart';

class ApiClient {
  final Dio _dio;
  final FirebaseAuth _firebaseAuth;

  ApiClient({Dio? dio, FirebaseAuth? firebaseAuth})
      : _dio = dio ?? Dio(BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        )),
        _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        print('🌐 REQUEST [${options.method}] => PATH: ${options.path}');
        print('📝 DATA: ${options.data}');
        
        // Add auth token to headers if user is logged in
        final user = _firebaseAuth.currentUser;
        if (user != null) {
          try {
            final token = await user.getIdToken();
             print('🔑 Token: ${token?.substring(0, 20)}...'); 
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          } catch (e) {
            print('⚠️ Error getting token: $e');
          }
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ RESPONSE [${response.statusCode}] => PATH: ${response.requestOptions.path}');
        print('📄 DATA: ${response.data}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        print('❌ ERROR [${e.response?.statusCode}] => PATH: ${e.requestOptions.path}');
        print('❌ MESSAGE: ${e.message}');
        print('❌ RESPONSE DATA: ${e.response?.data}');
        return handler.next(e);
      },
    ));
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) {
    return _dio.put(path, data: data);
  }

  Future<Response> delete(String path) {
    return _dio.delete(path);
  }
}
