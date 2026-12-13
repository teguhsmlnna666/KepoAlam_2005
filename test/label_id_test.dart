import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/utils/label_id.dart';

void main() {
  test('tanggalId memformat tanggal ke bahasa Indonesia', () {
    expect(tanggalId(DateTime(2026, 12, 11)), '11 Des 2026');
  });

  test('tanggalId tanpa nol di depan dan bulan Mei', () {
    expect(tanggalId(DateTime(2026, 5, 1)), '1 Mei 2026');
  });
}