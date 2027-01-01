import 'package:flutter/material.dart';

import '../models/cleaning_package.dart';
import '../models/kos_address.dart';
import '../services/auth_service.dart';
import '../services/jadwal_service.dart';
import '../theme.dart';
import '../widgets/schedule_calender.dart';
import 'address_page.dart';
import '../models/room_size.dart';
import 'detail_page.dart';
import '../models/cleaning_order.dart';
import 'summary_page.dart';
import '../models/paymen_method.dart';
import '../widgets/payment_picker.dart';

class OrderPage extends StatefulWidget {
  final CleaningPackage pkg;
  final AppUser user;
  final KosAddress address;
  final ValueChanged<KosAddress> onAddressChanged;
  final VoidCallback onChat;

  const OrderPage({
    super.key,
    required this.pkg,
    required this.user,
    required this.address,
    required this.onAddressChanged,
    required this.onChat,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  static const _hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _hariPenuh = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  static const _jam = ['09.00', '11.00', '13.00', '15.00'];
  static const _biayaLayanan = 5000;

  late final List<DateTime> _days = _buildDays();
  late DateTime _date = _days.first;
  String? _jamDipilih; // null = belum memilih, pakai jam awal
  int _sizeIndex = 0;
  String? _payment;
  late KosAddress _address = widget.address;
  final _note = TextEditingController();

  List<DateTime> _buildDays() {
    final now = DateTime.now();
    final start = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    final list = <DateTime>[];
    for (var i = 0; i < 21; i++) {
      final d = start.add(Duration(days: i));
      if (petugasTersedia(d) > 0) list.add(d);
    }
    return list;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  RoomSize get _size => kRoomSizes[_sizeIndex];
  String get _jamAktif => _jamDipilih ?? _jam.first;
  int get _harga => widget.pkg.price;
  int get _total => _harga + _biayaLayanan;

  bool _sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> _ubahAlamat() async {
    final hasil = await Navigator.of(context).push<KosAddress>(
      MaterialPageRoute(
        builder: (_) => AddressPage(
          initial: _address,
          name: widget.user.name,
          contact: widget.user.email,
          onChat: widget.onChat,
        ),
      ),
    );
    if (hasil != null && mounted) {
      setState(() => _address = hasil);
      widget.onAddressChanged(hasil);
    }
  }

  Future<void> _lanjut() async {
    final draft = CleaningOrder(
      packageName: widget.pkg.name,
      size: _size.label,
      date: _date,
      jam: _jamAktif,
      kos: _address.kos,
      alamat: _address.alamat,
      note: _note.text.trim(),
      payment: _payment!,
      price: _harga,
      fee: _biayaLayanan,
    );
    if (_payment == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Pilih metode pembayaran dulu')),
        );
      return;
    }

    final hasil = await Navigator.of(context).push<CleaningOrder>(
      MaterialPageRoute(
        builder: (_) =>
            SummaryPage(draft: draft, user: widget.user, onChat: widget.onChat),
      ),
    );

    // Pesanan sudah dibuat: tutup halaman ini dan kirim hasilnya ke Beranda.
    if (hasil != null && mounted) Navigator.of(context).pop(hasil);
  }

  Future<void> _showDetail() async {
    final hasil = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => DetailPage(
          pkg: widget.pkg,
          initialSize: _sizeIndex,
          onChat: widget.onChat,
        ),
      ),
    );
    if (hasil != null && mounted) setState(() => _sizeIndex = hasil);
  }

  Widget _sectionTitle(String t) => Text(
    t,
    style: const TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w800,
      color: AppColors.green,
    ),
  );

  Widget _dayCard(DateTime d) {
    final selected = _sama(d, _date);
    return GestureDetector(
      onTap: () => setState(() => _date = d),
      child: Container(
        width: 64,
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : const Color(0xFFEFF5F0),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _hariPendek[d.weekday - 1],
              style: TextStyle(
                fontSize: 12.5,
                color: selected ? AppColors.green : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${d.day}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _jamChip(String j) {
    final selected = _jamDipilih == j;
    return GestureDetector(
      onTap: () => setState(() => _jamDipilih = j),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.green : const Color(0xFFEFF5F0),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
          ),
        ),
        child: Text(
          j,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.green,
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            color: bold ? AppColors.green : AppColors.textMuted,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 17 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: AppColors.green,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            color: AppColors.green,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0x26FFFFFF),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.arrow_back,
                                size: 16,
                                color: Colors.white,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Kembali  ·  langkah 1 dari 2',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.onChat,
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppColors.greenSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.chat_bubble_rounded,
                            color: AppColors.green,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Jadwal & alamat',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Isi
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Detail layanan
                  GestureDetector(
                    onTap: _showDetail,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.greenSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Detail layanan & ukuran kamar',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.green,
                            ),
                          ),
                          Icon(Icons.chevron_right, color: AppColors.green),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Tanggal
                  _sectionTitle('Kapan kamar dibersihkan?'),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${kBulan[_date.month - 1]} ${_date.year}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const Text(
                        'Geser untuk tanggal lain',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 84,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _days.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, i) => _dayCard(_days[i]),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${_hariPenuh[_date.weekday - 1]}, ${_date.day} ${kBulan[_date.month - 1]} ${_date.year}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Jam
                  _sectionTitle('Pilih jam kedatangan'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [for (final j in _jam) _jamChip(j)],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Ketuk jam untuk meninjau pilihanmu.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Alamat
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Alamat kos',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                      GestureDetector(
                        onTap: _ubahAlamat,
                        behavior: HitTestBehavior.opaque,
                        child: const Padding(
                          padding: EdgeInsets.all(4),
                          child: Text(
                            'Ubah',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.green,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.greenSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _address.kos,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _address.alamat,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Catatan
                  const Text(
                    'Catatan untuk petugas (opsional)',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Kamar di lantai 2, dekat tangga.',
                      hintStyle: const TextStyle(color: AppColors.textMuted),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: AppColors.green,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Petugas akan membaca catatan ini sebelum datang.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Metode pembayaran',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PaymentPicker(
                    selected: _payment,
                    onChanged: (m) => setState(() => _payment = m),
                  ),
                  const SizedBox(height: 18),

                  // Rincian harga
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _priceRow(
                          '${widget.pkg.name} · ${_size.label}',
                          rupiah(_harga),
                        ),
                        const SizedBox(height: 8),
                        _priceRow('Biaya layanan', rupiah(_biayaLayanan)),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          child: Divider(height: 1, color: AppColors.border),
                        ),
                        _priceRow(
                          'Total pembayaran',
                          rupiah(_total),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Pembayaran dilakukan di langkah berikutnya.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bar bawah
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _jamDipilih == null
                        ? 'Atau gunakan jam awal untuk melanjutkan.'
                        : 'Jam kedatangan dipilih: $_jamDipilih',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _lanjut,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(56),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Tinjau jam $_jamAktif',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
