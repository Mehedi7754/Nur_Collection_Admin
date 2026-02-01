import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/admin_login.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(const AdminApp());
}

/// Admin panel application with dark theme
class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AdminColors.background,
        
        colorScheme: const ColorScheme.dark(
          primary: AdminColors.accent,
          onPrimary: Colors.black,
          secondary: AdminColors.accent,
          onSecondary: Colors.black,
          surface: AdminColors.surface,
          onSurface: AdminColors.text,
          error: AdminColors.error,
          background: AdminColors.background,
        ),
        
        appBarTheme: const AppBarTheme(
          backgroundColor: AdminColors.background,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: AdminColors.accent),
          titleTextStyle: TextStyle(
            color: AdminColors.text,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        
        cardTheme: CardTheme(
          color: AdminColors.surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AdminColors.divider, width: 0.5),
          ),
        ),
        
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AdminColors.surface,
          labelStyle: const TextStyle(color: AdminColors.textSecondary),
          hintStyle: const TextStyle(color: AdminColors.textSecondary),
          prefixIconColor: AdminColors.accent,
          suffixIconColor: AdminColors.accent,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AdminColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: AdminColors.divider),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AdminColors.accent, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
        
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AdminColors.accent,
            foregroundColor: Colors.black,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AdminColors.accent,
          foregroundColor: Colors.black,
          elevation: 4,
        ),
        
        dividerTheme: const DividerThemeData(
          color: AdminColors.divider,
          thickness: 1,
          space: 24,
        ),
      ),
      home: const AdminLoginScreen(),
    );
  }
}
