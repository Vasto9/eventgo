// -------------------------------------------------------
// profile_screen.dart — Perfil de usuario
// Autor principal: Ignacio Navas
// -------------------------------------------------------

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import 'welcome_screen.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel? user;
  const ProfileScreen({super.key, this.user});

  Future<void> _logout(BuildContext context) async {
    await ApiService.removeToken();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 12),
            // Avatar
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                border: Border.all(color: AppColors.accent, width: 2.5),
              ),
              child: Center(
                child: Text(
                  user != null ? user!.nombre[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold,
                    color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(user?.nombreCompleto ?? 'Usuario',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            if (user?.edad != null)
              Text('${user!.edad} años',
                style: const TextStyle(color: AppColors.textSecondary)),
            if (user?.telefono != null) ...[
              const SizedBox(height: 2),
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.phone, size: 14, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(user!.telefono!,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              ]),
            ],
            const SizedBox(height: 32),

            // Menú de opciones
            _MenuItem(
              icon: Icons.event,
              label: 'Mis Eventos',
              onTap: () {}, // TODO: navegar a mis eventos
            ),
            _MenuItem(
              icon: Icons.pending_actions,
              label: 'Pendientes',
              badge: '2',
              onTap: () {},
            ),
            _MenuItem(
              icon: Icons.chat_bubble_outline,
              label: 'Mensajes',
              onTap: () {},
            ),
            _MenuItem(
              icon: Icons.settings_outlined,
              label: 'Configuración',
              onTap: () {},
            ),
            const SizedBox(height: 16),
            const Divider(color: AppColors.divider),
            const SizedBox(height: 16),

            // Cerrar sesión
            _MenuItem(
              icon: Icons.logout,
              label: 'Cerrar sesión',
              color: AppColors.error,
              onTap: () => _logout(context),
            ),
            const SizedBox(height: 32),

            // Firma del equipo
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: const [
                  Text('EventGo v1.0.0',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  SizedBox(height: 6),
                  Text('Desarrollado por el Equipo 4 — 2B DAM Davante',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                    textAlign: TextAlign.center),
                  SizedBox(height: 4),
                  Text('Massimo Vasta · Mario Amador · Javier Muñoz · Ignacio Navas',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
                    textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String?  badge;
  final Color?   color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 38, height: 38,
          decoration: BoxDecoration(
            color: (color ?? AppColors.primary).withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: c, size: 20),
        ),
        title: Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w500)),
        trailing: badge != null
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accent, borderRadius: BorderRadius.circular(20)),
              child: Text(badge!, style: const TextStyle(
                color: Colors.black, fontSize: 11, fontWeight: FontWeight.bold)),
            )
          : Icon(Icons.chevron_right, color: AppColors.textSecondary, size: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
