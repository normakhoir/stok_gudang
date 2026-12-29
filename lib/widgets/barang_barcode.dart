import 'package:flutter/material.dart';

/// Barcode di halaman Detail barang.
/// - Kode 13 digit yang valid digambar sebagai barcode EAN-13 ASLI, sehingga
///   bisa dipindai oleh aplikasi scanner/kamera lain.
/// - Kode lain digambar sebagai pola dekoratif (tidak bisa dipindai).
class BarangBarcode extends StatelessWidget {
  final String kode;
  const BarangBarcode({super.key, required this.kode});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(200, 72),
          painter: _BarcodePainter(kode),
        ),
        const SizedBox(height: 2),
        Text(kode,
            style: const TextStyle(fontSize: 14, color: Color(0xFF1B1F27))),
      ],
    );
  }
}

const _kodeL = [
  '0001101', '0011001', '0010011', '0111101', '0100011',
  '0110001', '0101111', '0111011', '0110111', '0001011',
];
const _kodeG = [
  '0100111', '0110011', '0011011', '0100001', '0011101',
  '0111001', '0000101', '0010001', '0001001', '0010111',
];
const _kodeR = [
  '1110010', '1100110', '1101100', '1000010', '1011100',
  '1001110', '1010000', '1000100', '1001000', '1110100',
];
const _paritas = [
  'LLLLLL', 'LLGLGG', 'LLGGLG', 'LLGGGL', 'LGLLGG',
  'LGGLLG', 'LGGGLL', 'LGLGLG', 'LGLGGL', 'LGGLGL',
];

/// True jika [kode] adalah EAN-13 yang sah (13 digit + digit cek benar).
bool eanValid(String kode) {
  if (!RegExp(r'^\d{13}$').hasMatch(kode)) return false;
  var jumlah = 0;
  for (var i = 0; i < 12; i++) {
    jumlah += int.parse(kode[i]) * (i.isOdd ? 3 : 1);
  }
  return (10 - jumlah % 10) % 10 == int.parse(kode[12]);
}

/// Deretan modul (1 = batang hitam, 0 = spasi) sepanjang 95 modul.
String _modulEan13(String kode) {
  final d = kode.split('').map(int.parse).toList();
  final pola = _paritas[d[0]];
  final b = StringBuffer('101');
  for (var i = 0; i < 6; i++) {
    final digit = d[i + 1];
    b.write(pola[i] == 'L' ? _kodeL[digit] : _kodeG[digit]);
  }
  b.write('01010');
  for (var i = 0; i < 6; i++) {
    b.write(_kodeR[d[i + 7]]);
  }
  b.write('101');
  return b.toString();
}

class _BarcodePainter extends CustomPainter {
  final String kode;
  _BarcodePainter(this.kode);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1B1F27);

    if (eanValid(kode)) {
      // 95 modul + zona tenang 9 modul di kiri dan kanan.
      final modul = _modulEan13(kode);
      final lebarModul = size.width / (modul.length + 18);
      var x = 9 * lebarModul;
      for (var i = 0; i < modul.length; i++) {
        if (modul[i] == '1') {
          canvas.drawRect(
              Rect.fromLTWH(x, 0, lebarModul + 0.2, size.height), paint);
        }
        x += lebarModul;
      }
      return;
    }

    // Cadangan: pola dekoratif.
    final seed = kode.isEmpty ? [1, 2, 3] : kode.codeUnits;
    double x = 0;
    var i = 0;
    while (x < size.width) {
      final v = seed[i % seed.length] + i * 7;
      final bar = 1.5 + (v % 3) * 1.5;
      final gap = 1.5 + ((v ~/ 3) % 2) * 1.5;
      final w = (x + bar > size.width) ? size.width - x : bar;
      canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += bar + gap;
      i++;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter old) => old.kode != kode;
}
