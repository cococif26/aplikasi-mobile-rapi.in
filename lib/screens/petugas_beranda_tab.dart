import 'package:flutter/material.dart';

import '../models/cleaning_order.dart' show formatHariTanggal;
import '../services/auth_service.dart';
import '../state/petugas_state.dart';
import '../theme.dart';
import '../widgets/schedule_calender.dart' show kBulan;
import '../widgets/work_calendar.dart';
import 'petugas_order_detail_page.dart';

class PetugasBerandaTab extends StatefulWidget {
  final AppUser user;
  const PetugasBerandaTab({super.key, required this.user});

  @override
  State<PetugasBerandaTab> createState() => _PetugasBerandaTabState();
}

class _PetugasBerandaTabState extends State<PetugasBerandaTab> {
  final _calKey = GlobalKey();
  late final DateTime _today = dayOnly(DateTime.now());
  late DateTime _selected = _today;

  PetugasState get _st => PetugasState.instance;
  DateTime get _esok => _today.add(const Duration(days: 1));

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  CalDayStatus _statusFor(DateTime d) {
    if (_st.jobsOn(d).isNotEmpty) return CalDayStatus.jadwal;
    final l = _st.libur[dayOnly(d)];
    if (l == LiburStatus.menunggu) return CalDayStatus.menunggu;
    if (l == LiburStatus.disetujui) return CalDayStatus.libur;
    return CalDayStatus.none;
  }

  void _onSelect(DateTime d) {
    setState(() => _selected = dayOnly(d));
    if (d.isBefore(_esok)) return; // hari ini & lewat: hanya lihat pesanan
    if (_st.jobsOn(d).isNotEmpty) return; // ada pesanan: tidak bisa libur
    _sheetLibur(dayOnly(d));
  }

