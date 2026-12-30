import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';

/// Akses data lewat Supabase (PostgreSQL). Nama method dipertahankan dari versi
/// SQLite supaya layar tidak perlu berubah. Skema: database/supabase_schema.sql
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  SupabaseClient get _c => Supabase.instance.client;

  static const _pgUnique = '23505';
  static const _pgForeignKey = '23503';

  // ---------------------------------------------------------------- USERS
  /// Supabase Auth mewajibkan email, jadi username dipetakan ke email internal
  /// `username@gudang.app` (tidak pernah dikirimi email, pengguna hanya mengetik username).
  static const _domain = 'gudang.app';
  static String _authEmail(String username) =>
      '${username.trim().toLowerCase()}@$_domain';

  /// Login dengan Supabase Auth. Null bila username/password salah.
  Future<AppUser?> login(String username, String password) async {
    try {
      await _c.auth.signInWithPassword(
        email: _authEmail(username),
        password: password,
      );
    } on AuthException {
      return null;
    }
    final user = await getCurrentUser();
    if (user == null) await _c.auth.signOut();
    return user;
  }

  /// Profil pengguna yang sedang login (null bila belum login).
  Future<AppUser?> getCurrentUser() async {
    final authUser = _c.auth.currentUser;
    if (authUser == null) return null;
    final r = await _c
        .from('profiles')
        .select()
        .eq('auth_id', authUser.id)
        .maybeSingle();
    return r == null ? null : AppUser.fromMap(r);
  }

  /// Register hanya untuk role staf (role diatur trigger di database).
  /// Email asli disimpan di profil lewat metadata; login tetap memakai username.
  /// Mengembalikan false bila username sudah dipakai.
  Future<bool> registerStaf(
      String nama, String username, String email, String password) async {
    try {
      final res = await _c.auth.signUp(
        email: _authEmail(username),
        password: password,
        data: {
          'nama': nama.trim(),
          'username': username.trim().toLowerCase(),
          'email': email.trim().toLowerCase(),
        },
      );
      // Email yang sudah terdaftar dikembalikan tanpa identitas baru.
      if (res.user != null && (res.user!.identities?.isEmpty ?? false)) {
        return false;
      }
      // Pengguna kembali ke layar login, jadi akhiri sesi otomatis dari signUp.
      if (_c.auth.currentSession != null) await _c.auth.signOut();
      return true;
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('already')) return false;
      rethrow;
    }
  }

  Future<void> logout() => _c.auth.signOut();

  // ------------------------------------------------------------- KATEGORI
  Future<List<Kategori>> getKategori() async {
    final r = await _c.from('kategori').select().order('nama');
    return r.map<Kategori>(Kategori.fromMap).toList();
  }

  // -------------------------------------------------------------- PEMASOK
  Future<List<Pemasok>> getPemasok([String query = '']) async {
    final r = await _c.from('pemasok').select().order('nama');
    final q = query.trim().toLowerCase();
    return r
        .map<Pemasok>(Pemasok.fromMap)
        .where((p) =>
            q.isEmpty ||
            p.nama.toLowerCase().contains(q) ||
            p.telepon.toLowerCase().contains(q) ||
            p.alamat.toLowerCase().contains(q))
        .toList();
  }

  Future<void> insertPemasok(Pemasok p) async =>
      _c.from('pemasok').insert(p.toMap());

  Future<void> updatePemasok(Pemasok p) async =>
      _c.from('pemasok').update(p.toMap()).eq('id', p.id!);

  /// Mengembalikan false bila pemasok masih dipakai oleh barang.
  Future<bool> deletePemasok(int id) async {
    try {
      await _c.from('pemasok').delete().eq('id', id);
      return true;
    } on PostgrestException catch (e) {
      if (e.code == _pgForeignKey) return false;
      rethrow;
    }
  }

  // --------------------------------------------------------------- BARANG
  static const _barangSelect = '*, kategori(nama), pemasok(nama)';

  Barang _barangFrom(Map<String, dynamic> m) => Barang.fromMap({
        ...m,
        'kategori_nama': (m['kategori'] as Map?)?['nama'] ?? '',
        'pemasok_nama': (m['pemasok'] as Map?)?['nama'] ?? '',
      });

  Future<List<Barang>> getBarang([String query = '']) async {
    final r = await _c.from('barang').select(_barangSelect).order('nama');
    final q = query.trim().toLowerCase();
    return r
        .map<Barang>(_barangFrom)
        .where((b) =>
            q.isEmpty ||
            b.nama.toLowerCase().contains(q) ||
            b.kode.toLowerCase().contains(q) ||
            b.kategoriNama.toLowerCase().contains(q))
        .toList();
  }

  Future<Barang?> getBarangByKode(String kode) async {
    final r = await _c
        .from('barang')
        .select(_barangSelect)
        .eq('kode', kode.trim())
        .maybeSingle();
    return r == null ? null : _barangFrom(r);
  }

  /// Mengembalikan false bila kode barcode sudah dipakai barang lain.
  Future<bool> insertBarang(Barang b) async {
    try {
      await _c.from('barang').insert(b.toMap());
      return true;
    } on PostgrestException catch (e) {
      if (e.code == _pgUnique) return false;
      rethrow;
    }
  }

  Future<bool> updateBarang(Barang b) async {
    try {
      await _c.from('barang').update(b.toMap()).eq('id', b.id!);
      return true;
    } on PostgrestException catch (e) {
      if (e.code == _pgUnique) return false;
      rethrow;
    }
  }

  /// Mengembalikan false bila barang sudah dipakai dalam permintaan.
  Future<bool> deleteBarang(int id) async {
    try {
      await _c.from('barang').delete().eq('id', id);
      return true;
    } on PostgrestException catch (e) {
      if (e.code == _pgForeignKey) return false;
      rethrow;
    }
  }

  // ----------------------------------------------------------- PERMINTAAN
  static const _permintaanSelect =
      '*, profiles(nama), permintaan_item(jumlah, barang(nama))';

  Permintaan _permintaanFrom(Map<String, dynamic> m) {
    final items = (m['permintaan_item'] as List?) ?? const [];
    final ringkasan = items
        .map((e) => '${(e as Map)['barang']?['nama'] ?? ''} \u00d7${e['jumlah']}')
        .join(', ');
    return Permintaan.fromMap({
      ...m,
      'user_nama': (m['profiles'] as Map?)?['nama'] ?? '',
      'jumlah_jenis': items.length,
      'ringkasan': ringkasan,
    });
  }

  /// [userId] null = semua permintaan; terisi = hanya milik pengguna itu.
  Future<List<Permintaan>> getPermintaan({int? userId, String? status}) async {
    var q = _c.from('permintaan').select(_permintaanSelect);
    if (userId != null) q = q.eq('user_id', userId);
    if (status != null) q = q.eq('status', status);
    final r = await q.order('id', ascending: false);
    return r.map<Permintaan>(_permintaanFrom).toList();
  }

  Future<Permintaan?> getPermintaanById(int id) async {
    final r = await _c
        .from('permintaan')
        .select(_permintaanSelect)
        .eq('id', id)
        .maybeSingle();
    return r == null ? null : _permintaanFrom(r);
  }

  Future<List<PermintaanItem>> getItems(int permintaanId) async {
    final r = await _c
        .from('permintaan_item')
        .select('barang_id, jumlah, barang(nama, satuan)')
        .eq('permintaan_id', permintaanId)
        .order('id');
    return r
        .map<PermintaanItem>((m) => PermintaanItem.fromMap({
              ...m,
              'barang_nama': (m['barang'] as Map)['nama'],
              'satuan': (m['barang'] as Map)['satuan'],
            }))
        .toList();
  }

  /// Membuat permintaan baru dengan status awal 'diajukan'. Pembuatnya diambil
  /// dari akun yang login (parameter [userId] dipertahankan demi kompatibilitas).
  /// [items]: barangId -> jumlah.
  Future<int> createPermintaan(
      int userId, String catatan, Map<int, int> items) async {
    final r = await _c.rpc('buat_permintaan', params: {
      'p_catatan': catatan.trim(),
      'p_items': [
        for (final e in items.entries) {'barang_id': e.key, 'jumlah': e.value}
      ],
    });
    return (r as num).toInt();
  }

  /// Memajukan status satu tahap (hanya admin). Saat 'diterima' stok bertambah
  /// (dikerjakan fungsi majukan_status di database). Mengembalikan status baru,
  /// atau null bila sudah di tahap akhir.
  Future<String?> advanceStatus(int permintaanId) async {
    final r = await _c.rpc('majukan_status', params: {'p_id': permintaanId});
    return r as String?;
  }

  // ------------------------------------------------------------- RINGKASAN
  Map<String, int> _toIntMap(dynamic json) => {
        for (final e in (json as Map).entries)
          e.key as String: (e.value as num).toInt(),
      };

  Future<Map<String, int>> getRingkasan() async =>
      _toIntMap(await _c.rpc('ringkasan_admin'));

  /// Ringkasan permintaan milik akun yang login ([userId] diabaikan).
  Future<Map<String, int>> getRingkasanUser(int userId) async =>
      _toIntMap(await _c.rpc('ringkasan_user'));
}
