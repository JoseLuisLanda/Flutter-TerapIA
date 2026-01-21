import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:terapia_app/core/services/local_storage_service.dart';
import 'package:terapia_app/core/services/api_client.dart';
import 'package:terapia_app/core/constants/api_endpoints.dart';
import 'package:terapia_app/core/models/numerology_result.dart';

class NumerologyProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  
  NumerologyResult? _result;
  bool _isLoading = false;
  String? _error;

  NumerologyResult? get result => _result;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool _hasCachedResult = false;
  bool get hasCachedResult => _hasCachedResult;

  Future<void> loadCachedResult() async {
    // We need the current user ID to fetch their specific cache
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final cachedData = await LocalStorageService().getLastCalculation(user.uid, 'numerology');
    
    if (cachedData != null) {
      try {
        _result = NumerologyResult.fromJson(cachedData);
        _hasCachedResult = true;
        notifyListeners();
      } catch (e) {
        print('Error parsing cached result: $e');
      }
    }
  }

  List<CachedCalculation> _history = [];
  List<CachedCalculation> get history => _history;

  Future<void> loadHistory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    _history = await LocalStorageService().getHistory(user.uid, 'numerology');
    if (_history.isNotEmpty) {
        _hasCachedResult = true;
    }
    notifyListeners();
  }

  Future<void> deleteFromHistory(CachedCalculation item) async {
    await LocalStorageService().deleteCalculation(item.key);
    _history.remove(item);
    notifyListeners();
  }

  void selectFromHistory(CachedCalculation item) {
    try {
      final Map<String, dynamic> data = jsonDecode(item.jsonData);
      _result = NumerologyResult.fromJson(data);
      notifyListeners();
    } catch (e) {
      print('Error parsing history item: $e');
      _error = 'Error al cargar el historial.';
      notifyListeners();
    }
  }

  Future<void> calculatePreview(String fullName, String birthDate) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.post(ApiEndpoints.numerologyGenerate, data: {
        'fullName': fullName,
        'birthDate': birthDate,
        'category': 'numerology', // Required by backend schema
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          _result = NumerologyResult.fromJson(response.data);
          
          final user = FirebaseAuth.instance.currentUser;
          if (user != null) {
            // Inject input data into the saved JSON for recovery/display
            final Map<String, dynamic> dataToSave = Map<String, dynamic>.from(response.data);
            dataToSave['fullNameResult'] = fullName;
            dataToSave['birthDateResult'] = birthDate;

            final now = DateTime.now(); 
            await LocalStorageService().saveCalculation(
              userId: user.uid,
              type: 'numerology',
              data: dataToSave,
              label: '$fullName\n$birthDate',
            );
            _hasCachedResult = true;
            // Reload history to include this new one
            await loadHistory(); 
          }

        } catch (parseError) {
          print('Error parsing numerology result: $parseError');
          _error = 'Error processing server response';
        }
      } else {
        print('Server returned status: ${response.statusCode}');
        _error = 'Error calculating numerology (Status: ${response.statusCode})';
      }
    } catch (e) {
      _error = 'Failed to connect to server: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void clearResult() {
    _result = null;
    notifyListeners();
  }
}
