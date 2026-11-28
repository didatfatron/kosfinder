import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/constants/view_state.dart';
import 'package:kosfinder/core/errors/app_exception.dart';
import 'package:kosfinder/models/kos_filter_model.dart';
import 'package:kosfinder/providers/owner_kos_provider.dart';
import 'package:kosfinder/repositories/kos_repository.dart';
import 'package:kosfinder/services/supabase_kos_service.dart';

class FakeOwnerKosService implements KosService {
  List<Map<String, dynamic>> ownerKos = [];
  Map<String, dynamic>? inserted;
  Map<String, dynamic>? updated;
  Object? fetchError;
  Object? insertError;
  Object? updateError;
  Object? deleteError;
  String? requestedOwnerId;
  String? deletedId;
  Map<String, dynamic>? insertedPayload;
  Map<String, dynamic>? updatedPayload;

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async => [];

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async =>
      throw UnimplementedError();

  @override
  Future<List<Map<String, dynamic>>> fetchKosByOwner(String ownerId) async {
    requestedOwnerId = ownerId;
    if (fetchError != null) throw fetchError!;
    return ownerKos;
  }

  @override
  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data) async {
    if (insertError != null) throw insertError!;
    insertedPayload = data;
    return inserted ?? {...sampleKos, ...data};
  }

  @override
  Future<Map<String, dynamic>> updateKos(
    String id,
    Map<String, dynamic> data,
  ) async {
    if (updateError != null) throw updateError!;
    updatedPayload = data;
    return updated ?? {...sampleKos, ...data, 'id': id};
  }

  @override
  Future<void> deleteKos(String id) async {
    if (deleteError != null) throw deleteError!;
    deletedId = id;
  }
}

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

void main() {
  group('OwnerKosProvider', () {
    late FakeOwnerKosService service;
    late OwnerKosProvider provider;

    setUp(() {
      service = FakeOwnerKosService();
      provider = OwnerKosProvider(KosRepository(service), ownerId: 'owner-001');
    });

    tearDown(() => provider.dispose());

    test('memuat daftar kos milik pemilik yang login', () async {
      service.ownerKos = [sampleKos];
      await provider.loadKos();

      expect(service.requestedOwnerId, 'owner-001');
      expect(provider.state, ViewState.loaded);
      expect(provider.kosList.single.nama, 'Kos Melati');
      expect(provider.errorMessage, isNull);
    });

    test('menampilkan state empty jika pemilik belum memiliki kos', () async {
      await provider.loadKos();
      expect(provider.state, ViewState.empty);
      expect(provider.kosList, isEmpty);
    });

    test('menolak memuat daftar jika tidak ada pemilik login', () async {
      provider.setOwnerId(null);
      await provider.loadKos();

      expect(provider.state, ViewState.error);
      expect(provider.errorMessage, contains('login'));
    });

    test('menambahkan kos dengan owner_id dari sesi login', () async {
      final result = await provider.addKos({
        'nama': 'Kos Melati',
        'owner_id': 'owner-lain',
      });

      expect(result, isTrue);
      expect(service.insertedPayload?['owner_id'], 'owner-001');
      expect(provider.state, ViewState.empty);
    });

    test('mengubah data kos termasuk jumlah kamar tersedia', () async {
      final result = await provider.updateKos('kos-001', {
        'jumlah_kamar_tersedia': 3,
      });

      expect(result, isTrue);
      expect(service.updatedPayload?['jumlah_kamar_tersedia'], 3);
    });

    test('menghapus kos milik pemilik', () async {
      final result = await provider.deleteKos('kos-001');

      expect(result, isTrue);
      expect(service.deletedId, 'kos-001');
    });

    test('meneruskan penolakan akses RLS ke UI', () async {
      service.updateError = const AppException.authorization();

      final result = await provider.updateKos('kos-owner-lain', {
        'nama': 'Tidak diizinkan',
      });

      expect(result, isFalse);
      expect(provider.state, ViewState.error);
      expect(provider.errorMessage, const AppException.authorization().message);
    });

    test('meneruskan error koneksi ke UI', () async {
      service.fetchError = Exception('Connection refused');
      await provider.loadKos();

      expect(provider.state, ViewState.error);
      expect(provider.errorMessage, isNotNull);
      expect(provider.errorMessage, isNotEmpty);
    });

    test('menangani error koneksi saat menambah kos', () async {
      service.insertError = const AppException.network();

      final result = await provider.addKos({'nama': 'Kos Baru'});

      expect(result, isFalse);
      expect(provider.state, ViewState.error);
      expect(provider.errorMessage, const AppException.network().message);
    });

    test('mengosongkan daftar ketika pemilik logout', () async {
      service.ownerKos = [sampleKos];
      await provider.loadKos();

      provider.setOwnerId(null);

      expect(provider.kosList, isEmpty);
      expect(provider.state, ViewState.initial);
      expect(provider.ownerId, isNull);
    });
  });
}
