class SourceMetadata {
  final String bucket;
  final String ragPath;
  final String size;
  final String filePath;
  final String namespace;
  final int start;
  final int totalChunks;
  final int end;
  final int chunkIndex;
  final String contentType;

  SourceMetadata({
    required this.bucket,
    required this.ragPath,
    required this.size,
    required this.filePath,
    required this.namespace,
    required this.start,
    required this.totalChunks,
    required this.end,
    required this.chunkIndex,
    required this.contentType,
  });

  factory SourceMetadata.fromJson(Map<String, dynamic> json) {
    return SourceMetadata(
      bucket: json['bucket'] ?? '',
      ragPath: json['ragPath'] ?? '',
      size: json['size']?.toString() ?? '',
      filePath: json['filePath'] ?? '',
      namespace: json['namespace'] ?? '',
      start: json['start'] ?? 0,
      totalChunks: json['totalChunks'] ?? 0,
      end: json['end'] ?? 0,
      chunkIndex: json['chunkIndex'] ?? 0,
      contentType: json['contentType'] ?? '',
    );
  }
}

class ChatSource {
  final String id;
  final String text;
  final SourceMetadata metadata;

  ChatSource({
    required this.id,
    required this.text,
    required this.metadata,
  });

  factory ChatSource.fromJson(Map<String, dynamic> json) {
    return ChatSource(
      id: json['id'] ?? '',
      text: json['text'] ?? '',
      metadata: SourceMetadata.fromJson(json['metadata'] ?? {}),
    );
  }
}

class ChatResponse {
  final String answer;
  final List<ChatSource> sources;

  ChatResponse({
    required this.answer,
    required this.sources,
  });

  factory ChatResponse.fromJson(Map<String, dynamic> json) {
    return ChatResponse(
      answer: json['answer'] ?? '',
      sources: (json['sources'] as List<dynamic>?)
              ?.map((e) => ChatSource.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}
