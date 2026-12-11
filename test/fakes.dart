import 'dart:async';

import 'package:kepoalam_2005/services/auth_service.dart';
import 'package:kepoalam_2005/data/journal_database.dart';
import 'package:kepoalam_2005/models/journal_entry.dart';

/// Pengganti AuthService untuk tes: tanpa Firebase dan tanpa internet.
/// Password yang benar: "benar123".
class FakeAuthService implements AuthService {
  FakeAuthService({String? initialEmail}) : _email = initialEmail;

  String? _email;
  final _controller = StreamController<String?>.broadcast();

  @override
  Stream<String?> authStateChanges() async* {
    yield _email;
    yield* _controller.stream;
  }

  @override
  String? get currentEmail => _email;

  @override
  String? get currentUid => _email;

  @override
  Future<void> signIn(String email, String password) async {
    if (password != 'benar123') {
      throw AuthException('Email atau password salah.');
    }
    _email = email;
    _controller.add(email);
  }

  @override
  Future<void> register(String email, String password) async {
    _email = email;
    _controller.add(email);
  }

  @override
  Future<void> signOut() async {
    _email = null;
    _controller.add(null);
  }
}

/// Pengganti JournalStore untuk tes: data di memori, tanpa SQLite.
class MemoryJournalStore implements JournalStore {
  final List<JournalEntry> _rows = [];
  int _nextId = 1;

  @override
  Future<List<JournalEntry>> getAll(String uid) async =>
      _rows.where((e) => e.uid == uid).toList();

  @override
  Future<void> insert(JournalEntry entry) async {
    final ada = _rows.any(
      (e) => e.uid == entry.uid && e.taxonId == entry.taxonId,
    );
    if (!ada) _rows.add(entry.copyWith(id: _nextId++));
  }

  @override
  Future<void> updateNote(int id, String note) async {
    final i = _rows.indexWhere((e) => e.id == id);
    if (i != -1) _rows[i] = _rows[i].copyWith(note: note);
  }

  @override
  Future<void> delete(int id) async => _rows.removeWhere((e) => e.id == id);
}