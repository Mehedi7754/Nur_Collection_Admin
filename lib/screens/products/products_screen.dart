import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/product_model.dart';
import '../../services/admin_firestore_service.dart';
import '../../utils/constants.dart';
import 'add_product_screen.dart';
import 'edit_product_screen.dart';

/// Products list screen with CRUD operations
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _adminService = AdminFirestoreService();
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = true;
  String _selectedCategory = 'All';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final products = await _adminService.getAllProducts();
      setState(() {
        _products = products;
        _filterProducts();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load products: $e'),
            backgroundColor: AdminColors.error,
          ),
        );
      }
    }
  }

  void _filterProducts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredProducts = _products.where((product) {
        final matchesCategory =
            _selectedCategory == 'All' || product.category == _selectedCategory;
        final matchesSearch = product.name.toLowerCase().contains(query) ||
            product.category.toLowerCase().contains(query);
        return matchesCategory && matchesSearch;
      }).toList();
    });
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: const Text('Delete Product', style: TextStyle(color: AdminColors.text)),
        content: Text(
          'Are you sure you want to delete "${product.name}"?',
          style: const TextStyle(color: AdminColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _adminService.deleteProduct(product.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Product deleted successfully'),
              backgroundColor: AdminColors.success,
            ),
          );
        }
        _loadProducts();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete product: $e'),
              backgroundColor: AdminColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        title: const Text(
          'Products',
          style: TextStyle(color: AdminColors.text),
        ),
        backgroundColor: AdminColors.surface,
        iconTheme: const IconThemeData(color: AdminColors.text),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProducts,
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductScreen()),
          );
          if (result == true) {
            _loadProducts();
          }
        },
        backgroundColor: AdminColors.accent,
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AdminColors.accent),
              ),
            )
          : Column(
              children: [
                _buildFilters(),
                Expanded(child: _buildProductsList()),
              ],
            ),
    );
  }

  Widget _buildFilters() {
    return Container(
      color: AdminColors.surface,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            style: const TextStyle(color: AdminColors.text),
            decoration: InputDecoration(
              hintText: 'Search products...',
              hintStyle: const TextStyle(color: AdminColors.textSecondary),
              prefixIcon: const Icon(Icons.search, color: AdminColors.accent),
              filled: true,
              fillColor: AdminColors.surfaceLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (_) => _filterProducts(),
          ),
          const SizedBox(height: 12),

          // Category Filter
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: AppConstants.categories.length,
              itemBuilder: (context, index) {
                final category = AppConstants.categories[index];
                final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() {
                        _selectedCategory = category;
                        _filterProducts();
                      });
                    },
                    backgroundColor: AdminColors.surfaceLight,
                    selectedColor: AdminColors.accent,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AdminColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsList() {
    if (_filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: AdminColors.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'No products found',
              style: TextStyle(
                color: AdminColors.textSecondary,
                fontSize: 18,
              ),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive layout
        if (constraints.maxWidth > 1200) {
          return _buildDataTable();
        } else {
          return _buildProductCards();
        }
      },
    );
  }

  Widget _buildDataTable() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        color: AdminColors.surface,
        child: DataTable(
          headingRowColor: MaterialStateProperty.all(AdminColors.surfaceLight),
          columns: const [
            DataColumn(label: Text('Image', style: TextStyle(color: AdminColors.text))),
            DataColumn(label: Text('Name', style: TextStyle(color: AdminColors.text))),
            DataColumn(label: Text('Category', style: TextStyle(color: AdminColors.text))),
            DataColumn(label: Text('Price', style: TextStyle(color: AdminColors.text))),
            DataColumn(label: Text('Rating', style: TextStyle(color: AdminColors.text))),
            DataColumn(label: Text('Actions', style: TextStyle(color: AdminColors.text))),
          ],
          rows: _filteredProducts.map((product) {
            return DataRow(cells: [
              DataCell(
                CachedNetworkImage(
                  imageUrl: product.imageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const Icon(Icons.image, color: AdminColors.textSecondary),
                  errorWidget: (_, __, ___) => const Icon(Icons.broken_image, color: AdminColors.error),
                ),
              ),
              DataCell(Text(product.name, style: const TextStyle(color: AdminColors.text))),
              DataCell(Text(product.category, style: const TextStyle(color: AdminColors.textSecondary))),
              DataCell(Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(color: AdminColors.text))),
              DataCell(Text('⭐ ${product.rating}', style: const TextStyle(color: AdminColors.text))),
              DataCell(Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: AdminColors.accent),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProductScreen(product: product),
                        ),
                      );
                      if (result == true) {
                        _loadProducts();
                      }
                    },
                    tooltip: 'Edit',
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: AdminColors.error),
                    onPressed: () => _deleteProduct(product),
                    tooltip: 'Delete',
                  ),
                ],
              )),
            ]);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildProductCards() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _filteredProducts.length,
      itemBuilder: (context, index) {
        final product = _filteredProducts[index];
        return Card(
          color: AdminColors.surface,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CachedNetworkImage(
              imageUrl: product.imageUrl,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
              placeholder: (_, __) => const Icon(Icons.image, color: AdminColors.textSecondary),
              errorWidget: (_, __, ___) => const Icon(Icons.broken_image, color: AdminColors.error),
            ),
            title: Text(
              product.name,
              style: const TextStyle(color: AdminColors.text, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${product.category} • \$${product.price.toStringAsFixed(2)} • ⭐ ${product.rating}',
              style: const TextStyle(color: AdminColors.textSecondary),
            ),
            trailing: PopupMenuButton(
              color: AdminColors.surface,
              icon: const Icon(Icons.more_vert, color: AdminColors.text),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, color: AdminColors.accent),
                      SizedBox(width: 8),
                      Text('Edit', style: TextStyle(color: AdminColors.text)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, color: AdminColors.error),
                      SizedBox(width: 8),
                      Text('Delete', style: TextStyle(color: AdminColors.text)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) async {
                if (value == 'edit') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditProductScreen(product: product),
                    ),
                  );
                  if (result == true) {
                    _loadProducts();
                  }
                } else if (value == 'delete') {
                  _deleteProduct(product);
                }
              },
            ),
          ),
        );
      },
    );
  }
}
