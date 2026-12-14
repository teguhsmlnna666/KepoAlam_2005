import 'package:flutter/material.dart';

import '../widgets/app_logo.dart';
import '../widgets/auth_form.dart';

/// Halaman Daftar.
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const AppLogo(size: 88),
                const SizedBox(height: 16),
                AuthForm(
                  isRegister: true,
                  onSwitchMode: () => Navigator.pop(context),
                  onSuccess: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
