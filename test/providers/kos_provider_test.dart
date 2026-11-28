import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/constants/view_state.dart';
import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/providers/kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';

class FakeKosService implements KosService {
  List<Map<String, dynamic>> kosData = [];
  Map<String, dynamic>? detailData;
  Object? error;

  KosFilterModel? receivedFilter;

  Completer<List<Map<String, dynamic>>>? listCompleter;

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async {
    receivedFilter = filter;

    if (listCompleter != null) {
      return listCompleter!.future;
    }

    if (error != null) throw error!;

    return kosData;
  }

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async {
    if (error != null) throw error!;

    if (detailData == null) {
      throw Exception('Data tidak ditemukan');
    }

    return detailData!;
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

void main() {
  final timestamp = DateTime.parse('2026-11-28T10:00:00.000Z');

  final sampleKos = <String, dynamic>{
    'id': 'kos-001',
    'owner_id': 'owner-001',
    'nama': 'Kos Melati',
    'alamat': 'Jl. Sudirman No. 10',
    'area': 'Denpasar',
    'harga_bulanan': 750000,
    'fasilitas': ['Wi-Fi', 'AC'],
    'deskripsi': 'Kos dekat kampus',
    'jumlah_kamar_tersedia': 5,
    'created_at': timestamp.toIso8601String(),
    'updated_at': timestamp.toIso8601String(),
  };

  group('KosProvider', () {
    late FakeKosService service;
    late KosProvider provider;

    setUp(() {
      service = FakeKosService();
      provider = KosProvider(KosRepository(service));
    });

    tearDown(() {
      provider.dispose();
    });

    test('transisi loading ke loaded saat daftar kos tersedia', () async {
      service.kosData = [sampleKos];

      final future = provider.loadKos();

      expect(provider.listState, ViewState.loading);

      await future;

      expect(provider.listState, ViewState.loaded);
      expect(provider.kosList, hasLength(1));
      expect(provider.kosList.first.nama, 'Kos Melati');
      expect(provider.errorMessage, isNull);
      expect(service.receivedFilter, isNull);
    });

    test('transisi loading ke empty saat daftar kos kosong', () async {
      service.kosData = [];

      final future = provider.loadKos();

      expect(provider.listState, ViewState.loading);

      await future;

      expect(provider.listState, ViewState.empty);
      expect(provider.kosList, isEmpty);
      expect(provider.errorMessage, isNull);
      expect(provider.hasActiveFilters, isFalse);
      expect(provider.emptyMessage, 'Belum ada data kos tersedia.');
    });

    test('transisi loading ke error saat koneksi gagal', () async {
      service.error = Exception('Connection refused');

      final future = provider.loadKos();

      expect(provider.listState, ViewState.loading);

      await future;

      expect(provider.listState, ViewState.error);
      expect(provider.errorMessage, isNotNull);
      expect(provider.errorMessage, isNotEmpty);
    });

    test('menerapkan perubahan query pencarian area atau alamat', () async {
      service.kosData = [sampleKos];

      const filter = KosFilterModel(keyword: 'Denpasar');

      await provider.applyFilters(filter);

      expect(provider.searchQuery, 'Denpasar');
      expect(provider.activeFilter.keyword, 'Denpasar');
      expect(provider.hasActiveFilters, isTrue);
      expect(service.receivedFilter?.keyword, 'Denpasar');
      expect(provider.listState, ViewState.loaded);
    });

    test('menerapkan kombinasi filter harga dan fasilitas', () async {
      service.kosData = [sampleKos];

      const filter = KosFilterModel(
        keyword: 'Denpasar',
        minPrice: 500000,
        maxPrice: 1500000,
        facilities: ['Wi-Fi', 'AC'],
      );

      await provider.applyFilters(filter);

      expect(provider.searchQuery, 'Denpasar');
      expect(service.receivedFilter?.minPrice, 500000);
      expect(service.receivedFilter?.maxPrice, 1500000);
      expect(service.receivedFilter?.facilities, ['Wi-Fi', 'AC']);
      expect(provider.listState, ViewState.loaded);
    });

    test('menampilkan pesan khusus saat hasil filter kosong', () async {
      service.kosData = [];

      const filter = KosFilterModel(keyword: 'Area Tidak Ada');

      await provider.applyFilters(filter);

      expect(provider.listState, ViewState.empty);
      expect(provider.kosList, isEmpty);
      expect(provider.hasActiveFilters, isTrue);
      expect(
        provider.emptyMessage,
        'Kos tidak ditemukan. Coba ubah kata kunci atau filter.',
      );
    });

    test('menangani error koneksi saat filter diterapkan', () async {
      service.error = Exception('Connection refused');

      const filter = KosFilterModel(minPrice: 500000, facilities: ['Wi-Fi']);

      await provider.applyFilters(filter);

      expect(provider.listState, ViewState.error);
      expect(provider.errorMessage, isNotNull);
      expect(provider.errorMessage, isNotEmpty);
      expect(service.receivedFilter?.minPrice, 500000);
      expect(service.receivedFilter?.facilities, ['Wi-Fi']);
    });

    test(
      'reset filter menghapus query dan memuat daftar kos kembali',
      () async {
        service.kosData = [sampleKos];

        await provider.applyFilters(
          const KosFilterModel(
            keyword: 'Denpasar',
            minPrice: 500000,
            facilities: ['Wi-Fi'],
          ),
        );

        await provider.resetFilters();

        expect(provider.searchQuery, isEmpty);
        expect(provider.hasActiveFilters, isFalse);
        expect(provider.activeFilter.keyword, isNull);
        expect(provider.activeFilter.minPrice, isNull);
        expect(provider.activeFilter.maxPrice, isNull);
        expect(provider.activeFilter.facilities, isEmpty);
        expect(service.receivedFilter, isNull);
        expect(provider.listState, ViewState.loaded);
        expect(provider.kosList, hasLength(1));
      },
    );

    test('memuat detail kos berdasarkan ID', () async {
      service.detailData = sampleKos;

      final future = provider.loadKosDetail('kos-001');

      expect(provider.detailState, ViewState.loading);

      await future;

      expect(provider.detailState, ViewState.loaded);
      expect(provider.selectedKos?.id, 'kos-001');
      expect(provider.selectedKos?.nama, 'Kos Melati');
    });
  });
}
