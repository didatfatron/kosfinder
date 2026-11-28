import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/config/supabase_config.dart';
import 'package:kosfinder/core/errors/app_exception.dart';

void main() {
  group('SupabaseConfig.validated', () {
    test('mengembalikan konfigurasi valid jika URL dan anon key terisi', () {
      final config = SupabaseConfig.validated(
        url: 'https://example.supabase.co',
        anonKey: 'anon-key-placeholder',
      );

      expect(config.url, 'https://example.supabase.co');
      expect(config.anonKey, 'anon-key-placeholder');
    });

    test('melempar AppException ketika URL kosong', () {
      expect(
        () => SupabaseConfig.validated(
          url: '',
          anonKey: 'anon-key-placeholder',
        ),
        throwsA(
          isA<AppException>()
              .having(
                (e) => e.category,
                'category',
                AppErrorCategory.configuration,
              )
              .having((e) => e.message, 'message', contains('SUPABASE_URL')),
        ),
      );
    });

    test('melempar AppException ketika anon key kosong', () {
      expect(
        () => SupabaseConfig.validated(
          url: 'https://example.supabase.co',
          anonKey: '   ',
        ),
        throwsA(
          isA<AppException>()
              .having(
                (e) => e.category,
                'category',
                AppErrorCategory.configuration,
              )
              .having(
                (e) => e.message,
                'message',
                contains('SUPABASE_ANON_KEY'),
              ),
        ),
      );
    });

    test('melempar AppException ketika URL dan anon key sama-sama kosong', () {
      expect(
        () => SupabaseConfig.validated(
          url: '',
          anonKey: '',
        ),
        throwsA(
          isA<AppException>()
              .having(
                (e) => e.category,
                'category',
                AppErrorCategory.configuration,
              )
              .having(
                (e) => e.message,
                'message',
                allOf(contains('SUPABASE_URL'), contains('SUPABASE_ANON_KEY')),
              ),
        ),
      );
    });
  });

  group('AppException', () {
    test('menyediakan kategori jaringan, autentikasi, dan otorisasi', () {
      const networkError = AppException.network();
      const authError = AppException.authentication();
      const authzError = AppException.authorization();

      expect(networkError.category, AppErrorCategory.network);
      expect(networkError.message, isNotEmpty);

      expect(authError.category, AppErrorCategory.authentication);
      expect(authError.message, isNotEmpty);

      expect(authzError.category, AppErrorCategory.authorization);
      expect(authzError.message, isNotEmpty);
    });
  });
}
