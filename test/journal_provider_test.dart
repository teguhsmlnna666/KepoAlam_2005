import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/models/taxon.dart';
import 'package:kepoalam_2005/providers/journal_provider.dart';

import 'fakes.dart';

void main() {
  final taxon = Taxon(
    id: 1,
    name: 'Pycnonotus aurigaster',
    rank: 'species',
    commonName: 'Kutilang',
    observationsCount: 10,
  );

  test('add menyimpan, dan spesies yang sama tidak ganda', () async {
    final p = JournalProvider(
      MemoryJournalStore(),
      FakeAuthService(initialEmail: 'a@b.com'),
    );
    await p.add(taxon);
    await p.add(taxon);
    expect(p.entries.length, 1);
    expect(p.isSaved(1), isTrue);
  });

  test('remove menghapus entri', () async {
    final p = JournalProvider(
      MemoryJournalStore(),
      FakeAuthService(initialEmail: 'a@b.com'),
    );
    await p.add(taxon);
    await p.remove(p.entries.first.id!);
    expect(p.entries, isEmpty);
  });

  test('jurnal tiap akun terpisah', () async {
    final auth = FakeAuthService(initialEmail: 'a@b.com');
    final p = JournalProvider(MemoryJournalStore(), auth);
    await p.add(taxon);

    await auth.signIn('lain@b.com', 'benar123');
    await p.load();
    expect(p.isSaved(1), isFalse);
  });
}