import 'package:flutter/material.dart';
import 'package:terapia_app/core/services/api_client.dart';
import 'package:terapia_app/core/constants/api_endpoints.dart';
import 'package:terapia_app/features/runas/models/runa_result.dart';
import 'package:terapia_app/features/runas/models/runa_protocol.dart';
import 'package:terapia_app/core/services/local_storage_service.dart';

class RunasProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final LocalStorageService _storage = LocalStorageService();
  
  RunaResult? _result;
  RunaProtocol? _selectedProtocol;
  List<RunaProtocol> _availableProtocols = [];
  bool _isLoading = false;
  String? _error;

  RunasProvider() {
    _loadLastRuna();
  }

  RunaResult? get result => _result;
  RunaProtocol? get selectedProtocol => _selectedProtocol;
  List<RunaProtocol> get availableProtocols => _availableProtocols;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> _loadLastRuna() async {
    final data = await _storage.getLastCalculation('current_user', 'last_runa_result');
    if (data != null) {
      try {
        _result = RunaResult.fromJson(data);
        notifyListeners();
      } catch (e) {
        print("Error restoring last runa: $e");
      }
    }
  }

  Future<void> generateRuna({
    required String keyword,
    required String category,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    // Client-side keyword enhancement
    String optimizedKeyword = keyword.toLowerCase();
    String optimizedCategory = category.toLowerCase();

    // Map common user intents ... (keeping existing logic)
    if (optimizedKeyword.contains('dolor') || optimizedKeyword.contains('enfermedad') || optimizedKeyword.contains('sanar')) {
      optimizedKeyword = 'curación'; 
    } else if (optimizedKeyword.contains('pie') || optimizedKeyword.contains('caminar') || optimizedKeyword.contains('pierna') || optimizedKeyword.contains('rodilla')) {
      optimizedKeyword = 'movimiento';
    } else if (optimizedKeyword.contains('cabeza') || optimizedKeyword.contains('mente') || optimizedKeyword.contains('pensar') || optimizedKeyword.contains('estudiar')) {
      optimizedKeyword = 'sabiduría'; 
    } else if (optimizedKeyword.contains('dinero') || optimizedKeyword.contains('trabajo') || optimizedKeyword.contains('negocio') || optimizedKeyword.contains('riqueza')) {
      optimizedKeyword = 'riqueza'; 
    } else if (optimizedKeyword.contains('amor') || optimizedKeyword.contains('pareja') || optimizedKeyword.contains('relación')) {
       optimizedKeyword = 'armonía';
    } else if (optimizedKeyword.contains('protección') || optimizedKeyword.contains('cuidar') || optimizedKeyword.contains('seguridad')) {
       optimizedKeyword = 'protección'; 
    }

    if (optimizedCategory == 'general') {
      optimizedCategory = '';
    }

    try {
      final response = await _apiClient.post(
        ApiEndpoints.runasGenerate,
        data: {
          'keyword': optimizedKeyword,
          'category': optimizedCategory,
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        _result = RunaResult.fromJson(response.data);
        
        // Save to local storage
        await _storage.saveCalculation(
          userId: 'current_user', 
          type: 'last_runa_result', 
          data: response.data,
          label: _result!.runaName
        );
        
        // Fetch protocols list if not loaded
        if (_availableProtocols.isEmpty) {
          await fetchRunasProtocols();
        }
      } else {
        _error = 'Error generating rune: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchRunasProtocols() async {
    try {
      // 1. Try Cache First
      final cached = await _storage.getCachedProtocol('runas_protocols_list');
      if (cached != null) {
         List<dynamic>? list;
         if (cached['protocols'] is List) {
           list = cached['protocols'] as List;
         }
         
         if (list != null && list.isNotEmpty) {
           _availableProtocols = list.map((e) => RunaProtocol.fromJson(e)).toList();
            if (_availableProtocols.isNotEmpty) {
              _selectedProtocol = _availableProtocols.first;
            }
            notifyListeners();
            // If we have cache, we can return or background fetch update?
            // For now, return to avoid network call as requested.
            return; 
         }
      }

      // 2. Network Call
      final response = await _apiClient.get(ApiEndpoints.runasProtocols);
      print("Protocols Response: ${response.data}");

      List<dynamic>? list;
      if (response.statusCode == 200) {
        if (response.data is List) {
          list = response.data as List;
        } else if (response.data is Map && response.data['protocols'] is List) {
          list = response.data['protocols'] as List;
        }
        // Fallback for spanish keys root object? No, usually it's list or wrapped list.
      }

      if (list != null && list.isNotEmpty) {
        // Fix: Ensure we handle the spanish keys during mapping (Logic is in RunaProtocol.fromJson now)
        _availableProtocols = list.map((e) => RunaProtocol.fromJson(e)).toList();
        
        // Cache the result
        await _storage.cacheProtocol('runas_protocols_list', {'protocols': list});

      } else {
        // Fallback/Demo data if API fails or returns empty
        _availableProtocols = [
          RunaProtocol(
            id: '1',
            name: 'Secuencia de Respuesta Rúnica General',
            description: 'Método de 5 pasos para invocar cualquier runa en situaciones de emergencia.',
            modality: ['imaginado', 'hablado'],
            relatedRunes: ['Todas'],
            steps: [
              RunaStep(stepNumber: 1, instruction: 'Elige la runa y trázala en el aire.', notes: 'Visualiza con claridad.'),
              RunaStep(stepNumber: 2, instruction: 'Respira lento: inhala 4, retén 2, exhala 6.', notes: 'Estabiliza la mente.'),
              RunaStep(stepNumber: 3, instruction: 'Susurra el nombre de la runa tres veces.', notes: 'Activa la vibración.'),
            ]
          ),
          RunaProtocol(
            id: '2', 
            name: 'Runas de Extremidades',
            description: 'Método para trazar runas sobre el cuerpo para alivio localizado.',
            modality: ['corporal'],
            relatedRunes: ['Algiz', 'Thurisaz'],
            steps: [
              RunaStep(stepNumber: 1, instruction: 'Identifica la zona del cuerpo.', notes: ''),
              RunaStep(stepNumber: 2, instruction: 'Traza la runa sobre la piel con suavidad.', notes: ''),
              RunaStep(stepNumber: 3, instruction: 'Respira imaginando luz fluyendo hacia la zona.', notes: ''),
            ]
          )
        ];
      }
      
      // Select first one by default
      if (_availableProtocols.isNotEmpty) {
          _selectedProtocol = _availableProtocols.first;
      }
      notifyListeners();

    } catch (e) {
      print("Error fetching runas protocols: $e");
      // Fallback on error too
       if (_availableProtocols.isEmpty) { // Only fallback if we don't have cached data
         _availableProtocols = [
            RunaProtocol(
              id: '1',
              name: 'Secuencia de Respuesta Rúnica General (Offline)',
              description: 'Método de 5 pasos para invocar cualquier runa.',
              modality: ['imaginado', 'hablado'],
              relatedRunes: ['Todas'],
              steps: [
                RunaStep(stepNumber: 1, instruction: 'Elige la runa y trázala en el aire.', notes: ''),
                RunaStep(stepNumber: 2, instruction: 'Susurra el nombre de la runa.', notes: ''),
              ]
            )
         ];
         notifyListeners();
       }
    }
  }
  
  void selectProtocol(RunaProtocol protocol) {
    _selectedProtocol = protocol;
    notifyListeners();
  }
  
  void clearResult() {
    _result = null;
    _selectedProtocol = null;
    notifyListeners();
  }
}
