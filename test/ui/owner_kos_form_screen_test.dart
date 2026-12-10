import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/models/kos_model.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';
import 'package:kosfinder/ui/screens/owner_kos_form_screen.dart';

class FakeKosService implements KosService {
  FakeKosService({List<Map<String, dynamic>>? initialKos})
    : kos = List<Map<String, dynamic>>.from(initialKos ?? []);

  final List<Map<String, dynamic>> kos;
  Object? insertError;
  Object? updateError;
  Map<String, dynamic>? lastInserted;
  Map<String, dynamic>? lastUpdated;

  String get timestamp => '2026-11-28T10:00:00.000Z';

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async => kos;

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async =>
      kos.firstWhere((item) => item['id'] == id);

  @override
  Future<List<Map<String, dynamic>>> fetchKosByOwner(String ownerId) async =>
      kos.where((item) => item['owner_id'] == ownerId).toList();

  @override
  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data) async {
    if (insertError != null) throw insertError!;
    lastInserted = {...data};
    final item = {
      ...data,
      'id': 'kos-new',
      'created_at': timestamp,
      'updated_at': timestamp,
    };
    kos.add(item);
    return item;
  }

  @override
  Future<Map<String, dynamic>> updateKos(
    String id,
    Map<String, dynamic> data,
  ) async {
    if (updateError != null) throw updateError!;
    lastUpdated = {...data};
    final index = kos.indexWhere((item) => item['id'] == id);
    if (index < 0) throw const AppException.authorization();
    kos[index] = {...kos[index], ...data, 'updated_at': timestamp};
    return kos[index];
  }

  @override
  Future<void> deleteKos(String id) async {
    kos.removeWhere((item) => item['id'] == id);
  }
}

Map<String, dynamic> sampleKosJson() {
  const timestamp = '2026-11-28T10:00:00.000Z';
  return {
    'id': 'kos-001',
    'owner_id': 'owner-001',
    'nama': 'Kos Melati',
    'alamat': 'Jl. Sudirman No. 10',
    'area': 'Denpasar',
    'harga_bulanan': 750000,
    'fasilitas': ['Wi-Fi', 'AC'],
    'deskripsi': 'Dekat kampus',
    'jumlah_kamar_tersedia': 5,
    'created_at': timestamp,
    'updated_at': timestamp,
  };
}

KosModel sampleKosModel() => KosModel.fromJson(sampleKosJson());

Widget createTestApp({required OwnerKosProvider provider, KosModel? kos}) {
  return ChangeNotifierProvider<OwnerKosProvider>.value(
    value: provider,
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OwnerKosFormScreen(kos: kos),
                  ),
                );
              },
              child: const Text('Buka Form'),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> openForm(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.tap(find.text('Buka Form'));
  await tester.pump();
  await tester.pumpAndSettle();

  expect(find.byType(OwnerKosFormScreen), findsOneWidget);
}

