# Product Requirements Document (PRD): KosFinder

## 1. Masalah
- Informasi kos di sekitar kampus tersebar di media sosial, grup WhatsApp, dan informasi dari mulut ke mulut.
- Pencari kos kesulitan membandingkan harga bulanan dan fasilitas antar kos dalam satu tempat.
- Pemilik kos kesulitan memperbarui informasi jumlah kamar yang tersedia secara cepat.

## 2. Tujuan Terukur
- **T1**: Pencari kos dapat menemukan daftar kos, memfilter harga dan fasilitas, serta membuka detail kos dalam maksimal 3 langkah tanpa perlu login.
- **T2**: Pemilik kos dapat mendaftar, login, dan mempublikasikan data kos pertamanya dalam waktu kurang dari 3 menit.
- **T3**: Pemilik kos dapat memperbarui ketersediaan kamar atau menghapus data kos miliknya sendiri dalam waktu kurang dari 30 detik.
- **T4**: 100% operasi ubah dan hapus data kos hanya dapat dilakukan oleh pemilik data tersebut.

## 3. Pengguna
- **Pencari Kos**: Mahasiswa atau masyarakat yang mencari kos di sekitar kampus. Dapat mengakses seluruh informasi kos tanpa login.
- **Pemilik Kos**: Pemilik atau pengelola kos yang ingin mempublikasikan dan mengelola data kosnya. Wajib login terlebih dahulu.

## 4. Ruang Lingkup Versi Pertama (v1)
Platform target adalah aplikasi Android menggunakan Flutter dengan backend Supabase.

### Termasuk dalam Versi Pertama
- Daftar kos publik beserta pencarian berdasarkan nama area atau alamat.
- Filter harga bulanan (Rupiah) dan fasilitas (`Wi-Fi`, `AC`, `kamar mandi dalam`, `parkir`, `dapur`).
- Halaman detail kos (nama, alamat, area, harga bulanan dalam Rupiah, fasilitas, deskripsi, dan jumlah kamar tersedia).
- Registrasi dan login pemilik kos menggunakan email dan password.
- Pengelolaan data kos milik sendiri (tambah, ubah, hapus) oleh pemilik yang sudah login.
- Penanganan kondisi data kosong dan kegagalan koneksi Supabase (pesan kesalahan + tombol coba lagi).

### Tidak Termasuk dalam Versi Pertama
- Pembayaran atau pemesanan online.
- Fitur chat atau pesan langsung.
- Ulasan dan rating kos.
- Rekomendasi berbasis AI.
- Verifikasi identitas pemilik kos.
- Upload foto kos.
- Tampilan peta atau navigasi lokasi.

---

## 5. User Stories & Acceptance Criteria

### US-01: Melihat Daftar Kos
**Sebagai** pencari kos, **saya ingin** melihat daftar kos yang tersedia tanpa login, **sehingga** saya dapat membandingkan pilihan kos dengan mudah.

**Acceptance Criteria:**
- **Given** pencari membuka aplikasi dan koneksi Supabase normal serta data kos tersedia, **When** halaman utama dimuat, **Then** sistem menampilkan daftar kos berisi nama, area, harga per bulan dalam Rupiah, fasilitas, dan jumlah kamar tersedia.
- **Given** belum ada data kos di Supabase, **When** halaman daftar kos dimuat, **Then** sistem menampilkan pesan bahwa belum ada data kos yang tersedia.
- **Given** koneksi ke Supabase gagal saat memuat daftar kos, **When** halaman utama dibuka, **Then** sistem menampilkan pesan kesalahan koneksi dan tombol coba lagi untuk memuat ulang data.

### US-02: Mencari dan Menyaring Kos
**Sebagai** pencari kos, **saya ingin** mencari kos berdasarkan area atau alamat serta menyaring berdasarkan harga dan fasilitas, **sehingga** saya cepat menemukan kos yang sesuai kebutuhan.

