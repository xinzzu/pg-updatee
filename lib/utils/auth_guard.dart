import 'package:flutter/material.dart';
import 'package:pgcard/services/auth_service.dart';
import 'package:pgcard/pages/login/login.dart';

class AuthGuard {
  static final AuthGuard _instance = AuthGuard._internal();
  factory AuthGuard() => _instance;
  AuthGuard._internal();

  static GlobalKey<NavigatorState>? navigatorKey;

  // Method untuk logout dan redirect ke login
  static Future<void> forceLogout({String? message}) async {
    final authService = AuthService();
    await authService.logout();

    if (navigatorKey?.currentState != null) {
      // Tampilkan pesan jika ada
      if (message != null) {
        ScaffoldMessenger.of(navigatorKey!.currentContext!).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // Redirect ke login page
      navigatorKey!.currentState!.pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  // Method untuk mengecek status autentikasi
  static Future<bool> checkAuthStatus() async {
    final authService = AuthService();
    return await authService.validateToken();
  }
}
