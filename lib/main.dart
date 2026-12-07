// DompetHarian - aplikasi pencatat keuangan harian (Flutter + SQLite)
// Semua kode digabung dalam satu file: main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

void main() => runApp(const DompetHarianApp());

class DompetHarianApp extends StatelessWidget {
  const DompetHarianApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'DompetHarian',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            useMaterial3: true, colorSchemeSeed: const Color(0xFF2E7D32)),
        home: const SplashPage(),
      );
}

// ======================= UTIL =======================
String rupiah(num n) {
  final s = n.abs().round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return '${n < 0 ? '-' : ''}Rp $b';
}

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];
String tgl(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

// ======================= MODEL =======================
const kategoriPemasukan = ['Uang Saku', 'Gaji', 'Hadiah', 'Lainnya'];
const kategoriPengeluaran = [
  'Makan & Jajan', 'Transportasi', 'Sekolah', 'Hiburan', 'Tabungan', 'Lainnya'
];

class Transaksi {
  int? id;
  String jenis; // 'pemasukan' atau 'pengeluaran'
  int nominal;
  String kategori;
  DateTime tanggal;
  String catatan;
  String email;

  Transaksi({
    this.id,
    required this.jenis,
    required this.nominal,
    required this.kategori,
    required this.tanggal,
    this.catatan = '',
    required this.email,
  });

  bool get isMasuk => jenis == 'pemasukan';

  Map<String, dynamic> toMap() => {
        'id': id,
        'jenis': jenis,
        'nominal': nominal,
        'kategori': kategori,
        'tanggal': tanggal.toIso8601String(),
        'catatan': catatan,
        'email': email,
      };

  factory Transaksi.fromMap(Map<String, dynamic> m) => Transaksi(
        id: m['id'] as int?,
        jenis: m['jenis'] as String,
        nominal: m['nominal'] as int,
        kategori: m['kategori'] as String,
        tanggal: DateTime.parse(m['tanggal'] as String),
        catatan: (m['catatan'] ?? '') as String,
        email: m['email'] as String,
      );
}

// ======================= DATABASE (SQLite) =======================
class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  Database? _db;

  Future<Database> get db async => _db ??= await _init();

  Future<Database> _init() async {
    final dir = await getDatabasesPath();
    return openDatabase('$dir/dompetharian.db', version: 1,
        onCreate: (d, v) async {
      await d.execute('''CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT, email TEXT UNIQUE, password TEXT)''');
      await d.execute('''CREATE TABLE transaksi(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis TEXT, nominal INTEGER, kategori TEXT,
        tanggal TEXT, catatan TEXT, email TEXT)''');
    });
  }

  // ---- Akun ----
  Future<bool> register(String nama, String email, String password) async {
    final d = await db;
    final ada = await d.query('users', where: 'email = ?', whereArgs: [email]);
    if (ada.isNotEmpty) return false;
    await d.insert(
        'users', {'nama': nama, 'email': email, 'password': password});
    return true;
  }

  Future<String?> login(String email, String password) async {
    final r = await (await db).query('users',
        where: 'email = ? AND password = ?', whereArgs: [email, password]);
    return r.isEmpty ? null : r.first['nama'] as String;
  }

  // ---- CRUD transaksi ----
  Future<void> tambah(Transaksi t) async =>
      (await db).insert('transaksi', t.toMap()..remove('id'));

  Future<void> ubah(Transaksi t) async => (await db)
      .update('transaksi', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  Future<void> hapus(int id) async =>
      (await db).delete('transaksi', where: 'id = ?', whereArgs: [id]);

  Future<List<Transaksi>> semua(String email) async {
    final r = await (await db).query('transaksi',
        where: 'email = ?',
        whereArgs: [email],
        orderBy: 'tanggal DESC, id DESC');
    return r.map(Transaksi.fromMap).toList();
  }

  // ---- Ringkasan & laporan ----
  Future<int> total(String email, String jenis) async {
    final r = await (await db).rawQuery(
        'SELECT COALESCE(SUM(nominal),0) AS t FROM transaksi WHERE email=? AND jenis=?',
        [email, jenis]);
    return (r.first['t'] as num).toInt();
  }

  Future<List<Map<String, Object?>>> perKategori(
      String email, String jenis) async {
    return (await db).rawQuery(
        '''SELECT kategori, SUM(nominal) AS total FROM transaksi
           WHERE email=? AND jenis=? GROUP BY kategori ORDER BY total DESC''',
        [email, jenis]);
  }
}

// ======================= KOMPONEN =======================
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
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold)),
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
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 12)),
          Text(rupiah(nilai),
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
        ]),
      ]);
}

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

