import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../services/admin_firestore_service.dart';
import 'products/products_screen.dart';
import 'orders/orders_screen.dart';
import 'users/users_screen.dart';
import 'analytics_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _adminService = AdminFirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text(
          'DASHBOARD',
          style: TextStyle(
            letterSpacing: 2,
            fontWeight: FontWeight.w900,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await _adminService.logout();
              if (mounted) {
                Navigator.of(context).pushReplacementNamed('/');
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Expanded(
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width > 600 ? 4 : 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [
                  _buildNavCard(
                    context: context,
                    title: 'ORDERS',
                    icon: Icons.shopping_bag_outlined,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OrdersScreen())),
                  ),
                  _buildNavCard(
                    context: context,
                    title: 'PRODUCTS',
                    icon: Icons.inventory_2_outlined,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen())),
                  ),
                  _buildNavCard(
                    context: context,
                    title: 'USERS',
                    icon: Icons.people_outline_rounded,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const UsersScreen())),
                  ),
                  _buildNavCard(
                    context: context,
                    title: 'ANALYTICS',
                    icon: Icons.analytics_outlined,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnalyticsScreen())),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: AdminColors.accent),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: AdminColors.text,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
