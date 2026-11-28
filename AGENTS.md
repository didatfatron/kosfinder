# AGENTS.md — Aturan Pengembangan KosFinder

Dokumen ini menjadi pedoman wajib bagi setiap pengembang dan agen AI yang mengerjakan repository **KosFinder**.

## 1. Bahasa, Framework, dan Ruang Lingkup
- Gunakan **Flutter** dan **Dart** (target Android versi pertama).
- Backend menggunakan **Supabase** (PostgreSQL, Supabase Auth, PostgREST).
- Setiap fitur dan perubahan **harus merujuk pada** [ide.md](docs/input/ide.md) dan [PRD.md](docs/PRD.md).
- **Dilarang menambahkan fitur di luar ruang lingkup versi pertama**, yaitu: pembayaran online, chat, ulasan dan rating, rekomendasi AI, verifikasi identitas pemilik, upload foto, dan peta.

## 2. Arsitektur Berlapis
Seluruh fitur aplikasi wajib mengikuti alur dependensi satu arah:

`UI → Provider → Repository → Service → Supabase`

Pemisahan tanggung jawab per layer:
1. **UI (`lib/ui/screens/`, `lib/ui/widgets/`)**
   - Menampilkan state dari Provider dan meneruskan aksi pengguna ke Provider.
   - Tidak boleh memanggil `Repository`, `Service`, atau `SupabaseClient` secara langsung.
   - Wajib menangani seluruh kondisi state: loading, data tersedia, data kosong (pesan sesuai PRD), dan error koneksi (pesan kesalahan + tombol **Coba Lagi**).
2. **Provider (`lib/providers/`)**
   - Mengelola state UI, validasi alur interaksi, dan memanggil `Repository`.
   - Tidak boleh berisi query database atau detail SDK Supabase secara langsung.
3. **Repository (`lib/repositories/`)**
   - Menjembatani `Provider` dengan `Service`.
   - Mengonversi respons mentah menjadi model Dart (`lib/models/*_model.dart`) dan memetakan error teknis menjadi error domain yang jelas.
4. **Service (`lib/services/`)**
   - Satu-satunya layer yang berkomunikasi langsung dengan `SupabaseClient` (Auth dan PostgREST).
   - Mengirim query, filter, mutasi data, dan permintaan autentikasi ke Supabase.

Detail lengkap arsitektur tercantum pada [ARCHITECTURE.md](docs/ARCHITECTURE.md).

## 3. Konvensi Penamaan Kode
Gunakan penamaan yang konsisten di seluruh codebase:
- **File dan direktori**: `snake_case` (contoh: `kos_list_screen.dart`, `kos_provider.dart`).
- **Class, enum, typedef**: `PascalCase` (contoh: `KosModel`, `KosRepository`).
- **Variabel, fungsi, parameter, property**: `camelCase` (contoh: `hargaBulanan`, `fetchKosList`).
- **Konstanta**: `lowerCamelCase` atau `kPascalCase` untuk konstanta global yang konsisten.
- **Suffix file & class**:
  - Halaman: `*_screen.dart` (`KosListScreen`, `KosDetailScreen`)
  - Komponen reusable: `*_widget.dart` (`KosCardWidget`)
  - State management: `*_provider.dart` (`KosProvider`, `AuthProvider`)
  - Akses domain data: `*_repository.dart` (`KosRepository`, `AuthRepository`)
  - Integrasi eksternal: `*_service.dart` (`SupabaseKosService`, `SupabaseAuthService`)
  - Model data: `*_model.dart` (`KosModel`)

## 4. Keamanan dan Konfigurasi Rahasia
- **Dilarang keras** menaruh API key, password, token, atau secret apa pun di dalam source code, file konfigurasi yang di-commit, maupun file test.
- **Dilarang keras** menggunakan Supabase `service_role` key di aplikasi Flutter.
- Konfigurasi Supabase **wajib** disuntikkan saat build/run menggunakan `--dart-define`:
  - `SUPABASE_URL`
  - `SUPABASE_ANON_KEY` (anon/publishable key)
- Penegakan kepemilikan data kos (`owner_id`) dan pembatasan akses tabel (`kos` terbaca publik; `profiles` hanya `SELECT` untuk pemilik sendiri karena pembuatan profil dilakukan trigger database dan v1 tidak memiliki fitur edit profil) wajib dikawal di level database menggunakan **Row Level Security (RLS)** pada Supabase, bukan hanya validasi di sisi UI/Flutter.

## 5. Kualitas Kode dan Pengujian
- Setiap perubahan kode harus lolos analisis statis (`flutter analyze`) tanpa warning/error baru.
- Setiap perubahan logika atau UI sesuai PRD harus disertai pengujian yang relevan di folder `test/` (unit test untuk Model/Repository/Provider dan widget test untuk alur UI utama seperti daftar kosong, error + coba lagi, filter, dan form).
- Jangan men-commit perubahan sebelum `flutter test` yang relevan lulus.
