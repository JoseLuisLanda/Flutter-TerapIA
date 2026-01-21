import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';

part 'local_storage_service.g.dart';

@HiveType(typeId: 0)
class LocalUser extends HiveObject {
  @HiveField(0)
  late String uid;

  @HiveField(1)
  late String email;
  
  @HiveField(2)
  String? displayName;
  
  @HiveField(3)
  String? photoURL;
  
  @HiveField(4)
  String role = 'user';
  
  @HiveField(5)
  bool isPremium = false;
  
  @HiveField(6)
  String? rawData;
}

@HiveType(typeId: 1)
class CachedCalculation extends HiveObject {
  @HiveField(0)
  late String userId;

  @HiveField(1)
  late String type; 

  @HiveField(2)
  late DateTime createdAt;

  @HiveField(3)
  late String jsonData; 
  
  @HiveField(4)
  String? label; // e.g. "Luis - Life Path 7"
}

class LocalStorageService {
  Box<LocalUser>? _userBox;
  Box<CachedCalculation>? _calcBox;
  bool _isInitialized = false;

  static final LocalStorageService _instance = LocalStorageService._internal();

  factory LocalStorageService() {
    return _instance;
  }

  LocalStorageService._internal();

  Future<void> init() async {
    if (_isInitialized) return;

    await Hive.initFlutter();
    
    // Register Adapters
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(LocalUserAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(CachedCalculationAdapter());
    
    _userBox = await Hive.openBox<LocalUser>('local_users');
    _calcBox = await Hive.openBox<CachedCalculation>('cached_calculations');
    
    _isInitialized = true;
  }

  // --- User Methods ---

  Future<void> saveUser(LocalUser user) async {
    await _userBox?.put(user.uid, user);
  }

  LocalUser? getUser(String uid) {
    return _userBox?.get(uid);
  }

  Future<void> clearUser() async {
    await _userBox?.clear();
  }

  // --- Calculation Methods ---

  Future<void> saveCalculation({
    required String userId,
    required String type,
    required Map<String, dynamic> data,
    String? label,
  }) async {
    final calc = CachedCalculation()
      ..userId = userId
      ..type = type
      ..createdAt = DateTime.now()
      ..jsonData = jsonEncode(data)
      ..label = label;

    // For history, we DO NOT delete previous entries anymore.
    // We just add the new one.
    await _calcBox?.add(calc);
  }

  Future<Map<String, dynamic>?> getLastCalculation(String userId, String type) async {
    if (_calcBox == null) return null;
    try {
      final calculations = _calcBox!.values.where((c) => c.userId == userId && c.type == type).toList();
      if (calculations.isEmpty) return null;
      calculations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return jsonDecode(calculations.first.jsonData);
    } catch (e) {
      print('Hive Error: $e');
      return null;
    }
  }

  Future<List<CachedCalculation>> getHistory(String userId, String type) async {
    if (_calcBox == null) return [];
    try {
      final calculations = _calcBox!.values.where((c) => c.userId == userId && c.type == type).toList();
      // Sort newest first
      calculations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return calculations;
    } catch (e) {
      print('Hive Error: $e');
      return [];
    }
  }
  
  Future<void> deleteCalculation(dynamic key) async {
    await _calcBox?.delete(key);
  }
  // --- Protocol Caching Methods ---

  Future<Map<String, dynamic>?> getCachedProtocol(String id) async {
    if (_calcBox == null) return null;
    try {
      final cacheKey = 'proto_$id';
      // Find latest if multiple (though we try to keep one)
      final cached = _calcBox!.values
          .where((c) => c.userId == 'SYSTEM_CACHE' && c.type == cacheKey)
          .toList();
      
      if (cached.isEmpty) return null;
      
      // Return the newest one just in case
      cached.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return jsonDecode(cached.first.jsonData);
    } catch (e) {
      print('Hive Cache Get Error: $e');
      return null;
    }
  }

  Future<void> cacheProtocol(String id, Map<String, dynamic> data) async {
    if (_calcBox == null) return;
    try {
      final cacheKey = 'proto_$id';
      
      // Check for existing cache entry to update
      final existingEntries = _calcBox!.values
          .where((c) => c.userId == 'SYSTEM_CACHE' && c.type == cacheKey)
          .toList();

      if (existingEntries.isNotEmpty) {
        // Update the first found (or newest)
        final entryToUpdate = existingEntries.first; 
        entryToUpdate.createdAt = DateTime.now(); // Update timestamp
        entryToUpdate.jsonData = jsonEncode(data);
        await entryToUpdate.save();
        
        // Optional: cleanup duplicates if any
        for (var i = 1; i < existingEntries.length; i++) {
          await existingEntries[i].delete();
        }
      } else {
        // Create new
        final calc = CachedCalculation()
          ..userId = 'SYSTEM_CACHE'
          ..type = cacheKey
          ..createdAt = DateTime.now()
          ..jsonData = jsonEncode(data)
          ..label = data['nombre'] ?? 'Protocol $id';
        
        await _calcBox?.add(calc);
      }
    } catch (e) {
      print('Hive Cache Save Error: $e');
    }
  }
}

