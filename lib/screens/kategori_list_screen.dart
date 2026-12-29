import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../utils/helpers.dart';

/// Data referensi: Kategori barang (hanya ditampilkan).
class KategoriListScreen extends StatelessWidget {
  const KategoriListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori Barang')),
      body: FutureBuilder<List<Kategori>>(
        future: DatabaseHelper.instance.getKategori(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          if (list.isEmpty) {
            return const EmptyState(
                icon: Icons.category_outlined, pesan: 'Belum ada data kategori');
          }
          return ListView.separated(
            itemCount: list.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) => ListTile(
              leading: const Icon(Icons.category),
              title: Text(list[i].nama),
            ),
          );
        },
      ),
    );
  }
}
