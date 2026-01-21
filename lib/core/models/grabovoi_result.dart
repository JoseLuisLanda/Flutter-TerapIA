class GrabovoiResult {
  final String sequence;
  final String instructions;

  GrabovoiResult({
    required this.sequence,
    required this.instructions,
  });

  factory GrabovoiResult.fromJson(Map<String, dynamic> json) {
    return GrabovoiResult(
      sequence: json['sequence'] ?? '',
      instructions: json['instructions'] ?? '',
    );
  }
}
