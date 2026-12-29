import 'package:flutter/material.dart';

import '../widgets/responsif.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/barang_header.dart';
import '../widgets/cari_bar.dart';
import 'scan_screen.dart';

/// Pemilih barang (Figma "Pilih"). Mengembalikan [Barang] terpilih lewat
/// Navigator.pop. Barang yang sudah ada di daftar tampil "Sudah dipilih".
class PilihBarangScreen extends StatefulWidget {
  final List<Barang> barang;
  final Set<int> sudahDipilih;
  const PilihBarangScreen({
    super.key,
    required this.barang,
    this.sudahDipilih = const {},
  });

  @override
  State<PilihBarangScreen> createState() => _PilihBarangScreenState();
}

class _PilihBarangScreenState extends State<PilihBarangScreen> {
  final _cari = TextEditingController();

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final kode = await Navigator.push<String>(context,
        MaterialPageRoute(builder: (_) => const ScanScreen(langsung: true)));
    if (kode == null || !mounted) return;
    final cocok = widget.barang.where((b) => b.kode == kode);
    if (cocok.isEmpty) {
      tampilSnack(context, 'Barang dengan kode $kode tidak ditemukan');
      return;
    }
    final b = cocok.first;
    if (widget.sudahDipilih.contains(b.id)) {
      tampilSnack(context, '${b.nama} sudah dipilih');
      return;
    }
    Navigator.pop(context, b);
  }

  Widget _baris(Barang b) {
    final menipis = b.stok <= 5;
    final dipilih = widget.sudahDipilih.contains(b.id);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 11, 12, 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: menipis ? const Color(0xFFFFDAD4) : const Color(0xFFDCE6FF),
            ),
            child: Text('${b.stok}',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: menipis
                        ? const Color(0xFF8C2414)
                        : const Color(0xFF0B2A5A))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(b.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, color: AppColors.ink)),
                Text('${b.kategoriNama} \u2022 ${b.pemasokNama}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13, color: AppColors.sub)),
                Text(b.kode,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF5B6472))),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (dipilih)
            const Text('Sudah dipilih',
                style: TextStyle(fontSize: 12, color: AppColors.sub))
          else
            SizedBox(
              height: 34,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1E5CC6),
                  side: const BorderSide(color: Color(0xFF1E5CC6)),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17)),
                  textStyle: const TextStyle(fontSize: 13),
                ),
                onPressed: () => Navigator.pop(context, b),
                child: const Text('Pilih'),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _cari.text.trim().toLowerCase();
    final list = widget.barang
        .where((b) =>
            b.nama.toLowerCase().contains(q) || b.kode.toLowerCase().contains(q))
        .toList();
    return Scaffold(
      backgroundColor: AppColors.white,
      body: KontenTengah(
        maxWidth: 900,
        child: SafeArea(
        child: Column(
          children: [
            const BarangHeader(judul: 'Pilih Barang'),
            CariBar(
              controller: _cari,
              hint: 'Cari Barang',
              onChanged: (_) => setState(() {}),
              trailing: TombolOranye(icon: Icons.qr_code_scanner, onTap: _scan),
            ),
            Expanded(
              child: list.isEmpty
                  ? const Center(
                      child: Text('Barang tidak ditemukan',
                          style: TextStyle(fontSize: 16, color: AppColors.sub)))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => _baris(list[i]),
                    ),
            ),
          ],
        ),
      )),
    );
  }
}
