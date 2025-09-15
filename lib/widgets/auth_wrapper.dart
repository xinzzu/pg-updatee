import 'package:flutter/material.dart';
import 'package:pgcard/services/auth_service.dart';
import 'package:pgcard/services/token_service.dart';
import 'package:pgcard/pages/login/login.dart';
import 'package:pgcard/pages/main/main.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  _AuthWrapperState createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      final tokenService = TokenService();
      final authService = AuthService();

      // Migrasi token lama jika ada
      await tokenService.migrateOldToken();

      // Cek apakah ada token
      final hasToken = await tokenService.hasToken();

      if (!hasToken) {
        setState(() {
          _isAuthenticated = false;
          _isLoading = false;
        });
        return;
      }

      // Validasi token
      final isValid = await authService.validateToken();

      setState(() {
        _isAuthenticated = isValid;
        _isLoading = false;
      });
    } catch (e) {
      print('Error checking auth status: $e');
      setState(() {
        _isAuthenticated = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Memuat...'),
            ],
          ),
        ),
      );
    }

    return _isAuthenticated ? const MainScreen() : const LoginScreen();
  }
}
