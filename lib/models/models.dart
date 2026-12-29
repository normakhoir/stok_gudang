// Model data aplikasi Stok Gudang.

const List<String> kStatusUrut = ['diajukan', 'disetujui', 'diterima'];

String labelStatus(String s) {
  switch (s) {
    case 'diajukan':
      return 'Diajukan';
    case 'disetujui':
      return 'Disetujui';
    case 'diterima':
      return 'Diterima';
    default:
      return s;
  }
}

class AppUser {
  final int id;
  final String nama;
  final String username;
  final String role; // 'admin' (Kepala Gudang) atau 'staf'

  AppUser({
    required this.id,
    required this.nama,
    required this.username,
    required this.role,
  });

  /// Dipertahankan untuk layar lama: sekarang berisi username.
  String get email => username;

  bool get isAdmin => role == 'admin';
  String get labelRole => isAdmin ? 'Kepala Gudang' : 'Staf';

  factory AppUser.fromMap(Map<String, Object?> m) => AppUser(
        id: m['id'] as int,
        nama: m['nama'] as String,
        username: m['username'] as String,
        role: m['role'] as String,
      );
}

class Kategori {
  final int id;
  final String nama;
  Kategori({required this.id, required this.nama});

  factory Kategori.fromMap(Map<String, Object?> m) =>
      Kategori(id: m['id'] as int, nama: m['nama'] as String);
}

class Pemasok {
  final int? id;
  final String nama;
  final String telepon;
  final String alamat;

  Pemasok({
    this.id,
    required this.nama,
    required this.telepon,
    required this.alamat,
  });

  factory Pemasok.fromMap(Map<String, Object?> m) => Pemasok(
        id: m['id'] as int,
        nama: m['nama'] as String,
        telepon: m['telepon'] as String,
        alamat: m['alamat'] as String,
      );

  Map<String, Object?> toMap() => {
        'nama': nama,
        'telepon': telepon,
        'alamat': alamat,
      };
}

class Barang {
  final int? id;
  final String kode;
  final String nama;
  final int kategoriId;
  final String kategoriNama;
  final int pemasokId;
  final String pemasokNama;
  final int stok;
  final String satuan;

  Barang({
    this.id,
    required this.kode,
    required this.nama,
    required this.kategoriId,
    this.kategoriNama = '',
    required this.pemasokId,
    this.pemasokNama = '',
    required this.stok,
    required this.satuan,
  });

  factory Barang.fromMap(Map<String, Object?> m) => Barang(
        id: m['id'] as int,
        kode: m['kode'] as String,
        nama: m['nama'] as String,
        kategoriId: m['kategori_id'] as int,
        kategoriNama: (m['kategori_nama'] ?? '') as String,
        pemasokId: m['pemasok_id'] as int,
        pemasokNama: (m['pemasok_nama'] ?? '') as String,
        stok: m['stok'] as int,
        satuan: m['satuan'] as String,
      );

  Map<String, Object?> toMap() => {
        'kode': kode,
        'nama': nama,
        'kategori_id': kategoriId,
        'pemasok_id': pemasokId,
        'stok': stok,
        'satuan': satuan,
      };
}

class Permintaan {
  final int id;
  final int userId;
  final String userNama;
  final String tanggal;
  final String status;
  final String catatan;
  final int jumlahJenis;
  final String ringkasan; // mis. "Kabel LAN 5m ×4, Mouse USB ×2"

  Permintaan({
    required this.id,
    required this.userId,
    required this.userNama,
    required this.tanggal,
    required this.status,
    required this.catatan,
    required this.jumlahJenis,
    this.ringkasan = '',
  });

  factory Permintaan.fromMap(Map<String, Object?> m) => Permintaan(
        id: m['id'] as int,
        userId: m['user_id'] as int,
        userNama: (m['user_nama'] ?? '') as String,
        tanggal: m['tanggal'] as String,
        status: m['status'] as String,
        catatan: (m['catatan'] ?? '') as String,
        jumlahJenis: (m['jumlah_jenis'] ?? 0) as int,
        ringkasan: (m['ringkasan'] ?? '') as String,
      );

  /// Status berikutnya, atau null bila sudah di tahap terakhir.
  String? get statusBerikut {
    final i = kStatusUrut.indexOf(status);
    if (i < 0 || i >= kStatusUrut.length - 1) return null;
    return kStatusUrut[i + 1];
  }
}

class PermintaanItem {
  final int barangId;
  final String barangNama;
  final String satuan;
  final int jumlah;

  PermintaanItem({
    required this.barangId,
    required this.barangNama,
    required this.satuan,
    required this.jumlah,
  });

  factory PermintaanItem.fromMap(Map<String, Object?> m) => PermintaanItem(
        barangId: m['barang_id'] as int,
        barangNama: m['barang_nama'] as String,
        satuan: m['satuan'] as String,
        jumlah: m['jumlah'] as int,
      );
}
