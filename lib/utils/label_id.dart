const Map<String, String> _rankId = {
  'kingdom': 'Kerajaan',
  'phylum': 'Filum',
  'class': 'Kelas',
  'order': 'Bangsa',
  'family': 'Suku',
  'genus': 'Marga',
  'species': 'Spesies',
  'subspecies': 'Anak jenis',
};

const Map<String, String> _kategoriId = {
  'Aves': 'Burung',
  'Plantae': 'Tumbuhan',
  'Insecta': 'Serangga',
  'Actinopterygii': 'Ikan',
  'Mammalia': 'Mamalia',
  'Reptilia': 'Reptil',
  'Amphibia': 'Amfibi',
  'Arachnida': 'Laba-laba',
  'Mollusca': 'Moluska',
  'Fungi': 'Jamur',
  'Animalia': 'Hewan',
};

String rankLabel(String rank) => _rankId[rank] ?? rank;

String kategoriLabel(String? iconicTaxonName) =>
    _kategoriId[iconicTaxonName] ?? (iconicTaxonName ?? 'Lainnya');