import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/responsif.dart';

/// F6: memindai barcode (Figma "Scan"). Mengembalikan teks kode lewat
/// Navigator.pop.
/// - [langsung] false (default): setelah terbaca tampil kartu barang dengan
///   tombol "Buka detail barang".
/// - [langsung] true: kode langsung dikembalikan (dipakai form Barang/Permintaan).
class ScanScreen extends StatefulWidget {
  final bool langsung;
  const ScanScreen({super.key, this.langsung = false});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  static const _latar = Color(0xFF202020);
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    // Membatasi jenis barcode membuat pembacaan jauh lebih cepat.
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
    ],
  );
  String? _kode;
  Barang? _barang;
  bool _cari = false;
  bool _senter = false;
  String? _galat;

  /// Menyalakan/mematikan senter. Tidak semua perangkat punya senter
  /// (laptop/webcam, kamera depan) dan sebagian browser tidak mengizinkannya.
  Future<void> _toggleSenter() async {
    try {
      await _controller.toggleTorch();
      if (mounted) setState(() => _senter = !_senter);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Senter tidak tersedia di perangkat atau browser ini '
            '(laptop tidak punya senter).'),
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_kode != null || _cari) return;
    for (final b in capture.barcodes) {
      final kode = b.rawValue;
      if (kode != null && kode.isNotEmpty) {
        _proses(kode);
        return;
      }
    }
  }

  Future<void> _proses(String kode) async {
    // Cegah _proses terpanggil lagi sebelum layar ini tertutup. Tanpa ini,
    // deteksi beruntun memanggil pop berkali-kali dan menutup halaman form
    // di bawahnya juga (layar jadi kosong).
    if (_cari) return;
    _cari = true;
    if (widget.langsung) {
      // Matikan kamera dulu, baru tutup layar. Menutup layar saat kamera masih
      // mengirim hasil deteksi bisa membuat layar kosong (terutama di web).
      try {
        await _controller.stop().timeout(const Duration(seconds: 2));
      } catch (_) {}
      if (!mounted) return;
      Navigator.of(context).pop(kode);
      return;
    }
    Barang? b;
    String? galat;
    try {
      b = await DatabaseHelper.instance.getBarangByKode(kode);
    } catch (e) {
      galat = e.toString();
    }
    if (!mounted) return;
    setState(() {
      _kode = kode;
      _barang = b;
      _galat = galat;
      _cari = false;
    });
  }

  /// Cadangan untuk emulator/browser tanpa kamera.
  Future<void> _inputManual() async {
    final c = TextEditingController();
    final kode = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Input kode manual'),
        content: TextField(
          controller: c,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Kode barcode'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, c.text.trim()),
              child: const Text('OK')),
        ],
      ),
    );
    if (kode != null && kode.isNotEmpty && mounted) _proses(kode);
  }

  Widget _kartu() {
    final b = _barang;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: AppColors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(b != null ? Icons.check : Icons.error_outline,
                  size: 16,
                  color: b != null ? const Color(0xFF1B6E3C) : AppColors.danger),
              const SizedBox(width: 8),
              Text('Kode terbaca: $_kode',
                  style: TextStyle(
                      fontSize: 12,
                      color: b != null ? const Color(0xFF1B6E3C) : AppColors.danger)),
            ],
          ),
          const SizedBox(height: 10),
          if (b != null) ...[
            Text(b.nama,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.black)),
            Text('${b.kategoriNama} \u2022 ${b.pemasokNama}',
                style: const TextStyle(fontSize: 13, color: AppColors.sub)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                  color: AppColors.field, borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Stok saat ini',
                        style: TextStyle(fontSize: 13, color: AppColors.ink)),
                  ),
                  Text('${b.stok} ${b.satuan}',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.black)),
                ],
              ),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                  _galat == null
                      ? 'Barang dengan kode ini tidak ditemukan.'
                      : 'Gagal mencari barang: $_galat',
                  style: const TextStyle(fontSize: 15, color: AppColors.ink)),
            ),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(23)),
                  textStyle:
                      const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
              onPressed: b != null
                  ? () => Navigator.pop(context, _kode)
                  : () => setState(() {
                        _kode = null;
                        _barang = null;
                        _galat = null;
                      }),
              child: Text(b != null ? 'Buka detail barang' : 'Scan ulang'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _latar,
      body: KontenTengah(
        maxWidth: 640,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 17, 18, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.maybePop(context),
                      child: const Icon(Icons.arrow_back,
                          size: 24, color: AppColors.white),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Text('Scan Barcode',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white)),
                    ),
                    IconButton(
                      tooltip: _senter ? 'Matikan senter' : 'Nyalakan senter',
                      icon: Icon(
                          _senter
                              ? Icons.flashlight_off_outlined
                              : Icons.flashlight_on_outlined,
                          color: _senter ? AppColors.orange : AppColors.white),
                      onPressed: _toggleSenter,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
                      errorBuilder: (context, error, child) => _KameraError(
                        kode: error.errorCode.name,
                        detail: error.errorDetails?.message,
                      ),
                    ),
                    const Center(child: _Bidik()),
                    Align(
                      alignment: const Alignment(0, 0.62),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Arahkan kamera ke barcode barang',
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.white)),
                          if (_kode == null)
                            TextButton(
                              onPressed: _inputManual,
                              child: const Text('Input kode manual',
                                  style: TextStyle(
                                      fontSize: 12, color: Color(0x99FFFFFF))),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (_kode != null) _kartu(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bingkai bidik: empat sudut putih, gambar barcode, dan garis pemindai merah.
class _Bidik extends StatelessWidget {
  const _Bidik();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 180,
      child: CustomPaint(painter: _BidikPainter()),
    );
  }
}

