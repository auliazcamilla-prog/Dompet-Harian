import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';
import '../utils/format.dart';
import 'form_transaksi_page.dart';

class DetailPage extends StatelessWidget {
  final Transaksi t;
  const DetailPage({super.key, required this.t});

  Future<void> _hapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text('Data yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (yakin == true) {
      await DbHelper.instance.hapus(t.id!);
      if (context.mounted) Navigator.pop(context, true);
    }
  }

  Future<void> _edit(BuildContext context) async {
    final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
            builder: (_) => FormTransaksiPage(email: t.email, edit: t)));
    if (ok == true && context.mounted) Navigator.pop(context, true);
  }

  Widget _baris(String label, String nilai) => ListTile(
      title: Text(label, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(nilai, style: const TextStyle(fontSize: 16)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: ListView(children: [
        _baris('Jenis', t.isMasuk ? 'Pemasukan' : 'Pengeluaran'),
        _baris('Nominal', rupiah(t.nominal)),
        _baris('Kategori', t.kategori),
        _baris('Tanggal', tgl(t.tanggal)),
        _baris('Catatan', t.catatan.isEmpty ? '-' : t.catatan),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
                child: OutlinedButton.icon(
                    onPressed: () => _edit(context),
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'))),
            const SizedBox(width: 12),
            Expanded(
                child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => _hapus(context),
                    icon: const Icon(Icons.delete),
                    label: const Text('Hapus'))),
          ]),
        ),
      ]),
    );
  }
}
