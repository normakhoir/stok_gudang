import 'package:flutter/material.dart';

import '../widgets/responsif.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import 'permintaan_detail_screen.dart';
import 'pilih_barang_screen.dart';
import 'scan_screen.dart';

/// Staf mengajukan permintaan barang (transaksi utama, status awal: diajukan).
class PermintaanFormScreen extends StatefulWidget {
  const PermintaanFormScreen({super.key});

  @override
  State<PermintaanFormScreen> createState() => _PermintaanFormScreenState();
}

class _PermintaanFormScreenState extends State<PermintaanFormScreen> {
  static const _teks = Color(0xFF1B1F27);
  static const _teksSub = Color(0xFF4A5260);

  final _catatan = TextEditingController();
  final Map<int, int> _items = {}; // barangId -> jumlah
  final Map<int, Barang> _cache = {};
  List<Barang> _semuaBarang = [];
  bool _siap = false;
  bool _simpan = false;

  @override
  void initState() {
    super.initState();
    DatabaseHelper.instance.getBarang().then((list) {
      if (!mounted) return;
      setState(() {
        _semuaBarang = list;
        for (final b in list) {
          _cache[b.id!] = b;
        }
        _siap = true;
      });
    });
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  /// Stok dianggap menipis (boleh diajukan tanpa peringatan) bila <= angka ini.
  static const _batasMenipis = 5;

  /// Cari permintaan yang masih berjalan (berstatus 'diajukan' atau
  /// 'disetujui', belum diterima) dan sudah memuat barang ini.
  Future<(Permintaan, PermintaanItem)?> _cariSudahDiajukan(Barang b) async {
    try {
      final hasil = await Future.wait([
        DatabaseHelper.instance.getPermintaan(status: 'diajukan'),
        DatabaseHelper.instance.getPermintaan(status: 'disetujui'),
      ]);
      final daftar = [...hasil[0], ...hasil[1]]
        ..sort((x, y) => y.id.compareTo(x.id)); // terbaru dulu
      // Ambil semua item sekaligus (paralel), bukan satu per satu.
      final semua = await Future.wait(
          daftar.map((p) => DatabaseHelper.instance.getItems(p.id)));
      for (var i = 0; i < daftar.length; i++) {
        for (final it in semua[i]) {
          if (it.barangId == b.id) return (daftar[i], it);
        }
      }
    } catch (_) {
      // Bila pengecekan gagal, barang tetap boleh ditambahkan.
    }
    return null;
  }

  /// Menambah barang (jumlah awal 1). Bila sudah diajukan orang lain/lebih
  /// dulu, tampilkan dialog "Sudah diajukan".
  Future<void> _tambahBarang(Barang b) async {
    _cache[b.id!] = b;
    if (_items.containsKey(b.id)) return;
    // Peringatan hanya bila stok masih aman; stok menipis memang perlu diisi.
    final ada = b.stok > _batasMenipis ? await _cariSudahDiajukan(b) : null;
    if (!mounted) return;
    if (ada != null) {
      final aksi = await showDialog<String>(
        context: context,
        barrierColor: const Color(0x78000000),
        builder: (_) => _SudahDiajukanDialog(
            barang: b, permintaan: ada.$1, item: ada.$2),
      );
      if (!mounted) return;
      if (aksi == 'lihat') {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => PermintaanDetailScreen(permintaanId: ada.$1.id)));
        return;
      }
      if (aksi != 'tambah') return;
    }
    setState(() => _items[b.id!] = 1);
  }

  Future<void> _tambahDariDaftar() async {
    final b = await Navigator.push<Barang>(
        context,
        MaterialPageRoute(
            builder: (_) => PilihBarangScreen(
                barang: _semuaBarang, sudahDipilih: _items.keys.toSet())));
    if (b != null && mounted) await _tambahBarang(b);
  }

  Future<void> _tambahDariScan() async {
    final kode = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const ScanScreen(langsung: true)));
    if (kode == null || !mounted) return;
    // Cari di daftar yang sudah dimuat dulu (instan); baru ke server.
    final kodeBersih = kode.trim();
    Barang? b;
    for (final x in _semuaBarang) {
      if (x.kode == kodeBersih) {
        b = x;
        break;
      }
    }
    try {
      b ??= await DatabaseHelper.instance.getBarangByKode(kodeBersih);
    } catch (e) {
      if (!mounted) return;
      tampilSnack(context, 'Gagal mencari barang: $e');
      return;
    }
    if (!mounted) return;
    if (b == null) {
      tampilSnack(context, 'Barang dengan kode $kodeBersih tidak ditemukan');
      return;
    }
    await _tambahBarang(b);
  }

  Future<void> _kirim() async {
    if (_items.isEmpty) {
      tampilSnack(context, 'Pilih minimal 1 barang');
      return;
    }
    if (_items.values.any((j) => j < 1)) {
      tampilSnack(context, 'Jumlah minimal 1');
      return;
    }
    setState(() => _simpan = true);
    final id = await DatabaseHelper.instance
        .createPermintaan(AuthService.current!.id, _catatan.text, _items);
    if (!mounted) return;
    tampilSnack(context, 'Permintaan #$id berhasil diajukan');
    Navigator.pop(context, true);
  }

  Widget _aksiTeks(IconData icon, String label, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: AppColors.orange),
            const SizedBox(width: 6),
            Text(label,
                style: const TextStyle(fontSize: 14, color: AppColors.orange)),
          ],
        ),
      ),
    );
  }

  Widget _kartuItem(int id, int jumlah) {
    final b = _cache[id];
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(15, 14, 12, 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0x33000000)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b?.nama ?? 'Barang #$id',
                        style: const TextStyle(fontSize: 16, color: _teks)),
                    const SizedBox(height: 2),
                    Text(
                        '${b?.kategoriNama ?? ''} • stok saat ini ${b?.stok ?? '-'}',
                        style: const TextStyle(fontSize: 13, color: _teksSub)),
                  ],
                ),
              ),
              InkWell(
                onTap: () => setState(() => _items.remove(id)),
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.close, size: 20, color: _teksSub),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: 26,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0x80000000)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    InkWell(
                      onTap: jumlah > 1
                          ? () => setState(() => _items[id] = jumlah - 1)
                          : null,
                      child: Icon(Icons.remove,
                          size: 20,
                          color: jumlah > 1
                              ? AppColors.black
                              : const Color(0x66000000)),
                    ),
                    const SizedBox(width: 20),
                    Text('$jumlah',
                        style: const TextStyle(
                            fontSize: 14, color: AppColors.black)),
                    const SizedBox(width: 20),
                    InkWell(
                      onTap: () => setState(() => _items[id] = jumlah + 1),
                      child: const Icon(Icons.add,
                          size: 20, color: AppColors.orange),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 48,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.field,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(b?.satuan ?? '',
                    style: const TextStyle(
                        fontSize: 14, color: AppColors.black)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: KontenTengah(
        maxWidth: 800,
        child: SafeArea(
        child: !_siap
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: EdgeInsets.zero,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 17, 24, 0),
                    child: Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: const SizedBox(
                            width: 26,
                            height: 24,
                            child: Icon(Icons.arrow_back,
                                size: 24, color: AppColors.black),
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Text('Ajukan Permintaan',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.black)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Catatan (opsional)',
                            style: TextStyle(fontSize: 14, color: _teks)),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 64,
                          child: TextField(
                            controller: _catatan,
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            style: const TextStyle(fontSize: 14),
                            decoration: InputDecoration(
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                    const BorderSide(color: Color(0x66000000)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                    const BorderSide(color: Color(0x66000000)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide:
                                    const BorderSide(color: AppColors.orange),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            const Text('Barang diminta',
                                style: TextStyle(fontSize: 18, color: _teks)),
                            const Spacer(),
                            _aksiTeks(
                                Icons.add,
                                'Pilih',
                                _semuaBarang.isEmpty
                                    ? null
                                    : _tambahDariDaftar),
                            const SizedBox(width: 24),
                            _aksiTeks(Icons.center_focus_weak, 'Scan',
                                _tambahDariScan),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (_items.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: EmptyState(
                                icon: Icons.shopping_basket_outlined,
                                pesan:
                                    'Belum ada barang dipilih. Tekan Pilih atau Scan.'),
                          )
                        else
                          for (final e in _items.entries)
                            _kartuItem(e.key, e.value),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: SizedBox(
                      width: 306,
                      height: 54,
                      child: FilledButton(
                        onPressed: _simpan ? null : _kirim,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(306, 54),
                          padding: const EdgeInsets.all(10),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.field)),
                          textStyle: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        child: const Text('Ajukan Permintaan'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
      )),
    );
  }
}

/// Dialog "Sudah diajukan": hasil dialog 'lihat' | 'tambah' | null (batal).
class _SudahDiajukanDialog extends StatelessWidget {
  final Barang barang;
  final Permintaan permintaan;
  final PermintaanItem item;
  const _SudahDiajukanDialog(
      {required this.barang, required this.permintaan, required this.item});

  String _tgl() {
    final d = DateTime.tryParse(permintaan.tanggal);
    if (d == null) return permintaan.tanggal;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    const brown = Color(0xFF7A4600);
    const sub = Color(0xFF4A5260);
    const teks = Color(0xFF1B1F27);
    Widget aksi(String label, String? hasil, {bool bold = false}) => InkWell(
          onTap: () => Navigator.pop(context, hasil),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Text(label,
                style: TextStyle(
                    fontSize: 15,
                    color: AppColors.orange,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
          ),
        );
    return Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 30),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.warning_amber_rounded, size: 28, color: brown),
                SizedBox(width: 10),
                Text('Sudah diajukan',
                    style: TextStyle(fontSize: 22, color: teks)),
              ],
            ),
            const SizedBox(height: 14),
            Text('${barang.nama} sudah diajukan oleh ${permintaan.userNama}.',
                style: const TextStyle(fontSize: 15, color: sub)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEEE5),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Permintaan #${permintaan.id}',
                            style:
                                const TextStyle(fontSize: 14, color: teks)),
                        Text('${item.jumlah} ${item.satuan} • ${_tgl()}',
                            style:
                                const TextStyle(fontSize: 13, color: sub)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: warnaChipStatus(permintaan.status).$1,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(labelStatus(permintaan.status),
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: warnaChipStatus(permintaan.status).$2)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text(
                'Kalau jumlahnya sudah cukup, tidak perlu mengajukan lagi.',
                style: TextStyle(fontSize: 13, color: sub)),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                aksi('Lihat permintaan', 'lihat'),
                aksi('Batal', null),
              ],
            ),
            Center(child: aksi('Tetap tambahkan', 'tambah', bold: true)),
          ],
        ),
      ),
    );
  }
}
