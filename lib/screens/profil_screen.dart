import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/barang_header.dart';
import '../widgets/nav_bottom_bar.dart';
import 'login_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.current!;
    final inisial =
        user.nama.trim().isEmpty ? '?' : user.nama.trim()[0].toUpperCase();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            BarangHeader(judul: 'Akun', onBack: TabNav.keBeranda),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: 235,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 88,
                          height: 88,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                              color: AppColors.orange, shape: BoxShape.circle),
                          child: Text(inisial,
                              style: const TextStyle(
                                  fontSize: 36, color: AppColors.white)),
                        ),
                        const SizedBox(height: 12),
                        Text(user.nama,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 22, color: Color(0xFF1B1F27))),
                        const SizedBox(height: 6),
                        Text(user.email,
                            style: const TextStyle(
                                fontSize: 14, color: Color(0xFF4A5260))),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.orange.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(user.isAdmin ? 'Kepala Gudang (Admin)' : 'Staf',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.orange)),
                        ),
                        const SizedBox(height: 30),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(43),
                            padding: const EdgeInsets.all(10),
                          ),
                          onPressed: () async {
                            if (!await konfirmasi(
                                context, 'Keluar', 'Keluar dari akun ini?')) {
                              return;
                            }
                            await AuthService.logout();
                            if (!context.mounted) return;
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => const LoginScreen()),
                                (_) => false);
                          },
                          child: const Text('Keluar'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
