import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseIntegration {
  late SupabaseClient _supabase;

  SupabaseIntegration({required SupabaseClient supabase}) {
    _supabase = supabase;
  }

  login() {
    _supabase.auth.signInWithPassword(password: "password");

    return {};
  }

  signup(String email, String password, String fullName, String role) async {
    await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'role': role,
      },
    );
  }

  logout() {}

  checkAuth({required String token}) {
    _supabase.auth.signInAnonymously();
  }
}
