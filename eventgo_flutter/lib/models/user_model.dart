// -------------------------------------------------------
// user_model.dart — Modelo de Usuario
// Autor principal: Ignacio Navas
// -------------------------------------------------------

class UserModel {
  final int    id;
  final String email;
  final String nombre;
  final String apellidos;
  final String? telefono;
  final String? genero;
  final int?   edad;
  final String rol;
  final bool   activo;

  const UserModel({
    required this.id,
    required this.email,
    required this.nombre,
    required this.apellidos,
    this.telefono,
    this.genero,
    this.edad,
    required this.rol,
    required this.activo,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id:        json['id'],
    email:     json['email'],
    nombre:    json['nombre'],
    apellidos: json['apellidos'],
    telefono:  json['telefono'],
    genero:    json['genero'],
    edad:      json['edad'],
    rol:       json['rol'],
    activo:    json['activo'],
  );

  String get nombreCompleto => '$nombre $apellidos';
}
