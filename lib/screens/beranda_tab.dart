import 'package:flutter/material.dart';

import '../models/cleaning_order.dart';
import '../models/cleaning_package.dart';
import '../models/kos_address.dart';
import '../services/auth_service.dart';
import '../services/jadwal_service.dart';
import '../services/package_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/active_order_card.dart';
import '../widgets/chat_sheet.dart';
import '../widgets/pertugas_day_panel.dart';
import '../widgets/schedule_calender.dart';
import 'address_page.dart';
import 'chat_page.dart';
import 'order_page.dart';

class BerandaTab extends StatefulWidget {
  final AppUser user;
  const BerandaTab({super.key, required this.user});

  @override
  State<BerandaTab> createState() => _BerandaTabState();
}

class _BerandaTabState extends State<BerandaTab> {
  late Future<List<CleaningPackage>> _packagesFuture = PackageService.fetch();

  DateTime? _detailDate;
  int _detailFree = 0;

  void _reload() => setState(() => _packagesFuture = PackageService.fetch());

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openDetail(DateTime date, int free) {
    setState(() {
      _detailDate = date;
      _detailFree = free;
    });
  }

  void _closeDetail() => setState(() => _detailDate = null);

  List<PetugasSlot> _petugasPada(DateTime date, int free) {
    final n = kNamaPetugas.length;
    return List.generate(
      n,
      (i) => PetugasSlot(kNamaPetugas[i], (i + date.day) % n < free),
    );
  }

  void _openChat(PetugasSlot p) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ChatPage(petugasName: p.name)));
  }

  Future<void> _ubahAlamat() async {
    final hasil = await Navigator.of(context).push<KosAddress>(
      MaterialPageRoute(
        builder: (_) => AddressPage(
          initial: AppState.instance.address,
          name: widget.user.name,
          contact: widget.user.email,
          onChat: () => showChatSheet(context),
        ),
      ),
    );
    if (hasil != null && mounted) {
      AppState.instance.setAddress(hasil);
      _snack('Alamat berhasil diperbarui');
    }
  }

  Future<void> _pesan(CleaningPackage pkg) async {
    final hasil = await Navigator.of(context).push<CleaningOrder>(
      MaterialPageRoute(
        builder: (_) => OrderPage(
          pkg: pkg,
          user: widget.user,
          address: AppState.instance.address,
          onAddressChanged: AppState.instance.setAddress,
          onChat: () => showChatSheet(context),
        ),
      ),
    );
    if (hasil != null && mounted) {
      AppState.instance.setActiveOrder(hasil);
      _snack('Pesanan berhasil dibuat');
      await openOrderDetail(context, hasil);
    }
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
                  onTap: () => _pesan(items[i]),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final state = AppState.instance;
        return Scaffold(
          body: Column(
            children: [
              _Header(onChat: () => showChatSheet(context)),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Visibility(
                        visible: _detailDate == null,
                        maintainState: true,
                        child: ScheduleCalendar(
                          year: 2027,
                          initialMonth: 1,
                          freeFor: petugasTersedia,
                          onSelect: _openDetail,
                        ),
                      ),
                      if (_detailDate != null)
                        PetugasDayPanel(
                          date: _detailDate!,
                          petugas: _petugasPada(_detailDate!, _detailFree),
                          onClose: _closeDetail,
                          onChat: _openChat,
                        ),
                      const SizedBox(height: 14),
                      _AddressCard(
                        address: state.address,
                        onChange: _ubahAlamat,
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Mau bersihkan apa hari ini?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildPackages(),
                      const SizedBox(height: 2),
                      state.activeOrder == null
                          ? const EmptyOrderCard()
                          : ActiveOrderCard(
                              order: state.activeOrder!,
                              onTap: () =>
                                  openOrderDetail(context, state.activeOrder!),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onChat;
  const _Header({required this.onChat});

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
                Tooltip(
                  message: 'Chat petugas',
                  child: GestureDetector(
                    onTap: onChat,
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.greenSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.chat_bubble_rounded,
                        color: AppColors.green,
                        size: 22,
                      ),
                    ),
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
  final KosAddress address;
  final VoidCallback onChange;
  const _AddressCard({required this.address, required this.onChange});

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
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Text(
                    'Ubah',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.green,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            address.kos,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            address.alamat,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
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
