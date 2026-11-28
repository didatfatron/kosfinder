import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';
import 'package:kosfinder/ui/screens/kos_list_screen.dart';

class FakeKosService implements KosService {
  List<Map<String, dynamic>> kosData = [];
  Object? error;
  KosFilterModel? receivedFilter;

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async {
    receivedFilter = filter;

    if (error != null) {
      throw error!;
    }

    return kosData;
  }

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async {
    throw Exception('Not implemented');
  }

  @override
  Future<List<Map<String, dynamic>>> fetchKosByOwner(String ownerId) async {
    return [];
  }

  @override
  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data) async {
    return data;
  }

  @override
  Future<Map<String, dynamic>> updateKos(
    String id,
    Map<String, dynamic> data,
  ) async {
    return data;
  }

  @override
  Future<void> deleteKos(String id) async {}
}

Map<String, dynamic> sampleKos() {
  final now = DateTime(2026, 11, 28);

  return {
    'id': 'kos-1',
    'owner_id': 'owner-1',
    'nama': 'Kos Melati',
    'alamat': 'Jalan Mawar No. 10',
    'area': 'Denpasar',
    'harga_bulanan': 750000,
    'fasilitas': ['Wi-Fi', 'AC'],
    'deskripsi': 'Kos nyaman dekat kampus',
    'jumlah_kamar_tersedia': 3,
    'created_at': now.toIso8601String(),
    'updated_at': now.toIso8601String(),
  };
}

Widget createTestApp(KosProvider provider) {
  return ChangeNotifierProvider<KosProvider>.value(
    value: provider,
    child: const MaterialApp(home: KosListScreen()),
  );
}

void main() {
  late FakeKosService service;
  late KosProvider provider;

  setUp(() {
    service = FakeKosService();
    provider = KosProvider(KosRepository(service));
  });

  tearDown(() {
    provider.dispose();
  });

  testWidgets('menampilkan kolom pencarian dan filter', (tester) async {
    await tester.pumpWidget(createTestApp(provider));
    await provider.loadKos();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('kos-search-field')), findsOneWidget);
    expect(find.text('Filter Harga & Fasilitas'), findsOneWidget);
  });

  testWidgets('menerapkan pencarian berdasarkan area atau alamat', (
    tester,
  ) async {
    service.kosData = [sampleKos()];

    await tester.pumpWidget(createTestApp(provider));
    await provider.loadKos();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('kos-search-field')),
      'Denpasar',
    );

    await tester.tap(find.byKey(const ValueKey('search-submit-button')));
    await tester.pumpAndSettle();

    expect(service.receivedFilter?.keyword, 'Denpasar');
    expect(find.text('Kos Melati'), findsOneWidget);
  });

  testWidgets('menerapkan filter harga dan fasilitas sekaligus', (
    tester,
  ) async {
    service.kosData = [sampleKos()];

    await tester.pumpWidget(createTestApp(provider));
    await provider.loadKos();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Filter Harga & Fasilitas'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('min-price-field')),
      '500000',
    );

    await tester.enterText(
      find.byKey(const ValueKey('max-price-field')),
      '1500000',
    );

    await tester.ensureVisible(find.byKey(const ValueKey('facility-Wi-Fi')));
    await tester.tap(find.byKey(const ValueKey('facility-Wi-Fi')));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('apply-filter-button')),
    );
    await tester.tap(find.byKey(const ValueKey('apply-filter-button')));
    await tester.pumpAndSettle();

    expect(service.receivedFilter?.minPrice, 500000);
    expect(service.receivedFilter?.maxPrice, 1500000);
    expect(service.receivedFilter?.facilities, contains('Wi-Fi'));
    expect(find.text('Kos Melati'), findsOneWidget);
  });

  testWidgets('reset menghapus pencarian dan seluruh filter', (tester) async {
    service.kosData = [sampleKos()];

    await tester.pumpWidget(createTestApp(provider));
    await provider.loadKos();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('kos-search-field')),
      'Denpasar',
    );
    await tester.tap(find.byKey(const ValueKey('search-submit-button')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Filter Harga & Fasilitas'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('min-price-field')),
      '500000',
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('reset-filter-button')),
    );
    await tester.tap(find.byKey(const ValueKey('reset-filter-button')));
    await tester.pumpAndSettle();

    expect(provider.searchQuery, isEmpty);
    expect(provider.hasActiveFilters, isFalse);
    expect(service.receivedFilter, isNull);

    final searchField = tester.widget<TextField>(
      find.byKey(const ValueKey('kos-search-field')),
    );
    expect(searchField.controller?.text, isEmpty);
  });

  testWidgets('menampilkan pesan saat hasil pencarian tidak ditemukan', (
    tester,
  ) async {
    service.kosData = [];

    await tester.pumpWidget(createTestApp(provider));
    await provider.loadKos();
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('kos-search-field')),
      'Area Tidak Ada',
    );

    await tester.tap(find.byKey(const ValueKey('search-submit-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Kos tidak ditemukan. Coba ubah kata kunci atau filter.'),
      findsOneWidget,
    );
    expect(find.text('Reset Filter'), findsOneWidget);
  });
}
