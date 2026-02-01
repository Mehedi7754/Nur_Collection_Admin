import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

/// Service for admin operations with Firebase Firestore
class AdminFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ==================== AUTH & RBAC ====================

  /// Login with email and password
  Future<UserCredential> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  /// Get user role from Firestore
  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
      if (doc.exists) {
        return doc.data()?['role'] as String?;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user role: $e');
    }
  }

  /// Sign out
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// Check if user is currently logged in and is admin
  Future<bool> isCurrentUserAdmin() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    final role = await getUserRole(user.uid);
    return role == 'admin';
  }

  // ==================== PRODUCTS ====================

  /// Get all products from Firestore
  Future<List<ProductModel>> getAllProducts() async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.productsCollection)
          .get();
      
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  /// Add a new product to Firestore
  Future<void> addProduct(ProductModel product) async {
    try {
      await _firestore
          .collection(AppConstants.productsCollection)
          .add(product.toMap());
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }

  /// Update an existing product
  Future<void> updateProduct(String id, ProductModel product) async {
    try {
      await _firestore
          .collection(AppConstants.productsCollection)
          .doc(id)
          .update(product.toMap());
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  /// Delete a product
  Future<void> deleteProduct(String id) async {
    try {
      await _firestore
          .collection(AppConstants.productsCollection)
          .doc(id)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  // ==================== ORDERS ====================

  /// Get all orders as a stream
  Stream<List<OrderModel>> getAllOrders() {
    return _firestore
        .collection(AppConstants.ordersCollection)
        .orderBy('orderDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
            .toList());
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _firestore
          .collection(AppConstants.ordersCollection)
          .doc(orderId)
          .update({'status': status});
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // ==================== USERS ====================

  /// Get all users from Firestore
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .get();
      
      return snapshot.docs
          .map((doc) => UserModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to load users: $e');
    }
  }

  /// Get orders for a specific user
  Future<List<OrderModel>> getUserOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.ordersCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('orderDate', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => OrderModel.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to load user orders: $e');
    }
  }

  /// Update user address
  Future<void> updateUserAddress(String userId, String address) async {
    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .update({'address': address});
    } catch (e) {
      throw Exception('Failed to update user address: $e');
    }
  }

  // ==================== STATISTICS ====================

  /// Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      // Get products count
      final productsSnapshot = await _firestore
          .collection(AppConstants.productsCollection)
          .count()
          .get();
      final productsCount = productsSnapshot.count ?? 0;

      // Get orders count and total revenue
      final ordersSnapshot = await _firestore
          .collection(AppConstants.ordersCollection)
          .get();
      final ordersCount = ordersSnapshot.docs.length;
      final totalRevenue = ordersSnapshot.docs.fold<double>(
        0.0,
        (sum, doc) => sum + ((doc.data()['totalPrice'] ?? 0.0) as num).toDouble(),
      );

      // Get users count
      final usersSnapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .count()
          .get();
      final usersCount = usersSnapshot.count ?? 0;

      return {
        'productsCount': productsCount,
        'ordersCount': ordersCount,
        'usersCount': usersCount,
        'totalRevenue': totalRevenue,
      };
    } catch (e) {
      throw Exception('Failed to load dashboard statistics: $e');
    }
  }
}
