// -------------------------------------------------------
// welcome_screen.dart — Pantalla de bienvenida
// Autor principal: Javier Muñoz
// -------------------------------------------------------

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Imagen de fondo
          Image.network(
            'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?w=800',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: AppColors.primary),
          ),
          // Degradado oscuro
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.85),
                ],
              ),
            ),
          ),
          // Contenido
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo + nombre
                  Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.celebration, color: Colors.black, size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'EventGo',
                        style: TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Eslogan
                  const Text(
                    'Comienza a organizar el evento de tus sueños con un solo click',
                    style: TextStyle(
                      fontSize: 32, fontWeight: FontWeight.bold,
                      color: Colors.white, height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Conecta con proveedores, gestiona reservas y crea experiencias inolvidables.',
                    style: TextStyle(
                      fontSize: 15, color: Colors.white.withOpacity(0.75), height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Botón principal
                  ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    child: const Text('INICIAR SESIÓN'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
