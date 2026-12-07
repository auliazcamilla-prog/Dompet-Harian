import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';

class ProfilPage extends StatelessWidget {
  final String email, nama;
  const ProfilPage({super.key, required this.email, required this.nama});

  Future<void> _keluar(BuildContext context) async {
    final p = await SharedPreferences.getInstance();
    await p.remove('email');
    await p.remove('nama');
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const CircleAvatar(radius: 44, child: Icon(Icons.person, size: 48)),
        const SizedBox(height: 12),
        Text(nama, style: Theme.of(context).textTheme.headlineSmall),
        Text(email),
        const SizedBox(height: 24),
        OutlinedButton.icon(
            onPressed: () => _keluar(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar')),
      ]),
    );
  }
}
