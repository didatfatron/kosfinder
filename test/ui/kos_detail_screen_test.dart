import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';
import 'package:kosfinder/ui/screens/kos_detail_screen.dart';

class FakeKosService implements KosService {
  int detailCallCount = 0;
  bool failFirstRequest = false;

  final Map<String, dynamic> detailData = {
    'id': 'kos-1',
    'owner_id': 'owner-1',
    'nama': 'Kos Melati',
    'alamat': 'Jalan Mawar No. 10',
    'area': 'Denpasar',
    'harga_bulanan': 1200000,
    'fasilitas': ['Wi-Fi', 'AC', 'parkir'],
    'deskripsi': 'Kos nyaman dekat kampus.',
    'jumlah_kamar_tersedia': 5,
    'created_at': '2026-11-28T10:00:00.000Z',
    'updated_at': '2026-11-28T10:00:00.000Z',
  };

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async {
    return [];
  }

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async {
    detailCallCount++;

    if (failFirstRequest && detailCallCount == 1) {
      throw Exception('Simulasi koneksi gagal');
    }

    return detailData;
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

Widget createTestApp(KosProvider provider) {
  return ChangeNotifierProvider<KosProvider>.value(
    value: provider,
    child: const MaterialApp(home: KosDetailScreen(kosId: 'kos-1')),
  );
}

void main() {
  testWidgets('menampilkan seluruh informasi detail kos', (tester) async {
    final service = FakeKosService();
    final provider = KosProvider(KosRepository(service));

    await tester.pumpWidget(createTestApp(provider));
    await tester.pumpAndSettle();

    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Jalan Mawar No. 10, Denpasar'), findsOneWidget);
    expect(find.text('Rp1.200.000/bulan'), findsOneWidget);
    expect(find.text('Wi-Fi'), findsOneWidget);
    expect(find.text('AC'), findsOneWidget);
    expect(find.text('parkir'), findsOneWidget);
    expect(find.text('Kos nyaman dekat kampus.'), findsOneWidget);
    expect(find.text('5 kamar'), findsOneWidget);
  });

  testWidgets('tombol Coba Lagi memuat ulang detail kos', (tester) async {
    final service = FakeKosService()..failFirstRequest = true;
    final provider = KosProvider(KosRepository(service));

    await tester.pumpWidget(createTestApp(provider));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat data kos'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
    expect(service.detailCallCount, 1);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(service.detailCallCount, 2);
    expect(find.text('Kos Melati'), findsOneWidget);
  });
}