**Acceptance Criteria:**
- **Given** pencari berada di halaman daftar kos, **When** pencari memasukkan kata kunci nama area atau alamat, **Then** sistem menampilkan daftar kos yang area atau alamatnya sesuai kata kunci.
- **Given** pencari memilih filter harga bulanan dan/atau fasilitas (`Wi-Fi`, `AC`, `kamar mandi dalam`, `parkir`, `dapur`), **When** filter diterapkan, **Then** sistem hanya menampilkan kos yang memenuhi seluruh kriteria harga dan fasilitas yang dipilih.
- **Given** tidak ada kos yang cocok dengan pencarian atau filter, **When** hasil dimuat, **Then** sistem menampilkan pesan bahwa kos yang sesuai tidak ditemukan.
- **Given** koneksi Supabase gagal saat mencari atau menyaring, **When** permintaan dikirim, **Then** sistem menampilkan pesan kesalahan dan tombol coba lagi.

### US-03: Melihat Detail Kos
**Sebagai** pencari kos, **saya ingin** melihat informasi lengkap suatu kos, **sehingga** saya mengetahui detail sebelum memutuskan memilih kos.

**Acceptance Criteria:**
- **Given** pencari memilih salah satu kos dari daftar, **When** halaman detail terbuka, **Then** sistem menampilkan nama, alamat, area, harga bulanan dalam Rupiah, daftar fasilitas, deskripsi, dan jumlah kamar tersedia.
- **Given** koneksi Supabase gagal saat mengambil detail kos, **When** halaman detail dibuka, **Then** sistem menampilkan pesan kesalahan dan tombol coba lagi.

### US-04: Pendaftaran dan Login Pemilik Kos
**Sebagai** pemilik kos, **saya ingin** mendaftar dan login dengan email serta password, **sehingga** saya dapat mengelola data kos saya secara aman.

**Acceptance Criteria:**
- **Given** pemilik berada di halaman registrasi atau login, **When** pemilik memasukkan email dan password yang valid, **Then** akun terdaftar atau berhasil login dan diarahkan ke halaman pengelolaan kos miliknya.
- **Given** pemilik memasukkan email atau password yang tidak valid, **When** tombol daftar atau login ditekan, **Then** sistem menampilkan pesan kesalahan yang jelas dan menolak proses masuk.
- **Given** koneksi Supabase gagal saat registrasi atau login, **When** pemilik mengirimkan formulir, **Then** sistem menampilkan pesan kesalahan koneksi dan tombol coba lagi.

### US-05: Menambah Data Kos
**Sebagai** pemilik kos yang sudah login, **saya ingin** menambahkan data kos baru, **sehingga** pencari kos dapat menemukan kos saya.

**Acceptance Criteria:**
- **Given** pemilik sudah login dan mengisi nama, alamat, area, harga bulanan (Rupiah), fasilitas (`Wi-Fi`, `AC`, `kamar mandi dalam`, `parkir`, `dapur`), deskripsi, dan jumlah kamar tersedia, **When** pemilik menyimpan data, **Then** data kos tersimpan di Supabase atas kepemilikan akun tersebut dan muncul di daftar kos.
- **Given** koneksi Supabase gagal saat menyimpan data kos, **When** pemilik menekan tombol simpan, **Then** sistem menampilkan pesan kesalahan dan tombol coba lagi tanpa menghilangkan input yang sudah diisi.

### US-06: Mengubah dan Menghapus Data Kos Milik Sendiri
**Sebagai** pemilik kos yang sudah login, **saya ingin** mengubah dan menghapus data kos milik saya sendiri, **sehingga** informasi harga, fasilitas, dan ketersediaan kamar selalu akurat.

**Acceptance Criteria:**
- **Given** pemilik sudah login namun belum memiliki data kos, **When** halaman daftar kos milik sendiri dibuka, **Then** sistem menampilkan pesan bahwa belum ada kos yang ditambahkan.
- **Given** pemilik membuka data kos miliknya sendiri, **When** pemilik mengubah data (termasuk jumlah kamar tersedia) atau menghapus kos tersebut, **Then** perubahan atau penghapusan tersimpan di Supabase dan diperbarui pada daftar kos.
- **Given** pemilik mencoba mengubah atau menghapus data kos milik pengguna lain, **When** permintaan dikirim ke sistem, **Then** sistem menolak tindakan tersebut, data kos milik pengguna lain tidak berubah, dan pesan penolakan akses ditampilkan.
- **Given** koneksi Supabase gagal saat memuat, mengubah, atau menghapus data kos milik sendiri, **When** aksi dijalankan, **Then** sistem menampilkan pesan kesalahan dan tombol coba lagi.
