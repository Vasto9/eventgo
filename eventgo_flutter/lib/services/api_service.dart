// -------------------------------------------------------
// api_service.dart — Cliente HTTP para la API EventGo
// Autor principal: Massimo Vasta
// -------------------------------------------------------

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/service_model.dart';
import '../models/event_model.dart';

class ApiService {
  // 10.0.2.2 = localhost en Android Emulator
  // Para dispositivo físico, usa la IP local de tu PC: 192.168.x.x
  static const String baseUrl = 'http://10.0.2.2:8000';

  // ─── Token ────────────────────────────────────────────

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', token);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ─── Auth ─────────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String email,
    required String nombre,
    required String apellidos,
    required String password,
    String? telefono,
    String? genero,
    int?    edad,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email, 'nombre': nombre, 'apellidos': apellidos,
        'password': password, 'telefono': telefono,
        'genero': genero, 'edad': edad,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 201) {
      await saveToken(data['access_token']);
      return {'ok': true, 'usuario': data['usuario']};
    }
    return {'ok': false, 'detail': data['detail'] ?? 'Error al registrarse'};
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await saveToken(data['access_token']);
      return {'ok': true, 'usuario': data['usuario']};
    }
    return {'ok': false, 'detail': data['detail'] ?? 'Credenciales incorrectas'};
  }

  // ─── Servicios ────────────────────────────────────────

  static Future<List<ServiceModel>> getServicios({
    String? categoria,
    double? precioMax,
    String orden = 'precio',
  }) async {
    var uri = Uri.parse('$baseUrl/services').replace(queryParameters: {
      if (categoria != null) 'categoria': categoria,
      if (precioMax != null) 'precio_max': precioMax.toString(),
      'orden': orden,
    });
    final res = await http.get(uri, headers: await _authHeaders());
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return list.map((e) => ServiceModel.fromJson(e)).toList();
    }
    return [];
  }

  static Future<ServiceModel?> getServicio(int id) async {
    final res = await http.get(
      Uri.parse('$baseUrl/services/$id'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) return ServiceModel.fromJson(jsonDecode(res.body));
    return null;
  }

  // ─── Eventos ──────────────────────────────────────────

  static Future<List<EventModel>> getMisEventos() async {
    final res = await http.get(
      Uri.parse('$baseUrl/events/'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) {
      final List list = jsonDecode(res.body);
      return list.map((e) => EventModel.fromJson(e)).toList();
    }
    return [];
  }

  static Future<bool> crearEvento({
    required String titulo,
    required String categoria,
    required DateTime fecha,
    String? descripcion,
    String? ubicacion,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/events/'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'titulo': titulo, 'categoria': categoria,
        'fecha': fecha.toIso8601String(),
        'descripcion': descripcion, 'ubicacion': ubicacion,
      }),
    );
    return res.statusCode == 201;
  }

  // ─── Favoritos ────────────────────────────────────────

  static Future<List<dynamic>> getMisFavoritos() async {
    final res = await http.get(
      Uri.parse('$baseUrl/favorites/'),
      headers: await _authHeaders(),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    return [];
  }

  static Future<bool> addFavorito(int servicioId) async {
    final res = await http.post(
      Uri.parse('$baseUrl/favorites/$servicioId'),
      headers: await _authHeaders(),
    );
    return res.statusCode == 201;
  }

  static Future<bool> quitarFavorito(int servicioId) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/favorites/$servicioId'),
      headers: await _authHeaders(),
    );
    return res.statusCode == 204;
  }
}
