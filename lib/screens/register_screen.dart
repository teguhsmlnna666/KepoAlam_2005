import 'package:flutter/material.dart';

import '../widgets/auth_form.dart';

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
            child: AuthForm(
              isRegister: true,
              onSwitchMode: () => Navigator.pop(context),
              onSuccess: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ),
        ),
      ),
    );
  }
}