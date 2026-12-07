import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/transaksi.dart';
import '../utils/format.dart';

/// Form tambah transaksi. Jika [edit] diisi, form berfungsi sebagai edit.
class FormTransaksiPage extends StatefulWidget {
  final String email;
  final Transaksi? edit;
  const FormTransaksiPage({super.key, required this.email, this.edit});
  @override
  State<FormTransaksiPage> createState() => _FormTransaksiPageState();
}

class _FormTransaksiPageState extends State<FormTransaksiPage> {
  final _form = GlobalKey<FormState>();
  final _nominal = TextEditingController();
  final _catatan = TextEditingController();
  String _jenis = 'pengeluaran';
  String? _kategori;
  DateTime _tanggal = DateTime.now();

  List<String> get _daftarKategori =>
      _jenis == 'pemasukan' ? kategoriPemasukan : kategoriPengeluaran;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    if (e != null) {
      _jenis = e.jenis;
      _kategori = e.kategori;
      _tanggal = e.tanggal;
      _nominal.text = e.nominal.toString();
      _catatan.text = e.catatan;
    }
  }

  Future<void> _pilihTanggal() async {
    final d = await showDatePicker(
        context: context,
        initialDate: _tanggal,
        firstDate: DateTime(2020),
        lastDate: DateTime(2100));
    if (d != null) setState(() => _tanggal = d);
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final t = Transaksi(
      id: widget.edit?.id,
      jenis: _jenis,
      nominal: int.parse(_nominal.text),
      kategori: _kategori!,
      tanggal: _tanggal,
      catatan: _catatan.text.trim(),
      email: widget.email,
    );
    widget.edit == null
        ? await DbHelper.instance.tambah(t)
        : await DbHelper.instance.ubah(t);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.edit == null ? 'Tambah Transaksi' : 'Edit Transaksi')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'pemasukan', label: Text('Pemasukan')),
              ButtonSegment(value: 'pengeluaran', label: Text('Pengeluaran')),
            ],
            selected: {_jenis},
            onSelectionChanged: (s) => setState(() {
              _jenis = s.first;
              _kategori = null; // daftar kategori berbeda tiap jenis
            }),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _nominal,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Nominal (Rp)', border: OutlineInputBorder()),
            validator: (v) {
              final n = int.tryParse(v ?? '');
              return n == null || n <= 0 ? 'Nominal wajib diisi' : null;
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _kategori,
            decoration: const InputDecoration(
                labelText: 'Kategori', border: OutlineInputBorder()),
            items: _daftarKategori
                .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                .toList(),
            onChanged: (v) => setState(() => _kategori = v),
            validator: (v) => v == null ? 'Pilih kategori' : null,
          ),
          const SizedBox(height: 12),
          ListTile(
            shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.grey),
                borderRadius: BorderRadius.circular(4)),
            leading: const Icon(Icons.calendar_today),
            title: Text(tgl(_tanggal)),
            onTap: _pilihTanggal,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _catatan,
            maxLines: 2,
            decoration: const InputDecoration(
                labelText: 'Catatan (opsional)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _simpan, child: const Text('Simpan')),
        ]),
      ),
    );
  }
}
