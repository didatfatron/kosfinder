/// Kategori error domain pada aplikasi KosFinder.
enum AppErrorCategory {
  network,
  authentication,
  authorization,
  configuration,
  unknown,
}

/// Exception domain dengan pesan aman untuk ditampilkan di lapisan UI.
class AppException implements Exception {
  const AppException({
    required this.category,
    required this.message,
  });

  /// Error akibat gangguan koneksi atau kegagalan komunikasi ke Supabase.
  const AppException.network([
    this.message =
        'Gagal terhubung ke server. Periksa koneksi internet Anda lalu coba lagi.',
  ]) : category = AppErrorCategory.network;

  /// Error proses autentikasi pemilik (registrasi, login, atau sesi).
  const AppException.authentication([
    this.message =
        'Autentikasi gagal. Periksa kembali email dan password Anda.',
  ]) : category = AppErrorCategory.authentication;

  /// Error penolakan akses atau otorisasi RLS pada data kos.
  const AppException.authorization([
    this.message =
        'Akses ditolak. Anda tidak memiliki izin untuk melakukan tindakan ini.',
  ]) : category = AppErrorCategory.authorization;

  /// Error konfigurasi environment sebelum aplikasi terhubung ke backend.
  const AppException.configuration([
    this.message = 'Konfigurasi aplikasi belum valid.',
  ]) : category = AppErrorCategory.configuration;

  /// Error tak terduga dengan pesan aman untuk pengguna.
  const AppException.unknown([
    this.message = 'Terjadi kesalahan. Silakan coba lagi.',
  ]) : category = AppErrorCategory.unknown;

  final AppErrorCategory category;
  final String message;

  @override
  String toString() => 'AppException(${category.name}): $message';
}
