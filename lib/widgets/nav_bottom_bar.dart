import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Pintasan pindah tab dari layar mana pun (panah kembali di layar tab
/// membawa pengguna ke Beranda).
class TabNav {
  static void Function(int)? pilih;
  static void keBeranda() => pilih?.call(0);
}

/// Bottom navigation sesuai desain Figma: bar abu #E9E9E9 setinggi 80,
/// pil oranye 60x30 untuk tab aktif, label 12 (bold bila aktif).
class NavBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  const NavBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const _items = <_NavItem>[
    _NavItem('Beranda', Icons.grid_view_outlined),
    _NavItem('Barang', Icons.inventory_2_outlined),
    _NavItem('Pemasok', Icons.local_shipping_outlined),
    _NavItem('Permintaan', Icons.assignment_turned_in_outlined),
    _NavItem('Akun', Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      decoration: const BoxDecoration(
        color: AppColors.field,
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _items.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(i),
                child: _NavButton(item: _items[i], aktif: i == selectedIndex),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  const _NavItem(this.label, this.icon);
}

class _NavButton extends StatelessWidget {
  final _NavItem item;
  final bool aktif;
  const _NavButton({required this.item, required this.aktif});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 13,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              width: 60,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: aktif ? AppColors.orange : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                item.icon,
                size: 22,
                color: aktif ? AppColors.white : AppColors.black,
              ),
            ),
          ),
        ),
        Positioned(
          top: 50,
          left: 0,
          right: 0,
          child: Text(
            item.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.visible,
            softWrap: false,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.black,
              fontWeight: aktif ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}


/// Navigasi samping untuk layar lebar (desktop/web): logo + daftar menu
/// dengan pil oranye pada menu aktif.
class NavSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  const NavSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: AppColors.field,
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.inventory_2_outlined,
                    size: 24, color: AppColors.white),
              ),
              const SizedBox(width: 12),
              const Text('Stok Gudang',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 28),
          for (var i = 0; i < NavBottomBar._items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Material(
                color: i == selectedIndex ? AppColors.orange : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  onTap: () => onSelected(i),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        const SizedBox(width: 16),
                        Icon(NavBottomBar._items[i].icon,
                            size: 22,
                            color: i == selectedIndex
                                ? AppColors.white
                                : AppColors.black),
                        const SizedBox(width: 14),
                        Text(NavBottomBar._items[i].label,
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: i == selectedIndex
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: i == selectedIndex
                                    ? AppColors.white
                                    : AppColors.black)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
