import 'package:flutter/material.dart';
import '../utils/format.dart';

class SaldoCard extends StatelessWidget {
  final int masuk, keluar;
  const SaldoCard({super.key, required this.masuk, required this.keluar});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Saldo', style: TextStyle(color: Colors.white70)),
          Text(rupiah(masuk - keluar),
              style: const TextStyle(
                  color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(children: [
            _kecil('Pemasukan', masuk, Icons.arrow_downward),
            const Spacer(),
            _kecil('Pengeluaran', keluar, Icons.arrow_upward),
          ]),
        ]),
      ),
    );
  }

  Widget _kecil(String label, int nilai, IconData ikon) => Row(children: [
        Icon(ikon, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(rupiah(nilai),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
        ]),
      ]);
}
