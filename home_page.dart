import 'package:flutter/material.dart';
import '../components/saldo_card.dart';
import '../components/transaksi_tile.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';

class HomePage extends StatelessWidget {
  final String email, nama;
  final VoidCallback onChanged;
  const HomePage(
      {super.key,
      required this.email,
      required this.nama,
      required this.onChanged});

  Future<(int, int, List<Transaksi>)> _muat() async {
    final db = DbHelper.instance;
    final masuk = await db.total(email, 'pemasukan');
    final keluar = await db.total(email, 'pengeluaran');
    final terbaru = (await db.semua(email)).take(5).toList();
    return (masuk, keluar, terbaru);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _muat(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final (masuk, keluar, terbaru) = snap.data!;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('Halo, $nama 👋',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          SaldoCard(masuk: masuk, keluar: keluar),
          const SizedBox(height: 16),
          Text('Transaksi Terbaru',
              style: Theme.of(context).textTheme.titleMedium),
          if (terbaru.isEmpty)
            const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Belum ada transaksi. Tekan + untuk menambah.'))),
          for (final t in terbaru) TransaksiTile(t: t, onChanged: onChanged),
        ]);
      },
    );
  }
}
