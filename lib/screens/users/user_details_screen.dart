import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/user_model.dart';
import '../../models/order_model.dart';
import '../../services/admin_firestore_service.dart';
import '../../utils/constants.dart';

/// User details screen with order history and address update
class UserDetailsScreen extends StatefulWidget {
  final UserModel user;

  const UserDetailsScreen({super.key, required this.user});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _adminService = AdminFirestoreService();
  final _addressController = TextEditingController();
  List<OrderModel> _orders = [];
  bool _isLoadingOrders = true;
  bool _isUpdatingAddress = false;

  @override
  void initState() {
    super.initState();
    _addressController.text = widget.user.address ?? '';
    _loadUserOrders();
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadUserOrders() async {
    setState(() => _isLoadingOrders = true);
    try {
      final orders = await _adminService.getUserOrders(widget.user.id);
      setState(() {
        _orders = orders;
        _isLoadingOrders = false;
      });
    } catch (e) {
      setState(() => _isLoadingOrders = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load orders: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  Future<void> _updateAddress() async {
    final newAddress = _addressController.text.trim();
    if (newAddress == widget.user.address) {
      return;
    }

    setState(() => _isUpdatingAddress = true);

    try {
      await _adminService.updateUserAddress(widget.user.id, newAddress);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address updated successfully'),
            backgroundColor: AdminColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() => _isUpdatingAddress = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update address: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text(
          'User Details',
          style: TextStyle(color: AdminColors.text),
        ),
        backgroundColor: AdminColors.surface,
        iconTheme: const IconThemeData(color: AdminColors.text),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info Card
            Card(
              color: AdminColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: AdminColors.accent.withOpacity(0.2),
                          child: Text(
                            (widget.user.name?.isNotEmpty ?? false)
                                ? widget.user.name![0].toUpperCase()
                                : widget.user.email[0].toUpperCase(),
                            style: const TextStyle(
                              color: AdminColors.accent,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                                Text(
                                  widget.user.name ?? 'No Name',
                                  style: const TextStyle(
                                    color: AdminColors.text,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Text(
                                      widget.user.email,
                                      style: const TextStyle(
                                        color: AdminColors.textSecondary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (widget.user.role != null) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: widget.user.role == 'admin' 
                                              ? Colors.red.withOpacity(0.2) 
                                              : Colors.blue.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          widget.user.role!.toUpperCase(),
                                          style: TextStyle(
                                            color: widget.user.role == 'admin' ? Colors.red : Colors.blue,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Address Section
            const Text(
              'Delivery Address',
              style: TextStyle(
                color: AdminColors.text,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              color: AdminColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _addressController,
                      style: const TextStyle(color: AdminColors.text),
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Enter delivery address',
                        hintStyle: const TextStyle(color: AdminColors.textSecondary),
                        filled: true,
                        fillColor: AdminColors.surfaceLight,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: AdminColors.accent, width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _isUpdatingAddress ? null : _updateAddress,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AdminColors.accent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isUpdatingAddress
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Update Address',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Order History Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Order History',
                  style: TextStyle(
                    color: AdminColors.text,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_orders.length} orders',
                  style: const TextStyle(
                    color: AdminColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _isLoadingOrders
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(AdminColors.accent),
                      ),
                    ),
                  )
                : _orders.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Text(
                            'No orders yet',
                            style: const TextStyle(
                              color: AdminColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: _orders.map((order) {
                          return _buildOrderCard(order);
                        }).toList(),
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final dateFormat = DateFormat('MMM d, y');

    return Card(
      color: AdminColors.surface,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AdminColors.accent.withOpacity(0.2),
          child: const Icon(Icons.shopping_bag, color: AdminColors.accent),
        ),
        title: Text(
          'Order #${order.id.substring(0, 8)}',
          style: const TextStyle(
            color: AdminColors.text,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          dateFormat.format(order.orderDate),
          style: const TextStyle(color: AdminColors.textSecondary),
        ),
        trailing: Text(
          '\$${order.totalPrice.toStringAsFixed(2)}',
          style: const TextStyle(
            color: AdminColors.text,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
