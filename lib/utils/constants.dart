import 'package:flutter/material.dart';

/// Admin panel premium black theme colors
class AdminColors {
  static const Color primary = Color(0xFF000000); // Pure Black
  static const Color accent = Color(0xFFFFD700); // Gold accent for premium feel
  static const Color background = Color(0xFF000000); // Pure Black background
  static const Color surface = Color(0xFF121212); // Deep Grey surface
  static const Color surfaceLight = Color(0xFF1E1E1E); // Slightly lighter grey
  static const Color text = Color(0xFFFFFFFF); // Pure White text
  static const Color textSecondary = Color(0xFFAAAAAA); // Muted grey text
  static const Color error = Color(0xFFCF6679); // Material Dark error
  static const Color success = Color(0xFF03DAC6); // Teal success
  static const Color warning = Color(0xFFFFB74D); // Soft orange warning
  static const Color divider = Color(0xFF2C2C2C); // Subtle divider
}

/// Shared constants from e-commerce app
class AppConstants {
  static const String appName = 'NUR COLLECTION Admin';
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  
  static const List<String> categories = [
    'All',
    'T-shirt',
    'Shirt',
    'Baby dress',
    'Pant',
    'Woman dress',
  ];
  
  static const List<String> orderStatuses = [
    'Pending',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled',
  ];
}

/// Admin credentials (hardcoded for development)
class AdminCredentials {
  static const String username = 'admin';
  static const String password = 'admin123';
}
