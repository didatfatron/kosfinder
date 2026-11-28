
class KosModel {
  const KosModel({
    required this.id,
    required this.ownerId,
    required this.nama,
    required this.alamat,
    required this.area,
    required this.hargaBulanan,
    required this.fasilitas,
    required this.deskripsi,
    required this.jumlahKamarTersedia,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String ownerId;
  final String nama;
  final String alamat;
  final String area;
  final int hargaBulanan;
  final List<String> fasilitas;
  final String deskripsi;
  final int jumlahKamarTersedia;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory KosModel.fromJson(Map<String, dynamic> json) {
    return KosModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      nama: json['nama'] as String,
      alamat: json['alamat'] as String,
      area: json['area'] as String,
      hargaBulanan: (json['harga_bulanan'] as num).toInt(),
      fasilitas: List<String>.from(json['fasilitas'] as List),
      deskripsi: json['deskripsi'] as String,
      jumlahKamarTersedia:
          (json['jumlah_kamar_tersedia'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'nama': nama,
      'alamat': alamat,
      'area': area,
      'harga_bulanan': hargaBulanan,
      'fasilitas': fasilitas,
      'deskripsi': deskripsi,
      'jumlah_kamar_tersedia': jumlahKamarTersedia,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
