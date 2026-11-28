import 'package:flutter/foundation.dart';

import '../core/constants/view_state.dart';
import '../core/errors/app_exception.dart';
import '../models/kos_filter_model.dart';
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

  String _searchQuery = '';
  KosFilterModel _activeFilter = const KosFilterModel();

  List<KosModel> get kosList => List.unmodifiable(_kosList);
  KosModel? get selectedKos => _selectedKos;

  ViewState get listState => _listState;
  ViewState get detailState => _detailState;

  String? get errorMessage => _errorMessage;
  String? get detailErrorMessage => _detailErrorMessage;

  String get searchQuery => _searchQuery;

  KosFilterModel get activeFilter => _activeFilter;

  bool get hasActiveFilters => _activeFilter.hasFilters;

  /// Pesan kosong dibedakan antara daftar awal dan hasil pencarian.
  String get emptyMessage {
    if (hasActiveFilters) {
      return 'Kos tidak ditemukan. Coba ubah kata kunci atau filter.';
    }

    return 'Belum ada data kos tersedia.';
  }

  /// Memuat daftar kos menggunakan filter yang sedang aktif.
  Future<void> loadKos() async {
    _listState = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.getKosList(
        filter: hasActiveFilters ? _activeFilter : null,
      );

      _kosList = result;
      _listState = result.isEmpty ? ViewState.empty : ViewState.loaded;
    } catch (error) {
      _listState = ViewState.error;
      _errorMessage = _getErrorMessage(error);
    }

    notifyListeners();
  }

  /// Menerapkan kata kunci dan filter, lalu memuat ulang daftar kos.
  Future<void> applyFilters(KosFilterModel filter) async {
    _activeFilter = filter;
    _searchQuery = filter.keyword?.trim() ?? '';

    await loadKos();
  }

  /// Menghapus seluruh filter dan memuat ulang daftar kos.
  Future<void> resetFilters() async {
    _activeFilter = const KosFilterModel();
    _searchQuery = '';

    await loadKos();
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
