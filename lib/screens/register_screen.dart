import 'package:flutter/material.dart';

import '../widgets/responsif.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/auth_widgets.dart';

/// Register hanya untuk role staf. Akun admin dibuat langsung di database.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final err = await AuthService.register(
        _nama.text, _username.text, _email.text, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      tampilSnack(context, err);
      return;
    }
    tampilSnack(context, 'Registrasi berhasil, silakan masuk');
    Navigator.pop(context);
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(t,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.black)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: KontenTengah(
        maxWidth: 560,
        child: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 24, top: 11),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.maybePop(context),
                        child: const Icon(Icons.arrow_back,
                            size: 24, color: AppColors.black),
                      ),
                      const SizedBox(width: 16),
                      const Text('Daftar Staf',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.black)),
                    ],
                  ),
                ),
                const SizedBox(height: 36),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 29),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _label('Nama Lengkap'),
                      AuthField(
                        controller: _nama,
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => Validators.wajib(v, 'Nama'),
                      ),
                      const SizedBox(height: 17),
                      _label('Username'),
                      AuthField(
                        controller: _username,
                        keyboardType: TextInputType.text,
                        validator: Validators.username,
                      ),
                      const SizedBox(height: 17),
                      _label('Email'),
                      AuthField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.email,
                      ),
                      const SizedBox(height: 17),
                      _label('Password'),
                      AuthField(
                        controller: _password,
                        obscure: true,
                        validator: Validators.password,
                      ),
                      const SizedBox(height: 17),
                      _label('Konfirmasi Password'),
                      AuthField(
                        controller: _konfirmasi,
                        obscure: true,
                        validator: (v) => v != _password.text
                            ? 'Konfirmasi password tidak sama'
                            : null,
                      ),
                      const SizedBox(height: 43),
                      Center(
                          child: AuthButton(
                              label: 'Daftar',
                              loading: _loading,
                              onPressed: _daftar)),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      )),
    );
  }
}
