import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/journal_entry.dart';
import '../providers/journal_provider.dart';
import '../widgets/journal_card.dart';
import '../widgets/fade_slide_in.dart';

/// Halaman Jurnal.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key});

  /// Mengubah catatan jurnal.
  Future<void> _editNote(BuildContext context, JournalEntry entry) async {
    final journal = context.read<JournalProvider>(); // dibaca sebelum await
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _NoteDialog(entry: entry),
    );
    if (note != null) await journal.updateNote(entry.id!, note);
  }

  /// Menanyakan konfirmasi hapus.
  Future<bool> _askDelete(BuildContext context, JournalEntry entry) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus dari jurnal?'),
        content: Text('${entry.commonName} akan dihapus dari jurnalmu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    return yes == true;
  }

  /// Menghapus jurnal setelah dikonfirmasi.
  Future<void> _confirmDelete(BuildContext context, JournalEntry entry) async {
    final journal = context.read<JournalProvider>(); // dibaca sebelum await
    if (await _askDelete(context, entry)) await journal.remove(entry.id!);
  }

  @override
  Widget build(BuildContext context) {
    final entries = context.watch<JournalProvider>().entries;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jurnal Saya',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(
                entries.isEmpty
                    ? 'Catat spesies yang kamu temui'
                    : '${entries.length} temuan tersimpan di perangkat ini',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 56,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Jurnalmu masih kosong.\nSimpan spesies dari tab Jelajah.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  itemCount: entries.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return FadeSlideIn(
                      key: ValueKey('anim-${entry.id}'),
                      index: index,
                      child: Dismissible(
                        key: ValueKey('hapus-${entry.id}'),
                        direction: DismissDirection.endToStart, // hanya geser ke kiri
                        confirmDismiss: (_) => _askDelete(context, entry),
                        onDismissed: (_) =>
                            context.read<JournalProvider>().remove(entry.id!),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: scheme.error,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.delete_outline, color: scheme.onError),
                        ),
                        child: JournalCard(
                          entry: entry,
                          onEdit: () => _editNote(context, entry),
                          onDelete: () => _confirmDelete(context, entry),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Dialog untuk mengisi catatan.
class _NoteDialog extends StatefulWidget {
  final JournalEntry entry;

  const _NoteDialog({required this.entry});

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.entry.note);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Catatan: ${widget.entry.commonName}'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLines: 4,
        maxLength: 200,
        decoration: const InputDecoration(
          hintText: 'Di mana dan kapan kamu melihatnya?',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}