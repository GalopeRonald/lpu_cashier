import 'package:flutter/material.dart';
import 'dart:async';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/custom_input.dart';
import '../portal/home_portal_screen.dart';
import 'register_screen.dart';

// --- LOGIN SCREEN (Recreates login.html) ---
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController(text: '');
  final _nameController = TextEditingController(text: '');
  bool _isLoading = false;

  void _handleLogin() {
    setState(() => _isLoading = true);

    Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      final id = _idController.text;
      final name = _nameController.text;
      final success = AuthService().login(id, name);

      setState(() => _isLoading = false);

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePortalScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter valid credentials or register first.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const RedBackgroundShape(),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                surfaceTintColor: Colors.white,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Welcome\nLPU!', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.lpuRed, fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 8),
                      const Text('Decentralized Cashier & Queue Platform', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 30),
                      CustomInput(controller: _idController, hint: 'Student Number / Admin ID', icon: Icons.badge_outlined),
                      const SizedBox(height: 15),
                      CustomInput(controller: _nameController, hint: 'Full Name', icon: Icons.person_outline),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.lpuRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 5,
                          ),
                          child: Text(_isLoading ? 'Authenticating...' : 'Login', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterScreen()));
                        },
                        child: const Text('Create a Student Account', style: TextStyle(color: Colors.grey, fontSize: 12, decoration: TextDecoration.underline)),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}