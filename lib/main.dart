import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/supabase_config.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  await AuthService.restoreSession(); // T4: pulihkan sesi login
  runApp(const GudangApp());
}

class GudangApp extends StatelessWidget {
  const GudangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stok Gudang',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: AuthService.current == null ? const LoginScreen() : const HomeShell(),
    );
  }
}
