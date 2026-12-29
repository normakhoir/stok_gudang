import 'package:flutter/material.dart';

/// Header halaman Figma: panah kembali (24px dari kiri) + judul 20 semibold.
class BarangHeader extends StatelessWidget {
  final String judul;
  final VoidCallback? onBack;
  final Widget? trailing;
  const BarangHeader({super.key, required this.judul, this.onBack, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 17, 18, 0),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onBack ?? () => Navigator.maybePop(context),
            child: const SizedBox(
              width: 26,
              height: 24,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Icon(Icons.arrow_back, size: 24, color: Colors.black),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              judul,
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w600, color: Colors.black),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
