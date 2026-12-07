import 'package:intl/intl.dart';

String rupiah(num n) =>
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)
        .format(n);

String tgl(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);
