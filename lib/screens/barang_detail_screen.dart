import 'package:flutter/material.dart';

import '../widgets/responsif.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/barang_barcode.dart';
import '../widgets/barang_header.dart';
import 'barang_form_screen.dart';

/// Detail barang (Figma "Detail barang"). Mengembalikan true lewat
/// Navigator.pop bila data diubah/dihapus (admin) agar daftar dimuat ulang.
class BarangDetailScreen extends StatelessWidget {
  final Barang barang;
  const BarangDetailScreen({super.key, required this.barang});

  bool get _admin => AuthService.current?.isAdmin ?? false;
  bool get _aman => barang.stok > 5;

  Future<void> _ubah(BuildContext context) async {
    final ok = await Navigator.push<bool>(context,
        MaterialPageRoute(builder: (_) => BarangFormScreen(barang: barang)));
    if (ok == true && context.mounted) Navigator.pop(context, true);
  }

  Future<void> _hapus(BuildContext context) async {
    if (!await konfirmasi(context, 'Hapus Barang',
        'Hapus barang akan menghapus barang yang dihapus dan stok akan berkurang.')) {
      return;
    }
    final ok = await DatabaseHelper.instance.deleteBarang(barang.id!);
    if (!context.mounted) return;
    tampilSnack(
        context,
        ok
            ? 'Barang dihapus'
            : 'Barang tidak dapat dihapus karena sudah dipakai dalam permintaan');
    if (ok) Navigator.pop(context, true);
  }

  Widget _baris(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: Text(k,
                  style: const TextStyle(
                      fontSize: 15, height: 1.2, color: Color(0xFF4A5260))),
            ),
            Expanded(
              child: Text(v,
                  style: const TextStyle(
                      fontSize: 15, height: 1.2, color: Colors.black)),
            ),
          ],
        ),
      );

  // ------------------------------------------------------------ bagian

  Widget _kartuStok() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 17.5),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        height: 165.333,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.orange,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(barang.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white)),
            const SizedBox(height: 4),
            Text(barang.kategoriNama,
                style: const TextStyle(fontSize: 14, color: Colors.white)),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('${barang.stok}',
                    style: const TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w700,
                        height: 1.1,
                        color: Colors.white)),
                const SizedBox(width: 12),
                Text(barang.satuan,
                    style: const TextStyle(fontSize: 18, color: Colors.white)),
              ],
            ),
            const Text('Stok saat ini',
                style: TextStyle(fontSize: 13, color: Colors.white)),
          ],
        ),
      );

  Widget _badgeStok() => Padding(
        padding: const EdgeInsets.only(left: 17.5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          decoration: BoxDecoration(
            color: _aman ? const Color(0xFFDDF3E4) : const Color(0xFFFFDAD4),
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            _aman ? 'Stok aman' : 'Stok menipis',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _aman ? const Color(0xFF14572F) : const Color(0xFF8C2414)),
          ),
        ),
      );

  Widget _kartuRincian() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 17.5),
        padding: const EdgeInsets.fromLTRB(16, 19, 16, 3),
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.field,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            _baris('Kode\nbarcode', barang.kode),
            _baris('Nama barang', barang.nama),
            _baris('Kategori', barang.kategoriNama),
            _baris('Pemasok', barang.pemasokNama),
            _baris('Satuan', barang.satuan),
          ],
        ),
      );

  Widget _tombolAdmin(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 17.5),
        child: Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: () => _ubah(context),
                child: const Text('Ubah'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(43),
                  foregroundColor: AppColors.orange,
                  side: const BorderSide(color: AppColors.orange),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.field)),
                  textStyle:
                      const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
                onPressed: () => _hapus(context),
                child: const Text('Hapus'),
              ),
            ),
          ],
        ),
      );

  // ------------------------------------------------------------- layout

  @override
  Widget build(BuildContext context) {
    final lebar = layarLebar(context);
    return Scaffold(
      backgroundColor: AppColors.white,
      body: KontenTengah(
        maxWidth: 1000,
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const BarangHeader(judul: 'Detail Barang'),
                const SizedBox(height: 21),
                if (lebar)
                  // Desktop/web: dua kolom.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _kartuStok(),
                            const SizedBox(height: 17),
                            _badgeStok(),
                            const SizedBox(height: 28),
                            Center(child: BarangBarcode(kode: barang.kode)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            _kartuRincian(),
                            if (_admin) ...[
                              const SizedBox(height: 24),
                              _tombolAdmin(context),
                            ],
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  _kartuStok(),
                  const SizedBox(height: 17),
                  _badgeStok(),
                  const SizedBox(height: 17),
                  _kartuRincian(),
                  const SizedBox(height: 21),
                  Center(child: BarangBarcode(kode: barang.kode)),
                  if (_admin) ...[
                    const SizedBox(height: 24),
                    _tombolAdmin(context),
                  ],
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
