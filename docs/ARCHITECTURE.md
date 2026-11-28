# Arsitektur Aplikasi KosFinder

Dokumen ini menjelaskan arsitektur versi pertama aplikasi Android **KosFinder** berdasarkan [PRD.md](PRD.md) dan aturan pengembangan pada [../AGENTS.md](../AGENTS.md).

## 1. Gambaran Arsitektur

KosFinder menggunakan arsitektur berlapis dengan ketergantungan searah:

```text
UI (Screens / Widgets)
  ↓
Provider (State Management)
  ↓
Repository (Domain Mapping & Error Handling)
  ↓
Service (Supabase Client Wrapper)
  ↓
Supabase (Auth + PostgreSQL dengan RLS)
```

Prinsip utama:
- Pencari kos dapat mengakses data kos publik tanpa login (`anon` role di Supabase).
- Pemilik kos harus login menggunakan email dan password (`authenticated` role di Supabase).
- Keamanan kepemilikan data ditegakkan oleh database melalui **Row Level Security (RLS)**, bukan hanya oleh logika antarmuka Flutter.

### Struktur Direktori yang Direkomendasikan (`lib/`)
```text
lib/
├── core/
│   ├── config/          # Pembacaan --dart-define (SUPABASE_URL, SUPABASE_ANON_KEY)
│   ├── constants/       # Konstanta fasilitas PRD & format Rupiah
│   └── errors/          # Representasi error domain & koneksi
├── models/              # KosModel, OwnerProfileModel, KosFilterModel
├── services/            # SupabaseAuthService, SupabaseKosService
├── repositories/        # AuthRepository, KosRepository
├── providers/           # AuthProvider, KosProvider, OwnerKosProvider
└── ui/
    ├── screens/         # Halaman daftar, detail, login/register, kelola kos
    └── widgets/         # Komponen kartu kos, filter, state kosong, state error
```

---

## 2. Tanggung Jawab Setiap Layer

| Layer | Tanggung Jawab | Batasan |
| :--- | :--- | :--- |
| **UI** | Merender tampilan, form input, daftar kos, detail kos, indikator loading, pesan data kosong, serta pesan error + tombol **Coba Lagi**. | Tidak memanggil Repository, Service, atau Supabase secara langsung. |
| **Provider** | Menyimpan state UI (`loading`, `data`, `empty`, `error`), memicu aksi ke Repository, mengelola status sesi pemilik, dan memberi tahu UI (`notifyListeners`). | Tidak membangun query SQL/PostgREST atau parsing JSON mentah. |
| **Repository** | Mengabstraksikan sumber data, mengubah response map menjadi model Dart (`KosModel`), menyusun parameter filter, dan memetakan exception jaringan/Supabase ke error aplikasi. | Tidak mengandung widget Flutter atau state UI. |
| **Service** | Berkomunikasi langsung dengan `SupabaseClient` untuk operasi Auth (`signUp`, `signInWithPassword`, `signOut`) dan tabel `kos` (`select`, `insert`, `update`, `delete`). | Tidak menyimpan state UI maupun aturan presentasi. |

---

## 3. Alur Fitur Utama

### A. Pencarian dan Penampilan Daftar Kos (US-01, US-02, US-03)
1. **UI** (`KosListScreen`) memuat halaman dan memanggil `KosProvider.loadKosList()`.
2. **Provider** mengubah state menjadi `loading`, lalu memanggil `KosRepository.getKosList(query, filter)`.
3. **Repository** meneruskan parameter pencarian (kata kunci nama area atau alamat), batas harga bulanan (Rupiah), dan daftar fasilitas (`Wi-Fi`, `AC`, `kamar mandi dalam`, `parkir`, `dapur`) ke `SupabaseKosService`.
4. **Service** mengirim query `SELECT` ke tabel `kos` di Supabase (menggunakan key publik/anon tanpa login):
   - Filter teks mencocokkan kolom `area` atau `alamat` (*case-insensitive*).
   - Filter harga menyaring `harga_bulanan` dalam rentang yang dipilih.
   - Filter fasilitas menyaring baris yang memuat seluruh fasilitas terpilih.
5. **Repository** memetakan hasil menjadi `List<KosModel>`.
6. **Provider** mengevaluasi hasil:
   - Jika daftar kosong → state menjadi `empty` (membedakan antara data kos belum ada vs hasil pencarian/filter tidak ditemukan).
   - Jika ada data → state menjadi `loaded` dan UI merender daftar kos dengan harga per bulan dalam Rupiah.
7. Saat pengguna mengetuk salah satu item, **UI** membuka `KosDetailScreen` yang menampilkan nama, alamat, area, harga bulanan, fasilitas, deskripsi, dan jumlah kamar tersedia (diambil via `KosProvider` / `KosRepository`).

