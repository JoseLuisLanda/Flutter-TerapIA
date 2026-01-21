import 'package:flutter/material.dart';
import '../models/chat_response.dart';
import '../repositories/chat_repository.dart';

class ChatProvider extends ChangeNotifier {
  final ChatRepository _repository;

  ChatProvider(this._repository);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  ChatResponse? _lastResponse;
  ChatResponse? get lastResponse => _lastResponse;

  Future<void> sendQuery(String query) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _lastResponse = await _repository.sendQuery(query: query, preview: false);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void reset() {
    _lastResponse = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }
}
