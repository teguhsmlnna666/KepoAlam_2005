import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/taxon_provider.dart';
import 'screens/auth_gate.dart';
import 'screens/register_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KepoAlamApp());
}

class KepoAlamApp extends StatelessWidget {
  /// Diisi FakeAuthService saat pengujian; null = pakai Firebase sungguhan.
  final AuthService? authService;

  const KepoAlamApp({super.key, this.authService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => authService ?? FirebaseAuthService(),
        ),
        ChangeNotifierProvider(create: (_) => TaxonProvider()..load()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'KepoAlam 2005',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthGate(),
          '/register': (context) => const RegisterScreen(),
        },
      ),
    );
  }
}