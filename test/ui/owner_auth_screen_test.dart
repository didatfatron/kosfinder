import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';
import 'package:kosfinder/services/supabase_auth_service.dart';
import 'package:kosfinder/ui/screens/owner_auth_screen.dart';

class FakeAuthService implements AuthService {
  Object? error;
  String? currentUserId;

  String? registeredEmail;
  String? signedInEmail;

  @override
  Future<void> signUp({required String email, required String password}) async {
    if (error != null) throw error!;

    registeredEmail = email;
    currentUserId = 'owner-001';
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (error != null) throw error!;

    signedInEmail = email;
    currentUserId = 'owner-001';
  }

  @override
  Future<void> signOut() async {
    currentUserId = null;
  }

  @override
  String? getCurrentUserId() => currentUserId;

  @override
  Future<Map<String, dynamic>?> fetchCurrentProfile() async => null;
}

class FakeKosService implements KosService {
  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async => [];

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async =>
      throw UnimplementedError();

  @override
  Future<List<Map<String, dynamic>>> fetchKosByOwner(String ownerId) async =>
      [];

  @override
  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data) async =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>> updateKos(
    String id,
    Map<String, dynamic> data,
  ) async => throw UnimplementedError();

  @override
  Future<void> deleteKos(String id) async => throw UnimplementedError();
}

Widget createTestApp(AuthProvider provider) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: provider),
      ChangeNotifierProvider<OwnerKosProvider>(
        create: (_) => OwnerKosProvider(
          KosRepository(FakeKosService()),
          ownerId: 'owner-001',
        )..loadKos(),
      ),
    ],
    child: const MaterialApp(home: OwnerAuthScreen()),
  );
}

void main() {
  group('OwnerAuthScreen', () {
    late FakeAuthService service;
    late AuthProvider provider;

    setUp(() {
      service = FakeAuthService();
      provider = AuthProvider(AuthRepository(service));
    });

    tearDown(() {
      provider.dispose();
    });

    testWidgets('menampilkan form login', (tester) async {
      await tester.pumpWidget(createTestApp(provider));

      expect(find.text('Login Pemilik Kos'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
    });

    testWidgets('validasi email dan password kosong', (tester) async {
      await tester.pumpWidget(createTestApp(provider));

      await tester.tap(find.byKey(const ValueKey('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(find.text('Email wajib diisi.'), findsOneWidget);
      expect(find.text('Password wajib diisi.'), findsOneWidget);
      expect(service.signedInEmail, isNull);
    });

    testWidgets('berpindah dari login ke registrasi', (tester) async {
      await tester.pumpWidget(createTestApp(provider));

      await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
      await tester.pumpAndSettle();

      expect(find.text('Daftar Akun Pemilik'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Sudah punya akun? Login'), findsOneWidget);
    });

    testWidgets('registrasi berhasil', (tester) async {
      await tester.pumpWidget(createTestApp(provider));

      await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('owner-email-field')),
        'pemilik@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('owner-password-field')),
        'password123',
      );

      await tester.tap(find.byKey(const ValueKey('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(service.registeredEmail, 'pemilik@example.com');
      expect(provider.isAuthenticated, isTrue);
      expect(find.text('Kelola Kos Saya'), findsOneWidget);
    });

    testWidgets('login berhasil', (tester) async {
      await tester.pumpWidget(createTestApp(provider));

      await tester.enterText(
        find.byKey(const ValueKey('owner-email-field')),
        'pemilik@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('owner-password-field')),
        'password123',
      );

      await tester.tap(find.byKey(const ValueKey('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(service.signedInEmail, 'pemilik@example.com');
      expect(provider.isAuthenticated, isTrue);
      expect(find.text('Kelola Kos Saya'), findsOneWidget);
    });

    testWidgets('menampilkan error kredensial salah', (tester) async {
      service.error = const AppException.authentication(
        'Email atau password salah.',
      );

      await tester.pumpWidget(createTestApp(provider));

      await tester.enterText(
        find.byKey(const ValueKey('owner-email-field')),
        'pemilik@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('owner-password-field')),
        'password123',
      );

      await tester.tap(find.byKey(const ValueKey('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(find.text('Email atau password salah.'), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-error-message')), findsOneWidget);
    });

    testWidgets('menampilkan error koneksi dan dapat mencoba lagi', (
      tester,
    ) async {
      service.error = Exception('Connection refused');

      await tester.pumpWidget(createTestApp(provider));

      await tester.enterText(
        find.byKey(const ValueKey('owner-email-field')),
        'pemilik@example.com',
      );
      await tester.enterText(
        find.byKey(const ValueKey('owner-password-field')),
        'password123',
      );

      await tester.tap(find.byKey(const ValueKey('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('auth-error-message')), findsOneWidget);

      service.error = null;

      await tester.tap(find.byKey(const ValueKey('auth-submit-button')));
      await tester.pumpAndSettle();

      expect(provider.isAuthenticated, isTrue);
      expect(find.text('Kelola Kos Saya'), findsOneWidget);
    });
  });
}
