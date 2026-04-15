// -------------------------------------------------------
// event_model.dart — Modelo de Evento
// Autor principal: Ignacio Navas
// -------------------------------------------------------

class EventModel {
  final int      id;
  final String   titulo;
  final String?  descripcion;
  final String   categoria;
  final DateTime fecha;
  final String?  ubicacion;
  final int      usuarioId;

  const EventModel({
    required this.id,
    required this.titulo,
    this.descripcion,
    required this.categoria,
    required this.fecha,
    this.ubicacion,
    required this.usuarioId,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) => EventModel(
    id:          json['id'],
    titulo:      json['titulo'],
    descripcion: json['descripcion'],
    categoria:   json['categoria'],
    fecha:       DateTime.parse(json['fecha']),
    ubicacion:   json['ubicacion'],
    usuarioId:   json['usuario_id'],
  );

  String get categoriaDisplay {
    const map = {
      'cumpleanos':  'Cumpleaños',
      'boda':        'Boda',
      'comunion':    'Comunión',
      'celebracion': 'Celebración',
      'empresa':     'Empresa',
    };
    return map[categoria] ?? categoria;
  }
}
