import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/models/owner_profile_model.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/services/supabase_auth_service.dart';

class FakeAuthService implements AuthService {
  Object? error;
  Map<String, dynamic>? profileData;
  String? currentUserId = 'owner-001';

  String? registeredEmail;
  String? registeredPassword;
  String? signedInEmail;
  String? signedInPassword;

  bool isSignedOut = false;

  @override
  Future<void> signUp({required String email, required String password}) async {
    if (error != null) throw error!;

    registeredEmail = email;
    registeredPassword = password;
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (error != null) throw error!;

    signedInEmail = email;
    signedInPassword = password;
  }

  @override
  Future<void> signOut() async {
    if (error != null) throw error!;

    isSignedOut = true;
    currentUserId = null;
  }

  @override
  String? getCurrentUserId() {
    if (error != null) throw error!;

    return currentUserId;
  }

  @override
  Future<Map<String, dynamic>?> fetchCurrentProfile() async {
    if (error != null) throw error!;

    return profileData;
  }
}

void main() {
  final timestamp = DateTime.parse('2026-11-28T10:00:00.000Z');

  final sampleProfile = <String, dynamic>{
    'id': 'owner-001',
    'email': 'pemilik@example.com',
    'created_at': timestamp.toIso8601String(),
  };

  group('AuthRepository', () {
    late FakeAuthService service;
    late AuthRepository repository;

    setUp(() {
      service = FakeAuthService();
      repository = AuthRepository(service);
    });

    test('melakukan registrasi pemilik dengan email dan password', () async {
      await repository.signUp(
        email: 'pemilik@example.com',
        password: 'password123',
      );

      expect(service.registeredEmail, 'pemilik@example.com');
      expect(service.registeredPassword, 'password123');
    });

    test('melakukan login dengan email dan password', () async {
      await repository.signInWithPassword(
        email: 'pemilik@example.com',
        password: 'password123',
      );

      expect(service.signedInEmail, 'pemilik@example.com');
      expect(service.signedInPassword, 'password123');
    });

    test('membaca ID user yang sedang login', () {
      expect(repository.getCurrentUserId(), 'owner-001');
    });

    test('mengambil profil pemilik dan mengubahnya menjadi model', () async {
      service.profileData = sampleProfile;

      final result = await repository.getCurrentProfile();

      expect(result, isA<OwnerProfileModel>());
      expect(result?.id, 'owner-001');
      expect(result?.email, 'pemilik@example.com');
      expect(result?.createdAt, timestamp);
    });

    test('mengembalikan null jika profil tidak tersedia', () async {
      service.profileData = null;

      final result = await repository.getCurrentProfile();

      expect(result, isNull);
    });

    test('melakukan logout pemilik', () async {
      await repository.signOut();

      expect(service.isSignedOut, isTrue);
      expect(repository.getCurrentUserId(), isNull);
    });

    test('memetakan kredensial salah menjadi error authentication', () async {
      service.error = const AppException.authentication(
        'Email atau password salah.',
      );

      await expectLater(
        repository.signInWithPassword(
          email: 'salah@example.com',
          password: 'salah',
        ),
        throwsA(
          isA<AppException>().having(
            (error) => error.category,
            'category',
            AppErrorCategory.authentication,
          ),
        ),
      );
    });

    test('memetakan kegagalan koneksi menjadi error network', () async {
      service.error = Exception('Connection refused');

      await expectLater(
        repository.signUp(
          email: 'pemilik@example.com',
          password: 'password123',
        ),
        throwsA(
          isA<AppException>().having(
            (error) => error.category,
            'category',
            AppErrorCategory.network,
          ),
        ),
      );
    });

    test('mempertahankan AppException yang sudah ada', () async {
      service.error = const AppException.authentication();

      await expectLater(
        repository.signOut(),
        throwsA(
          isA<AppException>().having(
            (error) => error.category,
            'category',
            AppErrorCategory.authentication,
          ),
        ),
      );
    });
  });
}
