import 'package:flutter/material.dart';
import '../components/transaksi_tile.dart';
import '../database/db_helper.dart';

/// Riwayat transaksi, diurutkan berdasarkan tanggal.
class TransaksiPage extends StatelessWidget {
  final String email;
  final VoidCallback onChanged;
  const TransaksiPage({super.key, required this.email, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: DbHelper.instance.semua(email),
      builder: (context, snap) {
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final data = snap.data!;
        if (data.isEmpty) return const Center(child: Text('Belum ada transaksi'));
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: data.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) => TransaksiTile(t: data[i], onChanged: onChanged),
        );
      },
    );
  }
}