class _BidikPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sudut = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    const L = 36.0;
    final w = size.width, h = size.height;
    // kiri-atas, kanan-atas, kiri-bawah, kanan-bawah
    canvas.drawPath(
        Path()..moveTo(0, L)..lineTo(0, 0)..lineTo(L, 0), sudut);
    canvas.drawPath(
        Path()..moveTo(w - L, 0)..lineTo(w, 0)..lineTo(w, L), sudut);
    canvas.drawPath(
        Path()..moveTo(0, h - L)..lineTo(0, h)..lineTo(L, h), sudut);
    canvas.drawPath(
        Path()..moveTo(w - L, h)..lineTo(w, h)..lineTo(w, h - L), sudut);

    // gambar barcode di tengah
    final bar = Paint()..color = const Color(0xCCFFFFFF);
    const pola = [3, 1, 2, 1, 4, 2, 1, 3, 1, 2, 2, 1, 3, 1, 4, 1, 2, 3, 1, 2, 1, 4, 2, 1];
    var x = w / 2 - 60;
    var i = 0;
    while (x < w / 2 + 60) {
      final lebar = pola[i % pola.length].toDouble() * 1.6;
      canvas.drawRect(Rect.fromLTWH(x, h / 2 - 40, lebar, 80), bar);
      x += lebar + 2.4;
      i++;
    }

    // garis pemindai
    canvas.drawLine(Offset(-6, h / 2), Offset(w + 6, h / 2),
        Paint()
          ..color = const Color(0xFFE5342B)
          ..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// Ditampilkan saat kamera tidak bisa dibuka; menjelaskan penyebabnya.
class _KameraError extends StatelessWidget {
  final String kode;
  final String? detail;
  const _KameraError({required this.kode, this.detail});

  String get _saran {
    switch (kode) {
      case 'permissionDenied':
        return 'Izin kamera ditolak. '
            'Klik ikon gembok di bilah alamat browser '
            '(atau Setelan aplikasi di HP), izinkan Kamera, '
            'lalu buka ulang layar ini.';
      case 'unsupported':
        return 'Perangkat atau browser ini tidak mendukung scan kamera. '
            'Gunakan "Input kode manual".';
      default:
        return 'Kamera tidak dapat dibuka. '
            'Pastikan tidak dipakai aplikasi lain, '
            'dan alamat situs memakai HTTPS (atau localhost). '
            'Atau gunakan "Input kode manual".';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF202020),
      child: Align(
        alignment: const Alignment(0, -0.85),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            '$_saran\n(kode: $kode${detail == null ? '' : ' - $detail'})',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xCCFFFFFF)),
          ),
        ),
      ),
    );
  }
}
