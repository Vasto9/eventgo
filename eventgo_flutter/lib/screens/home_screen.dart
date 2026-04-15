// -------------------------------------------------------
// home_screen.dart — Pantalla principal con navbar
// Autor principal: Mario Amador
// -------------------------------------------------------

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/user_model.dart';
import '../models/service_model.dart';
import '../services/api_service.dart';
import 'service_detail_screen.dart';
import 'category_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final UserModel? user;
  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  List<ServiceModel> _newArrivals = [];
  bool _loading = true;

  final List<Map<String, dynamic>> _categorias = [
    {'label': 'Cumpleaños', 'icon': Icons.cake,          'key': 'cumpleanos'},
    {'label': 'Comuniones', 'icon': Icons.church,        'key': 'comunion'},
    {'label': 'Bodas',      'icon': Icons.favorite,      'key': 'boda'},
    {'label': 'Empresa',    'icon': Icons.business,      'key': 'empresa'},
  ];

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    final services = await ApiService.getServicios();
    if (mounted) setState(() { _newArrivals = services; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHome(),
      const CategoryScreen(),
      const FavoritesScreen(),
      ProfileScreen(user: widget.user),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined),      label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), label: 'Categorías'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_outline),   label: 'Favoritos'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline),     label: 'Perfil'),
        ],
      ),
    );
  }

  Widget _buildHome() {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          // AppBar con búsqueda
          SliverAppBar(
            floating: true,
            backgroundColor: AppColors.background,
            title: Row(
              children: [
                Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.accent, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.celebration, color: Colors.black, size: 18),
                ),
                const SizedBox(width: 10),
                const Text('EventGo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {}, // TODO: implementar búsqueda
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Saludo
                  if (widget.user != null) ...[
                    Text('Hola, ${widget.user!.nombre} 👋',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('¿Qué evento organizamos hoy?',
                      style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 28),
                  ],

                  // Categorías
                  const Text('Categorías',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 12,
                      mainAxisSpacing: 12, childAspectRatio: 2.2,
                    ),
                    itemCount: _categorias.length,
                    itemBuilder: (_, i) => _CategoryCard(
                      label: _categorias[i]['label'],
                      icon:  _categorias[i]['icon'],
                      onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) =>
                          CategoryScreen(filtroCategoria: _categorias[i]['key']))),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // New Arrivals
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('New Arrivals',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      TextButton(
                        onPressed: () => setState(() => _currentIndex = 1),
                        child: const Text('Ver todo',
                          style: TextStyle(color: AppColors.accent, fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Lista horizontal de servicios
          if (_loading)
            const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator(color: AppColors.accent)))
          else if (_newArrivals.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('No hay servicios disponibles aún.',
                    style: TextStyle(color: AppColors.textSecondary)),
                ),
              ),
            )
          else
            SliverToBoxAdapter(
              child: SizedBox(
                height: 210,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemCount: _newArrivals.length,
                  itemBuilder: (_, i) => _ServiceCard(
                    service: _newArrivals[i],
                    onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) =>
                        ServiceDetailScreen(service: _newArrivals[i]))),
                  ),
                ),
              ),
            ),

          // Botón "Shop New Arrivals"
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: OutlinedButton(
                onPressed: () => setState(() => _currentIndex = 1),
                child: const Text('Shop New Arrivals'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Widgets internos ────────────────────────────────────

class _CategoryCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryCard({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.accent, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onTap;

  const _ServiceCard({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: service.imagenUrl != null
                ? Image.network(service.imagenUrl!,
                    height: 110, width: double.infinity, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _placeholder())
                : _placeholder(),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.nombre,
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(service.precioFormateado,
                        style: const TextStyle(
                          color: AppColors.accent, fontWeight: FontWeight.bold, fontSize: 14)),
                      Row(children: [
                        const Icon(Icons.star, color: Colors.amber, size: 13),
                        const SizedBox(width: 2),
                        Text(service.ratingFormateado,
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ]),
                    ],
                  ),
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
    color: AppColors.primaryLight.withOpacity(0.3),
    child: const Icon(Icons.image_outlined, color: AppColors.textSecondary, size: 32),
  );
}
