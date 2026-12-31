import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/business.dart';
import 'supabase_service.dart';

class AuthService {
  const AuthService();

  SupabaseClient get _client => SupabaseService.client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  Future<AuthResponse> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
      emailRedirectTo: SupabaseService.authRedirectUrl,
    );
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: SupabaseService.authRedirectUrl,
    );
  }

  Future<UserResponse> updatePassword(String newPassword) async {
    return _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<ResendResponse> resendVerificationEmail(String email) async {
    return _client.auth.resend(
      type: OtpType.signup,
      email: email.trim(),
      emailRedirectTo: SupabaseService.authRedirectUrl,
    );
  }

  Future<UserProfile?> fetchProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final row = await _client
        .from('profiles')
        .select('id, full_name, email, created_at, updated_at')
        .eq('id', user.id)
        .maybeSingle();

    if (row == null) return null;
    return UserProfile.fromMap(row);
  }

  Future<UserProfile> updateProfile({required String fullName}) async {
    final userId = SupabaseService.requireUserId();
    final trimmed = fullName.trim();

    await _client.auth.updateUser(UserAttributes(data: {'full_name': trimmed}));

    final row = await _client
        .from('profiles')
        .update({'full_name': trimmed})
        .eq('id', userId)
        .select('id, full_name, email, created_at, updated_at')
        .single();

    return UserProfile.fromMap(row);
  }
}
