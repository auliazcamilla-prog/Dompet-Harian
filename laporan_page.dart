import 'package:flutter/material.dart';
import '../components/saldo_card.dart';
import '../database/db_helper.dart';
import '../utils/format.dart';

class LaporanPage extends StatelessWidget {
  final String email;
  const LaporanPage({super.key, required this.email});

  Future<(int, int, List<Map<String, Object?>>)> _muat() async {
    final db = DbHelper.instance;
    return (
      await db.total(email, 'pemasukan'),
      await db.total(email, 'pengeluaran'),
      await db.perKategori(email, 'pengeluaran'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _muat(),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final (masuk, keluar, kategori) = snap.data!;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('Laporan Keuangan',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          SaldoCard(masuk: masuk, keluar: keluar),
          const SizedBox(height: 16),
          Text('Pengeluaran per Kategori',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (kategori.isEmpty) const Text('Belum ada pengeluaran.'),
          for (final k in kategori) ...[
            Row(children: [
              Expanded(child: Text(k['kategori'] as String)),
              Text(rupiah(k['total'] as num)),
            ]),
            const SizedBox(height: 4),
            LinearProgressIndicator(
                value: keluar == 0 ? 0 : (k['total'] as num) / keluar),
            const SizedBox(height: 14),
          ],
        ]);
      },
    );
  }
}
