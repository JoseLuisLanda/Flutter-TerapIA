class RunaProtocol {
  final String id;
  final String name;
  final String description;
  final List<String> modality;
  final List<RunaStep> steps;
  final List<String> relatedRunes;

  RunaProtocol({
    required this.id,
    required this.name,
    required this.description,
    required this.modality,
    required this.steps,
    required this.relatedRunes,
  });

  factory RunaProtocol.fromJson(Map<String, dynamic> json) {
    return RunaProtocol(
      id: json['id'] ?? '',
      name: json['name'] ?? json['nombre'] ?? '',
      description: json['description'] ?? json['descripcion'] ?? '',
      modality: (json['modality'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? 
                (json['modalidad'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      steps: (json['steps'] as List<dynamic>?)?.map((e) => RunaStep.fromJson(e)).toList() ??
             (json['pasos'] as List<dynamic>?)?.map((e) => RunaStep.fromJson(e)).toList() ??
             [],
      relatedRunes: (json['related_runes'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class RunaStep {
  final int stepNumber;
  final String instruction;
  final String notes;

  RunaStep({
    required this.stepNumber,
    required this.instruction,
    required this.notes,
  });

  factory RunaStep.fromJson(Map<String, dynamic> json) {
    return RunaStep(
      stepNumber: json['step_number'] ?? json['orden'] ?? 0,
      instruction: json['instruction'] ?? json['descripcion'] ?? '',
      notes: json['notes'] ?? json['notas'] ?? '',
    );
  }
}
