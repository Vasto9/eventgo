// -------------------------------------------------------
// favorites_screen.dart — Lista de favoritos del usuario
// Autor principal: Ignacio Navas
// -------------------------------------------------------

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/service_model.dart';
import '../services/api_service.dart';
import 'service_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<ServiceModel> _favoritos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await ApiService.getMisFavoritos();
    if (mounted) {
      setState(() {
        _favoritos = raw.map<ServiceModel>(
          (e) => ServiceModel.fromJson(e['servicio'])).toList();
        _loading = false;
      });
    }
  }

  Future<void> _quitar(int servicioId) async {
    await ApiService.quitarFavorito(servicioId);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Favoritos',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                if (_favoritos.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text('${_favoritos.length} items',
                      style: const TextStyle(color: AppColors.accent,
                        fontWeight: FontWeight.w600, fontSize: 13)),
                  ),
              ],
            ),
          ),

          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
              : _favoritos.isEmpty
                ? _emptyState()
                : Column(
                    children: [
                      Expanded(
                        child: GridView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, crossAxisSpacing: 12,
                            mainAxisSpacing: 12, childAspectRatio: 0.72,
                          ),
                          itemCount: _favoritos.length,
                          itemBuilder: (_, i) => _FavCard(
                            service: _favoritos[i],
                            onTap: () => Navigator.push(context,
                              MaterialPageRoute(builder: (_) =>
                                ServiceDetailScreen(service: _favoritos[i]))),
                            onRemove: () => _quitar(_favoritos[i].id),
                          ),
                        ),
                      ),
                      // Botón añadir todo al carrito
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: ElevatedButton.icon(
                          onPressed: () {}, // TODO: carrito
                          icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                          label: const Text('Añadir al carrito'),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.favorite_border, size: 64,
          color: AppColors.textSecondary.withOpacity(0.4)),
        const SizedBox(height: 16),
        const Text('Sin favoritos aún',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        const Text('Guarda servicios pulsando el ♥',
          style: TextStyle(color: AppColors.textSecondary)),
      ],
    ),
  );
}

class _FavCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavCard({required this.service, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: service.imagenUrl != null
                    ? Image.network(service.imagenUrl!,
                        height: 110, width: double.infinity, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder())
                    : _placeholder(),
                ),
                // Botón quitar favorito
                Positioned(top: 8, right: 8,
                  child: GestureDetector(
                    onTap: onRemove,
                    child: Container(
                      width: 30, height: 30,
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite,
                        color: AppColors.error, size: 16),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.nombre, maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(service.precioFormateado,
                    style: const TextStyle(color: AppColors.accent,
                      fontWeight: FontWeight.bold, fontSize: 15)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    height: 110, width: double.infinity,
    color: AppColors.primaryLight.withOpacity(0.2),
    child: const Icon(Icons.image_outlined, color: AppColors.textSecondary, size: 30),
  );
}