### B. Registrasi dan Login Pemilik (US-04)
1. Pemilik membuka halaman autentikasi dan mengisi **email** serta **password**.
2. **UI** memanggil `AuthProvider.register(...)` atau `AuthProvider.login(...)`.
3. **Provider** memvalidasi input dasar (format email & password tidak kosong), mengubah state ke `loading`, dan memanggil `AuthRepository`.
4. **Repository** memanggil `SupabaseAuthService` yang mengeksekusi `supabase.auth.signUp` atau `supabase.auth.signInWithPassword`.
5. Saat pendaftaran berhasil di Supabase Auth, trigger database (`public.handle_new_user()`) otomatis membuat baris pada tabel `public.profiles`. Karena PRD versi pertama belum mencakup fitur ubah profil, klien `authenticated` hanya diberi hak `SELECT` atas profil miliknya sendiri (`auth.uid() = id`) dan tidak melakukan `INSERT`/`UPDATE`/`DELETE` langsung ke `public.profiles`.
6. Jika berhasil, sesi `User` disimpan di `AuthProvider`, dan UI mengarahkan pemilik ke halaman pengelolaan kos miliknya.
7. Jika kredensial salah atau email sudah terdaftar, error dipetakan menjadi pesan yang jelas di UI tanpa crash.

### C. Tambah, Ubah, dan Hapus Data Kos (US-05, US-06)
1. Pemilik yang sudah login membuka halaman pengelolaan kos miliknya (`OwnerKosProvider.loadMyKos(userId)`).
2. **Tambah Kos**:
   - Pemilik mengisi nama, alamat, area, harga bulanan (Rupiah), fasilitas pilihan, deskripsi, dan jumlah kamar tersedia.
   - `OwnerKosProvider` → `KosRepository.createKos(...)` → `SupabaseKosService.insertKos(...)`.
   - `owner_id` otomatis terikat pada `auth.uid()` di Supabase.
3. **Ubah & Hapus Kos**:
   - Pemilik memilih kos miliknya untuk mengubah data (misalnya jumlah kamar tersedia) atau menghapusnya.
   - `SupabaseKosService` mengirim `UPDATE` atau `DELETE` dengan filter `id` kos dan `owner_id`.
   - **Penegakan RLS**: PostgreSQL memeriksa `auth.uid() = owner_id`. Jika ada permintaan yang mencoba mengubah/menghapus kos milik pengguna lain, RLS menolak akses sehingga baris milik pengguna lain tidak berubah, dan layer Repository/Provider mengembalikan pesan penolakan akses ke UI.

---

## 4. Integrasi Flutter dengan Supabase

- Aplikasi membaca kredensial melalui `String.fromEnvironment` pada startup (`main.dart` / `SupabaseConfig`):
  - `SUPABASE_URL`
  - `SUPABASE_ANON_KEY`
- Contoh perintah menjalankan atau mem-build aplikasi:
  ```bash
  flutter run \
    --dart-define=SUPABASE_URL=<url-project-supabase> \
    --dart-define=SUPABASE_ANON_KEY=<anon-atau-publishable-key>
  ```
- Jika `SUPABASE_URL` atau `SUPABASE_ANON_KEY` kosong, aplikasi menghentikan inisialisasi secara eksplisit agar tidak berjalan dengan konfigurasi yang tidak valid.
- Aplikasi **tidak pernah** menggunakan `service_role` key. Semua operasi tunduk pada kebijakan RLS di Supabase.

---

## 5. Penanganan Loading, Data Kosong, dan Error Koneksi

Setiap operasi asinkron pada Provider memodelkan status secara eksplisit:

1. **Loading**
   - Provider mengatur `isLoading = true` (atau enum state `ViewState.loading`) sebelum memanggil Repository.
   - UI menampilkan indikator progres (`CircularProgressIndicator`) dan menonaktifkan aksi duplikat saat menyimpan/login.
2. **Data Kosong**
   - **Daftar kos publik kosong**: menampilkan pesan bahwa belum ada data kos yang tersedia.
   - **Hasil pencarian/filter kosong**: menampilkan pesan bahwa kos yang sesuai kriteria tidak ditemukan.
   - **Daftar kos milik pemilik kosong**: menampilkan pesan bahwa pemilik belum menambahkan data kos.
3. **Error Koneksi & Kegagalan Backend**
   - `Repository` menangkap exception jaringan (timeout, tidak ada internet) maupun `AuthException` / `PostgrestException` dari `Service`.
   - Provider menyimpan pesan kesalahan yang ramah pengguna ke state `error`.
   - UI menampilkan pesan kesalahan tersebut beserta tombol **Coba Lagi** yang memicu ulang aksi terakhir.
   - Khusus pada form tambah/ubah data kos yang gagal disimpan karena koneksi terputus, nilai input yang sudah diisi pengguna tetap dipertahankan di form agar dapat dikirim ulang melalui tombol coba lagi.
