import 'package:flutter/foundation.dart';

import '../core/constants/view_state.dart';
import '../core/errors/app_exception.dart';
import '../models/kos_model.dart';
import '../repositories/kos_repository.dart';

class KosProvider extends ChangeNotifier {
  KosProvider(this._repository);

  final KosRepository _repository;

  List<KosModel> _kosList = [];
  KosModel? _selectedKos;

  ViewState _listState = ViewState.initial;
  ViewState _detailState = ViewState.initial;

  String? _errorMessage;
  String? _detailErrorMessage;

  List<KosModel> get kosList => List.unmodifiable(_kosList);
  KosModel? get selectedKos => _selectedKos;

  ViewState get listState => _listState;
  ViewState get detailState => _detailState;

  String? get errorMessage => _errorMessage;
  String? get detailErrorMessage => _detailErrorMessage;

  /// Memuat daftar kos publik.
  Future<void> loadKos() async {
    _listState = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getKosList();

      _kosList = result;
      _listState =
          result.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (error) {
      _listState = ViewState.error;
      _errorMessage = _getErrorMessage(error);
    }

    notifyListeners();
  }

  /// Memuat detail satu kos berdasarkan ID.
  Future<void> loadKosDetail(String id) async {
    _detailState = ViewState.loading;
    _detailErrorMessage = null;
    _selectedKos = null;
    notifyListeners();

    try {
      _selectedKos = await _repository.getKosById(id);
      _detailState = ViewState.loaded;
    } catch (error) {
      _detailState = ViewState.error;
      _detailErrorMessage = _getErrorMessage(error);
    }

    notifyListeners();
  }

  String _getErrorMessage(Object error) {
    if (error is AppException) {
      return error.message;
    }

    return const AppException.unknown().message;
  }
}
