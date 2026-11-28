import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/errors/app_exception.dart';
import '../models/kos_filter_model.dart';

abstract interface class KosService {
  Future<List<Map<String, dynamic>>> fetchKosList({KosFilterModel? filter});

  Future<Map<String, dynamic>> fetchKosById(String id);

  Future<List<Map<String, dynamic>>> fetchKosByOwner(String ownerId);

  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data);

  Future<Map<String, dynamic>> updateKos(String id, Map<String, dynamic> data);

  Future<void> deleteKos(String id);
}

class SupabaseKosService implements KosService {
  SupabaseKosService(this._client);

  final SupabaseClient _client;

  static const String _table = 'kos';

  @override
  Future<List<Map<String, dynamic>>> fetchKosList({
    KosFilterModel? filter,
  }) async {
    var query = _client.from(_table).select();

    if (filter != null) {
      final keyword = filter.keyword?.trim();

      if (keyword != null && keyword.isNotEmpty) {
        final safeKeyword = keyword.replaceAll(',', r'\,');

        query = query.or(
          'area.ilike.%$safeKeyword%,alamat.ilike.%$safeKeyword%',
        );
      }

      if (filter.minPrice != null) {
        query = query.gte('harga_bulanan', filter.minPrice!);
      }

      if (filter.maxPrice != null) {
        query = query.lte('harga_bulanan', filter.maxPrice!);
      }

      if (filter.facilities.isNotEmpty) {
        query = query.contains('fasilitas', filter.facilities);
      }
    }

    final response = await query.order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async {
    final response = await _client.from(_table).select().eq('id', id).single();

    return Map<String, dynamic>.from(response);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchKosByOwner(String ownerId) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('owner_id', ownerId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<Map<String, dynamic>> insertKos(Map<String, dynamic> data) async {
    final response = await _client.from(_table).insert(data).select().single();

    return Map<String, dynamic>.from(response);
  }

  @override
  Future<Map<String, dynamic>> updateKos(
    String id,
    Map<String, dynamic> data,
  ) async {
    final response = await _client
        .from(_table)
        .update(data)
        .eq('id', id)
        .select();

    final rows = List<Map<String, dynamic>>.from(response);

    if (rows.isEmpty) {
      throw const AppException.authorization();
    }

    return rows.first;
  }

  @override
  Future<void> deleteKos(String id) async {
    final response = await _client.from(_table).delete().eq('id', id).select();

    final rows = List<Map<String, dynamic>>.from(response);

    if (rows.isEmpty) {
      throw const AppException.authorization();
    }
  }
}
