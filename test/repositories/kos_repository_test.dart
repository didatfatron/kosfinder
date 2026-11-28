import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/models/kos_model.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';

class FakeSupabaseKosService implements KosService {
  List<Map<String, dynamic>> kosData = [];
  List<Map<String, dynamic>> ownerKosData = [];

  Map<String, dynamic>? detailData;
  Map<String, dynamic>? insertedData;
  Map<String, dynamic>? updatedData;

  Object? error;
  Object? updateError;
  Object? deleteError;

  KosFilterModel? receivedFilter;
  String? receivedOwnerId;
  String? receivedKosId;

  Map<String, dynamic>? receivedInsertData;
  Map<String, dynamic>? receivedUpdateData;

  bool deleteCalled = false;

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async {
    receivedFilter = filter;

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
    receivedOwnerId = ownerId;

    if (error != null) throw error!;

    return ownerKosData;
  }

  @override
  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data) async {
    if (error != null) throw error!;

    receivedInsertData = data;

    if (insertedData == null) {
      throw Exception('Insert gagal');
    }

    return insertedData!;
  }

  @override
  Future<Map<String, dynamic>> updateKos(
    String id,
    Map<String, dynamic> data,
  ) async {
    receivedKosId = id;
    receivedUpdateData = data;

    if (updateError != null) throw updateError!;
    if (error != null) throw error!;

    if (updatedData == null) {
      throw const AppException.authorization();
    }

    return updatedData!;
  }

  @override
  Future<void> deleteKos(String id) async {
    receivedKosId = id;
    deleteCalled = true;

    if (deleteError != null) throw deleteError!;
    if (error != null) throw error!;
  }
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

  group('KosRepository', () {
    late FakeSupabaseKosService service;
    late KosRepository repository;

    setUp(() {
      service = FakeSupabaseKosService();
      repository = KosRepository(service);
    });

    test('mengambil daftar kos dan mengubahnya menjadi KosModel', () async {
      service.kosData = [sampleKos];

      final result = await repository.getKosList();

      expect(result, hasLength(1));
      expect(result.first, isA<KosModel>());
      expect(result.first.nama, 'Kos Melati');
      expect(result.first.hargaBulanan, 750000);
    });

    test('mengembalikan daftar kosong ketika tidak ada data kos', () async {
      service.kosData = [];

      final result = await repository.getKosList();

      expect(result, isEmpty);
    });

    test('meneruskan filter kata kunci ke service', () async {
      const filter = KosFilterModel(keyword: 'Denpasar');

      await repository.getKosList(filter: filter);

      expect(service.receivedFilter?.keyword, 'Denpasar');
    });

    test('meneruskan batas harga ke service', () async {
      const filter = KosFilterModel(minPrice: 500000, maxPrice: 1500000);

      await repository.getKosList(filter: filter);

      expect(service.receivedFilter?.minPrice, 500000);
      expect(service.receivedFilter?.maxPrice, 1500000);
    });

    test('meneruskan beberapa fasilitas ke service', () async {
      const filter = KosFilterModel(facilities: ['Wi-Fi', 'AC', 'parkir']);

      await repository.getKosList(filter: filter);

      expect(service.receivedFilter?.facilities, ['Wi-Fi', 'AC', 'parkir']);
    });

    test('mengambil detail kos berdasarkan ID', () async {
      service.detailData = sampleKos;

      final result = await repository.getKosById('kos-001');

      expect(result.id, 'kos-001');
      expect(result.nama, 'Kos Melati');
      expect(result.area, 'Denpasar');
    });

    test('mengambil daftar kos berdasarkan pemilik', () async {
      service.ownerKosData = [sampleKos];

      final result = await repository.fetchKosByOwner('owner-001');

      expect(service.receivedOwnerId, 'owner-001');
      expect(result, hasLength(1));
      expect(result.first.nama, 'Kos Melati');
    });

    test('mengembalikan daftar kosong untuk pemilik tanpa kos', () async {
      service.ownerKosData = [];

      final result = await repository.fetchKosByOwner('owner-001');

      expect(result, isEmpty);
    });

    test('menambahkan kos dan mengembalikan KosModel', () async {
      service.insertedData = sampleKos;

      final result = await repository.insertKos({
        'nama': 'Kos Melati',
        'owner_id': 'owner-001',
      });

      expect(service.receivedInsertData?['nama'], 'Kos Melati');
      expect(result, isA<KosModel>());
      expect(result.id, 'kos-001');
    });

    test('mengubah kos dan mengembalikan KosModel', () async {
      service.updatedData = {...sampleKos, 'nama': 'Kos Melati Baru'};

      final result = await repository.updateKos('kos-001', {
        'nama': 'Kos Melati Baru',
      });

      expect(service.receivedKosId, 'kos-001');
      expect(service.receivedUpdateData?['nama'], 'Kos Melati Baru');
      expect(result.nama, 'Kos Melati Baru');
    });

    test(
      'memetakan update tanpa baris terdampak menjadi authorization',
      () async {
        service.updatedData = null;

        await expectLater(
          repository.updateKos('kos-milik-orang-lain', {'nama': 'Kos Baru'}),
          throwsA(
            isA<AppException>().having(
              (error) => error.category,
              'category',
              AppErrorCategory.authorization,
            ),
          ),
        );
      },
    );

    test('menghapus kos melalui service', () async {
      await repository.deleteKos('kos-001');

      expect(service.receivedKosId, 'kos-001');
      expect(service.deleteCalled, isTrue);
    });

    test('mempertahankan error authorization saat delete', () async {
      service.deleteError = const AppException.authorization();

      await expectLater(
        repository.deleteKos('kos-milik-orang-lain'),
        throwsA(
          isA<AppException>().having(
            (error) => error.category,
            'category',
            AppErrorCategory.authorization,
          ),
        ),
      );
    });

    test('memetakan kegagalan koneksi menjadi AppException network', () async {
      service.error = Exception('Connection refused');

      await expectLater(
        repository.getKosList(),
        throwsA(
          isA<AppException>().having(
            (error) => error.category,
            'category',
            AppErrorCategory.network,
          ),
        ),
      );
    });

    test('memetakan error koneksi pada operasi pemilik', () async {
      service.error = Exception('Connection refused');

      await expectLater(
        repository.fetchKosByOwner('owner-001'),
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
      service.error = const AppException.authorization();

      await expectLater(
        repository.getKosList(),
        throwsA(
          isA<AppException>().having(
            (error) => error.category,
            'category',
            AppErrorCategory.authorization,
          ),
        ),
      );
    });
  });
}
