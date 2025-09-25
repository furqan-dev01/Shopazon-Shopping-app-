import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screens/login_page.dart';
import 'screens/signup_page.dart';
import 'screens/forgot_password_page.dart';
import 'screens/home_page.dart';
import 'screens/product_detail_page.dart';
import 'screens/discounted_products_page.dart';
import 'screens/wishlist_page.dart';
import 'screens/profile_page.dart';
import 'screens/cart_page.dart';
import 'screens/search_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with error handling
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print('Firebase initialization error: $e');
    // Continue without Firebase for now
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  ThemeData _buildLightTheme() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0A58CA)),
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0A58CA),
        brightness: Brightness.dark,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirestoreService.getHomeConfig(),
      builder: (context, configSnap) {
        final data = configSnap.data?.data() as Map<String, dynamic>?;
        final String mode = (data?['themeMode'] as String?) ??
            ((data?['darkMode'] == true) ? 'dark' : 'light');
        final ThemeMode themeMode = switch (mode) {
          'dark' => ThemeMode.dark,
          'system' => ThemeMode.system,
          _ => ThemeMode.light,
        };

        return MaterialApp(
          title: 'Shopazon',
          debugShowCheckedModeBanner: false,
          theme: _buildLightTheme(),
          darkTheme: _buildDarkTheme(),
          themeMode: themeMode,
          home: StreamBuilder(
            stream: AuthService.authStateChanges,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              
              if (snapshot.hasData && AuthService.isSignedIn) {
                return const HomePage();
              }
              
              return const LoginPage();
            },
          ),
          onGenerateRoute: (settings) {
        // Authentication routes
        if (settings.name == '/login') {
          return MaterialPageRoute(builder: (_) => const LoginPage());
        }
        if (settings.name == '/signup') {
          return MaterialPageRoute(builder: (_) => const SignupPage());
        }
        if (settings.name == '/forgot-password') {
          return MaterialPageRoute(builder: (_) => const ForgotPasswordPage());
        }
        
        // Main app routes
        if (settings.name == '/home') {
          return MaterialPageRoute(builder: (_) => const HomePage());
        }
        if (settings.name == '/product') {
          final args = settings.arguments as Map<String, dynamic>?;
          final List<String> ids = (args?['ids'] as List<dynamic>? ?? []).map((e) => e as String).toList();
          final int index = (args?['index'] as int?) ?? 0;
          return MaterialPageRoute(
            builder: (_) => ProductDetailPage(productIds: ids, initialIndex: index),
          );
        }
        if (settings.name == '/discounted-products') {
          return MaterialPageRoute(
            builder: (_) => const DiscountedProductsPage(),
          );
        }
        if (settings.name == '/wishlist') {
          return MaterialPageRoute(
            builder: (_) => const WishlistPage(),
          );
        }
        if (settings.name == '/profile') {
          return MaterialPageRoute(
            builder: (_) => const ProfilePage(),
          );
        }
        if (settings.name == '/cart') {
          return MaterialPageRoute(
            builder: (_) => const CartPage(),
          );
        }
        if (settings.name == '/search') {
          return MaterialPageRoute(
            builder: (_) => const SearchPage(),
          );
        }
        return null;
          },
        );
      },
    );
  }
}