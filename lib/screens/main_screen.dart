import 'package:flutter/material.dart';

import 'explore_screen.dart';
import 'journal_screen.dart';
import 'settings_screen.dart';

import 'package:provider/provider.dart';

import '../providers/journal_provider.dart';

/// Halaman utama dengan menu navigasi bawah.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    ExploreScreen(),
    JournalScreen(),
    SettingsScreen(),
  ];

  /// Pindah ke tab yang dipilih.
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    // setelah frame pertama, supaya tidak memanggil notifyListeners saat build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<JournalProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.search), label: 'Jelajah'),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Jurnal',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Pengaturan',
          ),
        ],
      ),
    );
  }
}
