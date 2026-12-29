import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Label kecil di atas kolom isian (layar Tambah/Edit di Figma).
class LabelField extends StatelessWidget {
  final String label;
  final Widget child;
  const LabelField({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 14, color: AppColors.black)),
          const SizedBox(height: 6),
          child,
        ],
      );
}

/// Tombol "Simpan" oranye di tengah (lebar 235, tinggi 43).
class TombolSimpan extends StatelessWidget {
  final VoidCallback onPressed;
  const TombolSimpan({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) => Center(
        child: SizedBox(
          width: 235,
          height: 43,
          child: FilledButton(
            style: FilledButton.styleFrom(
                minimumSize: const Size(235, 43),
                textStyle:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
            onPressed: onPressed,
            child: const Text('Simpan'),
          ),
        ),
      );
}
