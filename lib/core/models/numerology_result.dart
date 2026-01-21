class NumerologyResult {
  final Map<String, dynamic> rawResult; // Keep raw for debugging/display if needed

  // High level
  final int destinyNumber;
  final NumerologyItem lifePath;
  final NumerologyItem soulDay;
  final NumerologyItem karmaMonth;
  final NumerologyItem giftYear;
  final List<String> recommendations;
  final String analysisText;

  NumerologyResult({
    required this.rawResult,
    required this.destinyNumber,
    required this.lifePath,
    required this.soulDay,
    required this.karmaMonth,
    required this.giftYear,
    required this.recommendations,
    required this.analysisText,
  });

  factory NumerologyResult.fromJson(Map<String, dynamic> json) {
    // The backend wraps actual result in "result" key usually, but check structure
    // Based on user input: 
    // { "preview": true, "result": { "destinyNumber": 8, "lifePath": {...} } }
    
    final data = json['result'] is Map<String, dynamic> ? json['result'] : json;

    return NumerologyResult(
      rawResult: json,
      destinyNumber: data['destinyNumber'] ?? 0,
      lifePath: NumerologyItem.fromJson(data['lifePath'] ?? {}),
      soulDay: NumerologyItem.fromJson(data['soulDay'] ?? {}),
      karmaMonth: NumerologyItem.fromJson(data['karmaMonth'] ?? {}),
      giftYear: NumerologyItem.fromJson(data['giftYear'] ?? {}),
      recommendations: (data['recommendations'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],
      analysisText: data['analysisText'] ?? '',
    );
  }
}

class NumerologyItem {
  final int number;
  final String title;
  final String positive;
  final String negative;
  final String evolution;
  final String calculation;

  NumerologyItem({
    required this.number,
    required this.title,
    required this.positive,
    required this.negative,
    required this.evolution,
    required this.calculation,
  });

  factory NumerologyItem.fromJson(Map<String, dynamic> json) {
    return NumerologyItem(
      number: json['number'] ?? 0,
      title: json['title'] ?? '',
      positive: json['positive'] ?? '',
      negative: json['negative'] ?? '',
      evolution: json['evolution'] ?? '',
      calculation: json['calculation'] ?? json['display'] ?? '',
    );
  }
}
