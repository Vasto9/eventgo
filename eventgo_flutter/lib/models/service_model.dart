// -------------------------------------------------------
// service_model.dart — Modelo de Servicio
// Autor principal: Ignacio Navas
// -------------------------------------------------------

class ServiceModel {
  final int     id;
  final String  nombre;
  final String? descripcion;
  final String  categoria;
  final double  precio;
  final String? imagenUrl;
  final int     proveedorId;
  final double  rating;
  final int     numResenas;
  final bool    activo;

  const ServiceModel({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.categoria,
    required this.precio,
    this.imagenUrl,
    required this.proveedorId,
    required this.rating,
    required this.numResenas,
    required this.activo,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
    id:          json['id'],
    nombre:      json['nombre'],
    descripcion: json['descripcion'],
    categoria:   json['categoria'],
    precio:      (json['precio'] as num).toDouble(),
    imagenUrl:   json['imagen_url'],
    proveedorId: json['proveedor_id'],
    rating:      (json['rating'] as num).toDouble(),
    numResenas:  json['num_resenas'],
    activo:      json['activo'],
  );

  String get precioFormateado => '\$${precio.toStringAsFixed(0)}';
  String get ratingFormateado => rating.toStringAsFixed(1);
}
