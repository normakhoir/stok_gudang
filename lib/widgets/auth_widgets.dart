import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Kolom isian gaya Figma (latar #E9E9E9, radius 15, padding 27, tinggi 50).
class AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final String? Function(String?)? validator;
  final Widget? suffix;

  const AuthField({
    super.key,
    required this.controller,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.validator,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      cursorColor: AppColors.orange,
      style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.black),
      decoration: InputDecoration(
        hintText: hint,
        suffixIcon: suffix,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 27, vertical: 15.5),
      ),
    );
  }
}

/// Tombol oranye lebar 235, radius 15, teks 20 medium putih.
class AuthButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const AuthButton(
      {super.key, required this.label, this.onPressed, this.loading = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 235,
      height: 43,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.all(10),
          minimumSize: const Size(235, 43),
          disabledBackgroundColor: AppColors.orange.withOpacity(0.6),
          disabledForegroundColor: AppColors.white,
        ),
        child: loading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.white))
            : Text(label),
      ),
    );
  }
}
