import 'package:flutter/material.dart';

import '../widgets/auth_form.dart';
import '../widgets/app_logo.dart';

/// Halaman Masuk.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const AppLogo(size: 88),
                const SizedBox(height: 16),
                AuthForm(
                  isRegister: false,
                  onSwitchMode: () => Navigator.pushNamed(context, '/register'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}