  void _scrollToCalendar() {
    final ctx = _calKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    }
  }

  // ---------- Panel-panel ----------
  void _sheetLibur(DateTime d) {
    final status = _st.libur[d];

    late final String judul;
    late final String subjudul;
    late final String catatan;
    String? aksi;
    VoidCallback? onAksi;
    var bahaya = false;

    if (status == null) {
      judul = 'Ajukan libur';
      subjudul = 'Kirim permintaan libur satu hari ke admin.';
      catatan = 'Jadwal baru ditandai sebagai libur setelah admin menyetujui pengajuan.';
      aksi = 'Kirim pengajuan';
      onAksi = () {
        _st.ajukanLibur(d);
        _snack('Pengajuan libur dikirim ke admin');
      };
    } else if (status == LiburStatus.menunggu) {
      judul = 'Menunggu persetujuan';
      subjudul = 'Pengajuan libur sudah terkirim ke admin.';
      catatan = 'Kamu bisa membatalkan pengajuan selama belum disetujui.';
      aksi = 'Batalkan pengajuan';
      bahaya = true;
      onAksi = () {
        _st.batalkanLibur(d);
        _snack('Pengajuan libur dibatalkan');
      };
    } else {
      judul = 'Libur disetujui';
      subjudul = 'Admin sudah menyetujui libur pada tanggal ini.';
      catatan = 'Hubungi admin kalau ingin mengubah jadwal libur.';
    }

    showDialog(
      context: context,
      builder: (dialogContext) {
        void tutup() => Navigator.of(dialogContext).pop();

        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ikon + tombol tutup
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.greenSoft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.calendar_month_outlined,
                          color: AppColors.green,
                        ),
                      ),
                      GestureDetector(
                        onTap: tutup,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.greenSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    judul,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.green,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subjudul,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Kotak tanggal libur
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAF8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tanggal libur',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatHariTanggal(d),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    catatan,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Tombol utama
                  if (aksi != null) ...[
                    FilledButton(
                      onPressed: () {
                        tutup();
                        onAksi!();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: bahaya
                            ? const Color(0xFFFFF0EC)
                            : AppColors.green,
                        foregroundColor: bahaya
                            ? const Color(0xFFB3361C)
                            : Colors.white,
                        minimumSize: const Size.fromHeight(54),
                        shape: const StadiumBorder(),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            aksi!,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (!bahaya) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Tombol kedua
                  FilledButton(
                    onPressed: tutup,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.greenSoft,
                      foregroundColor: AppColors.green,
                      minimumSize: const Size.fromHeight(54),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      status == null ? 'Batal' : 'Tutup',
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
        );
      },
    );
  }

  void _sheetNotifikasi() {
    final menunggu = _st.jobs
        .where((j) => j.status == JobStatus.menunggu)
        .toList();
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
                'Notifikasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 12),
              if (menunggu.isEmpty)
                const Text(
                  'Belum ada notifikasi baru.',
                  style: TextStyle(color: AppColors.textMuted),
                )
              else
                for (final j in menunggu)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.greenSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Pesanan #${j.id} (${j.kos}) menunggu konfirmasimu.',
                      style: const TextStyle(
                        fontSize: 13.5,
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

  void _sheetDetail(PetugasJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PetugasOrderDetailPage(jobId: job.id)),
    );
  }

  // ---------- Potongan UI ----------
  Widget _statCard({
    required int count,
    required String label,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 96),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 28,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: AppColors.green,
                    ),
                  ),
                  Icon(icon, size: 18, color: AppColors.green),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fullJobCard(PetugasJob job) {
    final menunggu = job.status == JobStatus.menunggu;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '#${job.id}',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                statusText(job.status),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: menunggu ? const Color(0xFF9A6B00) : AppColors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            job.kos,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.green,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                job.jam,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              Text(
                '  •  ${job.layanan}',
                style: const TextStyle(fontSize: 13.5, color: AppColors.green),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            job.alamat,
            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => _sheetDetail(job),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.green,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: const StadiumBorder(),
            ),
            child: const Text(
              'Lihat detail pesanan',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactJobCard(PetugasJob job) {
    return GestureDetector(
      onTap: () => _sheetDetail(job),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '#${job.id}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  job.jam,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              job.kos,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              job.layanan,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final namaDepan = widget.user.name.trim().split(' ').first;

    return ListenableBuilder(
      listenable: PetugasState.instance,
      builder: (context, _) {
        final jobs = _st.jobsOn(_selected);
        final adalahHariIni = _selected == _today;

        return Scaffold(
          body: Column(
            children: [
              // Bar atas (tetap)
              Container(
                width: double.infinity,
                color: AppColors.green,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              formatHariTanggal(_today),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Beranda',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: _sheetNotifikasi,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.notifications_none,
                                  color: AppColors.green,
                                ),
                              ),
                              if (_st.adaMenunggu)
                                Positioned(
                                  right: 2,
                                  top: 2,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppColors.green,
                                        width: 1.5,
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
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sapaan + statistik
                      Container(
                        width: double.infinity,
                        color: AppColors.green,
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, $namaDepan!',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Siap bikin kamar kost kembali bersih?',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                _statCard(
                                  count: _st.jumlahAktif,
                                  label: 'Kalender kerja ↓',
                                  icon: Icons.calendar_today_outlined,
                                  color: Colors.white,
                                  onTap: _scrollToCalendar,
                                ),
                                const SizedBox(width: 12),
                                _statCard(
                                  count: _st.jumlahSelesai,
                                  label: 'Selesai',
                                  icon: Icons.check,
                                  color: AppColors.accent,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Isi
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kalender kerja',
                              key: _calKey,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.user.name} · ${PetugasState.kodePetugas} · ${PetugasState.kota}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 14),
                            WorkCalendar(
                              year: _today.year,
                              initialMonth: _today.month,
                              selected: _selected,
                              today: _today,
                              statusFor: _statusFor,
                              onSelect: _onSelect,
                            ),
                            const SizedBox(height: 14),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.greenSoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    size: 20,
                                    color: AppColors.green,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Ketuk tanggal mulai ${_esok.day} ${kBulan[_esok.month - 1]} untuk mengajukan libur.',
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        height: 1.35,
                                        color: AppColors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  adalahHariIni
                                      ? 'Pesanan berikutnya'
                                      : 'Pesanan',
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.green,
                                  ),
                                ),
                                Text(
                                  '${_selected.day} ${kBulan[_selected.month - 1]}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (jobs.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: AppColors.greenSoft,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Text(
                                  'Tidak ada pesanan di tanggal ini.',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.green,
                                  ),
                                ),
                              )
                            else
                              for (var i = 0; i < jobs.length; i++)
                                i == 0
                                    ? _fullJobCard(jobs[i])
                                    : _compactJobCard(jobs[i]),
                            if (jobs.isNotEmpty)
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF0F0DA),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Sebelum berangkat',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.green,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Pastikan alat dan perlengkapan cleaning sudah lengkap.',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            FilledButton(
                              onPressed: () => _snack(
                                'Fitur tambah pesanan akan segera hadir',
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.greenSoft,
                                foregroundColor: AppColors.green,
                                minimumSize: const Size.fromHeight(52),
                                shape: const StadiumBorder(),
                              ),
                              child: const Text(
                                '+ Tambah pesanan',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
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
