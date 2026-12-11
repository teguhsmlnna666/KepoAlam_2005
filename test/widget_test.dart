import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/main.dart';

import 'fakes.dart';

void main() {
  testWidgets('Sudah login -> tampil bottom navigation', (tester) async {
    await tester.pumpWidget(
      KepoAlamApp(
        authService: FakeAuthService(initialEmail: 'a@b.com'),
        journalStore: MemoryJournalStore(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}