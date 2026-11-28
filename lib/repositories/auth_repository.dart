import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/errors/app_exception.dart';
import '../models/owner_profile_model.dart';
import '../services/supabase_auth_service.dart';

class AuthRepository {
  AuthRepository(this._service);

  final AuthService _service;

  Future<void> signUp({required String email, required String password}) async {
    try {
      await _service.signUp(email: email, password: password);
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _service.signInWithPassword(email: email, password: password);
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<void> signOut() async {
    try {
      await _service.signOut();
    } catch (error) {
      throw _mapException(error);
    }
  }

  String? getCurrentUserId() {
    try {
      return _service.getCurrentUserId();
    } catch (error) {
      throw _mapException(error);
    }
  }

  Future<OwnerProfileModel?> getCurrentProfile() async {
    try {
      final response = await _service.fetchCurrentProfile();

      if (response == null) {
        return null;
      }

      return OwnerProfileModel.fromJson(response);
    } catch (error) {
      throw _mapException(error);
    }
  }

  AppException _mapException(Object error) {
    if (error is AppException) {
      return error;
    }

    if (error is AuthException) {
      return AppException.authentication(
        'Email atau password tidak valid. Periksa kembali data Anda.',
      );
    }

    if (error is Exception) {
      return const AppException.network();
    }

    return const AppException.unknown();
  }
}
