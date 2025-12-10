import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:absensi_harian/pages/login_page.dart';
import 'package:absensi_harian/pages/home_page.dart';
import 'package:absensi_harian/services/local_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorage(prefs);

  runApp(AbsensiApp(storage: storage));
}

class AbsensiApp extends StatelessWidget {
  final LocalStorage storage;

  const AbsensiApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aplikasi Absensi',
      debugShowCheckedModeBanner: false,
      home: LoginPage(storage: storage),
      routes: {
        '/login': (_) => LoginPage(storage: storage),
        '/home': (_) => HomePage(storage: storage),
      },
    );
  }
}
