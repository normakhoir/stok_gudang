import 'package:flutter/material.dart';

import '../widgets/responsif.dart';

import '../db/database_helper.dart';
import '../models/models.dart';
import '../utils/helpers.dart';
import '../widgets/barang_header.dart';
import '../widgets/form_widgets.dart';

class PemasokFormScreen extends StatefulWidget {
  final Pemasok? pemasok;
  const PemasokFormScreen({super.key, this.pemasok});

  @override
  State<PemasokFormScreen> createState() => _PemasokFormScreenState();
}

class _PemasokFormScreenState extends State<PemasokFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _telepon;
  late final TextEditingController _alamat;

  bool get _edit => widget.pemasok != null;

  @override
  void initState() {
    super.initState();
    final p = widget.pemasok;
    _nama = TextEditingController(text: p?.nama ?? '');
    _telepon = TextEditingController(text: p?.telepon ?? '');
    _alamat = TextEditingController(text: p?.alamat ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _telepon.dispose();
    _alamat.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final p = Pemasok(
      id: widget.pemasok?.id,
      nama: _nama.text.trim(),
      telepon: _telepon.text.trim(),
      alamat: _alamat.text.trim(),
    );
    final db = DatabaseHelper.instance;
    if (_edit) {
      await db.updatePemasok(p);
    } else {
      await db.insertPemasok(p);
    }
    if (!mounted) return;
    tampilSnack(context, _edit ? 'Pemasok diperbarui' : 'Pemasok ditambahkan');
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final lebar = layarLebar(context);
    return Scaffold(
      backgroundColor: latarHalaman(context),
      body: KontenTengah(
        maxWidth: 900,
        child: SafeArea(
          child: Column(
            children: [
              BarangHeader(judul: _edit ? 'Edit Pemasok' : 'Tambah Pemasok'),
              Expanded(
                child: SingleChildScrollView(
                  padding: lebar
                      ? EdgeInsets.zero
                      : const EdgeInsets.fromLTRB(24, 22, 24, 24),
                  child: KartuDesktop(
                    child: Form(
                      key: _form,
                      child: Column(
                        children: [
                          barisDua(
                            context,
                            LabelField(
                              label: 'Nama Pemasok',
                              child: TextFormField(
                                controller: _nama,
                                textCapitalization: TextCapitalization.words,
                                validator: (v) =>
                                    Validators.wajib(v, 'Nama pemasok'),
                              ),
                            ),
                            LabelField(
                              label: 'Telepon',
                              child: TextFormField(
                                controller: _telepon,
                                keyboardType: TextInputType.phone,
                                validator: Validators.telepon,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          LabelField(
                            label: 'Alamat',
                            child: TextFormField(
                              controller: _alamat,
                              minLines: 1,
                              maxLines: 3,
                              validator: (v) => Validators.wajib(v, 'Alamat'),
                            ),
                          ),
                          const SizedBox(height: 28),
                          TombolSimpan(onPressed: _simpan),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
