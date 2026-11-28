import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/services/supabase_auth_service.dart';

class FakeAuthService implements AuthService {
  Object? error;

  String? currentUserId;

  String? registeredEmail;
  String? registeredPassword;

  String? signedInEmail;
  String? signedInPassword;

  bool isSignedOut = false;

  int signUpCallCount = 0;
  int signInCallCount = 0;

  Completer<void>? operationCompleter;

  @override
  Future<void> signUp({required String email, required String password}) async {
    signUpCallCount++;

    if (operationCompleter != null) {
      await operationCompleter!.future;
    }

    if (error != null) throw error!;

    registeredEmail = email;
    registeredPassword = password;
    currentUserId = 'owner-001';
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    signInCallCount++;

    if (operationCompleter != null) {
      await operationCompleter!.future;
    }

    if (error != null) throw error!;

    signedInEmail = email;
    signedInPassword = password;
    currentUserId = 'owner-001';
  }

  @override
  Future<void> signOut() async {
    if (error != null) throw error!;

    isSignedOut = true;
    currentUserId = null;
  }

  @override
  String? getCurrentUserId() => currentUserId;

  @override
  Future<Map<String, dynamic>?> fetchCurrentProfile() async {
    return null;
  }
}

void main() {
  group('AuthProvider', () {
    late FakeAuthService service;
    late AuthProvider provider;

    setUp(() {
      service = FakeAuthService();

      provider = AuthProvider(AuthRepository(service));
    });

    tearDown(() {
      provider.dispose();
    });

    test('status awal belum login dan tidak loading', () {
      expect(provider.isAuthenticated, isFalse);
      expect(provider.userId, isNull);
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('registrasi berhasil memperbarui status autentikasi', () async {
      final result = await provider.register(
        email: 'pemilik@example.com',
        password: 'password123',
      );

      expect(result, isTrue);
      expect(service.registeredEmail, 'pemilik@example.com');
      expect(service.registeredPassword, 'password123');
      expect(provider.isAuthenticated, isTrue);
      expect(provider.userId, 'owner-001');
      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
    });

    test('login berhasil memperbarui status autentikasi', () async {
      final result = await provider.login(
        email: 'pemilik@example.com',
        password: 'password123',
      );

      expect(result, isTrue);
      expect(service.signedInEmail, 'pemilik@example.com');
      expect(service.signedInPassword, 'password123');
      expect(provider.isAuthenticated, isTrue);
      expect(provider.userId, 'owner-001');
      expect(provider.errorMessage, isNull);
    });

    test('menolak email dengan format tidak valid', () async {
      final result = await provider.login(
        email: 'email-salah',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(provider.errorMessage, 'Format email tidak valid.');
      expect(service.signInCallCount, 0);
      expect(provider.isAuthenticated, isFalse);
    });

    test('menolak email kosong', () async {
      final result = await provider.register(
        email: '',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(provider.errorMessage, 'Email wajib diisi.');
      expect(service.signUpCallCount, 0);
    });

    test('menolak password kosong', () async {
      final result = await provider.login(
        email: 'pemilik@example.com',
        password: '',
      );

      expect(result, isFalse);
      expect(provider.errorMessage, 'Password wajib diisi.');
      expect(service.signInCallCount, 0);
    });

    test('menolak password kurang dari enam karakter', () async {
      final result = await provider.register(
        email: 'pemilik@example.com',
        password: '12345',
      );

      expect(result, isFalse);
      expect(provider.errorMessage, 'Password minimal 6 karakter.');
      expect(service.signUpCallCount, 0);
    });

    test('menangani kredensial yang ditolak', () async {
      service.error = const AppException.authentication(
        'Email atau password salah.',
      );

      final result = await provider.login(
        email: 'pemilik@example.com',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(provider.isAuthenticated, isFalse);
      expect(provider.errorMessage, 'Email atau password salah.');
      expect(provider.isLoading, isFalse);
    });

    test('menangani error koneksi', () async {
      service.error = Exception('Connection refused');

      final result = await provider.login(
        email: 'pemilik@example.com',
        password: 'password123',
      );

      expect(result, isFalse);
      expect(provider.isAuthenticated, isFalse);
      expect(provider.errorMessage, isNotNull);
      expect(provider.errorMessage, isNotEmpty);
      expect(provider.isLoading, isFalse);
    });

    test('logout berhasil menghapus sesi pengguna', () async {
      service.currentUserId = 'owner-001';

      provider = AuthProvider(AuthRepository(service));

      final result = await provider.logout();

      expect(result, isTrue);
      expect(service.isSignedOut, isTrue);
      expect(provider.isAuthenticated, isFalse);
      expect(provider.userId, isNull);
      expect(provider.errorMessage, isNull);
    });

    test('loading aktif selama proses login berlangsung', () async {
      service.operationCompleter = Completer<void>();

      final future = provider.login(
        email: 'pemilik@example.com',
        password: 'password123',
      );

      expect(provider.isLoading, isTrue);

      service.operationCompleter!.complete();

      final result = await future;

      expect(result, isTrue);
      expect(provider.isLoading, isFalse);
    });

    test('clearError menghapus pesan error', () async {
      await provider.login(email: 'email-salah', password: 'password123');

      expect(provider.errorMessage, isNotNull);

      provider.clearError();

      expect(provider.errorMessage, isNull);
    });
  });
}
