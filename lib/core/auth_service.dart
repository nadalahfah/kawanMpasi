import 'package:supabase_flutter/supabase_flutter.dart';

/// Semua urusan akun lewat sini, supaya halaman tidak memanggil Supabase langsung.
class AuthService {
  static GoTrueClient get _auth => Supabase.instance.client.auth;

  static String get email => _auth.currentUser?.email ?? '';

  static String get namaPanggilan {
    final nama = _auth.currentUser?.userMetadata?['nama'];
    return nama is String && nama.trim().isNotEmpty ? nama.trim() : 'Ayah/Bunda';
  }

  static Future<AuthResponse> masuk(String email, String sandi) =>
      _auth.signInWithPassword(email: email.trim(), password: sandi);

  static Future<AuthResponse> daftar(String nama, String email, String sandi) =>
      _auth.signUp(email: email.trim(), password: sandi, data: {'nama': nama.trim()});

  static Future<void> keluar() => _auth.signOut();
}
