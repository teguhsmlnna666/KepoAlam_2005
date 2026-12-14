import 'package:flutter/foundation.dart';

import '../data/journal_database.dart';
import '../models/journal_entry.dart';
import '../models/taxon.dart';
import '../services/auth_service.dart';

/// Mengatur daftar jurnal milik pengguna.
class JournalProvider extends ChangeNotifier {
  JournalProvider(this._store, this._auth);

  final JournalStore _store;
  final AuthService _auth;

  List<JournalEntry> _entries = [];
  bool _disposed = false;

  List<JournalEntry> get entries => _entries;

  /// Mengecek apakah spesies sudah ada di jurnal.
  bool isSaved(int taxonId) => _entries.any((e) => e.taxonId == taxonId);

  /// Memuat jurnal pengguna yang sedang masuk.
  Future<void> load() async {
    final uid = _auth.currentUid;
    _entries = uid == null ? [] : await _store.getAll(uid);
    notifyListeners();
  }

  /// Menyimpan spesies ke jurnal.
  Future<void> add(Taxon taxon) async {
    final uid = _auth.currentUid;
    if (uid == null) return;
    await _store.insert(JournalEntry.fromTaxon(taxon, uid));
    await load();
  }

  /// Menghapus jurnal.
  Future<void> remove(int id) async {
    _entries.removeWhere((e) => e.id == id); // tampilan langsung berubah
    notifyListeners();
    await _store.delete(id);
  }

  /// Mengubah catatan jurnal.
  Future<void> updateNote(int id, String note) async {
    await _store.updateNote(id, note);
    await load();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
