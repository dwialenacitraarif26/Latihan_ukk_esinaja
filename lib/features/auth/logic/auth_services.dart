import 'package:supabase_flutter/supabase_flutter.dart';

class AuthServices {
  // Mengambil instance Supabase client
  final SupabaseClient _supabase = Supabase.instance.client;

  // --- FUNGSI LOGIN ---
  Future<AuthResponse> signIn(String email, String password) async {
    try {
      // Menjalankan proses login ke Supabase
      return await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      // Melempar error agar bisa ditangkap oleh UI SnackBar
      throw Exception("Login gagal: ${e.toString()}");
    }
  }

  // --- FUNGSI LOGOUT ---
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      throw Exception("Gagal keluar: ${e.toString()}");
    }
  }

  // --- CEK APAKAH USER SEDANG LOGIN ---
  Session? get currentSession => _supabase.auth.currentSession;
  User? get currentUser => _supabase.auth.currentUser;
}