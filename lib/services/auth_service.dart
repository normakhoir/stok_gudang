import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../db/database_helper.dart';
import '../models/models.dart';

/// Autentikasi dan sesi login lewat Supabase Auth.
/// Sesi disimpan otomatis oleh supabase_flutter (T4: tetap login saat dibuka kembali).
class AuthService {
  AuthService._();

  static AppUser? current;

  /// Dipanggil saat aplikasi mulai: memulihkan sesi yang tersimpan.
  static Future<void> restoreSession() async {
    if (Supabase.instance.client.auth.currentSession == null) return;
    try {
      current = await DatabaseHelper.instance.getCurrentUser();
    } catch (_) {
      current = null; // mis. tidak ada internet saat membuka aplikasi
    }
    if (current == null) await Supabase.instance.client.auth.signOut();
  }

  /// Mengembalikan pesan error, atau null bila berhasil.
  static Future<String?> login(String username, String password) async {
    try {
      final user = await DatabaseHelper.instance.login(username, password);
      if (user == null) return 'Username atau password salah';
      current = user;
      return null;
    } catch (e, st) {
      debugPrint('LOGIN ERROR: $e\n$st');
      return _pesanError(e);
    }
  }

  /// Mengembalikan pesan error, atau null bila berhasil. Selalu role staf.
  static Future<String?> register(
      String nama, String username, String email, String password) async {
    try {
      final ok = await DatabaseHelper.instance
          .registerStaf(nama, username, email, password);
      return ok ? null : 'Username sudah dipakai';
    } on AuthException catch (e) {
      return e.message;
    } catch (e, st) {
      debugPrint('REGISTER ERROR: $e\n$st');
      return _pesanError(e);
    }
  }

  /// Menampilkan penyebab asli supaya mudah dilacak (mis. URL belum diisi,
  /// tabel/kolom belum dibuat, atau memang tidak ada internet).
  static String _pesanError(Object e) {
    if (supabaseUrl.contains('GANTI-DENGAN')) {
      return 'URL/anon key Supabase belum diisi di lib/config/supabase_config.dart';
    }
    if (e is PostgrestException) return 'Database: ${e.message}';
    if (e is AuthException) return e.message;
    return 'Gagal terhubung: $e';
  }

  static Future<void> logout() async {
    current = null;
    await Supabase.instance.client.auth.signOut();
  }
}