Future<void> scrollToFormItem(WidgetTester tester, Finder finder) async {
  final scrollable = find.byType(SingleChildScrollView).first;

  for (
    var i = 0;
    i < 8 &&
        !tester
            .getRect(finder)
            .overlaps(tester.getRect(find.byType(MaterialApp)));
    i++
  ) {
    await tester.drag(scrollable, const Offset(0, -400));
    await tester.pumpAndSettle();
  }

  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tapSubmit(WidgetTester tester) async {
  final submit = find.byKey(const ValueKey('kos-form-submit-button'));
  await scrollToFormItem(tester, submit);
  await tester.tap(submit);
  await tester.pumpAndSettle();
}

Future<void> fillForm(WidgetTester tester) async {
  await scrollToFormItem(tester, find.byType(TextFormField).at(0));
  await tester.enterText(find.byType(TextFormField).at(0), 'Kos Anggrek');
  await scrollToFormItem(tester, find.byType(TextFormField).at(1));
  await tester.enterText(
    find.byType(TextFormField).at(1),
    'Jl. Merdeka No. 20',
  );
  await scrollToFormItem(tester, find.byType(TextFormField).at(2));
  await tester.enterText(find.byType(TextFormField).at(2), 'Denpasar');
  await scrollToFormItem(tester, find.byType(TextFormField).at(3));
  await tester.enterText(find.byType(TextFormField).at(3), '900000');

  await scrollToFormItem(tester, find.text('Deskripsi'));
  await scrollToFormItem(tester, find.byType(TextFormField).at(4));
  await tester.enterText(
    find.byType(TextFormField).at(4),
    'Dekat kampus dan pusat kota',
  );

  await scrollToFormItem(tester, find.text('Jumlah Kamar Tersedia'));
  await scrollToFormItem(tester, find.byType(TextFormField).at(5));
  await tester.enterText(find.byType(TextFormField).at(5), '4');
}

void main() {
  group('OwnerKosFormScreen', () {
    late FakeKosService service;
    late OwnerKosProvider provider;

    setUp(() {
      service = FakeKosService();
      provider = OwnerKosProvider(KosRepository(service), ownerId: 'owner-001');
    });

    tearDown(() => provider.dispose());

    testWidgets('memvalidasi field wajib sebelum menyimpan', (tester) async {
      await openForm(tester, createTestApp(provider: provider));

      await tapSubmit(tester);
      await tester.pumpAndSettle();

      expect(find.text('Nama kos wajib diisi.'), findsOneWidget);
      expect(find.text('Alamat wajib diisi.'), findsOneWidget);
      expect(find.text('Area wajib diisi.'), findsOneWidget);
      expect(find.text('Harga harus lebih dari Rp0.'), findsOneWidget);
      expect(find.text('Jumlah kamar wajib diisi.'), findsOneWidget);
      expect(service.lastInserted, isNull);
    });

    testWidgets('berhasil menambahkan kos baru', (tester) async {
      await openForm(tester, createTestApp(provider: provider));
      await fillForm(tester);

      await tapSubmit(tester);
      await tester.pumpAndSettle();

      expect(service.lastInserted?['nama'], 'Kos Anggrek');
      expect(service.lastInserted?['harga_bulanan'], 900000);
      expect(service.lastInserted?['jumlah_kamar_tersedia'], 4);
      expect(service.lastInserted?['owner_id'], 'owner-001');
      expect(find.text('Buka Form'), findsOneWidget);
    });

    testWidgets('berhasil mengubah kos dengan data awal terisi', (
      tester,
    ) async {
      service.kos.add(sampleKosJson());

      await openForm(
        tester,
        createTestApp(provider: provider, kos: sampleKosModel()),
      );

      expect(find.text('Ubah Data Kos'), findsOneWidget);
      expect(find.text('Kos Melati'), findsOneWidget);
      expect(find.text('Denpasar'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Kos Melati Baru',
      );
      await tapSubmit(tester);
      await tester.pumpAndSettle();

      expect(service.lastUpdated?['nama'], 'Kos Melati Baru');
      expect(service.kos.first['nama'], 'Kos Melati Baru');
      expect(find.text('Buka Form'), findsOneWidget);
    });

    testWidgets('mempertahankan input saat koneksi gagal dan bisa retry', (
      tester,
    ) async {
      service.insertError = const AppException.network();

      await openForm(tester, createTestApp(provider: provider));
      await fillForm(tester);

      await tapSubmit(tester);
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('kos-form-error')), findsOneWidget);
      expect(find.text('Kos Anggrek'), findsOneWidget);
      expect(find.text('900000'), findsOneWidget);

      service.insertError = null;
      final retry = find.byKey(const ValueKey('kos-form-retry-button'));
      await scrollToFormItem(tester, retry);
      await tester.tap(retry);
      await tester.pumpAndSettle();

      expect(service.lastInserted?['nama'], 'Kos Anggrek');
      expect(service.lastInserted?['harga_bulanan'], 900000);
      expect(find.text('Buka Form'), findsOneWidget);
    });
  });
}
