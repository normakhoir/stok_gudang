import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Titik lebar: di atas ini dianggap layar desktop/web (sidebar, konten diperlebar).
const double kLebarDesktop = 800;

bool layarLebar(BuildContext context) =>
    MediaQuery.of(context).size.width >= kLebarDesktop;

/// Menaruh konten di tengah dengan lebar maksimum, supaya di desktop/web
/// tidak melar sampai ke tepi layar. Di HP tidak berpengaruh.
class KontenTengah extends StatelessWidget {
  final double maxWidth;
  final Widget child;
  const KontenTengah({super.key, this.maxWidth = 560, required this.child});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

/// Latar abu muda halaman di desktop/web (putih di HP).
Color latarHalaman(BuildContext context) =>
    layarLebar(context) ? const Color(0xFFF6F6F6) : AppColors.white;

/// Di desktop/web: membungkus isi (form, dsb.) dalam kartu putih bergaris
/// tipis. Di HP: isi dikembalikan apa adanya.
class KartuDesktop extends StatelessWidget {
  final Widget child;
  const KartuDesktop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!layarLebar(context)) return child;
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
        boxShadow: const [
          BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}

/// Dua kolom isian berdampingan di desktop, bertumpuk di HP.
Widget barisDua(BuildContext context, Widget a, Widget b) {
  if (layarLebar(context)) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Expanded(child: a), const SizedBox(width: 24), Expanded(child: b)],
    );
  }
  return Column(children: [a, const SizedBox(height: 16), b]);
}
