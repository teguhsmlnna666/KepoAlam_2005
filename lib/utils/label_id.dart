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

const List<String> _bulanId = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

String rankLabel(String rank) => _rankId[rank] ?? rank;

String kategoriLabel(String? iconicTaxonName) =>
    _kategoriId[iconicTaxonName] ?? (iconicTaxonName ?? 'Lainnya');

String tanggalId(DateTime d) => '${d.day} ${_bulanId[d.month - 1]} ${d.year}';    