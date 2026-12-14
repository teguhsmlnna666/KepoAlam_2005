import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/data/journal_database.dart';
import 'package:kepoalam_2005/models/journal_entry.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Membuat jurnal contoh.
JournalEntry entri(String uid, int taxonId) => JournalEntry(
      uid: uid,
      taxonId: taxonId,
      commonName: 'Kutilang',
      scientificName: 'Pycnonotus aurigaster',
      category: 'Burung',
      seenAt: DateTime(2026, 12, 11),
    );

void main() {
  sqfliteFfiInit();
  late JournalDatabase db;

  setUp(() {
    db = JournalDatabase(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });
  tearDown(() => db.close());

  test('getAll hanya mengembalikan data milik uid tersebut', () async {
    await db.insert(entri('A', 1));
    await db.insert(entri('B', 2));
    final milikA = await db.getAll('A');
    expect(milikA.length, 1);
    expect(milikA.first.taxonId, 1);
  });

  test('spesies yang sama untuk uid yang sama tidak ganda', () async {
    await db.insert(entri('A', 1));
    await db.insert(entri('A', 1));
    expect((await db.getAll('A')).length, 1);
  });

  test('updateNote dan delete', () async {
    await db.insert(entri('A', 1));
    final id = (await db.getAll('A')).first.id!;

    await db.updateNote(id, 'Di depan kampus');
    expect((await db.getAll('A')).first.note, 'Di depan kampus');

    await db.delete(id);
    expect(await db.getAll('A'), isEmpty);
  });
}