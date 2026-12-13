import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/widgets/app_logo.dart';

void main() {
  testWidgets('AppLogo menampilkan gambar dengan ukuran yang diminta', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: AppLogo(size: 64))),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 64);
    expect(image.height, 64);
  });
}