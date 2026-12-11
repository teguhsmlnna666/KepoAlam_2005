import 'package:flutter/material.dart';

import '../widgets/auth_form.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: AuthForm(
              isRegister: false,
              onSwitchMode: () => Navigator.pushNamed(context, '/register'),
            ),
          ),
        ),
      ),
    );
  }
}