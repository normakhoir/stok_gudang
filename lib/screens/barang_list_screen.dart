import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../utils/helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/barang_header.dart';
import '../widgets/nav_bottom_bar.dart';
import '../widgets/responsif.dart';
import 'barang_detail_screen.dart';
import 'barang_form_screen.dart';
import 'scan_screen.dart';

/// Data master 1: Barang. F4: pencarian. F6: scan barcode membuka detail barang.
class BarangListScreen extends StatefulWidget {
  const BarangListScreen({super.key});

  @override
  State<BarangListScreen> createState() => _BarangListScreenState();
}

class _BarangListScreenState extends State<BarangListScreen> {
  final _cari = TextEditingController();
  late Future<List<Barang>> _data;
  final bool _admin = AuthService.current!.isAdmin;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _muat() {
    _data = DatabaseHelper.instance.getBarang(_cari.text);
  }

  void _refresh() => setState(_muat);

  Future<void> _form([Barang? b]) async {
    final ok = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => BarangFormScreen(barang: b)));
    if (ok == true) _refresh();
  }

  Future<void> _hapus(Barang b) async {
    if (!await konfirmasi(context, 'Hapus Barang',
        'Hapus barang akan menghapus barang yang dihapus dan stok akan berkurang.')) {
      return;
    }
    final ok = await DatabaseHelper.instance.deleteBarang(b.id!);
    if (!mounted) return;
    tampilSnack(context,
        ok ? 'Barang dihapus' : 'Barang tidak dapat dihapus karena sudah dipakai dalam permintaan');
    if (ok) _refresh();
  }

  Future<void> _scan() async {
    final kode = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const ScanScreen()));
    if (kode == null || !mounted) return;
    final b = await DatabaseHelper.instance.getBarangByKode(kode);
    if (!mounted) return;
    if (b == null) {
      tampilSnack(context, 'Barang dengan kode $kode tidak ditemukan');
      return;
    }
    _detail(b);
  }

  Future<void> _detail(Barang b) async {
    final berubah = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => BarangDetailScreen(barang: b)));
    if (berubah == true && mounted) _refresh();
  }

  Widget _item(Barang b) {
    final menipis = b.stok <= 5;
    return InkWell(
      onTap: () => _detail(b),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 11.5, 0, 11.5),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE6E6E6), width: 1)),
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
                      style: const TextStyle(
                          fontSize: 16, color: Color(0xFF1B1F27))),
                  Text('${b.kategoriNama} \u2022 ${b.pemasokNama}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF4A5260))),
                  Text(b.kode,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF5B6472))),
                ],
              ),
            ),
            if (_admin) ...[
              IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.black),
                  onPressed: () => _form(b)),
              IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
                  onPressed: () => _hapus(b)),
              const SizedBox(width: 6),
            ] else
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Icon(Icons.chevron_right, size: 24, color: Color(0xFF1B1F27)),
              ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------ desktop/web

  Widget _headerTabel() {
    const gaya = TextStyle(
        fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.sub);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18.5),
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
      decoration: BoxDecoration(
          color: AppColors.field, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          const SizedBox(width: 60, child: Text('Stok', style: gaya)),
          const Expanded(flex: 4, child: Text('Nama barang', style: gaya)),
          const Expanded(flex: 2, child: Text('Kategori', style: gaya)),
          const Expanded(flex: 3, child: Text('Pemasok', style: gaya)),
          const Expanded(flex: 3, child: Text('Kode barcode', style: gaya)),
          SizedBox(width: _admin ? 96 : 32),
        ],
      ),
    );
  }

  Widget _barisTabel(Barang b) {
    const teks = TextStyle(fontSize: 14, color: AppColors.ink);
    final menipis = b.stok <= 5;
    return InkWell(
      onTap: () => _detail(b),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 18.5),
        padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 60,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: menipis ? const Color(0xFFFFDAD4) : const Color(0xFFDCE6FF),
                  ),
                  child: Text('${b.stok}',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: menipis
                              ? const Color(0xFF8C2414)
                              : const Color(0xFF0B2A5A))),
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Text(b.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: teks.copyWith(fontWeight: FontWeight.w500)),
            ),
            Expanded(
                flex: 2,
                child: Text(b.kategoriNama,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: teks)),
            Expanded(
                flex: 3,
                child: Text(b.pemasokNama,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: teks)),
            Expanded(flex: 3, child: Text(b.kode, style: teks)),
            if (_admin) ...[
              IconButton(
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit_outlined,
                      size: 20, color: AppColors.black),
                  onPressed: () => _form(b)),
              IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline,
                      size: 20, color: AppColors.danger),
                  onPressed: () => _hapus(b)),
            ] else
              const SizedBox(
                  width: 32,
                  child: Icon(Icons.chevron_right, size: 22, color: AppColors.ink)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lebar = layarLebar(context);
    return Scaffold(
      backgroundColor: AppColors.white,
      floatingActionButton: _admin
          ? FloatingActionButton(
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.field)),
              onPressed: () => _form(),
              child: const Icon(Icons.add))
          : null,
      body: SafeArea(
        child: Column(
          children: [
            BarangHeader(judul: 'Barang', onBack: TabNav.keBeranda),
            Padding(
              padding: const EdgeInsets.fromLTRB(18.5, 17, 18.5, 16),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: TextField(
                        controller: _cari,
                        style: const TextStyle(fontSize: 16, color: Colors.black),
                        decoration: InputDecoration(
                          hintText: 'Cari Barang',
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(left: 19, right: 10),
                            child: Icon(Icons.search, size: 24, color: AppColors.hint),
                          ),
                          prefixIconConstraints:
                              const BoxConstraints(minWidth: 0, minHeight: 0),
                          suffixIcon: _cari.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear,
                                      size: 20, color: AppColors.hint),
                                  onPressed: () {
                                    _cari.clear();
                                    _refresh();
                                  }),
                          contentPadding: const EdgeInsets.symmetric(vertical: 13),
                        ),
                        onChanged: (_) => _refresh(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Material(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.field),
                      onTap: _scan,
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.qr_code_scanner,
                            size: 24, color: AppColors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (lebar) _headerTabel(),
            Expanded(
              child: FutureBuilder<List<Barang>>(
                future: _data,
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final list = snap.data!;
                  if (list.isEmpty) {
                    return EmptyState(
                      icon: Icons.inventory_2_outlined,
                      pesan: _cari.text.isEmpty
                          ? 'Belum ada data barang'
                          : 'Barang "${_cari.text}" tidak ditemukan',
                    );
                  }
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) => lebar ? _barisTabel(list[i]) : _item(list[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
