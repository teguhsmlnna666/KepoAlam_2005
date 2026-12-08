import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/models/taxon.dart';

void main() {
  final json = {
    'id': 12345,
    'name': 'Pycnonotus aurigaster',
    'rank': 'species',
    'preferred_common_name': 'Kutilang',
    'iconic_taxon_name': 'Aves',
    'observations_count': 48210,
    'wikipedia_url': 'http://en.wikipedia.org/wiki/Sooty-headed_bulbul',
    'default_photo': {
      'medium_url': 'https://static.inaturalist.org/photos/1/medium.jpg',
      'attribution': '(c) seseorang, some rights reserved',
    },
  };

  test('fromJson membaca field dan menerjemahkan label', () {
    final t = Taxon.fromJson(json);
    expect(t.displayName, 'Kutilang');
    expect(t.rankText, 'Spesies');
    expect(t.kategoriText, 'Burung');
    expect(t.observationsCount, 48210);
    expect(t.wikipediaUrl, startsWith('https://'));
    expect(t.photoUrl, isNotNull);
  });

  test('tanpa nama Indonesia, commonName null dan displayName ilmiah', () {
    final tanpaNama = Map<String, dynamic>.from(json)
      ..remove('preferred_common_name')
      ..remove('default_photo');
    final t = Taxon.fromJson(tanpaNama);
    expect(t.commonName, isNull);
    expect(t.displayName, 'Pycnonotus aurigaster');
    expect(t.photoUrl, isNull);
  });
}