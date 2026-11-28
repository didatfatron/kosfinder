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

  AppException _mapException(Object error) {
    if (error is AppException) {
      return error;
    }

    if (error is Exception) {
      return const AppException.network();
    }

    return const AppException.unknown();
  }
}
