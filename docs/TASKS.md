# Rencana Implementasi Bertahap (TASKS): KosFinder

Dokumen ini memecah implementasi versi pertama aplikasi Android **KosFinder** menjadi tugas-tugas kecil berbasis *vertical slices* sesuai [ide.md](input/ide.md), [PRD.md](PRD.md), [ARCHITECTURE.md](ARCHITECTURE.md), [001_init.sql](../supabase/migrations/001_init.sql), dan aturan pada [AGENTS.md](../AGENTS.md).

Seluruh slice mengikuti arsitektur berlapis satu arah:
`UI → Provider → Repository → Service → Supabase`

---

## 1. Project Setup

### T-01: Konfigurasi Dependency, Konstanta Fasilitas, dan Formatter Rupiah
- **Tujuan**: Menambahkan dependency inti (`supabase_flutter`, `provider`) ke proyek Flutter serta menyediakan konstanta 5 fasilitas PRD (`Wi-Fi`, `AC`, `kamar mandi dalam`, `parkir`, `dapur`) dan formatter harga bulanan dalam Rupiah.
- **File yang Diubah/Dibuat**:
  - `pubspec.yaml`
  - `lib/core/constants/kos_constants.dart`
  - `lib/core/utils/currency_formatter.dart`
  - `test/core/currency_formatter_test.dart`
- **Dependensi**: Tidak ada.
- **Cara Verifikasi**:
  - Jalankan `flutter pub get`.
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/core/currency_formatter_test.dart` untuk memastikan format harga Rupiah per bulan sesuai.

### T-02: Konfigurasi Environment Supabase (`--dart-define`) dan Error Domain
- **Tujuan**: Menyediakan `SupabaseConfig` yang memisahkan pembacaan compile-time environment (`String.fromEnvironment` untuk `SUPABASE_URL` dan `SUPABASE_ANON_KEY`) dari logika validasi konfigurasi (misalnya melalui konstruktor/method validasi terpisah agar mudah diuji dengan nilai kosong maupun terisi tanpa bergantung pada perubahan environment saat runtime), tanpa secret di source code maupun `service_role`, serta definisi exception domain (`AppException`) untuk error koneksi, autentikasi, dan penolakan akses RLS.
- **File yang Diubah/Dibuat**:
  - `lib/core/config/supabase_config.dart`
  - `lib/core/errors/app_exception.dart`
  - `test/core/supabase_config_test.dart`
- **Dependensi**: `T-01`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/core/supabase_config_test.dart` untuk memverifikasi validasi konfigurasi kosong dan terisi secara terisolasi.

### T-03: Inisialisasi Aplikasi dan Kerangka Root
- **Tujuan**: Menginisialisasi `Supabase.initialize` menggunakan `SupabaseConfig` saat aplikasi dimulai, serta menyiapkan `MyApp` (`KosFinderApp`) dengan kerangka `MultiProvider` dan `MaterialApp` awal yang bersih untuk menerima screen dari slice berikutnya.
- **File yang Diubah/Dibuat**:
  - `lib/main.dart`
  - `test/widget_test.dart`
- **Dependensi**: `T-02`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/widget_test.dart` untuk memastikan widget root ter-render tanpa error.

---

## 2. Slice 1: Public Kos List & Detail (US-01, US-03)

### T-04: Model `KosModel` dan Enum `ViewState`
- **Tujuan**: Membuat `KosModel` yang memetakan seluruh kolom tabel `public.kos` (`id`, `owner_id`, `nama`, `alamat`, `area`, `harga_bulanan`, `fasilitas`, `deskripsi`, `jumlah_kamar_tersedia`, `created_at`, `updated_at`) beserta enum status UI (`initial`, `loading`, `loaded`, `empty`, `error`).
- **File yang Diubah/Dibuat**:
  - `lib/models/kos_model.dart`
  - `lib/core/constants/view_state.dart`
  - `test/models/kos_model_test.dart`
- **Dependensi**: `T-01`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/models/kos_model_test.dart` untuk memverifikasi `fromJson` dan `toJson` pada seluruh field kos.

### T-05: Service & Repository untuk Baca Daftar dan Detail Kos
- **Tujuan**: Mengimplementasikan query `SELECT` publik pada `SupabaseKosService` (daftar kos dan detail kos berdasarkan `id`) serta `KosRepository` untuk konversi ke `KosModel` dan pemetaan exception jaringan/PostgREST menjadi `AppException`.
- **File yang Diubah/Dibuat**:
  - `lib/services/supabase_kos_service.dart`
  - `lib/repositories/kos_repository.dart`
  - `test/repositories/kos_repository_test.dart`
