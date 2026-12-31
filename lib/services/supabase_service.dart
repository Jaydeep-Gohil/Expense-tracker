import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  const SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser => client.auth.currentUser;

  static Session? get currentSession => client.auth.currentSession;

  static String requireUserId() {
    final user = currentUser;
    if (user == null) {
      throw const AuthException('You must be signed in to perform this action.');
    }
    return user.id;
  }

  static const String authRedirectUrl =
      'io.supabase.expensetracker://login-callback/';

  static String formatError(Object error) {
    if (error is AuthException) {
      final code = error.code?.toLowerCase() ?? '';
      final msg = error.message.toLowerCase();
      if (code == 'over_email_send_rate_limit' ||
          msg.contains('rate limit')) {
        return 'Too many emails sent right now. Please wait a bit before trying again (or disable Confirm Email / add custom SMTP in Supabase Auth settings).';
      }
      if (code == 'email_not_confirmed' || msg.contains('email not confirmed')) {
        return 'Please confirm your email address first before signing in.';
      }
      if (msg.contains('error sending confirmation email') ||
          msg.contains('error sending recovery email')) {
        return 'Supabase email server is currently busy or hit its hourly limit. Please try again later or disable Confirm Email / configure custom SMTP in Supabase.';
      }
      if (code == 'user_already_exists' || msg.contains('already registered')) {
        return 'An account with this email already exists. Try logging in instead.';
      }
      if (msg.contains('code verifier')) {
        return 'Please open the reset link on the same device and app where you requested it.';
      }
      if (code == 'otp_expired' || msg.contains('expired')) {
        return 'This link has expired. Please request a new one.';
      }
      return error.message;
    }
    if (error is PostgrestException) {
      if (error.code == 'PGRST205' || error.code == 'PGRST202') {
        return 'Database schema is not deployed yet. Please run the SQL migrations in supabase/migrations/ on your Supabase project.';
      }
      if (error.code == '23505') {
        return 'An item with that name already exists.';
      }
      if (error.code == '42501') {
        if (kDebugMode) {
          return 'You do not have permission to perform this action. (${error.message})';
        }
        return 'You do not have permission to perform this action.';
      }
      return error.message;
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
