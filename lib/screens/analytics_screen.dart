import 'package:flutter/material.dart';
import '../services/admin_firestore_service.dart';
import '../utils/constants.dart';
import '../widgets/stat_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _adminService = AdminFirestoreService();
  Map<String, dynamic>? _stats;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _adminService.getDashboardStats();
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading analytics: $e'), backgroundColor: AdminColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: AdminColors.surface,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Performance Overview',
                    style: TextStyle(
                      color: AdminColors.text,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildStatsGrid(),
                  const SizedBox(height: 40),
                  _buildChartPlaceholder('Revenue Trend'),
                  const SizedBox(height: 24),
                  _buildChartPlaceholder('Order Volume'),
                ],
              ),
            ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : 2,
      childAspectRatio: 1.5,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        StatCard(
          title: 'Total Revenue',
          value: '\$${(_stats!['totalRevenue'] ?? 0.0).toStringAsFixed(2)}',
          icon: Icons.monetization_on,
          color: const Color(0xFF9C27B0),
        ),
        StatCard(
          title: 'Orders',
          value: '${_stats!['ordersCount'] ?? 0}',
          icon: Icons.shopping_cart,
          color: AdminColors.warning,
        ),
        StatCard(
          title: 'Products',
          value: '${_stats!['productsCount'] ?? 0}',
          icon: Icons.inventory_2,
          color: AdminColors.accent,
        ),
        StatCard(
          title: 'Users',
          value: '${_stats!['usersCount'] ?? 0}',
          icon: Icons.people,
          color: AdminColors.success,
        ),
      ],
    );
  }

  Widget _buildChartPlaceholder(String title) {
    return Container(
      width: double.infinity,
      height: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AdminColors.textSecondary, fontSize: 16),
          ),
          const Spacer(),
          const Center(
            child: Icon(Icons.bar_chart_rounded, size: 100, color: AdminColors.surfaceLight),
          ),
          const Spacer(),
          const Center(
            child: Text(
              'Chart visualization will appear here',
              style: TextStyle(color: AdminColors.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
