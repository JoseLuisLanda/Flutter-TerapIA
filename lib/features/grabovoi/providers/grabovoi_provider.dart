import 'package:flutter/material.dart';
import 'package:terapia_app/core/services/api_client.dart';
import 'package:terapia_app/core/constants/api_endpoints.dart';
import 'package:terapia_app/core/models/grabovoi_protocol.dart';
import 'package:terapia_app/core/models/protocol_index_item.dart';

import 'package:terapia_app/core/services/local_storage_service.dart';

class GrabovoiProvider extends ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final LocalStorageService _storage = LocalStorageService(); // Singleton access
  
  GrabovoiProtocol? _protocol;
  List<ProtocolIndexItem> _availableProtocols = [];
  bool _isLoading = false;
  String? _error;

  GrabovoiProtocol? get protocol => _protocol;
  List<ProtocolIndexItem> get availableProtocols => _availableProtocols;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchAvailableProtocols() async {
    // Only fetch if empty to avoid reloading constantly, or add pull-to-refresh later
    if (_availableProtocols.isNotEmpty) return;
    
    // We will fetch in background mostly, but could show load state if critical
    try {
      print('FETCHING PROTOCOLS: ${ApiEndpoints.protocolsIndex}/grabovoi');
      final response = await _apiClient.get('${ApiEndpoints.protocolsIndex}/grabovoi');
      if (response.statusCode == 200) {
        print('PROTOCOLS RESPONSE DATA: ${response.data}');
        final List data = response.data['protocolos'] ?? []; 
        print('PROTOCOLS LIST: $data');
        _availableProtocols = data.map((e) => ProtocolIndexItem.fromJson(e)).toList();
        print('PARSED PROTOCOLS: ${_availableProtocols.length}');
        notifyListeners();
      }
    } catch (e) {
      print('Error fetching protocols index: $e');
    }
  }

  // Count available protocols per category to display on cards
  int getCountForCategory(String category) {
    return _availableProtocols.where((p) => p.categoria.toLowerCase() == category.toLowerCase()).length;
  }
  
  Future<void> selectProtocol(ProtocolIndexItem item) async {
    // 1. Optimistic update with available data
    _protocol = GrabovoiProtocol(
      nombre: item.nombre,
      descripcion: item.descripcion,
      tipo: 'grabovoi',
      categoria: item.categoria,
      dificultad: item.dificultad,
      keywords: item.keywords,
      pasos: item.pasos, // Might be empty if index doesn't have them
      duracionMinutos: item.duracionMinutos,
    );
    notifyListeners();

    // 2. Fetch full details if ID is present
    if (item.id.isNotEmpty) {
      await _fetchProtocolDetails(item.id);
    }
  }

  Future<void> _fetchProtocolDetails(String id) async {
    try {
      // 2a. Check Cache first
      await _storage.init(); // Ensure initialized
      final cachedData = await _storage.getCachedProtocol(id);
      
      if (cachedData != null) {
        print('CACHE HIT for Protocol $id');
        _protocol = GrabovoiProtocol.fromJson(cachedData);
        notifyListeners();
        // Return here? Or fetch background to update? 
        // User requested "use cache if exists", so we return.
        return;
      }

      print('CACHE MISS. FETCHING DETAILS: ${ApiEndpoints.protocolsDetail}/$id');
      final response = await _apiClient.get('${ApiEndpoints.protocolsDetail}/$id');
      
      if (response.statusCode == 200) {
        print('DETAIL RESPONSE: ${response.data}');
        final data = response.data;
        // Check if wrapped in 'result' or 'protocolo' or direct
        final protocolData = data is Map<String, dynamic> && data.containsKey('protocolo') 
            ? data['protocolo'] 
            : data;

        // Merge or replace
        _protocol = GrabovoiProtocol.fromJson(protocolData);
        notifyListeners();
        
        // 2b. Start Caching
        print('Caching Protocol $id');
        await _storage.cacheProtocol(id, _protocol!.toJson());
      }
    } catch (e) {
      print('Error fetching protocol details: $e');
      // We don't verify _error here to not break the UI showing partial data
    }
  }

  Future<void> generateProtocol(List<String> keywords) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiClient.post(ApiEndpoints.protocolsGenerate, data: {
        'tecnica': 'grabovoi',
        'keyword': keywords.join(' '), // Send as single string if backend expects "keyword"
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Handle if response is a list or single object
        if (response.data is List) {
           if (response.data.isNotEmpty) {
             _protocol = GrabovoiProtocol.fromJson(response.data[0]);
           }
        } else {
             _protocol = GrabovoiProtocol.fromJson(response.data);
        }
      } else {
        _error = 'Error generating protocol';
      }
    } catch (e) {
      _error = 'Failed to connect to server: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> refreshCurrentProtocol() async {
    if (_protocol == null) return;
    
    try {
      // If we have an ID, fetch by ID
      if (_protocol!.id != null && _protocol!.id!.isNotEmpty) {
        final response = await _apiClient.get('${ApiEndpoints.protocolsDetail}/${_protocol!.id}');
        if (response.statusCode == 200) {
           final data = response.data;
           final protocolData = data is Map<String, dynamic> && data.containsKey('protocolo') 
              ? data['protocolo'] 
              : data;
           
           _protocol = GrabovoiProtocol.fromJson(protocolData);
           notifyListeners();
           // Update cache
           await _storage.cacheProtocol(_protocol!.id!, _protocol!.toJson());
        }
      } 
      // If it has keywords but no ID (Generated), re-generate
      else if (_protocol!.keywords.isNotEmpty) {
        print('REFRESHING PROTOCOL BY GENERATION');
        await generateProtocol(_protocol!.keywords);
      }
    } catch (e) {
      print('Error refreshing protocol: $e');
      rethrow;
    }
  }

  void clearResult() {
    _protocol = null;
    notifyListeners();
  }
}
