import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/errors/app_exception.dart';
import '../models/kos_filter_model.dart';
import '../models/kos_model.dart';
import '../services/supabase_kos_service.dart';

class KosRepository {
  KosRepository(this._service);

  final KosService _service;

  Future<List<KosModel>> getKosList({KosFilterModel? filter}) async {
    try {
      final response = await _service.fetchKosList(filter: filter);

      return response.map(KosModel.fromJson).toList();
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<KosModel> getKosById(String id) async {
    try {
      final response = await _service.fetchKosById(id);

      return KosModel.fromJson(response);
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<List<KosModel>> fetchKosByOwner(String ownerId) async {
    try {
      final response = await _service.fetchKosByOwner(ownerId);

      return response.map(KosModel.fromJson).toList();
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<KosModel> insertKos(Map<String, dynamic> data) async {
    try {
      final response = await _service.insertKos(data);

      return KosModel.fromJson(response);
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<KosModel> updateKos(String id, Map<String, dynamic> data) async {
    try {
      final response = await _service.updateKos(id, data);

      return KosModel.fromJson(response);
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<void> deleteKos(String id) async {
    try {
      await _service.deleteKos(id);
    } catch (error) {
      throw _mapException(error);
    }
  }

  AppException _mapException(Object error) {
    if (error is AppException) {
      return error;
    }

    if (error is PostgrestException) {
      if (error.code == '42501' || error.code == '401' || error.code == '403') {
        return const AppException.authorization();
      }

      return const AppException.network();
    }

    if (error is Exception) {
      return const AppException.network();
    }

    return const AppException.unknown();
  }
}
