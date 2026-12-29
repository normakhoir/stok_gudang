import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/barang_header.dart';
import '../widgets/cari_bar.dart';
import '../widgets/kartu_permintaan.dart';
import '../widgets/nav_bottom_bar.dart';
import '../widgets/responsif.dart';
import 'permintaan_detail_screen.dart';
import 'permintaan_form_screen.dart';

/// Daftar permintaan.
/// Admin: semua permintaan + filter status (chip).
/// Staf: tab "Milik saya" / "Semua staf" agar tidak mengajukan barang yang
/// sama dua kali; ada peringatan di tab "Semua staf".
class PermintaanListScreen extends StatefulWidget {
  const PermintaanListScreen({super.key});

  @override
  State<PermintaanListScreen> createState() => _PermintaanListScreenState();
}

class _PermintaanListScreenState extends State<PermintaanListScreen> {
  final _user = AuthService.current!;
  final _cari = TextEditingController();
  String? _status; // filter admin
  bool _semuaStaf = false; // tab staf
  late Future<List<Permintaan>> _data;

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
    _data = DatabaseHelper.instance
        .getPermintaan(status: _user.isAdmin ? _status : null);
  }

  void _refresh() => setState(_muat);

  Future<void> _buat() async {
    final ok = await Navigator.push<bool>(
        context, MaterialPageRoute(builder: (_) => const PermintaanFormScreen()));
    if (ok == true) _refresh();
  }

  Future<void> _buka(Permintaan p) async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => PermintaanDetailScreen(permintaanId: p.id)));
    if (mounted) _refresh();
  }

  List<Permintaan> _saring(List<Permintaan> semua) {
    final q = _cari.text.trim().toLowerCase().replaceAll('#', '');
    return semua.where((p) {
      if (!_user.isAdmin && !_semuaStaf && p.userId != _user.id) return false;
      if (q.isEmpty) return true;
      return p.id.toString() == q || p.userNama.toLowerCase().contains(q);
    }).toList();
  }

  // ---------------------------------------------------------------- admin

  Widget _chip(String label, bool aktif, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: aktif ? AppColors.orange : AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
              color: aktif ? AppColors.orange : const Color(0xFFCFCFCF)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (aktif) ...[
                  const Icon(Icons.check, size: 16, color: AppColors.white),
                  const SizedBox(width: 4),
                ],
                Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        color: aktif ? AppColors.white : AppColors.black)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterAdmin() => SizedBox(
        height: 32,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 18.5),
          children: [
            _chip('Semua', _status == null, () {
              _status = null;
              _refresh();
            }),
            for (final s in kStatusUrut)
              _chip(labelStatus(s), _status == s, () {
                _status = s;
                _refresh();
              }),
          ],
        ),
      );

  Widget _daftarAdmin(List<Permintaan> list) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(18.5, 16, 18.5, 24),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final p = list[i];
          return KartuPermintaan(
            judul: 'Permintaan #${p.id}',
            subjudul: '${p.userNama} \u2022 ${p.jumlahJenis} jenis barang',
            onTap: () => _buka(p),
          );
        },
      );

  // ----------------------------------------------------------------- staf

  Widget _segmen() {
    Widget tab(String t, bool aktif, VoidCallback onTap) => Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: aktif ? AppColors.orange : Colors.transparent,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Text(t,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: aktif ? AppColors.white : AppColors.black)),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.5),
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
            color: AppColors.field, borderRadius: BorderRadius.circular(19)),
        child: Row(children: [
          tab('Milik saya', !_semuaStaf, () => setState(() => _semuaStaf = false)),
          tab('Semua staf', _semuaStaf, () => setState(() => _semuaStaf = true)),
        ]),
      ),
    );
  }

  Widget _peringatan() => Padding(
        padding: const EdgeInsets.fromLTRB(18.5, 12, 18.5, 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
              color: const Color(0xFFFFF1CC),
              borderRadius: BorderRadius.circular(10)),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: Color(0xFF7A4600)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Cek dulu daftarnya. Kalau barangmu sudah diajukan staf lain, tidak perlu mengajukan lagi.',
                  style: TextStyle(fontSize: 12, height: 1.3, color: Color(0xFF5A3A00)),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _barisStaf(Permintaan p) {
    final milikSaya = p.userId == _user.id;
    return InkWell(
      onTap: () => _buka(p),
      child: Container(
        padding: const EdgeInsets.fromLTRB(18.5, 10, 18.5, 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text('#${p.id} \u2022 ${p.userNama}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.ink)),
                      ),
                      if (milikSaya) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                              color: const Color(0xFFDBE7F8),
                              borderRadius: BorderRadius.circular(4)),
                          child: const Text('Anda',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0B3F85))),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(formatTanggal(p.tanggal),
                      style: const TextStyle(fontSize: 12, color: AppColors.sub)),
                  Text(p.ringkasan,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.sub)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            StatusChip(p.status),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------ desktop/web

  Widget _tabel(List<Permintaan> list) {
    const gaya = TextStyle(
        fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.sub);
    const teks = TextStyle(fontSize: 14, color: AppColors.ink);
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18.5),
          padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
          decoration: BoxDecoration(
              color: AppColors.field, borderRadius: BorderRadius.circular(10)),
          child: const Row(
            children: [
              SizedBox(width: 70, child: Text('No', style: gaya)),
              Expanded(flex: 3, child: Text('Pembuat', style: gaya)),
              Expanded(flex: 3, child: Text('Tanggal', style: gaya)),
              Expanded(flex: 5, child: Text('Barang', style: gaya)),
              SizedBox(width: 100, child: Text('Status', style: gaya)),
              SizedBox(width: 32),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final p = list[i];
              final milikSaya = p.userId == _user.id;
              return InkWell(
                onTap: () => _buka(p),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 18.5),
                  padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.line)),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                          width: 70,
                          child: Text('#${p.id}',
                              style: teks.copyWith(fontWeight: FontWeight.w600))),
                      Expanded(
                        flex: 3,
                        child: Row(
                          children: [
                            Flexible(
                                child: Text(p.userNama,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: teks)),
                            if (!_user.isAdmin && milikSaya) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                    color: const Color(0xFFDBE7F8),
                                    borderRadius: BorderRadius.circular(4)),
                                child: const Text('Anda',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF0B3F85))),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Expanded(
                          flex: 3, child: Text(formatTanggal(p.tanggal), style: teks)),
                      Expanded(
                        flex: 5,
                        child: Text(p.ringkasan,
                            maxLines: 2, overflow: TextOverflow.ellipsis, style: teks),
                      ),
                      SizedBox(
                        width: 100,
                        child: Align(
                            alignment: Alignment.centerLeft,
                            child: StatusChip(p.status)),
                      ),
                      const SizedBox(
                          width: 32,
                          child: Icon(Icons.chevron_right,
                              size: 22, color: AppColors.ink)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      floatingActionButton: _user.isAdmin
          ? null
          : FloatingActionButton(
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.field)),
              onPressed: _buat,
              child: const Icon(Icons.add)),
      body: SafeArea(
        child: Column(
          children: [
            BarangHeader(judul: 'Permintaan', onBack: TabNav.keBeranda),
            CariBar(
                controller: _cari,
                hint: 'Cari nama',
                onChanged: (_) => setState(() {})),
            if (_user.isAdmin) _filterAdmin() else _segmen(),
            if (!_user.isAdmin && _semuaStaf) _peringatan(),
            Expanded(
              child: FutureBuilder<List<Permintaan>>(
                future: _data,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return Center(child: Text('Gagal memuat: ${snap.error}'));
                  }
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final list = _saring(snap.data!);
                  if (list.isEmpty) {
                    return EmptyState(
                      icon: Icons.assignment_outlined,
                      pesan: (_cari.text.isNotEmpty || _status != null)
                          ? 'Tidak ada permintaan yang cocok'
                          : (_user.isAdmin
                              ? 'Belum ada permintaan barang'
                              : 'Belum ada permintaan. Tekan tombol + untuk mengajukan.'),
                    );
                  }
                  if (layarLebar(context)) return _tabel(list);
                  if (_user.isAdmin) return _daftarAdmin(list);
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (_, i) => _barisStaf(list[i]),
                    ),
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
