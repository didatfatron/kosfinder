import 'package:flutter/foundation.dart';

import '../core/errors/app_exception.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository) {
    _userId = _repository.getCurrentUserId();
  }

  final AuthRepository _repository;

  String? _userId;
  bool _isLoading = false;
  String? _errorMessage;

  String? get userId => _userId;

  bool get isAuthenticated => _userId != null;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  /// Mendaftarkan akun pemilik kos.
  Future<bool> register({
    required String email,
    required String password,
  }) async {
    final validationError = _validateCredentials(
      email: email,
      password: password,
    );

    if (validationError != null) {
      _setError(validationError);
      return false;
    }

    _startLoading();

    try {
      await _repository.signUp(email: email.trim(), password: password);

      _userId = _repository.getCurrentUserId();
      _errorMessage = null;

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  /// Login pemilik kos menggunakan email dan password.
  Future<bool> login({required String email, required String password}) async {
    final validationError = _validateCredentials(
      email: email,
      password: password,
    );

    if (validationError != null) {
      _setError(validationError);
      return false;
    }

    _startLoading();

    try {
      await _repository.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      _userId = _repository.getCurrentUserId();
      _errorMessage = null;

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  /// Logout pemilik kos.
  Future<bool> logout() async {
    _startLoading();

    try {
      await _repository.signOut();

      _userId = null;
      _errorMessage = null;

      return true;
    } catch (error) {
      _errorMessage = _getErrorMessage(error);
      return false;
    } finally {
      _finishLoading();
    }
  }

  String? _validateCredentials({
    required String email,
    required String password,
  }) {
    final trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty) {
      return 'Email wajib diisi.';
    }

    final emailPattern = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

    if (!emailPattern.hasMatch(trimmedEmail)) {
      return 'Format email tidak valid.';
    }

    if (password.isEmpty) {
      return 'Password wajib diisi.';
    }

    if (password.length < 6) {
      return 'Password minimal 6 karakter.';
    }

    return null;
  }

  String _getErrorMessage(Object error) {
    if (error is AppException) {
      return error.message;
    }

    return const AppException.unknown().message;
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _startLoading() {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
  }

  void _finishLoading() {
    _isLoading = false;
    notifyListeners();
  }

  /// Menghapus pesan error sebelum pengguna mencoba kembali.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
