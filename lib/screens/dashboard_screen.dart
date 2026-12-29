import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/kartu_permintaan.dart';
import '../widgets/responsif.dart';
import 'permintaan_detail_screen.dart';
import 'permintaan_form_screen.dart';

/// F5: ringkasan admin. Staf hanya melihat ringkasan permintaan miliknya sendiri.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.current!;
    return Scaffold(
      body: user.isAdmin ? const _RingkasanAdmin() : KontenTengah(
              maxWidth: 720,
              child: _BerandaStaf(userId: user.id, nama: user.nama)),
    );
  }
}

class _KartuAngka extends StatelessWidget {
  final String label;
  final int nilai;
  final IconData icon;
  final Color bg;
  final Color bulat;
  final Color warnaIkon;
  final Color? warnaAngka;
  const _KartuAngka({
    required this.label,
    required this.nilai,
    required this.icon,
    required this.bg,
    required this.bulat,
    required this.warnaIkon,
    this.warnaAngka,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: bulat, shape: BoxShape.circle),
            child: Icon(icon, size: 18, color: warnaIkon),
          ),
          const Spacer(),
          Text('$nilai',
              style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: warnaAngka ?? AppColors.black)),
          Text(label,
              style: const TextStyle(fontSize: 13, color: AppColors.ink)),
        ],
      ),
    );
  }
}

class _KartuStatusAdmin extends StatelessWidget {
  final String status;
  final int nilai;
  const _KartuStatusAdmin({required this.status, required this.nilai});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _warnaKartuStaf(status);
    return Container(
      height: 78,
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(15)),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$nilai',
              style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.w700, color: fg, height: 1.1)),
          Text(labelStatus(status),
              style: TextStyle(fontSize: 12, color: fg)),
        ],
      ),
    );
  }
}

class _RingkasanAdmin extends StatefulWidget {
  const _RingkasanAdmin();

  @override
  State<_RingkasanAdmin> createState() => _RingkasanAdminState();
}

class _RingkasanAdminState extends State<_RingkasanAdmin> {
  late Future<(Map<String, int>, List<Permintaan>)> _f;

  @override
  void initState() {
    super.initState();
    _f = _muat();
  }

  Future<(Map<String, int>, List<Permintaan>)> _muat() async {
    final d = await DatabaseHelper.instance.getRingkasan();
    final w = await DatabaseHelper.instance.getPermintaan(status: 'diajukan');
    return (d, w);
  }

