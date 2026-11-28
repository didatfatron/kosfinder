import 'dart:async';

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
  Completer<List<Map<String, dynamic>>>? completer;

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async {
    if (completer != null) {
      return completer!.future;
    }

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

  testWidgets('menampilkan loading indicator', (tester) async {
    service.completer = Completer<List<Map<String, dynamic>>>();

    await tester.pumpWidget(createTestApp(provider));

    final future = provider.loadKos();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    service.completer!.complete([]);
    await future;
    await tester.pumpAndSettle();
  });

  testWidgets('menampilkan daftar kartu kos', (tester) async {
    service.kosData = [sampleKos()];

    await tester.pumpWidget(createTestApp(provider));

    await provider.loadKos();
    await tester.pumpAndSettle();

    expect(find.text('KosFinder'), findsOneWidget);
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Denpasar • Jalan Mawar No. 10'), findsOneWidget);
    expect(find.text('Kamar tersedia: 3'), findsOneWidget);
    expect(find.text('Rp750.000/bulan'), findsOneWidget);
  });

  testWidgets('menampilkan empty state ketika tidak ada data', (tester) async {
    service.kosData = [];

    await tester.pumpWidget(createTestApp(provider));

    await provider.loadKos();
    await tester.pumpAndSettle();

    expect(find.text('Belum ada kos tersedia'), findsOneWidget);
  });

  testWidgets('menampilkan error dan dapat mencoba lagi', (tester) async {
    service.error = Exception('Connection failed');

    await tester.pumpWidget(createTestApp(provider));

    await provider.loadKos();
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat data kos'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    service.error = null;
    service.kosData = [sampleKos()];

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
  });
}
