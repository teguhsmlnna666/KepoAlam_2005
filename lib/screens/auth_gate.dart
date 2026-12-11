import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import 'login_screen.dart';
import 'main_screen.dart';

/// Menentukan halaman pertama berdasarkan status login.
/// Tidak ada Navigator.push: saat status berubah, StreamBuilder
/// membangun ulang dan menampilkan halaman yang sesuai.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Stream dibuat SEKALI di initState
  late final Stream<String?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = context.read<AuthService>().authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: _authStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final email = snapshot.data;
        return email == null ? const LoginScreen() : const MainScreen();
      },
    );
  }
}