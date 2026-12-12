import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/taxon_provider.dart';
import 'screens/auth_gate.dart';
import 'screens/register_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';
import 'data/journal_database.dart';
import 'providers/journal_provider.dart';
import 'providers/theme_provider.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const KepoAlamApp());
}

class KepoAlamApp extends StatelessWidget {
  /// Diisi objek tiruan saat pengujian; null = pakai yang sungguhan.
  final AuthService? authService;
  final JournalStore? journalStore;

  const KepoAlamApp({super.key, this.authService, this.journalStore});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => authService ?? FirebaseAuthService(),
        ),
        ChangeNotifierProvider(create: (_) => TaxonProvider()..load()),
        ChangeNotifierProvider(
          create: (context) => JournalProvider(
            journalStore ?? JournalDatabase(),
            context.read<AuthService>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..load()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) => MaterialApp(
          title: 'KepoAlam 2005',
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeProvider.mode, // dulu: ThemeMode.system
          initialRoute: '/',
          routes: {
            '/': (context) => const AuthGate(),
            '/register': (context) => const RegisterScreen(),
          },
        ),
      ),
    );
  }
}