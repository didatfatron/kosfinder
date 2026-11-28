import 'package:flutter/foundation.dart';

import '../core/constants/view_state.dart';
import '../core/errors/app_exception.dart';
import '../models/kos_model.dart';
import '../repositories/kos_repository.dart';

class OwnerKosProvider extends ChangeNotifier {
  factory OwnerKosProvider(KosRepository repository, {String? ownerId}) {
    return OwnerKosProvider._(repository, ownerId);
  }

  OwnerKosProvider._(this._repository, this._ownerId);

  final KosRepository _repository;
  String? _ownerId;

  List<KosModel> _kosList = [];
  ViewState _state = ViewState.initial;
  String? _errorMessage;

  List<KosModel> get kosList => List.unmodifiable(_kosList);
  ViewState get state => _state;
  String? get errorMessage => _errorMessage;
  String? get ownerId => _ownerId;

  void setOwnerId(String? ownerId) {
    if (_ownerId == ownerId) return;
    _ownerId = ownerId;
    _kosList = [];
    _errorMessage = null;
    _state = ViewState.initial;
    notifyListeners();
    if (ownerId != null) loadKos();
  }

  Future<void> loadKos() async {
    final id = _ownerId;
    if (id == null || id.isEmpty) {
      _kosList = [];
      _state = ViewState.error;
      _errorMessage = const AppException.authentication(
        'Silakan login sebagai pemilik kos.',
      ).message;
      notifyListeners();
      return;
    }

    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _kosList = await _repository.fetchKosByOwner(id);
      _state = _kosList.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (error) {
      _state = ViewState.error;
      _errorMessage = _getErrorMessage(error);
    }
    notifyListeners();
  }

  Future<bool> addKos(Map<String, dynamic> data) async {
    final id = _ownerId;
    if (id == null || id.isEmpty) {
      _setAuthenticationError();
      return false;
    }

    _startMutation();
    try {
      await _repository.insertKos({...data, 'owner_id': id});
      await loadKos();
      return _state != ViewState.error;
    } catch (error) {
      _finishMutationWithError(error);
      return false;
    }
  }

  Future<bool> updateKos(String id, Map<String, dynamic> data) async {
    if (_ownerId == null || _ownerId!.isEmpty) {
      _setAuthenticationError();
      return false;
    }

    _startMutation();
    try {
      await _repository.updateKos(id, data);
      await loadKos();
      return _state != ViewState.error;
    } catch (error) {
      _finishMutationWithError(error);
      return false;
    }
  }

  Future<bool> deleteKos(String id) async {
    if (_ownerId == null || _ownerId!.isEmpty) {
      _setAuthenticationError();
      return false;
    }

    _startMutation();
    try {
      await _repository.deleteKos(id);
      await loadKos();
      return _state != ViewState.error;
    } catch (error) {
      _finishMutationWithError(error);
      return false;
    }
  }

  void _startMutation() {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _finishMutationWithError(Object error) {
    _state = ViewState.error;
    _errorMessage = _getErrorMessage(error);
    notifyListeners();
  }

  void _setAuthenticationError() {
    _state = ViewState.error;
    _errorMessage = const AppException.authentication(
      'Silakan login sebagai pemilik kos.',
    ).message;
    notifyListeners();
  }

  String _getErrorMessage(Object error) {
    if (error is AppException) return error.message;
    return const AppException.unknown().message;
  }
}
