import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/auth_widgets.dart';
import 'home_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _sembunyi = true;
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final err = await AuthService.login(_username.text, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      tampilSnack(context, err);
      return;
    }
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 303),
              child: Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(AppRadius.logo),
                        ),
                        child: const Icon(Icons.inventory_2_outlined,
                            size: 48, color: AppColors.white),
                      ),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'Stok Gudang',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppColors.black),
                    ),
                    const SizedBox(height: 23),
                    AuthField(
                      controller: _username,
                      hint: 'Username',
                      keyboardType: TextInputType.text,
                      validator: Validators.username,
                    ),
                    const SizedBox(height: 23),
                    AuthField(
                      controller: _password,
                      hint: 'Password',
                      obscure: _sembunyi,
                      validator: Validators.password,
                      suffix: IconButton(
                        icon: Icon(
                            _sembunyi ? Icons.visibility : Icons.visibility_off,
                            size: 20,
                            color: AppColors.hint),
                        onPressed: () => setState(() => _sembunyi = !_sembunyi),
                      ),
                    ),
                    const SizedBox(height: 23),
                    Center(
                      child: AuthButton(
                          label: 'Masuk', loading: _loading, onPressed: _login),
                    ),
                    const SizedBox(height: 23),
                    Center(
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen())),
                        child: const Text.rich(
                          TextSpan(
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: AppColors.black),
                            children: [
                              TextSpan(text: 'Belum punya akun? '),
                              TextSpan(
                                  text: 'Daftar sebagai staf',
                                  style: TextStyle(color: AppColors.orange)),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
