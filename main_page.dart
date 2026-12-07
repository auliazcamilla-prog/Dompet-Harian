import 'package:flutter/material.dart';
import 'form_transaksi_page.dart';
import 'home_page.dart';
import 'laporan_page.dart';
import 'profil_page.dart';
import 'transaksi_page.dart';

/// Halaman menu: Beranda, Transaksi, Laporan, Profil.
class MainPage extends StatefulWidget {
  final String email, nama;
  const MainPage({super.key, required this.email, required this.nama});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;
  int _refresh = 0; // dinaikkan setiap data berubah supaya halaman memuat ulang

  void _berubah() => setState(() => _refresh++);

  @override
  Widget build(BuildContext context) {
    final halaman = [
      HomePage(email: widget.email, nama: widget.nama, onChanged: _berubah),
      TransaksiPage(email: widget.email, onChanged: _berubah),
      LaporanPage(email: widget.email),
      ProfilPage(email: widget.email, nama: widget.nama),
    ];
    return Scaffold(
      body: SafeArea(
          child: KeyedSubtree(
              key: ValueKey('$_index-$_refresh'), child: halaman[_index])),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                  builder: (_) => FormTransaksiPage(email: widget.email)));
          if (ok == true) _berubah();
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Transaksi'),
          NavigationDestination(icon: Icon(Icons.pie_chart), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