- **Dependensi**: `T-02`, `T-04`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/repositories/kos_repository_test.dart` dengan fake/mock service untuk skenario data tersedia, data kosong, dan kegagalan koneksi Supabase.

### T-06: `KosProvider` untuk Daftar Kos Publik & Detail Kos
- **Tujuan**: Membuat `KosProvider` yang mengelola state loading, data tersedia, data kosong, dan error koneksi saat memuat daftar kos tanpa login maupun saat mengambil detail satu kos.
- **File yang Diubah/Dibuat**:
  - `lib/providers/kos_provider.dart`
  - `test/providers/kos_provider_test.dart`
- **Dependensi**: `T-05`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/providers/kos_provider_test.dart` untuk memverifikasi transisi state `loading → loaded`, `loading → empty`, dan `loading → error`.

### T-07: UI Daftar Kos Publik dan Komponen State (Loading, Kosong, Error + Coba Lagi)
- **Tujuan**: Membangun `KosListScreen`, `KosCardWidget` (nama, area, harga per bulan Rupiah, fasilitas, jumlah kamar tersedia), `EmptyStateWidget`, dan `ErrorStateWidget` (pesan kesalahan + tombol **Coba Lagi**), serta menghubungkannya sebagai halaman utama pada `main.dart`.
- **File yang Diubah/Dibuat**:
  - `lib/ui/screens/kos_list_screen.dart`
  - `lib/ui/widgets/kos_card_widget.dart`
  - `lib/ui/widgets/empty_state_widget.dart`
  - `lib/ui/widgets/error_state_widget.dart`
  - `lib/main.dart`
  - `test/ui/kos_list_screen_test.dart`
- **Dependensi**: `T-03`, `T-06`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/ui/kos_list_screen_test.dart` untuk memverifikasi tampilan indikator loading, daftar kartu kos, pesan data kosong, dan pesan error + aksi tombol **Coba Lagi**.

### T-08: UI Halaman Detail Kos (`KosDetailScreen`)
- **Tujuan**: Membangun `KosDetailScreen` yang menampilkan nama, alamat, area, harga bulanan dalam Rupiah, daftar fasilitas, deskripsi, dan jumlah kamar tersedia, lengkap dengan state loading dan error koneksi + tombol **Coba Lagi**, serta navigasi dari item di `KosListScreen`.
- **File yang Diubah/Dibuat**:
  - `lib/ui/screens/kos_detail_screen.dart`
  - `lib/ui/screens/kos_list_screen.dart`
  - `test/ui/kos_detail_screen_test.dart`
- **Dependensi**: `T-07`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/ui/kos_detail_screen_test.dart` untuk memverifikasi seluruh field detail kos tampil dan tombol **Coba Lagi** bekerja saat gagal memuat detail.

---

## 3. Slice 2: Search & Filter (US-02)

### T-09: Model `KosFilterModel` dan Dukungan Filter di Service & Repository
- **Tujuan**: Membuat `KosFilterModel` (kata kunci `area` atau `alamat`, rentang `harga_bulanan` dalam Rupiah, serta daftar fasilitas dari 5 pilihan PRD) dan menambahkan parameter query pencarian & penyaringan pada `SupabaseKosService` dan `KosRepository`.
- **File yang Diubah/Dibuat**:
  - `lib/models/kos_filter_model.dart`
  - `lib/services/supabase_kos_service.dart`
  - `lib/repositories/kos_repository.dart`
  - `test/models/kos_filter_model_test.dart`
  - `test/repositories/kos_repository_test.dart`
- **Dependensi**: `T-05`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/models/kos_filter_model_test.dart test/repositories/kos_repository_test.dart` untuk memverifikasi penerusan filter area/alamat, batas harga, dan multi-fasilitas.

### T-10: State Pencarian dan Filter pada `KosProvider`
- **Tujuan**: Memperbarui `KosProvider` untuk menyimpan kata kunci pencarian dan `KosFilterModel` aktif, memicu ulang pengambilan data saat filter diterapkan/direset, dan membedakan kondisi kosong awal vs hasil pencarian/filter tidak ditemukan.
- **File yang Diubah/Dibuat**:
  - `lib/providers/kos_provider.dart`
  - `test/providers/kos_provider_test.dart`
- **Dependensi**: `T-06`, `T-09`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/providers/kos_provider_test.dart` untuk menguji perubahan query pencarian, kombinasi filter harga & fasilitas, pesan tidak ditemukan, serta error koneksi saat menyaring.

