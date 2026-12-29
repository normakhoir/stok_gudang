import 'package:flutter/material.dart';

import '../widgets/responsif.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/barang_header.dart';
import '../widgets/form_widgets.dart';
import 'scan_screen.dart';

class BarangFormScreen extends StatefulWidget {
  final Barang? barang;
  const BarangFormScreen({super.key, this.barang});

  @override
  State<BarangFormScreen> createState() => _BarangFormScreenState();
}

class _BarangFormScreenState extends State<BarangFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _kode;
  late final TextEditingController _nama;
  late final TextEditingController _stok;
  String _satuan = 'pcs';
  static const _opsiSatuan = ['pcs', 'rim', 'botol', 'box', 'pak', 'unit', 'kg', 'liter', 'lusin', 'roll'];
  List<Kategori> _kategori = [];
  List<Pemasok> _pemasok = [];
  int? _kategoriId;
  int? _pemasokId;
  bool _siap = false;

  bool get _edit => widget.barang != null;

  @override
  void initState() {
    super.initState();
    final b = widget.barang;
    _kode = TextEditingController(text: b?.kode ?? '');
    _nama = TextEditingController(text: b?.nama ?? '');
    _stok = TextEditingController(text: b?.stok.toString() ?? '0');
    if (b != null && b.satuan.isNotEmpty) _satuan = b.satuan;
    _kategoriId = b?.kategoriId;
    _pemasokId = b?.pemasokId;
    _muatReferensi();
  }

  Future<void> _muatReferensi() async {
    final k = await DatabaseHelper.instance.getKategori();
    final p = await DatabaseHelper.instance.getPemasok();
    if (!mounted) return;
    setState(() {
      _kategori = k;
      _pemasok = p;
      _siap = true;
    });
  }

  @override
  void dispose() {
    _kode.dispose();
    _nama.dispose();
    _stok.dispose();
    super.dispose();
  }

  Future<void> _scanKode() async {
    final kode = await Navigator.push<String>(
        context, MaterialPageRoute(builder: (_) => const ScanScreen(langsung: true)));
    if (kode != null) setState(() => _kode.text = kode);
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final b = Barang(
      id: widget.barang?.id,
      kode: _kode.text.trim(),
      nama: _nama.text.trim(),
      kategoriId: _kategoriId!,
      pemasokId: _pemasokId!,
      stok: int.parse(_stok.text.trim()),
      satuan: _satuan,
    );
    final db = DatabaseHelper.instance;
    final ok = _edit ? await db.updateBarang(b) : await db.insertBarang(b);
    if (!mounted) return;
    if (!ok) {
      tampilSnack(context, 'Kode barcode sudah dipakai barang lain');
      return;
    }
    tampilSnack(context, _edit ? 'Barang diperbarui' : 'Barang ditambahkan');
    Navigator.pop(context, true);
  }

  InputDecoration get _dd => const InputDecoration(
      contentPadding: EdgeInsets.symmetric(horizontal: 27, vertical: 13));

  @override
  Widget build(BuildContext context) {
    final opsiSatuan = {..._opsiSatuan, _satuan}.toList();
    final lebar = layarLebar(context);

    final fKode = LabelField(
      label: 'Kode barcode',
      child: TextFormField(
        controller: _kode,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: const Icon(Icons.qr_code_scanner, color: AppColors.orange),
            onPressed: _scanKode,
          ),
        ),
        validator: (v) => Validators.wajib(v, 'Kode barcode'),
      ),
    );
    final fNama = LabelField(
      label: 'Nama barang',
      child: TextFormField(
        controller: _nama,
        textCapitalization: TextCapitalization.words,
        validator: (v) => Validators.wajib(v, 'Nama barang'),
      ),
    );
    final fKategori = LabelField(
      label: 'Kategori',
      child: DropdownButtonFormField<int>(
        value: _kategoriId,
        isExpanded: true,
        decoration: _dd,
        borderRadius: BorderRadius.circular(15),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: [
          for (final k in _kategori) DropdownMenuItem(value: k.id, child: Text(k.nama)),
        ],
        onChanged: (v) => setState(() => _kategoriId = v),
        validator: (v) => v == null ? 'Pilih kategori' : null,
      ),
    );
    final fPemasok = LabelField(
      label: 'Pemasok',
      child: DropdownButtonFormField<int>(
        value: _pemasokId,
        isExpanded: true,
        decoration: _dd,
        borderRadius: BorderRadius.circular(15),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: [
          for (final p in _pemasok) DropdownMenuItem(value: p.id, child: Text(p.nama)),
        ],
        onChanged: (v) => setState(() => _pemasokId = v),
        validator: (v) => v == null ? 'Pilih pemasok' : null,
      ),
    );
    final fStok = LabelField(
      label: 'Stok',
      child: TextFormField(
        controller: _stok,
        keyboardType: TextInputType.number,
        validator: (v) => Validators.angka(v, nama: 'Stok'),
      ),
    );
    final fSatuan = LabelField(
      label: 'Satuan',
      child: DropdownButtonFormField<String>(
        value: _satuan,
        isExpanded: true,
        decoration: _dd,
        borderRadius: BorderRadius.circular(15),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: [
          for (final u in opsiSatuan) DropdownMenuItem(value: u, child: Text(u)),
        ],
        onChanged: (v) => setState(() => _satuan = v ?? _satuan),
      ),
    );

    return Scaffold(
      backgroundColor: latarHalaman(context),
      body: KontenTengah(
        maxWidth: 900,
        child: SafeArea(
          child: Column(
            children: [
              BarangHeader(judul: _edit ? 'Edit Barang' : 'Tambah Barang'),
              Expanded(
                child: !_siap
                    ? const Center(child: CircularProgressIndicator())
                    : (_pemasok.isEmpty
                        ? const EmptyState(
                            icon: Icons.local_shipping_outlined,
                            pesan:
                                'Tambahkan data pemasok terlebih dahulu sebelum menambah barang')
                        : SingleChildScrollView(
                            padding: lebar
                                ? EdgeInsets.zero
                                : const EdgeInsets.fromLTRB(24, 22, 24, 24),
                            child: KartuDesktop(
                              child: Form(
                                key: _form,
                                child: Column(
                                  children: [
                                    barisDua(context, fKode, fNama),
                                    const SizedBox(height: 16),
                                    barisDua(context, fKategori, fPemasok),
                                    const SizedBox(height: 16),
                                    // Stok & Satuan selalu berdampingan.
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(child: fStok),
                                        SizedBox(width: lebar ? 24 : 16),
                                        Expanded(child: fSatuan),
                                      ],
                                    ),
                                    const SizedBox(height: 28),
                                    TombolSimpan(onPressed: _simpan),
                                  ],
                                ),
                              ),
                            ),
                          )),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
