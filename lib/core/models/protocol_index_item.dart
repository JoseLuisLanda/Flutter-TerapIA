import 'package:terapia_app/core/models/grabovoi_protocol.dart';

class ProtocolIndexItem {
  final String id;
  final String nombre;
  final String descripcion;
  final String categoria;
  final String dificultad;
  final int duracionMinutos;
  final List<GrabovoiStep> pasos;
  final List<String> keywords;

  ProtocolIndexItem({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.categoria,
    required this.dificultad,
    required this.duracionMinutos,
    this.pasos = const [],
    this.keywords = const [],
  });

  factory ProtocolIndexItem.fromJson(Map<String, dynamic> json) {
    return ProtocolIndexItem(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? json['descripcion_corta'] ?? '',
      categoria: json['categoria'] ?? 'general',
      dificultad: json['dificultad'] ?? 'básico',
      duracionMinutos: json['duracion_minutos'] ?? 0,
      keywords: (json['keywords'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      pasos: (json['pasos'] as List<dynamic>?)
              ?.map((e) => GrabovoiStep.fromJson(e))
              .toList() ??
          [],
    );
  }
}
