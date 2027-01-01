const kBiayaLayanan = 5000;

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Contoh: "Selasa, 11 Agustus 2026"
String formatHariTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

class CleaningOrder {
  final String id;
  final String packageName;
  final String size;
  final DateTime date;
  final String jam;
  final String kos;
  final String alamat;
  final String note;
  final String payment;
  final int price;
  final int fee;

  const CleaningOrder({
    this.id = '',
    required this.packageName,
    required this.size,
    required this.date,
    required this.jam,
    required this.kos,
    required this.alamat,
    this.note = '',
    this.payment = '',
    required this.price,
    required this.fee,
  });

  int get total => price + fee;

  CleaningOrder withId(String newId) => CleaningOrder(
    id: newId,
    packageName: packageName,
    size: size,
    date: date,
    jam: jam,
    kos: kos,
    alamat: alamat,
    note: note,
    payment: payment,
    price: price,
    fee: fee,
  );

  Map<String, dynamic> toJson() => {
    'package': packageName,
    'roomSize': size,
    'date': date.toIso8601String().substring(0, 10),
    'time': jam,
    'kos': kos,
    'address': alamat,
    'note': note,
    'payment': payment,
    'price': price,
    'fee': fee,
    'total': total,
  };
}