### T-11: UI Kolom Pencarian Area/Alamat dan Filter Harga & Fasilitas
- **Tujuan**: Menambahkan input pencarian area/alamat dan widget filter (`KosFilterWidget`) untuk batas harga bulanan (Rupiah) serta 5 fasilitas (`Wi-Fi`, `AC`, `kamar mandi dalam`, `parkir`, `dapur`) pada `KosListScreen`, termasuk tampilan pesan tidak ditemukan dan error + tombol **Coba Lagi**.
- **File yang Diubah/Dibuat**:
  - `lib/ui/widgets/kos_filter_widget.dart`
  - `lib/ui/screens/kos_list_screen.dart`
  - `test/ui/kos_search_filter_test.dart`
- **Dependensi**: `T-07`, `T-10`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/ui/kos_search_filter_test.dart` untuk memverifikasi input pencarian, pemilihan filter harga & fasilitas, reset filter, dan pesan hasil filter kosong.

---

## 4. Slice 3: Owner Authentication (US-04)

### T-12: Model Profil Pemilik, `SupabaseAuthService`, dan `AuthRepository`
- **Tujuan**: Membuat `OwnerProfileModel` (baca-saja dari tabel `public.profiles` untuk pemilik sendiri), `SupabaseAuthService` (`signUp`, `signInWithPassword`, `signOut`, pembacaan sesi aktif & profil), serta `AuthRepository` yang memetakan error kredensial tidak valid dan kegagalan koneksi.
- **File yang Diubah/Dibuat**:
  - `lib/models/owner_profile_model.dart`
  - `lib/services/supabase_auth_service.dart`
  - `lib/repositories/auth_repository.dart`
  - `test/repositories/auth_repository_test.dart`
- **Dependensi**: `T-02`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/repositories/auth_repository_test.dart` untuk memverifikasi skenario daftar, login sukses, email/password salah, logout, dan error koneksi.

### T-13: `AuthProvider` untuk Registrasi, Login, dan Logout Pemilik
- **Tujuan**: Membuat `AuthProvider` untuk mengelola sesi pemilik kos, validasi dasar email & password, state loading, pesan error kredensial maupun error koneksi, serta mendaftarkannya ke `MultiProvider` di `main.dart`.
- **File yang Diubah/Dibuat**:
  - `lib/providers/auth_provider.dart`
  - `lib/main.dart`
  - `test/providers/auth_provider_test.dart`
- **Dependensi**: `T-03`, `T-12`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/providers/auth_provider_test.dart` untuk memverifikasi validasi input, perubahan status autentikasi, dan penanganan error.

### T-14: UI Halaman Registrasi & Login Pemilik (`OwnerAuthScreen`)
- **Tujuan**: Membangun `OwnerAuthScreen` dengan formulir email dan password (mode Login dan Daftar), pesan kesalahan validasi/kredensial serta error koneksi + tombol **Coba Lagi**, tombol akses pemilik pada `KosListScreen`, serta dukungan logout.
- **File yang Diubah/Dibuat**:
  - `lib/ui/screens/owner_auth_screen.dart`
  - `lib/ui/screens/kos_list_screen.dart`
  - `test/ui/owner_auth_screen_test.dart`
- **Dependensi**: `T-07`, `T-13`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/ui/owner_auth_screen_test.dart` untuk memverifikasi validasi form, alur login/daftar sukses, penolakan kredensial salah, dan error koneksi + coba lagi.

---

## 5. Slice 4: Owner CRUD (US-05, US-06)

### T-15: Operasi Mutasi & Daftar Kos Pemilik di Service & Repository
- **Tujuan**: Menambahkan method `fetchKosByOwner`, `insertKos`, `updateKos`, dan `deleteKos` pada `SupabaseKosService` serta `KosRepository`. Operasi `update` dan `delete` wajib memeriksa jumlah/daftar baris yang dikembalikan (`.select()`) agar dapat mendeteksi ketika 0 baris berhasil diubah atau dihapus akibat kebijakan RLS—tidak menganggap operasi berhasil hanya karena tidak muncul exception—dan memetakannya menjadi error penolakan akses (`AppException`), selain menangani error koneksi.
- **File yang Diubah/Dibuat**:
  - `lib/services/supabase_kos_service.dart`
  - `lib/repositories/kos_repository.dart`
  - `test/repositories/kos_repository_test.dart`
