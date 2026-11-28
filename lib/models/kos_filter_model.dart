class KosFilterModel {
  const KosFilterModel({
    this.keyword,
    this.minPrice,
    this.maxPrice,
    this.facilities = const [],
  });

  /// Kata kunci untuk mencari area atau alamat kos.
  final String? keyword;

  /// Batas harga minimum per bulan dalam Rupiah.
  final int? minPrice;

  /// Batas harga maksimum per bulan dalam Rupiah.
  final int? maxPrice;

  /// Fasilitas yang wajib dimiliki kos.
  final List<String> facilities;

  bool get hasFilters {
    return (keyword != null && keyword!.trim().isNotEmpty) ||
        minPrice != null ||
        maxPrice != null ||
        facilities.isNotEmpty;
  }
}
