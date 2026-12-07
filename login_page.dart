import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/db_helper.dart';
import 'main_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _login = true;

  void _pesan(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final db = DbHelper.instance;
    final email = _email.text.trim();
    String? nama;

    if (_login) {
      nama = await db.login(email, _pass.text);
      if (nama == null) return _pesan('Email atau kata sandi salah');
    } else {
      nama = _nama.text.trim();
      final ok = await db.register(nama, email, _pass.text);
      if (!ok) return _pesan('Email sudah terdaftar');
    }

    final p = await SharedPreferences.getInstance();
    await p.setString('email', email);
    await p.setString('nama', nama);
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => MainPage(email: email, nama: nama!)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(children: [
                Text(_login ? 'Masuk' : 'Buat Akun',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                if (!_login) ...[
                  TextFormField(
                    controller: _nama,
                    decoration: const InputDecoration(
                        labelText: 'Nama', border: OutlineInputBorder()),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: 'Email', border: OutlineInputBorder()),
                  validator: (v) => v == null || !v.contains('@')
                      ? 'Email tidak valid'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pass,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Kata sandi', border: OutlineInputBorder()),
                  validator: (v) => v == null || v.length < 6
                      ? 'Minimal 6 karakter'
                      : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      onPressed: _submit,
                      child: Text(_login ? 'Masuk' : 'Daftar')),
                ),
                TextButton(
                  onPressed: () => setState(() => _login = !_login),
                  child: Text(_login
                      ? 'Belum punya akun? Daftar'
                      : 'Sudah punya akun? Masuk'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
