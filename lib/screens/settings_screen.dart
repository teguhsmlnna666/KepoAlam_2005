import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/journal_provider.dart';
import '../providers/theme_provider.dart';
import '../services/auth_service.dart';

/// Halaman Pengaturan.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final auth = context.read<AuthService>();
    final themeProvider = context.watch<ThemeProvider>();
    final total = context.watch<JournalProvider>().entries.length;
    final isDark = themeProvider.mode == ThemeMode.dark ||
    (themeProvider.mode == ThemeMode.system &&
        MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final email = auth.currentEmail ?? '-';

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      children: [
        const Text(
          'Pengaturan',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.primary,
              foregroundColor: scheme.onPrimary,
              child: Text(email.substring(0, 1).toUpperCase()),
            ),
            title: const Text('Akun'),
            subtitle: Text(email),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            value: isDark,
            onChanged: (value) => themeProvider.setDark(value),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: const Text('Temuan di jurnal'),
                trailing: Text(
                  '$total',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.public),
                title: Text('Sumber data'),
                subtitle: Text('iNaturalist (api.inaturalist.org)'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => auth.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar'),
          style: OutlinedButton.styleFrom(
            foregroundColor: scheme.error,
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }
}