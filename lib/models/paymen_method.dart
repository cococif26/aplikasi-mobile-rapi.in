const kPayCash = 'Tunai (cash)';
const kPayEwallet = 'Dompet digital';
const kPayQris = 'QRIS';
const kPayBank = 'Transfer bank';
const kPayVa = 'Virtual account';

const kPaymentMethods = [kPayCash, kPayEwallet, kPayQris, kPayBank, kPayVa];

class EWallet {
  final String name;
  final String scheme; // membuka aplikasi
  final String web; // cadangan kalau aplikasi tidak ada
  const EWallet(this.name, this.scheme, this.web);
}

const kEWallets = [
  EWallet('OVO', 'ovo://', 'https://www.ovo.id'),
  EWallet('DANA', 'dana://', 'https://www.dana.id'),
  EWallet('GoPay', 'gojek://', 'https://www.gojek.com/gopay/'),
];

// GANTI dengan data rekening Rapi.in yang sebenarnya.
const kBankRapiin = 'BCA';
const kRekeningRapiin = '1234567890';
const kAtasNama = 'Rapi.in Jasa Kebersihan';
const kVaBank = 'BCA';

String groupDigits(String s) {
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && i % 4 == 0) b.write(' ');
    b.write(s[i]);
  }
  return b.toString();
}

/// Nomor VA contoh (16 digit) dari nomor pesanan, misal RPI-28544.
String nomorVa(String orderId) {
  final d = orderId.replaceAll(RegExp(r'\D'), '').padLeft(8, '0');
  return '88080000$d';
}
