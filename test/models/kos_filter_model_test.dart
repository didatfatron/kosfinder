import 'package:flutter_test/flutter_test.dart';
import 'package:kosfinder/models/kos_filter_model.dart';

void main() {
  group('KosFilterModel', () {
    test('membuat filter kata kunci area atau alamat', () {
      const filter = KosFilterModel(keyword: 'Denpasar');

      expect(filter.keyword, 'Denpasar');
      expect(filter.hasFilters, isTrue);
    });

    test('membuat filter rentang harga dalam Rupiah', () {
      const filter = KosFilterModel(minPrice: 500000, maxPrice: 1500000);

      expect(filter.minPrice, 500000);
      expect(filter.maxPrice, 1500000);
      expect(filter.hasFilters, isTrue);
    });

    test('mendukung beberapa fasilitas sekaligus', () {
      const filter = KosFilterModel(facilities: ['Wi-Fi', 'AC', 'parkir']);

      expect(filter.facilities, ['Wi-Fi', 'AC', 'parkir']);
      expect(filter.hasFilters, isTrue);
    });

    test('mendukung kombinasi kata kunci harga dan fasilitas', () {
      const filter = KosFilterModel(
        keyword: 'Denpasar',
        minPrice: 500000,
        maxPrice: 1500000,
        facilities: ['Wi-Fi', 'AC'],
      );

      expect(filter.keyword, 'Denpasar');
      expect(filter.minPrice, 500000);
      expect(filter.maxPrice, 1500000);
      expect(filter.facilities, ['Wi-Fi', 'AC']);
      expect(filter.hasFilters, isTrue);
    });

    test('filter kosong tidak dianggap memiliki penyaringan', () {
      const filter = KosFilterModel();

      expect(filter.keyword, isNull);
      expect(filter.minPrice, isNull);
      expect(filter.maxPrice, isNull);
      expect(filter.facilities, isEmpty);
      expect(filter.hasFilters, isFalse);
    });
  });
}
