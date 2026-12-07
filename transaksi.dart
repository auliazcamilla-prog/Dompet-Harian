const kategoriPemasukan = ['Uang Saku', 'Gaji', 'Hadiah', 'Lainnya'];
const kategoriPengeluaran = [
  'Makan & Jajan',
  'Transportasi',
  'Sekolah',
  'Hiburan',
  'Tabungan',
  'Lainnya',
];

class Transaksi {
  int? id;
  String jenis; // 'pemasukan' atau 'pengeluaran'
  int nominal;
  String kategori;
  DateTime tanggal;
  String catatan;
  String email; // pemilik transaksi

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