// ======================= SPLASH =======================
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
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold)),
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

// ======================= LOGIN / REGISTER =======================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _login = true;

  void _pesan(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final db = DbHelper.instance;
    final email = _email.text.trim();
    String? nama;

    if (_login) {
      nama = await db.login(email, _pass.text);
      if (nama == null) return _pesan('Email atau kata sandi salah');
    } else {
      nama = _nama.text.trim();
      final ok = await db.register(nama, email, _pass.text);
      if (!ok) return _pesan('Email sudah terdaftar');
    }

    final p = await SharedPreferences.getInstance();
    await p.setString('email', email);
    await p.setString('nama', nama);
    if (!mounted) return;
    final namaFinal = nama;
    Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => MainPage(email: email, nama: namaFinal)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(children: [
                Text(_login ? 'Masuk' : 'Buat Akun',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 24),
                if (!_login) ...[
                  TextFormField(
                    controller: _nama,
                    decoration: const InputDecoration(
                        labelText: 'Nama', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: 'Email', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || !v.contains('@') ? 'Email tidak valid' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pass,
                  obscureText: true,
                  decoration: const InputDecoration(
                      labelText: 'Kata sandi', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.length < 6 ? 'Minimal 6 karakter' : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      onPressed: _submit,
                      child: Text(_login ? 'Masuk' : 'Daftar')),
                ),
                TextButton(
                  onPressed: () => setState(() => _login = !_login),
                  child: Text(_login
                      ? 'Belum punya akun? Daftar'
                      : 'Sudah punya akun? Masuk'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

// ======================= MENU UTAMA =======================
class MainPage extends StatefulWidget {
  final String email, nama;
  const MainPage({super.key, required this.email, required this.nama});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _index = 0;
  int _refresh = 0; // naik setiap data berubah -> halaman memuat ulang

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

// ======================= BERANDA =======================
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
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final (masuk, keluar, terbaru) = snap.data!;
        return ListView(padding: const EdgeInsets.all(16), children: [
          Text('Halo, $nama',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          SaldoCard(masuk: masuk, keluar: keluar),
          const SizedBox(height: 16),
          Text('Transaksi Terbaru',
              style: Theme.of(context).textTheme.titleMedium),
          if (terbaru.isEmpty)
            const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                    child: Text('Belum ada transaksi. Tekan + untuk menambah.'))),
          for (final t in terbaru) TransaksiTile(t: t, onChanged: onChanged),
        ]);
      },
    );
  }
}

// ======================= RIWAYAT TRANSAKSI =======================
class TransaksiPage extends StatelessWidget {
  final String email;
  final VoidCallback onChanged;
  const TransaksiPage(
      {super.key, required this.email, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: DbHelper.instance.semua(email),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snap.data!;
        if (data.isEmpty) {
          return const Center(child: Text('Belum ada transaksi'));
        }
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: data.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) =>
              TransaksiTile(t: data[i], onChanged: onChanged),
        );
      },
    );
  }
}

// ======================= FORM TAMBAH / EDIT =======================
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
    if (widget.edit == null) {
      await DbHelper.instance.tambah(t);
    } else {
      await DbHelper.instance.ubah(t);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(
              widget.edit == null ? 'Tambah Transaksi' : 'Edit Transaksi')),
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
              _kategori = null;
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

// ======================= DETAIL =======================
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

// ======================= LAPORAN =======================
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
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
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

// ======================= PROFIL =======================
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
