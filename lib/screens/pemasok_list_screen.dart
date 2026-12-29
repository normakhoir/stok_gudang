import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../utils/helpers.dart';
import '../theme/app_theme.dart';
import '../widgets/barang_header.dart';
import '../widgets/cari_bar.dart';
import '../widgets/nav_bottom_bar.dart';
import '../widgets/responsif.dart';
import 'pemasok_form_screen.dart';

/// Data master 2: Pemasok (CRUD lengkap; tombol aksi hanya untuk admin).
class PemasokListScreen extends StatefulWidget {
  const PemasokListScreen({super.key});

  @override
  State<PemasokListScreen> createState() => _PemasokListScreenState();
}

class _PemasokListScreenState extends State<PemasokListScreen> {
  final _cari = TextEditingController();
  late Future<List<Pemasok>> _data;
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
    _data = DatabaseHelper.instance.getPemasok(_cari.text);
  }

  void _refresh() => setState(_muat);

  Future<void> _form([Pemasok? p]) async {
    final ok = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => PemasokFormScreen(pemasok: p)));
    if (ok == true) _refresh();
  }

  Future<void> _hapus(Pemasok p) async {
    if (!await konfirmasi(context, 'Hapus Pemasok',
        'Hapus pemasok akan menghapus pemasok dan barang yang berkaitan dengan pemasok akan dihapus.')) {
      return;
    }
    final ok = await DatabaseHelper.instance.deletePemasok(p.id!);
    if (!mounted) return;
    tampilSnack(context,
        ok ? 'Pemasok dihapus' : 'Pemasok tidak dapat dihapus karena masih dipakai oleh barang');
    if (ok) _refresh();
  }

  Widget _item(Pemasok p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 11, 6, 11),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFFCDEFE0)),
            child: const Icon(Icons.local_shipping_outlined,
                size: 22, color: Color(0xFF1E8A5A)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, color: AppColors.ink)),
                Text(p.telepon,
                    style: const TextStyle(fontSize: 12, color: AppColors.sub)),
                Text(p.alamat,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.sub)),
              ],
            ),
          ),
          if (_admin) ...[
            IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.edit_outlined,
                    size: 20, color: AppColors.black),
                onPressed: () => _form(p)),
            IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: AppColors.danger),
                onPressed: () => _hapus(p)),
            const SizedBox(width: 6),
          ],
        ],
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
          const SizedBox(width: 56),
          const Expanded(flex: 3, child: Text('Nama pemasok', style: gaya)),
          const Expanded(flex: 2, child: Text('Telepon', style: gaya)),
          const Expanded(flex: 4, child: Text('Alamat', style: gaya)),
          SizedBox(width: _admin ? 96 : 0),
        ],
      ),
    );
  }

  Widget _barisTabel(Pemasok p) {
    const teks = TextStyle(fontSize: 14, color: AppColors.ink);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18.5),
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFFCDEFE0)),
            child: const Icon(Icons.local_shipping_outlined,
                size: 20, color: Color(0xFF1E8A5A)),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(p.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: teks.copyWith(fontWeight: FontWeight.w500)),
          ),
          Expanded(flex: 2, child: Text(p.telepon, style: teks)),
          Expanded(
            flex: 4,
            child: Text(p.alamat,
                maxLines: 2, overflow: TextOverflow.ellipsis, style: teks),
          ),
          if (_admin) ...[
            IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined,
                    size: 20, color: AppColors.black),
                onPressed: () => _form(p)),
            IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: AppColors.danger),
                onPressed: () => _hapus(p)),
          ],
        ],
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
            BarangHeader(judul: 'Pemasok', onBack: TabNav.keBeranda),
            CariBar(
                controller: _cari, hint: 'Cari Pemasok', onChanged: (_) => _refresh()),
            if (lebar) _headerTabel(),
            Expanded(
              child: FutureBuilder<List<Pemasok>>(
                future: _data,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(child: Text('Gagal memuat: ${snap.error}'));
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final list = snap.data!;
                  if (list.isEmpty) {
                    return EmptyState(
                      icon: Icons.local_shipping_outlined,
                      pesan: _cari.text.isEmpty
                          ? 'Belum ada data pemasok'
                          : 'Pemasok "${_cari.text}" tidak ditemukan',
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
