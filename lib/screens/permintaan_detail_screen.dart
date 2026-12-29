import 'package:flutter/material.dart';

import '../widgets/responsif.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/barang_header.dart';

/// Detail permintaan. Hanya admin yang dapat memajukan status (satu tahap sekali).
class PermintaanDetailScreen extends StatefulWidget {
  final int permintaanId;
  const PermintaanDetailScreen({super.key, required this.permintaanId});

  @override
  State<PermintaanDetailScreen> createState() => _PermintaanDetailScreenState();
}

class _PermintaanDetailScreenState extends State<PermintaanDetailScreen> {
  Permintaan? _p;
  List<PermintaanItem> _items = [];
  bool _loading = true;
  final bool _admin = AuthService.current!.isAdmin;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final p = await DatabaseHelper.instance.getPermintaanById(widget.permintaanId);
    final items = await DatabaseHelper.instance.getItems(widget.permintaanId);
    if (!mounted) return;
    setState(() {
      _p = p;
      _items = items;
      _loading = false;
    });
  }

  Future<void> _majukan() async {
    final p = _p!;
    final next = p.statusBerikut;
    if (next == null) return;
    final pesan = next == 'diterima'
        ? 'Ubah status menjadi "${labelStatus(next)}"? Stok barang akan bertambah sesuai jumlah permintaan.'
        : 'Ubah status menjadi "${labelStatus(next)}"?';
    if (!await konfirmasi(context, 'Ubah status', pesan)) return;
    await DatabaseHelper.instance.advanceStatus(p.id);
    if (!mounted) return;
    tampilSnack(context, 'Status diubah menjadi ${labelStatus(next)}');
    _muat();
  }

  Widget _baris(String k, Widget v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 74,
                child: Text(k,
                    style: const TextStyle(fontSize: 13, color: AppColors.sub))),
            Expanded(child: v),
          ],
        ),
      );

  Text _teks(String t) =>
      Text(t, style: const TextStyle(fontSize: 13, color: AppColors.black));

  Widget _stepper(Permintaan p) {
    final aktif = kStatusUrut.indexOf(p.status);
    Widget langkah(int i) {
      final selesai = i < aktif;
      final sekarang = i == aktif;
      final terakhir = i == kStatusUrut.length - 1;
      final warna = selesai
          ? const Color(0xFF2E9E4F)
          : sekarang
              ? (terakhir ? const Color(0xFF2E9E4F) : const Color(0xFF1E5CC6))
              : const Color(0xFF8A8A8A);
      return Expanded(
        child: Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
              child: (selesai || sekarang)
                  ? const Icon(Icons.check, size: 18, color: AppColors.white)
                  : const Icon(Icons.circle_outlined,
                      size: 14, color: AppColors.white),
            ),
            const SizedBox(height: 6),
            Text(labelStatus(kStatusUrut[i]),
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: sekarang ? FontWeight.w700 : FontWeight.w400,
                    color: AppColors.black)),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(children: [for (var i = 0; i < kStatusUrut.length; i++) langkah(i)]),
    );
  }

  Widget _daftarBarang() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Daftar barang',
              style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.black)),
          const SizedBox(height: 10),
          for (final it in _items)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD9D9D9)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.inventory_2_outlined,
                      size: 18, color: AppColors.ink),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(it.barangNama,
                        style: const TextStyle(fontSize: 14, color: AppColors.ink)),
                  ),
                  Text('${it.jumlah} ${it.satuan}',
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black)),
                ],
              ),
            ),
        ],
      );

  Widget _tombolUbah(Permintaan p) => Center(
        child: SizedBox(
          width: 280,
          child: FilledButton(
            style: FilledButton.styleFrom(
                textStyle:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
            onPressed: _majukan,
            child: Text('Ubah ke ${labelStatus(p.statusBerikut!)}'),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = _p;
    final lebar = layarLebar(context);
    final milikStafLain = p != null && !_admin && p.userId != AuthService.current!.id;

    Widget? banner() => !milikStafLain
        ? null
        : Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                color: AppColors.field, borderRadius: BorderRadius.circular(10)),
            child: const Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.ink),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Permintaan milik staf lain. Kamu hanya dapat melihatnya.',
                    style: TextStyle(fontSize: 12, color: AppColors.ink),
                  ),
                ),
              ],
            ),
          );

    Widget info(Permintaan p) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: AppColors.field, borderRadius: BorderRadius.circular(10)),
          child: Column(
            children: [
              _baris('Pembuat', _teks(p.userNama)),
              _baris('Tanggal', _teks(formatTanggal(p.tanggal))),
              _baris('Status',
                  Align(alignment: Alignment.centerLeft, child: StatusChip(p.status))),
              _baris('Catatan', _teks(p.catatan.isEmpty ? '-' : p.catatan)),
            ],
          ),
        );

    Widget isi(Permintaan p) {
      final tombol = (_admin && p.statusBerikut != null) ? _tombolUbah(p) : null;
      if (lebar) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(children: [
                _stepper(p),
                const SizedBox(height: 16),
                if (banner() != null) banner()!,
                info(p),
              ]),
            ),
            const SizedBox(width: 32),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _daftarBarang(),
                  if (tombol != null) ...[const SizedBox(height: 14), tombol],
                ],
              ),
            ),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepper(p),
          const SizedBox(height: 16),
          if (banner() != null) banner()!,
          info(p),
          const SizedBox(height: 20),
          _daftarBarang(),
          if (tombol != null) ...[const SizedBox(height: 14), tombol],
        ],
      );
    }

    return Scaffold(
      backgroundColor: latarHalaman(context),
      body: KontenTengah(
        maxWidth: 1000,
        child: SafeArea(
          child: Column(
            children: [
              BarangHeader(judul: 'Permintaan #${widget.permintaanId}'),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : p == null
                        ? const EmptyState(
                            icon: Icons.error_outline,
                            pesan: 'Permintaan tidak ditemukan')
                        : SingleChildScrollView(
                            padding: lebar
                                ? EdgeInsets.zero
                                : const EdgeInsets.fromLTRB(24, 20, 24, 24),
                            child: KartuDesktop(child: isi(p)),
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
