import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Kolom pencarian Figma (tinggi 50, ikon kaca pembesar) dengan tombol
/// opsional di kanan (mis. tombol scan oranye di halaman Barang).
class CariBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final Widget? trailing;
  const CariBar({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18.5, 17, 18.5, 16),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 50,
              child: TextField(
                controller: controller,
                style: const TextStyle(fontSize: 16, color: Colors.black),
                decoration: InputDecoration(
                  hintText: hint,
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 19, right: 10),
                    child: Icon(Icons.search, size: 24, color: AppColors.hint),
                  ),
                  prefixIconConstraints:
                      const BoxConstraints(minWidth: 0, minHeight: 0),
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                ),
                onChanged: onChanged,
              ),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 5), trailing!],
        ],
      ),
    );
  }
}

/// Tombol persegi oranye 48x48 (scan).
class TombolOranye extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const TombolOranye({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.field),
          onTap: onTap,
          child: SizedBox(
              width: 48,
              height: 48,
              child: Icon(icon, size: 24, color: AppColors.white)),
        ),
      );
}
