import '../errors/app_exception.dart';

/// Konfigurasi koneksi Supabase yang disuntikkan melalui `--dart-define`.
class SupabaseConfig {
  const SupabaseConfig._({
    required this.url,
    required this.anonKey,
  });

  /// Membaca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari compile-time
  /// environment (`--dart-define`) lalu memvalidasinya.
  factory SupabaseConfig.fromEnvironment() {
    const url = String.fromEnvironment('SUPABASE_URL');
    const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    return SupabaseConfig.validated(url: url, anonKey: anonKey);
  }

  /// Membuat konfigurasi tervalidasi dari nilai yang disuntikkan langsung.
  ///
  /// Dipisahkan dari `String.fromEnvironment` agar validasi dapat diuji secara
  /// terisolasi dalam unit test.
  factory SupabaseConfig.validated({
    required String url,
    required String anonKey,
  }) {
    final trimmedUrl = url.trim();
    final trimmedAnonKey = anonKey.trim();

    final missingKeys = <String>[];
    if (trimmedUrl.isEmpty) {
      missingKeys.add('SUPABASE_URL');
    }
    if (trimmedAnonKey.isEmpty) {
      missingKeys.add('SUPABASE_ANON_KEY');
    }

    if (missingKeys.isNotEmpty) {
      throw AppException.configuration(
        'Konfigurasi Supabase belum lengkap: ${missingKeys.join(' dan ')} wajib diisi melalui --dart-define.',
      );
    }

    return SupabaseConfig._(
      url: trimmedUrl,
      anonKey: trimmedAnonKey,
    );
  }

  final String url;
  final String anonKey;
}
