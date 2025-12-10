import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/local_storage.dart';

class LoginPage extends StatefulWidget {
  final LocalStorage storage;
  const LoginPage({Key? key, required this.storage}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final user = widget.storage.getUser();
    if (user != null) {
      _usernameCtrl.text = user['username'] ?? '';
      _passwordCtrl.text = user['password'] ?? '';
    }
  }

  void _login() async {
    setState(() {
      _error = null;
    });
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final saved = widget.storage.getUser();
    final username = _usernameCtrl.text.trim();
    final password = _passwordCtrl.text.trim();

    await Future.delayed(const Duration(milliseconds: 300)); // sedikit delay UX

    if (saved == null) {
      // simpan user baru
      await widget.storage.saveUser(username, password);
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      if (saved['username'] == username && saved['password'] == password) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        setState(() {
          _error = 'Username atau password salah.';
        });
      }
    }

    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat.yMMMMd().format(DateTime.now());
    return Scaffold(
      body: Center(
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          child: Container(
            padding: const EdgeInsets.all(20),
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Absensi Harian', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(today, style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 18),
                Form(
                  key: _formKey,
                  child: Column(children: [
                    TextFormField(
                      controller: _usernameCtrl,
                      decoration: const InputDecoration(labelText: 'Username'),
                      validator: (v) => v == null || v.isEmpty ? 'Masukkan username' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: _passwordCtrl,
                      decoration: const InputDecoration(labelText: 'Password'),
                      obscureText: true,
                      validator: (v) => v == null || v.isEmpty ? 'Masukkan password' : null,
                    ),
                    const SizedBox(height: 12),
                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
                        child: _loading ? const SizedBox(width:20, height:20, child: CircularProgressIndicator(strokeWidth:2)) : const Text('Login / Register'),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Catatan: Jika pertama kali login, akun akan tersimpan secara lokal.',
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ]),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
