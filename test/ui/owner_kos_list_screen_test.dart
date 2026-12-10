import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/providers/auth_provider.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/auth_repository.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_auth_service.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';
import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/ui/screens/owner_kos_list_screen.dart';

class FakeKosService implements KosService {
  FakeKosService({List<Map<String, dynamic>>? initialKos})
    : kos = List<Map<String, dynamic>>.from(initialKos ?? []);

  final List<Map<String, dynamic>> kos;
  Object? fetchError;
  Object? deleteError;

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async => kos;

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async =>
      kos.firstWhere((item) => item['id'] == id);

  @override
  Future<List<Map<String, dynamic>>> fetchKosByOwner(String ownerId) async {
    if (fetchError != null) throw fetchError!;
    return kos.where((item) => item['owner_id'] == ownerId).toList();
  }

  @override
  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data) async {
    final item = {...data, 'id': 'kos-new'};
    kos.add(item);
    return item;
  }

  @override
  Future<Map<String, dynamic>> updateKos(
    String id,
    Map<String, dynamic> data,
  ) async {
    final index = kos.indexWhere((item) => item['id'] == id);
    if (index < 0) throw const AppException.authorization();
    kos[index] = {...kos[index], ...data};
    return kos[index];
  }

  @override
  Future<void> deleteKos(String id) async {
    if (deleteError != null) throw deleteError!;
    kos.removeWhere((item) => item['id'] == id);
  }
}

class FakeAuthService implements AuthService {
  String? currentUserId = 'owner-001';

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async {}

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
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

Map<String, dynamic> sampleKos() {
  final timestamp = DateTime.parse(
    '2026-11-28T10:00:00.000Z',
  ).toIso8601String();

  return {
    'id': 'kos-001',
    'owner_id': 'owner-001',
    'nama': 'Kos Melati',
    'alamat': 'Jl. Sudirman No. 10',
    'area': 'Denpasar',
    'harga_bulanan': 750000,
    'fasilitas': ['Wi-Fi', 'AC'],
    'deskripsi': 'Kos dekat kampus',
    'jumlah_kamar_tersedia': 5,
    'created_at': timestamp,
    'updated_at': timestamp,
  };
}

Widget createTestApp({
  required AuthProvider authProvider,
  required OwnerKosProvider ownerProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
      ChangeNotifierProvider<OwnerKosProvider>.value(value: ownerProvider),
    ],
    child: const MaterialApp(home: OwnerKosListScreen()),
  );
}

void main() {
  group('OwnerKosListScreen', () {
    late FakeKosService kosService;
    late AuthProvider authProvider;
    late OwnerKosProvider ownerProvider;

    setUp(() {
      kosService = FakeKosService();
      authProvider = AuthProvider(AuthRepository(FakeAuthService()));
      ownerProvider = OwnerKosProvider(
        KosRepository(kosService),
        ownerId: 'owner-001',
      );
    });

    tearDown(() {
      authProvider.dispose();
      ownerProvider.dispose();
    });

    testWidgets('menampilkan pesan ketika belum ada kos', (tester) async {
      await ownerProvider.loadKos();

      await tester.pumpWidget(
        createTestApp(authProvider: authProvider, ownerProvider: ownerProvider),
      );
      await tester.pumpAndSettle();

      expect(find.text('Kelola Kos Saya'), findsOneWidget);
      expect(find.byKey(const ValueKey('owner-empty-message')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('owner-add-kos-button')),
        findsOneWidget,
      );
    });

    testWidgets('membatalkan penghapusan ketika memilih Batal', (tester) async {
      kosService.kos.add(sampleKos());
      await ownerProvider.loadKos();

      await tester.pumpWidget(
        createTestApp(authProvider: authProvider, ownerProvider: ownerProvider),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete-kos-kos-001')));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(kosService.kos, hasLength(1));
      expect(find.text('Kos Melati'), findsOneWidget);
    });

    testWidgets('menghapus kos setelah konfirmasi', (tester) async {
      kosService.kos.add(sampleKos());
      await ownerProvider.loadKos();

      await tester.pumpWidget(
        createTestApp(authProvider: authProvider, ownerProvider: ownerProvider),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete-kos-kos-001')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('confirm-delete-kos')));
      await tester.pumpAndSettle();

      expect(kosService.kos, isEmpty);
      expect(find.byKey(const ValueKey('owner-empty-message')), findsOneWidget);
      expect(find.text('Kos berhasil dihapus.'), findsOneWidget);
    });

    testWidgets('menampilkan penolakan akses saat hapus tidak diizinkan', (
      tester,
    ) async {
      kosService.kos.add(sampleKos());
      kosService.deleteError = const AppException.authorization();
      await ownerProvider.loadKos();

      await tester.pumpWidget(
        createTestApp(authProvider: authProvider, ownerProvider: ownerProvider),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('delete-kos-kos-001')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('confirm-delete-kos')));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('owner-error-message')), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(find.byKey(const ValueKey('owner-retry-button')), findsOneWidget);
    });

    testWidgets('menangani error koneksi dan berhasil mencoba lagi', (
      tester,
    ) async {
      kosService.kos.add(sampleKos());
      kosService.fetchError = Exception('Connection refused');
      await ownerProvider.loadKos();

      await tester.pumpWidget(
        createTestApp(authProvider: authProvider, ownerProvider: ownerProvider),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('owner-error-message')), findsOneWidget);
      expect(find.byKey(const ValueKey('owner-retry-button')), findsOneWidget);

      kosService.fetchError = null;
      await tester.tap(find.byKey(const ValueKey('owner-retry-button')));
      await tester.pumpAndSettle();

      expect(find.text('Kos Melati'), findsOneWidget);
      expect(find.byKey(const ValueKey('owner-error-message')), findsNothing);
    });
  });
}
