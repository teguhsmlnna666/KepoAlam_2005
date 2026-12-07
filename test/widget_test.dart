import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/main.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Aplikasi menampilkan bottom navigation', (tester) async {
    await tester.pumpWidget(const KepoAlamApp());
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}