import 'package:flutter/material.dart';
import '../models/transaksi.dart';
import '../pages/detail_page.dart';
import '../utils/format.dart';

class TransaksiTile extends StatelessWidget {
  final Transaksi t;
  final VoidCallback onChanged;
  const TransaksiTile({super.key, required this.t, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final warna = t.isMasuk ? Colors.green : Colors.red;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: warna.withOpacity(0.12),
        child: Icon(t.isMasuk ? Icons.arrow_downward : Icons.arrow_upward,
            color: warna),
      ),
      title: Text(t.kategori),
      subtitle: Text(tgl(t.tanggal)),
      trailing: Text('${t.isMasuk ? '+' : '-'} ${rupiah(t.nominal)}',
          style: TextStyle(color: warna, fontWeight: FontWeight.w600)),
      onTap: () async {
        final berubah = await Navigator.push<bool>(
            context, MaterialPageRoute(builder: (_) => DetailPage(t: t)));
        if (berubah == true) onChanged();
      },
    );
  }
}
