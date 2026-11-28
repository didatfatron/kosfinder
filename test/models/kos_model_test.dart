
import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/core/constants/view_state.dart';
import 'package:kosfinder/models/kos_model.dart';

void main() {
  final createdAt = DateTime.parse('2026-11-28T10:00:00.000Z');
  final updatedAt = DateTime.parse('2026-11-28T12:00:00.000Z');

  final kosJson = <String, dynamic>{
    'id': 'kos-001',
    'owner_id': 'owner-001',
    'nama': 'Kos Melati',
    'alamat': 'Jl. Sudirman No. 10',
    'area': 'Denpasar',
    'harga_bulanan': 750000,
    'fasilitas': [
      'Wi-Fi',
      'AC',
      'kamar mandi dalam',
    ],
    'deskripsi': 'Kos nyaman dekat kampus',
    'jumlah_kamar_tersedia': 5,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt.toIso8601String(),
  };

  group('KosModel', () {
    test('fromJson memetakan seluruh 11 kolom database', () {
      final kos = KosModel.fromJson(kosJson);

      expect(kos.id, 'kos-001');
      expect(kos.ownerId, 'owner-001');
      expect(kos.nama, 'Kos Melati');
      expect(kos.alamat, 'Jl. Sudirman No. 10');
      expect(kos.area, 'Denpasar');
      expect(kos.hargaBulanan, 750000);
      expect(
        kos.fasilitas,
        ['Wi-Fi', 'AC', 'kamar mandi dalam'],
      );
      expect(kos.deskripsi, 'Kos nyaman dekat kampus');
      expect(kos.jumlahKamarTersedia, 5);
      expect(kos.createdAt, createdAt);
      expect(kos.updatedAt, updatedAt);
    });

    test('toJson menghasilkan seluruh kolom dengan nama database', () {
      final kos = KosModel.fromJson(kosJson);
      final result = kos.toJson();

      expect(result.keys.toSet(), kosJson.keys.toSet());
      expect(result['id'], 'kos-001');
      expect(result['owner_id'], 'owner-001');
      expect(result['nama'], 'Kos Melati');
      expect(result['alamat'], 'Jl. Sudirman No. 10');
      expect(result['area'], 'Denpasar');
      expect(result['harga_bulanan'], 750000);
      expect(
        result['fasilitas'],
        ['Wi-Fi', 'AC', 'kamar mandi dalam'],
      );
      expect(result['deskripsi'], 'Kos nyaman dekat kampus');
      expect(result['jumlah_kamar_tersedia'], 5);
      expect(result['created_at'], createdAt.toIso8601String());
      expect(result['updated_at'], updatedAt.toIso8601String());
    });

    test('fromJson dan toJson dapat melakukan round trip', () {
      final kos = KosModel.fromJson(kosJson);
      final result = KosModel.fromJson(kos.toJson());

      expect(result.toJson(), kos.toJson());
    });

    test('mendukung fasilitas kosong dan jumlah kamar nol', () {
      final json = {
        ...kosJson,
        'fasilitas': <String>[],
        'jumlah_kamar_tersedia': 0,
      };

      final kos = KosModel.fromJson(json);

      expect(kos.fasilitas, isEmpty);
      expect(kos.jumlahKamarTersedia, 0);
    });

    test('mendukung harga dan jumlah kamar bertipe num', () {
      final json = {
        ...kosJson,
        'harga_bulanan': 750000.0,
        'jumlah_kamar_tersedia': 5.0,
      };

      final kos = KosModel.fromJson(json);

      expect(kos.hargaBulanan, 750000);
      expect(kos.jumlahKamarTersedia, 5);
    });
  });

  group('ViewState', () {
    test('memiliki lima status UI sesuai requirement', () {
      expect(
        ViewState.values,
        [
          ViewState.initial,
          ViewState.loading,
          ViewState.loaded,
          ViewState.empty,
          ViewState.error,
        ],
      );
    });
  });
}
