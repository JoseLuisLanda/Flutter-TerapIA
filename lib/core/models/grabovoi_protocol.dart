class GrabovoiProtocol {
  final String nombre;
  final String descripcion;
  final String tipo;
  final String categoria;
  final String dificultad;
  final List<String> keywords;
  final List<GrabovoiStep> pasos;
  final int duracionMinutos;
  final String? audioUrl;
  final String? audioPath;
  final String? id; // Added for refreshing

  GrabovoiProtocol({
    required this.nombre,
    required this.descripcion,
    required this.tipo,
    required this.categoria,
    required this.dificultad,
    required this.keywords,
    required this.pasos,
    required this.duracionMinutos,
    this.audioUrl,
    this.audioPath,
    this.id,
  });

  factory GrabovoiProtocol.fromJson(Map<String, dynamic> json) {
    return GrabovoiProtocol(
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      tipo: json['tipo'] ?? 'grabovoi',
      categoria: json['categoria'] ?? 'general',
      dificultad: json['dificultad'] ?? 'básico',
      duracionMinutos: json['duracion_minutos'] ?? 10,
      keywords: (json['keywords'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      pasos: (json['pasos'] as List<dynamic>?)
              ?.map((e) => GrabovoiStep.fromJson(e))
              .toList() ??
          [],
      audioUrl: json['audio_url'] ?? json['audioUrl'],
      audioPath: json['audio_path'] ?? json['audioPath'],
      id: json['id'],
    );
  }
  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'tipo': tipo,
      'categoria': categoria,
      'dificultad': dificultad,
      'duracion_minutos': duracionMinutos,
      'keywords': keywords,
      'pasos': pasos.map((e) => e.toJson()).toList(),
      'audio_url': audioUrl,
      'audio_path': audioPath,
      'id': id,
    };
  }
}

class GrabovoiStep {
  final int orden;
  final String accion;
  final String descripcion;

  GrabovoiStep({
    required this.orden,
    required this.accion,
    required this.descripcion,
  });

  factory GrabovoiStep.fromJson(Map<String, dynamic> json) {
    return GrabovoiStep(
      orden: json['orden'] ?? 0,
      accion: json['accion'] ?? '',
      descripcion: json['descripcion'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orden': orden,
      'accion': accion,
      'descripcion': descripcion,
    };
  }
}
