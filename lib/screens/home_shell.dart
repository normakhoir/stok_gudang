import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/nav_bottom_bar.dart';
import '../widgets/responsif.dart';
import 'barang_list_screen.dart';
import 'dashboard_screen.dart';
import 'pemasok_list_screen.dart';
import 'permintaan_list_screen.dart';
import 'profil_screen.dart';

/// Kerangka navigasi utama (bottom navigation) yang sama untuk kedua role.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    TabNav.pilih = (i) => setState(() => _index = i);
  }

  @override
  void dispose() {
    TabNav.pilih = null;
    super.dispose();
  }

  static const _halaman = <Widget Function()>[
    DashboardScreen.new,
    BarangListScreen.new,
    PemasokListScreen.new,
    PermintaanListScreen.new,
    ProfilScreen.new,
  ];

  @override
  Widget build(BuildContext context) {
    // Dibuat ulang setiap pindah tab supaya data selalu terbaru.
    final halaman = _halaman[_index]();
    if (layarLebar(context)) {
      return Scaffold(
        backgroundColor: AppColors.white,
        body: Row(
          children: [
            NavSidebar(
              selectedIndex: _index,
              onSelected: (i) => setState(() => _index = i),
            ),
            Expanded(child: KontenTengah(maxWidth: 1200, child: halaman)),
          ],
        ),
      );
    }
    return Scaffold(
      body: halaman,
      bottomNavigationBar: NavBottomBar(
        selectedIndex: _index,
        onSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}
