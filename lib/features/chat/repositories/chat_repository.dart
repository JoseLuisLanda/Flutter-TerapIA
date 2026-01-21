import 'package:dio/dio.dart';
import '../../../core/services/api_client.dart';
import '../models/chat_response.dart';

class ChatRepository {
  final ApiClient _apiClient;

  ChatRepository(this._apiClient);

  Future<ChatResponse> sendQuery({
    required String query,
    bool preview = true,
    int k = 4,
    String ragPath = 'rag/terapia',
  }) async {
    try {
      final response = await _apiClient.post(
        '/chat/rag',
        data: {
          'query': query,
          'preview': preview,
          'k': k,
          'ragPath': ragPath,
        },
      );

      return ChatResponse.fromJson(response.data);
    } catch (e) {
      // Handle Dio errors specifically if needed, otherwise rethrow
      throw Exception('Error sending chat query: $e');
    }
  }
}
