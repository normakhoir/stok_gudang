import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Kartu permintaan bergaris tepi dengan panah (Beranda admin & daftar admin).
class KartuPermintaan extends StatelessWidget {
  final String judul;
  final String subjudul;
  final VoidCallback onTap;
  const KartuPermintaan({
    super.key,
    required this.judul,
    required this.subjudul,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD9D9D9)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(subjudul,
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.sub)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 22, color: AppColors.ink),
          ],
        ),
      ),
    );
  }
}
