class RunaResult {
  final String title;
  final String categoryId;
  final String runaName; // result.runa
  final String description; // result.description
  final String protocolText; // result.protocolText
  final String runaUrl; // result.runaUrl

  RunaResult({
    required this.title,
    required this.categoryId,
    required this.runaName,
    required this.description,
    required this.protocolText,
    required this.runaUrl,
  });

  factory RunaResult.fromJson(Map<String, dynamic> json) {
    // Check if structure matches expected 'title', 'categoryId', 'result': {}
    final result = json['result'] ?? {};
    
    return RunaResult(
      title: json['title'] ?? '',
      categoryId: json['categoryId'] ?? 'general',
      runaName: result['runa'] ?? json['runa'] ?? '', 
      description: result['description'] ?? '',
      protocolText: result['protocolText'] ?? '',
      runaUrl: result['runaUrl'] ?? '',
    );
  }
}
