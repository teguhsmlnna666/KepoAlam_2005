import 'package:flutter/foundation.dart';

import '../data/journal_database.dart';
import '../models/journal_entry.dart';
import '../models/taxon.dart';
import '../services/auth_service.dart';

class JournalProvider extends ChangeNotifier {
  JournalProvider(this._store, this._auth);

  final JournalStore _store;
  final AuthService _auth;

  List<JournalEntry> _entries = [];
  bool _disposed = false;

  List<JournalEntry> get entries => _entries;

  /// Dipakai UI tanpa await: cukup membaca daftar di memori.
  bool isSaved(int taxonId) => _entries.any((e) => e.taxonId == taxonId);

  /// Muat jurnal milik pengguna yang sedang login.
  Future<void> load() async {
    final uid = _auth.currentUid;
    _entries = uid == null ? [] : await _store.getAll(uid);
    notifyListeners();
  }

  Future<void> add(Taxon taxon) async {
    final uid = _auth.currentUid;
    if (uid == null) return;
    await _store.insert(JournalEntry.fromTaxon(taxon, uid));
    await load();
  }

  Future<void> remove(int id) async {
    _entries.removeWhere((e) => e.id == id); // tampilan langsung berubah
    notifyListeners();
    await _store.delete(id);
  }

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
