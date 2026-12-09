import 'package:flutter/material.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'providers/taxon_provider.dart';

void main() {
  runApp(const KepoAlamApp());
}

class KepoAlamApp extends StatelessWidget {
  const KepoAlamApp({super.key});

    @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TaxonProvider()..load(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'KepoAlam 2005',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        initialRoute: '/',
        routes: {
          '/': (context) => const MainScreen(),
        },
      ),
    );
  }
}