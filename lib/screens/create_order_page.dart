import 'package:flutter/material.dart';

import '../models/cleaning_order.dart';
import '../models/cleaning_package.dart';
import '../models/kos_address.dart';
import '../models/room_size.dart';
import '../services/auth_service.dart';
import '../services/jadwal_service.dart';
import '../services/order_service.dart';
import '../services/package_service.dart';
import '../theme.dart';
import '../widgets/payment_picker.dart';
import '../widgets/schedule_calender.dart';
import 'address_page.dart';
import '../state/app_state.dart';
import '../widgets/active_order_card.dart';

class CreateOrderPage extends StatefulWidget {
  final AppUser user;
  final VoidCallback onChat;
  final bool showBack;
  final ValueChanged<CleaningOrder>? onCreated;

  const CreateOrderPage({
    super.key,
    required this.user,
    required this.onChat,
    this.showBack = true,
    this.onCreated,
  });

  @override
  State<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends State<CreateOrderPage> {
  static const _hariPendek = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  static const _jam = ['09.00', '11.00', '13.00', '15.00'];

  late Future<List<CleaningPackage>> _future = PackageService.fetch();
  late final List<DateTime> _days = _buildDays();
  late DateTime _date = _days.first;
  KosAddress get _address => AppState.instance.address;

  @override
  void initState() {
    super.initState();
    AppState.instance.addListener(_refresh);
  }

  @override
  void dispose() {
    AppState.instance.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  CleaningPackage? _pkg;
  int _sizeIndex = 0;
  String _jamDipilih = _jam.first;
  String? _payment;
  bool _loading = false;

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

  bool _sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  bool get _siap => _pkg != null && _payment != null;

  String get _hint {
    if (_pkg == null) return 'Pilih layanan untuk menampilkan total.';
    if (_payment == null) return 'Pilih metode pembayaran untuk melanjutkan.';
    return 'Total sudah termasuk biaya layanan.';
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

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
    if (hasil != null) AppState.instance.setAddress(hasil);
  }

  Future<void> _konfirmasi() async {
    final pkg = _pkg;
    final payment = _payment;
    if (pkg == null || payment == null) return;

    final draft = CleaningOrder(
      packageName: pkg.name,
      size: kRoomSizes[_sizeIndex].label,
      date: _date,
      jam: _jamDipilih,
      kos: _address.kos,
      alamat: _address.alamat,
      payment: payment,
      price: pkg.price,
      fee: kBiayaLayanan,
    );

    setState(() => _loading = true);
    try {
      final order = await OrderService.create(draft, widget.user.token);
      if (!mounted) return;
      if (widget.onCreated != null) {
        setState(() {
          _loading = false;
          _pkg = null;
          _payment = null;
          _sizeIndex = 0;
        });
        widget.onCreated!(order);
      } else {
        Navigator.of(context).pop(order);
      }
    } on OrderException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack(e.message);
    }
  }

  // ---------- Dialog pilih layanan ----------
  void _pilihLayanan() {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: StatefulBuilder(
          builder: (ctx, setDialog) => Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pilih layanan',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(dialogContext).pop(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.greenSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.close, color: AppColors.green),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Tarif di bawah belum termasuk biaya layanan ${rupiah(kBiayaLayanan)}.',
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                FutureBuilder<List<CleaningPackage>>(
                  future: _future,
                  builder: (context, snap) {
                    if (snap.connectionState != ConnectionState.done) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.green,
                          ),
                        ),
                      );
                    }
                    if (snap.hasError) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            snap.error.toString(),
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.green,
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () {
                              setState(() => _future = PackageService.fetch());
                              setDialog(() {});
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.green,
                              shape: const StadiumBorder(),
                              side: const BorderSide(color: AppColors.green),
                            ),
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      );
                    }
                    final items = snap.data ?? [];
                    if (items.isEmpty) {
                      return const Text('Belum ada paket tersedia.');
                    }
                    return Column(
                      children: [
                        for (final p in items)
                          GestureDetector(
                            onTap: () {
                              setState(() => _pkg = p);
                              Navigator.of(dialogContext).pop();
                            },
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F8F5),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: _pkg?.id == p.id
                                      ? AppColors.green
                                      : AppColors.border,
                                  width: _pkg?.id == p.id ? 1.6 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p.name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.green,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          p.description,
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    rupiah(p.price),
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Potongan UI ----------
  Widget _section(String no, String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.greenSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  no,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _label(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.green,
      ),
    ),
  );

  Widget _dayCard(DateTime d) {
    final selected = _sama(d, _date);
    return GestureDetector(
      onTap: () => setState(() => _date = d),
      child: Container(
        width: 62,
        decoration: BoxDecoration(
          color: selected ? AppColors.accent : const Color(0xFFF4F8F5),
          borderRadius: BorderRadius.circular(12),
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
                fontSize: 12,
                color: selected ? AppColors.green : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${d.day}',
              style: const TextStyle(
                fontSize: 18,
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
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.green : const Color(0xFFF4F8F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
          ),
        ),
        child: Text(
          j,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.green,
          ),
        ),
      ),
    );
  }

  Widget _sizeChip(int i) {
    final selected = i == _sizeIndex;
    return GestureDetector(
      onTap: () => setState(() => _sizeIndex = i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? AppColors.green : const Color(0xFFF4F8F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.green : AppColors.border,
          ),
        ),
        child: Text(
          kRoomSizes[i].label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.green,
          ),
        ),
      ),
    );
  }

  Widget _sumRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: bold ? 15.5 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
              color: bold ? AppColors.green : AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 17 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.green : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pkg = _pkg;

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
                  if (widget.showBack)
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
                              'Kembali',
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
                  const SizedBox(height: 14),
                  const Text(
                    'Buat pesanan',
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

          // Formulir
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Atur layanan dalam satu formulir.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (AppState.instance.activeOrder != null) ...[
                    ActiveOrderCard(
                      order: AppState.instance.activeOrder!,
                      onTap: () => openOrderDetail(
                        context,
                        AppState.instance.activeOrder!,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  const SizedBox(height: 14),

                  // 01 Layanan
                  _section(
                    '01',
                    'Layanan kebersihan',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Jenis layanan'),
                        GestureDetector(
                          onTap: _pilihLayanan,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4F8F5),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    pkg == null
                                        ? 'Pilih layanan'
                                        : '${pkg.name} · ${rupiah(pkg.price)}',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: pkg == null
                                          ? FontWeight.w400
                                          : FontWeight.w700,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppColors.green,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _label('Ukuran kamar'),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (var i = 0; i < kRoomSizes.length; i++)
                              _sizeChip(i),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 02 Jadwal & alamat
                  _section(
                    '02',
                    'Jadwal & alamat',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(
                          'Tanggal · ${kBulan[_date.month - 1]} ${_date.year}',
                        ),
                        SizedBox(
                          height: 66,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _days.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 8),
                            itemBuilder: (_, i) => _dayCard(_days[i]),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _label('Jam kedatangan · WIB'),
                        Row(
                          children: [
                            for (var i = 0; i < _jam.length; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              Expanded(child: _jamChip(_jam[i])),
                            ],
                          ],
                        ),
                        const SizedBox(height: 14),
                        _label('Alamat kunjungan'),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.greenSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _address.kos,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.green,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _address.alamat,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: _ubahAlamat,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 9,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: const Text(
                                    'Ubah',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 03 Pembayaran
                  _section(
                    '03',
                    'Pembayaran',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label('Metode pembayaran'),
                        PaymentPicker(
                          selected: _payment,
                          onChanged: (m) => setState(() => _payment = m),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Total & tombol
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sumRow(
                    'Tarif layanan',
                    pkg == null ? '—' : rupiah(pkg.price),
                  ),
                  _sumRow(
                    'Biaya layanan',
                    pkg == null ? '—' : rupiah(kBiayaLayanan),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 6),
                    child: Divider(height: 1, color: AppColors.border),
                  ),
                  _sumRow(
                    'Total pembayaran',
                    pkg == null ? '—' : rupiah(pkg.price + kBiayaLayanan),
                    bold: true,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _hint,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: (_siap && !_loading) ? _konfirmasi : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xFFDCE8DF),
                      disabledForegroundColor: AppColors.textMuted,
                      minimumSize: const Size.fromHeight(54),
                      shape: const StadiumBorder(),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Konfirmasi pesanan',
                            style: TextStyle(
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
