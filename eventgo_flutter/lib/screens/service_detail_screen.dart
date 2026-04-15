// -------------------------------------------------------
// service_detail_screen.dart — Detalle de un servicio
// Autor principal: Mario Amador
// -------------------------------------------------------

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/service_model.dart';
import '../services/api_service.dart';

class ServiceDetailScreen extends StatefulWidget {
  final ServiceModel service;
  const ServiceDetailScreen({super.key, required this.service});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  bool _esFavorito = false;
  bool _loadingFav = false;

  Future<void> _toggleFavorito() async {
    setState(() => _loadingFav = true);
    bool ok;
    if (_esFavorito) {
      ok = await ApiService.quitarFavorito(widget.service.id);
    } else {
      ok = await ApiService.addFavorito(widget.service.id);
    }
    if (mounted && ok) setState(() => _esFavorito = !_esFavorito);
    if (mounted) setState(() => _loadingFav = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Imagen de cabecera con AppBar encima
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.black45,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: _loadingFav
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2,
                          color: AppColors.accent))
                    : IconButton(
                        icon: Icon(
                          _esFavorito ? Icons.favorite : Icons.favorite_border,
                          color: _esFavorito ? AppColors.error : Colors.white,
                          size: 20,
                        ),
                        onPressed: _toggleFavorito,
                      ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: s.imagenUrl != null
                ? Image.network(s.imagenUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: AppColors.primary))
                : Container(color: AppColors.primary,
                    child: const Icon(Icons.celebration, size: 80,
                      color: Colors.white30)),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumb
                  Row(children: [
                    const Text('Página Principal',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const Icon(Icons.chevron_right, size: 14, color: AppColors.textSecondary),
                    Text(s.categoria,
                      style: const TextStyle(color: AppColors.accent, fontSize: 12)),
                  ]),
                  const SizedBox(height: 12),

                  // Nombre + precio
                  Text(s.nombre,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(s.precioFormateado,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
                          color: AppColors.accent)),
                      Row(children: [
                        const Icon(Icons.star, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text(s.ratingFormateado,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                        Text(' (${s.numResenas})',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Descripción
                  const Text('Descripción',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(s.descripcion ?? 'Sin descripción disponible.',
                    style: const TextStyle(color: AppColors.textSecondary,
                      fontSize: 14, height: 1.6)),

                  const SizedBox(height: 28),

                  // "You might also like" placeholder
                  const Text('También te puede gustar',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Container(
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('Más servicios próximamente',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  ),
                  const SizedBox(height: 100), // espacio para el botón flotante
                ],
              ),
            ),
          ),
        ],
      ),

      // Botón Añadir al carrito
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Añadido al carrito ✓'),
                  backgroundColor: AppColors.primary,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.shopping_cart_outlined, size: 18),
            label: Text('Añadir al carrito · ${s.precioFormateado}'),
          ),
        ),
      ),
    );
  }
}
