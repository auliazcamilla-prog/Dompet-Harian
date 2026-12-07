import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'main_page.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  Future<void> _mulai(BuildContext context) async {
    final p = await SharedPreferences.getInstance();
    final email = p.getString('email');
    final nama = p.getString('nama') ?? '';
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => email == null
            ? const LoginPage()
            : MainPage(email: email, nama: nama),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: c.primary,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.account_balance_wallet,
              size: 96, color: Colors.white),
          const SizedBox(height: 12),
          const Text('DompetHarian',
              style: TextStyle(
                  color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const Text('Catat uang, atur masa depan',
              style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 40),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white, foregroundColor: c.primary),
            onPressed: () => _mulai(context),
            child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text('Mulai')),
          ),
        ]),
      ),
    );
  }
}
