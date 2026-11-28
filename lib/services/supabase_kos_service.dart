import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class KosService {
  Future<List<Map<String, dynamic>>> fetchKosList();

  Future<Map<String, dynamic>> fetchKosById(String id);
}

class SupabaseKosService implements KosService {
  SupabaseKosService(this._client);

  final SupabaseClient _client;

  static const String _table = 'kos';

  @override
  Future<List<Map<String, dynamic>>> fetchKosList() async {
    final response = await _client
        .from(_table)
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  @override
  Future<Map<String, dynamic>> fetchKosById(String id) async {
    final response = await _client
        .from(_table)
        .select()
        .eq('id', id)
        .single();

    return Map<String, dynamic>.from(response);
  }
}