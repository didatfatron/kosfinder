/// Konstanta domain KosFinder sesuai PRD versi pertama.
abstract final class KosConstants {
  static const String facilityWifi = 'Wi-Fi';
  static const String facilityAc = 'AC';
  static const String facilityKamarMandiDalam = 'kamar mandi dalam';
  static const String facilityParkir = 'parkir';
  static const String facilityDapur = 'dapur';

  /// Lima fasilitas resmi pada KosFinder v1 sesuai PRD dan constraint database.
  static const List<String> facilities = <String>[
    facilityWifi,
    facilityAc,
    facilityKamarMandiDalam,
    facilityParkir,
    facilityDapur,
  ];

  /// Label tampilan UI untuk masing-masing fasilitas.
  static const Map<String, String> facilityLabels = <String, String>{
    facilityWifi: 'Wi-Fi',
    facilityAc: 'AC',
    facilityKamarMandiDalam: 'Kamar mandi dalam',
    facilityParkir: 'Parkir',
    facilityDapur: 'Dapur',
  };

  /// Mengembalikan label tampilan yang sesuai untuk [facility].
  static String formatFacilityLabel(String facility) {
    return facilityLabels[facility] ?? facility;
  }
}