- **Dependensi**: `T-05`, `T-12`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/repositories/kos_repository_test.dart` untuk memverifikasi `insert`, `update`, `delete`, deteksi 0 baris terdampak (penolakan akses RLS saat menyentuh kos milik pengguna lain), dan error koneksi.

### T-16: `OwnerKosProvider` untuk Pengelolaan Kos Milik Sendiri
- **Tujuan**: Membuat `OwnerKosProvider` untuk memuat daftar kos milik pemilik yang login (`loading`, `loaded`, `empty`, `error`), menambah kos baru, mengubah data kos (termasuk `jumlah_kamar_tersedia`), menghapus kos, serta meneruskan pesan error koneksi atau penolakan akses RLS ke UI.
- **File yang Diubah/Dibuat**:
  - `lib/providers/owner_kos_provider.dart`
  - `lib/main.dart`
  - `test/providers/owner_kos_provider_test.dart`
- **Dependensi**: `T-13`, `T-15`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/providers/owner_kos_provider_test.dart` untuk memverifikasi skenario daftar kosong pemilik, tambah, ubah, hapus, penolakan akses kos milik pengguna lain, dan error koneksi.

### T-17: UI Halaman Pengelolaan Kos Pemilik (`OwnerKosListScreen`)
- **Tujuan**: Membangun `OwnerKosListScreen` yang menampilkan daftar kos milik pemilik yang login (dengan pesan kosong bila belum ada kos yang ditambahkan), tombol tambah/ubah/hapus (dengan dialog konfirmasi hapus), tombol logout, penanganan error koneksi + tombol **Coba Lagi**, serta penolakan akses jika aksi gagal otorisasi.
- **File yang Diubah/Dibuat**:
  - `lib/ui/screens/owner_kos_list_screen.dart`
  - `lib/ui/screens/owner_auth_screen.dart`
  - `test/ui/owner_kos_list_screen_test.dart`
- **Dependensi**: `T-14`, `T-16`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/ui/owner_kos_list_screen_test.dart` untuk memverifikasi tampilan kosong pemilik, aksi hapus kos, penolakan akses, dan error + tombol **Coba Lagi**.

### T-18: UI Formulir Tambah & Edit Kos (`OwnerKosFormScreen`)
- **Tujuan**: Membangun `OwnerKosFormScreen` untuk menambah dan mengubah data kos (nama, alamat, area, harga bulanan Rupiah, pilihan dari 5 fasilitas PRD, deskripsi, jumlah kamar tersedia) beserta validasi input, memastikan nilai input form tetap dipertahankan bila penyimpanan gagal karena error koneksi disertai pesan kesalahan dan tombol **Coba Lagi**, serta menyambungkan navigasi dari `OwnerKosListScreen`.
- **File yang Diubah/Dibuat**:
  - `lib/ui/screens/owner_kos_form_screen.dart`
  - `lib/ui/screens/owner_kos_list_screen.dart`
  - `test/ui/owner_kos_form_screen_test.dart`
- **Dependensi**: `T-17`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze`.
  - Jalankan `flutter test test/ui/owner_kos_form_screen_test.dart` untuk memverifikasi validasi form, tambah & edit kos sukses, serta input tetap terjaga saat error koneksi + tombol **Coba Lagi**.

---

## 6. Verifikasi Akhir

### T-19: Verifikasi Akhir Aplikasi, PRD, dan Keamanan RLS
- **Tujuan**: Melakukan pemeriksaan akhir menyeluruh atas keseluruhan implementasi aplikasi KosFinder terhadap acceptance criteria [PRD.md](PRD.md), aturan arsitektur berlapis pada [AGENTS.md](../AGENTS.md) dan [ARCHITECTURE.md](ARCHITECTURE.md), serta skenario keamanan RLS pada [001_init.sql](../supabase/migrations/001_init.sql) (akses publik hanya baca `kos`, pemilik hanya dapat menambah/mengubah/menghapus kos miliknya sendiri, penolakan akses 0 baris RLS pada update/delete milik pengguna lain, serta tanpa secret/key di kode).
- **File yang Diubah/Dibuat**:
  - Tidak ada perubahan kode fitur (hanya perbaikan bila ditemukan celah pada verifikasi atau penambahan test regresi di `test/` jika diperlukan).
- **Dependensi**: `T-18`.
- **Cara Verifikasi**:
  - Jalankan `flutter analyze` dan pastikan 0 error maupun warning.
  - Jalankan seluruh suite pengujian dengan `flutter test` dan pastikan seluruh unit test dan widget test lulus.
  - Periksa kesesuaian setiap user story (`US-01` s.d. `US-06`), batasan ruang lingkup v1, dan skenario penegakan keamanan RLS.
