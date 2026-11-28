import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class AuthService {
  Future<void> signUp({required String email, required String password});

  Future<void> signInWithPassword({
    required String email,
    required String password,
  });

  Future<void> signOut();

  String? getCurrentUserId();

  Future<Map<String, dynamic>?> fetchCurrentProfile();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;

  static const String _profileTable = 'profiles';

  @override
  Future<void> signUp({required String email, required String password}) async {
    await _client.auth.signUp(email: email, password: password);
  }

  @override
  Future<void> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  @override
  String? getCurrentUserId() {
    return _client.auth.currentUser?.id;
  }

  @override
  Future<Map<String, dynamic>?> fetchCurrentProfile() async {
    final user = _client.auth.currentUser;

    if (user == null) {
      return null;
    }

    final response = await _client
        .from(_profileTable)
        .select('id, email, created_at')
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) {
      return null;
    }

    return Map<String, dynamic>.from(response);
  }
}
