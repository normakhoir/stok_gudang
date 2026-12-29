import 'package:flutter/material.dart';

/// Gambar barcode dekoratif (144x64) + teks kode, seperti di desain Detail barang.
/// Pola batang diturunkan dari digit kode agar konsisten per barang.
class BarangBarcode extends StatelessWidget {
  final String kode;
  const BarangBarcode({super.key, required this.kode});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(144, 64),
          painter: _BarcodePainter(kode),
        ),
        const SizedBox(height: 2),
        Text(kode,
            style: const TextStyle(fontSize: 14, color: Color(0xFF4A5260))),
      ],
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final String kode;
  _BarcodePainter(this.kode);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF4A5260);
    final seed = kode.isEmpty ? [1, 2, 3] : kode.codeUnits;
    double x = 0;
    var i = 0;
    while (x < size.width) {
      final v = seed[i % seed.length] + i * 7;
      final bar = 1.5 + (v % 3) * 1.5; // 1.5, 3, 4.5
      final gap = 1.5 + ((v ~/ 3) % 2) * 1.5; // 1.5, 3
      final w = (x + bar > size.width) ? size.width - x : bar;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += bar + gap;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter old) => old.kode != kode;
}
