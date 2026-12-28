import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'main.dart' as website;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://eukkhlbgmcnhstdfmeea.supabase.co',
    publishableKey: 'sb_publishable_lEJEIHL2_d22-lQFfSLEig_J60MEAEC',
  );
  runApp(const AdminWebApp());
}

class AdminWebApp extends StatelessWidget {
  const AdminWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ASCA Administration',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Segoe UI',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          primary: const Color(0xFF2E7D32),
          secondary: const Color(0xFF1B5E20),
          surface: const Color(0xFFFCF7EE),
        ),
        scaffoldBackgroundColor: const Color(0xFFFCF7EE),
      ),
      home: const Scaffold(
        backgroundColor: Color(0xFFFCF7EE),
        body: website.AdminPage(),
      ),
    );
  }
}
