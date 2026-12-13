# KepoAlam 2005

Aplikasi Flutter untuk menjelajahi flora dan fauna Indonesia, dan menyimpan
temuan ke jurnal pribadi. Proyek akhir Aplikasi Mobile (DIF61144/DIF61145),
Informatika, Universitas Andalas.

- Nama: Teguh Esa Maulanna
- applicationId: `dev.appmob.teguh.kepoalam_2005`

## Fitur

- Masuk dan daftar (Firebase Authentication, email dan kata sandi)
- Jelajah spesies: pencarian, filter kategori (Semua, Burung, Bunga, Ikan),
  muat lebih banyak
- Detail spesies: foto (Hero), nama ilmiah, statistik, tautan Wikipedia
- Jurnal pribadi per akun: simpan, edit catatan, hapus (menu atau geser)
- Pengaturan: mode gelap, jumlah temuan, keluar

## Teknologi

Flutter, Provider (ChangeNotifier), http, sqflite, shared_preferences,
firebase_auth, url_launcher.

## Layanan eksternal

### iNaturalist API v1 (tanpa API key)

- Endpoint: `GET https://api.inaturalist.org/v1/taxa`
- Parameter: `rank=species`, `locale=id`, `per_page`, `page`, `q`, `taxon_id`
- Batas wajar pemakaian: maksimal 60 permintaan per menit.
- Hanya spesies yang punya nama umum bahasa Indonesia yang ditampilkan.
- Atribusi foto ditampilkan pada halaman detail (field `attribution`).
- Data dan foto milik kontributor iNaturalist; lisensi mengikuti masing-masing foto.

### Firebase (proyek milik sendiri, paket Spark)

- Dipakai untuk Authentication metode email dan kata sandi.
- `lib/firebase_options.dart` dan `android/app/google-services.json` ikut
  di-commit karena berisi konfigurasi klien Firebase, bukan rahasia.
  Akses data dilindungi oleh aturan dan autentikasi Firebase.

## Penyimpanan lokal

### SQLite (`kepoalam.db`, versi 1), tabel `journal`

| Kolom           | Tipe    | Keterangan                          |
|-----------------|---------|-------------------------------------|
| id              | INTEGER | Primary key, autoincrement          |
| uid             | TEXT    | UID pengguna Firebase               |
| taxon_id        | INTEGER | ID spesies di iNaturalist           |
| common_name     | TEXT    | Nama umum (Indonesia)               |
| scientific_name | TEXT    | Nama ilmiah                         |
| category        | TEXT    | Kategori (Burung, Tumbuhan, dst.)   |
| photo_url       | TEXT    | URL foto (boleh kosong)             |
| note            | TEXT    | Catatan pengguna, default kosong    |
| seen_at         | TEXT    | Waktu disimpan (ISO 8601)           |

Batasan: `UNIQUE(uid, taxon_id)`, sehingga satu spesies hanya sekali per akun.

### shared_preferences

| Kunci       | Tipe | Keterangan                                              |
|-------------|------|---------------------------------------------------------|
| `dark_mode` | bool | true = gelap, false = terang. Tidak ada = ikut sistem.  |

## Struktur folder

- `lib/models`: Taxon, JournalEntry, ExploreCategory
- `lib/services`: TaxonService (REST), AuthService (Firebase)
- `lib/providers`: TaxonProvider, JournalProvider, ThemeProvider
- `lib/data`: JournalDatabase (SQLite)
- `lib/screens`, `lib/widgets`, `lib/theme`, `lib/utils`
- `test/`: tes unit dan widget

## Menjalankan

    flutter pub get
    flutter run
    flutter test --concurrency=1

## Build rilis

Buat keystore sendiri, salin `android/key.properties.example` menjadi
`android/key.properties`, isi dengan data keystore, lalu:

    flutter build apk --release

Keystore dan `key.properties` tidak disimpan di repo.