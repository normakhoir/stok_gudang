import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Validator form (T3: form menolak input yang salah).
class Validators {
  static String? wajib(String? v, [String nama = 'Kolom ini']) =>
      (v == null || v.trim().isEmpty) ? '$nama wajib diisi' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
    final ok = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v.trim());
    return ok ? null : 'Format email tidak valid';
  }

  /// Username 3-20 karakter: huruf, angka, titik, garis bawah (tanpa spasi).
  static String? username(String? v) {
    if (v == null || v.trim().isEmpty) return 'Username wajib diisi';
    if (!RegExp(r'^[a-zA-Z0-9._]{3,20}$').hasMatch(v.trim())) {
      return 'Username 3-20 karakter: huruf, angka, titik, atau _';
    }
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password wajib diisi';
    if (v.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  static String? telepon(String? v) {
    if (v == null || v.trim().isEmpty) return 'Telepon wajib diisi';
    if (!RegExp(r'^[0-9+]{8,15}$').hasMatch(v.trim())) {
      return 'Telepon 8-15 digit angka';
    }
    return null;
  }

  /// Bilangan bulat >= [min].
  static String? angka(String? v, {int min = 0, String nama = 'Nilai'}) {
    if (v == null || v.trim().isEmpty) return '$nama wajib diisi';
    final n = int.tryParse(v.trim());
    if (n == null) return '$nama harus berupa angka bulat';
    if (n < min) return '$nama minimal $min';
    return null;
  }
}

String formatTanggal(String iso) {
  final d = DateTime.tryParse(iso)?.toLocal();
  if (d == null) return iso;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}

Color warnaStatus(String status) {
  switch (status) {
    case 'diajukan':
      return Colors.orange;
    case 'disetujui':
      return Colors.blue;
    case 'diterima':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

void tampilSnack(BuildContext context, String pesan) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));
}

/// Dialog konfirmasi sesuai Figma: kartu putih sudut 25, tombol teks oranye.
Future<bool> konfirmasi(BuildContext context, String judul, String isi) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: AppColors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 36),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 18, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black)),
            const SizedBox(height: 10),
            Text(isi,
                style: const TextStyle(
                    fontSize: 13, height: 1.35, color: AppColors.sub)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _TombolDialog('Batal', () => Navigator.pop(ctx, false)),
                _TombolDialog('Ya', () => Navigator.pop(ctx, true)),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return r ?? false;
}

class _TombolDialog extends StatelessWidget {
  final String teks;
  final VoidCallback onTap;
  const _TombolDialog(this.teks, this.onTap);

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
            foregroundColor: AppColors.orange,
            padding: const EdgeInsets.symmetric(horizontal: 14)),
        child: Text(teks,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      );
}

/// Tampilan daftar kosong (T3).
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String pesan;
  const EmptyState({super.key, required this.icon, required this.pesan});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            Text(pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

/// Warna chip status di Figma: (latar, teks).
(Color, Color) warnaChipStatus(String status) {
  switch (status) {
    case 'diajukan':
      return (const Color(0xFFFFEFD2), const Color(0xFF7A4600));
    case 'disetujui':
      return (const Color(0xFFDBE7F8), const Color(0xFF0B3F85));
    default:
      return (const Color(0xFFDDF1E2), const Color(0xFF14572F));
  }
}

class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = warnaChipStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(labelStatusLokal(status),
          style: TextStyle(color: fg, fontWeight: FontWeight.w500, fontSize: 11)),
    );
  }

  static String labelStatusLokal(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