  Future<void> _buka(Permintaan p) async {
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => PermintaanDetailScreen(permintaanId: p.id)));
    if (mounted) setState(() => _f = _muat());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(Map<String, int>, List<Permintaan>)>(
      future: _f,
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('Gagal memuat: ${snap.error}'));
        }
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final (d, menunggu) = snap.data!;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 17),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('Halo, ${AuthService.current!.nama}',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black)),
              ),
              const SizedBox(height: 22),
              Builder(builder: (context) {
                final k = <Widget>[
                  _KartuAngka(
                    label: 'Total barang',
                    nilai: d['barang']!,
                    icon: Icons.inventory_2_outlined,
                    bg: const Color(0xFFE8EDF8),
                    bulat: const Color(0xFFCBD8F3),
                    warnaIkon: const Color(0xFF2F5DB8),
                  ),
                  _KartuAngka(
                    label: 'Total pemasok',
                    nilai: d['pemasok']!,
                    icon: Icons.local_shipping_outlined,
                    bg: const Color(0xFFE2F3EC),
                    bulat: const Color(0xFFC3E8D8),
                    warnaIkon: const Color(0xFF1E8A5A),
                  ),
                  _KartuAngka(
                    label: 'Total staf',
                    nilai: d['staf']!,
                    icon: Icons.groups_outlined,
                    bg: const Color(0xFFE8EDF8),
                    bulat: const Color(0xFFD8D9F4),
                    warnaIkon: const Color(0xFF5B49C4),
                  ),
                  _KartuAngka(
                    label: 'Stok menipis (5 atau kurang)',
                    nilai: d['stok_menipis']!,
                    icon: Icons.warning_amber_rounded,
                    bg: const Color(0xFFFFE1DB),
                    bulat: AppColors.white,
                    warnaIkon: const Color(0xFFD2321E),
                    warnaAngka: const Color(0xFFD2321E),
                  ),
                ];
                final lebar = layarLebar(context);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: lebar
                      ? Row(children: [
                          for (var i = 0; i < k.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            Expanded(child: k[i]),
                          ],
                        ])
                      : Column(children: [
                          Row(children: [
                            Expanded(child: k[0]),
                            const SizedBox(width: 12),
                            Expanded(child: k[1]),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            Expanded(child: k[2]),
                            const SizedBox(width: 12),
                            Expanded(child: k[3]),
                          ]),
                        ]),
                );
              }),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Permintaan',
                          style: TextStyle(fontSize: 18, color: _teksGelap)),
                    ),
                    Text('${d['permintaan']} total',
                        style: const TextStyle(fontSize: 14, color: _teksAbu)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    for (var i = 0; i < kStatusUrut.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _KartuStatusAdmin(
                            status: kStatusUrut[i], nilai: d[kStatusUrut[i]]!),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text('Menunggu Persetujuan',
                    style: TextStyle(fontSize: 18, color: _teksGelap)),
              ),
              const SizedBox(height: 12),
              if (menunggu.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Text('Tidak ada permintaan yang menunggu.',
                      style: TextStyle(fontSize: 14, color: _teksAbu)),
                ),
              if (layarLebar(context))
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      for (final p in menunggu)
                        SizedBox(
                          width: 460,
                          child: KartuPermintaan(
                            judul: 'Permintaan #${p.id}',
                            subjudul:
                                '${p.userNama} \u2022 ${p.jumlahJenis} jenis barang',
                            onTap: () => _buka(p),
                          ),
                        ),
                    ],
                  ),
                )
              else
                for (final p in menunggu)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    child: KartuPermintaan(
                      judul: 'Permintaan #${p.id}',
                      subjudul: '${p.userNama} \u2022 ${p.jumlahJenis} jenis barang',
                      onTap: () => _buka(p),
                    ),
                  ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

const _teksGelap = Color(0xFF1B1F27);
const _teksAbu = Color(0xFF4A5260);

/// Warna kartu status di desain Figma: (latar, teks).
(Color, Color) _warnaKartuStaf(String status) {
  switch (status) {
    case 'diajukan':
      return (const Color(0xFFFFEFD2), const Color(0xFF7A4600));
    case 'disetujui':
      return (const Color(0xFFDBE7F8), const Color(0xFF0B3F85));
    default:
      return (const Color(0xFFDDF1E2), const Color(0xFF14572F));
  }
}

class _KartuStatusStaf extends StatelessWidget {
  final String status;
  final int nilai;
  const _KartuStatusStaf({required this.status, required this.nilai});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _warnaKartuStaf(status);
    return Container(
      height: 114,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(25),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$nilai',
              style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w700, color: fg, height: 1.1)),
          Text(labelStatus(status),
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: fg)),
        ],
      ),
    );
  }
}

class _BerandaStaf extends StatelessWidget {
  final int userId;
  final String nama;
  const _BerandaStaf({required this.userId, required this.nama});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, int>>(
      future: DatabaseHelper.instance.getRingkasanUser(userId),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final d = snap.data!;
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 17),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text('Halo, $nama',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.black)),
              ),
              const SizedBox(height: 50),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Expanded(
                      child: Text('Permintaan saya',
                          style: TextStyle(fontSize: 18, color: _teksGelap)),
                    ),
                    Text('${d['permintaan']} total',
                        style: const TextStyle(fontSize: 14, color: _teksAbu)),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17.5),
                child: Row(
                  children: [
                    for (var i = 0; i < kStatusUrut.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _KartuStatusStaf(
                            status: kStatusUrut[i], nilai: d[kStatusUrut[i]]!),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 34),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 43.5),
                child: SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                      padding: const EdgeInsets.all(10),
                      textStyle:
                          const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const PermintaanFormScreen())),
                    icon: const Icon(Icons.add, size: 22),
                    label: const Text('Ajukan Permintaan'),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17.5),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.field,
                    borderRadius: BorderRadius.circular(AppRadius.field),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: _teksGelap),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Ringkasan lengkap gudang hanya dapat dibuka oleh Kepala Gudang.',
                          style: TextStyle(fontSize: 14, color: _teksGelap),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
