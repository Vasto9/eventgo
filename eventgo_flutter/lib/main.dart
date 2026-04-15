// =============================================================
//  EVENTGO — App de gestión y organización de eventos
//  Proyecto Intermodular 2B DAM — Davante
// =============================================================
//
//  👤 MASSIMO VASTA      → Arquitectura Flutter, navegación entre
//                          pantallas y configuración del estado global.
//
//  👤 MARIO AMADOR       → Pantallas Home, categorías y detalle de
//                          servicios. Diseño del catálogo y carrito.
//
//  👤 JAVIER MUÑOZ       → Pantallas de Login y Registro. Flujo de
//                          autenticación y persistencia de sesión JWT.
//
//  👤 IGNACIO NAVAS      → Pantallas de Perfil, Favoritos y Eventos.
//                          Integración con la API y gestión del estado.
//
// =============================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('access_token');

  runApp(EventGoApp(isLoggedIn: token != null));
}

class EventGoApp extends StatelessWidget {
  final bool isLoggedIn;
  const EventGoApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EventGo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: isLoggedIn ? const HomeScreen() : const WelcomeScreen(),
    );
  }
}
