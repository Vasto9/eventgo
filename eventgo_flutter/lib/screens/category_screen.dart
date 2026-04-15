// -------------------------------------------------------
// category_screen.dart — Catálogo de servicios por categoría
// Autor principal: Mario Amador
// -------------------------------------------------------

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/service_model.dart';
import '../services/api_service.dart';
import 'service_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  final String? filtroCategoria;
  const CategoryScreen({super.key, this.filtroCategoria});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<ServiceModel> _servicios = [];
  bool _loading = true;
  String _orden = 'precio';

  final List<Map<String, String>> _tabs = [
    {'label': 'Todos',       'key': ''},
    {'label': 'Bodas',       'key': 'boda'},
    {'label': 'Comuniones',  'key': 'comunion'},
    {'label': 'Cumpleaños',  'key': 'cumpleanos'},
    {'label': 'Empresa',     'key': 'empresa'},
  ];

  late String _selectedTab;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.filtroCategoria ?? '';
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final s = await ApiService.getServicios(
      categoria: _selectedTab.isEmpty ? null : _selectedTab,
      orden: _orden,
    );
    if (mounted) setState(() { _servicios = s; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Por categoría',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                // Orden
                DropdownButton<String>(
                  value: _orden,
                  dropdownColor: AppColors.surfaceLight,
                  underline: const SizedBox(),
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  items: const [
                    DropdownMenuItem(value: 'precio',  child: Text('Precio ↑')),
                    DropdownMenuItem(value: 'rating',  child: Text('Valoración ↓')),
                  ],
                  onChanged: (v) { if (v != null) { _orden = v; _load(); } },
                ),
              ],
            ),
          ),
          // Tabs de categoría
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemCount: _tabs.length,
              itemBuilder: (_, i) {
                final selected = _selectedTab == _tabs[i]['key'];
                return GestureDetector(
                  onTap: () { setState(() => _selectedTab = _tabs[i]['key']!); _load(); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.accent : AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(_tabs[i]['label']!,
                      style: TextStyle(
                        color: selected ? Colors.black : AppColors.textSecondary,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        fontSize: 13,
                      )),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Lista de servicios
          Expanded(
            child: _loading
              ? const Center(child: CircularProgressIndicator(color: AppColors.accent))
              : _servicios.isEmpty
                ? const Center(child: Text('No hay servicios en esta categoría.',
                    style: TextStyle(color: AppColors.textSecondary)))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: _servicios.length,
                    itemBuilder: (_, i) => _ServiceTile(
                      service: _servicios[i],
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                          ServiceDetailScreen(service: _servicios[i]))),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onTap;
  const _ServiceTile({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              child: service.imagenUrl != null
                ? Image.network(service.imagenUrl!,
                    width: 100, height: 100, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder())
                : _placeholder(),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(service.nombre, maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(service.descripcion ?? '',
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(service.precioFormateado,
                          style: const TextStyle(color: AppColors.accent,
                            fontWeight: FontWeight.bold, fontSize: 16)),
                        Row(children: [
                          const Icon(Icons.star, color: Colors.amber, size: 14),
                          const SizedBox(width: 3),
                          Text(service.ratingFormateado,
                            style: const TextStyle(fontSize: 12,
                              color: AppColors.textSecondary)),
                        ]),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    width: 100, height: 100,
    color: AppColors.primaryLight.withOpacity(0.2),
    child: const Icon(Icons.image_outlined, color: AppColors.textSecondary),
  );
}
