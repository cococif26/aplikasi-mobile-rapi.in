import 'package:flutter/material.dart';

import '../models/cleaning_package.dart';
import '../services/auth_service.dart';
import '../services/package_service.dart';
import '../theme.dart';
import '../widgets/schedule_calender.dart';
import 'login_page.dart';

class HomePage extends StatefulWidget {
  final AppUser user;
  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _packagesKey = GlobalKey();
  late Future<List<CleaningPackage>> _packagesFuture;

  static const _petugas = ['Andi Saputra', 'Siti Rahma', 'Budi Santoso'];

  // Jumlah petugas tersedia per tanggal. Nanti diisi dari jadwal yang diatur admin.
  // Contoh aturan: hari Minggu penuh, tanggal kelipatan 5 ada 2 petugas,
  // selain itu 1 petugas. Nanti diganti data jadwal dari admin.
  int _petugasTersedia(DateTime d) {
    if (d.weekday == DateTime.sunday) return 0;
    return d.day % 5 == 0 ? 2 : 1;
  }

  @override
  void initState() {
    super.initState();
    _packagesFuture = PackageService.fetch();
  }

  void _reload() {
    setState(() {
      _packagesFuture = PackageService.fetch();
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _scrollToPackages() {
    final ctx = _packagesKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  void _showPetugas(DateTime date, int free) {
    final count = free < _petugas.length ? free : _petugas.length;
    final names = List.generate(
      count,
      (i) => _petugas[(date.day + i) % _petugas.length],
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Petugas bertugas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                formatTanggal(date),
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 12),
              if (names.isEmpty)
                const Text('Tidak ada petugas tersedia di tanggal ini.')
              else
                for (final n in names)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: AppColors.greenSoft,
                      child: Text(
                        n[0],
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    title: Text(
                      n,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    trailing: const Text(
                      'Tersedia',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.green,
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAccount() {
    final name = widget.user.name;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.greenSoft,
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              Text(
                widget.user.email,
                style: const TextStyle(color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (route) => false,
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.green,
                  minimumSize: const Size.fromHeight(50),
                  shape: const StadiumBorder(),
                  side: const BorderSide(color: AppColors.green, width: 1.4),
                ),
                child: const Text(
                  'Keluar',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPackages() {
    return FutureBuilder<List<CleaningPackage>>(
      future: _packagesFuture,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.green),
            ),
          );
        }
        if (snap.hasError) {
          return _ErrorCard(message: snap.error.toString(), onRetry: _reload);
        }
        final items = snap.data ?? [];
        if (items.isEmpty) {
          return const Text(
            'Belum ada paket tersedia.',
            style: TextStyle(color: AppColors.textMuted),
          );
        }
        return Column(
          children: [
            for (var i = 0; i < items.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _PackageCard(
                  pkg: items[i],
                  yellow: i.isOdd,
                  onTap: () =>
                      _snack('Form pemesanan ${items[i].name} menyusul'),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _Header(onPesan: _scrollToPackages),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ScheduleCalendar(
                    year: 2027,
                    initialMonth: 1,
                    freeFor: _petugasTersedia,
                    onSelect: _showPetugas,
                  ),
                  const SizedBox(height: 14),
                  _AddressCard(onChange: () => _snack('Ubah alamat menyusul')),
                  const SizedBox(height: 22),
                  Text(
                    'Mau bersihkan apa hari ini?',
                    key: _packagesKey,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPackages(),
                  const SizedBox(height: 2),
                  const _EmptyOrderCard(),
                ],
              ),
            ),
          ),
          _BottomNav(
            onTap: (i, label) {
              if (i == 3) {
                _showAccount();
              } else if (i != 0) {
                _snack('Halaman $label akan segera hadir');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onPesan;
  const _Header({required this.onPesan});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.green,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            const Text(
              'CUSTOMER / BERANDA',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 11,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rapi.in',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                FilledButton(
                  onPressed: onPesan,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.greenSoft,
                    foregroundColor: AppColors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Pesan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final VoidCallback onChange;
  const _AddressCard({required this.onChange});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Alamat kos',
                style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
              ),
              GestureDetector(
                onTap: onChange,
                child: const Text(
                  'Ubah',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.green,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Kos Melati · Kamar 12',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Jl. Melati No. 8, Bandung',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  final CleaningPackage pkg;
  final bool yellow;
  final VoidCallback onTap;
  const _PackageCard({
    required this.pkg,
    required this.yellow,
    required this.onTap,
  });

  IconData get _icon {
    switch (pkg.icon) {
      case 'sparkle':
        return Icons.auto_awesome_outlined;
      case 'deep':
        return Icons.auto_fix_high_outlined;
      default:
        return Icons.cleaning_services_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: yellow ? AppColors.yellowSoft : AppColors.greenSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(_icon, color: AppColors.green, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pkg.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  pkg.description,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
                GestureDetector(
                  onTap: onTap,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.only(top: 8, bottom: 2),
                    child: Text(
                      'Pilih jadwal →',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            rupiah(pkg.price),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.yellowSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.yellowBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(fontSize: 13, color: AppColors.green),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.green,
              shape: const StadiumBorder(),
              side: const BorderSide(color: AppColors.green),
              backgroundColor: Colors.white,
            ),
            child: const Text(
              'Coba lagi',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyOrderCard extends StatelessWidget {
  const _EmptyOrderCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.greenSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Belum ada pesanan aktif',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Pilih layanan di atas untuk mulai memesan.',
            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final void Function(int index, String label) onTap;
  const _BottomNav({required this.onTap});

  static const _icons = [
    Icons.home_outlined,
    Icons.receipt_long_outlined,
    Icons.chat_bubble_outline,
    Icons.person_outline,
  ];
  static const _labels = ['Beranda', 'Pesanan', 'Bantuan', 'Akun'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.green,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _icons.length; i++)
                Expanded(
                  flex: i == 0 ? 5 : 3,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i, _labels[i]),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: i == 0 ? AppColors.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: i == 0
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _icons[i],
                                  size: 20,
                                  color: AppColors.green,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _labels[i],
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.green,
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _icons[i],
                                  size: 20,
                                  color: Colors.white70,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _labels[i],
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
