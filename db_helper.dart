import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/transaksi.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  Database? _db;

  Future<Database> get db async => _db ??= await _init();

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'dompetharian.db');
    return openDatabase(path, version: 1, onCreate: (d, v) async {
      await d.execute('''CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT, email TEXT UNIQUE, password TEXT)''');
      await d.execute('''CREATE TABLE transaksi(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis TEXT, nominal INTEGER, kategori TEXT,
        tanggal TEXT, catatan TEXT, email TEXT)''');
    });
  }

  String _hash(String p) => sha256.convert(utf8.encode(p)).toString();

  // ---------- AKUN ----------
  /// Mengembalikan false jika email sudah terdaftar.
  Future<bool> register(String nama, String email, String password) async {
    final d = await db;
    final ada = await d.query('users', where: 'email = ?', whereArgs: [email]);
    if (ada.isNotEmpty) return false;
    await d.insert('users',
        {'nama': nama, 'email': email, 'password': _hash(password)});
    return true;
  }

  /// Mengembalikan nama pengguna jika berhasil, null jika gagal.
  Future<String?> login(String email, String password) async {
    final d = await db;
    final r = await d.query('users',
        where: 'email = ? AND password = ?',
        whereArgs: [email, _hash(password)]);
    return r.isEmpty ? null : r.first['nama'] as String;
  }

  // ---------- TRANSAKSI (CRUD) ----------
  Future<void> tambah(Transaksi t) async =>
      (await db).insert('transaksi', t.toMap()..remove('id'));

  Future<void> ubah(Transaksi t) async => (await db)
      .update('transaksi', t.toMap(), where: 'id = ?', whereArgs: [t.id]);

  Future<void> hapus(int id) async =>
      (await db).delete('transaksi', where: 'id = ?', whereArgs: [id]);

  Future<List<Transaksi>> semua(String email) async {
    final r = await (await db).query('transaksi',
        where: 'email = ?', whereArgs: [email], orderBy: 'tanggal DESC, id DESC');
    return r.map(Transaksi.fromMap).toList();
  }

  // ---------- RINGKASAN & LAPORAN ----------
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
