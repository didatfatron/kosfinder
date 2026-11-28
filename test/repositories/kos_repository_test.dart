import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/models/kos_model.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';

class FakeSupabaseKosService implements KosService {
  List<Map<String, dynamic>> kosData = [];
  Map<String, dynamic>? detailData;
  Object? error;

  @override
  Future<List<Map<String, dynamic>>> fetchKosList() async {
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

    test('mengambil detail kos berdasarkan ID', () async {
      service.detailData = sampleKos;

      final result = await repository.getKosById('kos-001');

      expect(result.id, 'kos-001');
      expect(result.nama, 'Kos Melati');
      expect(result.area, 'Denpasar');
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