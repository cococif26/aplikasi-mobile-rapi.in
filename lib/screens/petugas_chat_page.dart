import 'package:flutter/material.dart';

import '../state/petugas_state.dart';
import '../theme.dart';
import '../widgets/schedule_calender.dart' show kBulan;
import '../widgets/tab_header.dart';

class _Pesan {
  final String teks;
  final bool dariPetugas;
  final DateTime? waktu;
  const _Pesan(this.teks, {required this.dariPetugas, this.waktu});
}

/// Percakapan per pesanan, tersimpan selama aplikasi terbuka.
final Map<String, List<_Pesan>> _percakapan = {};

class PetugasChatPage extends StatefulWidget {
  final PetugasJob job;
  const PetugasChatPage({super.key, required this.job});

  @override
  State<PetugasChatPage> createState() => _PetugasChatPageState();
}

class _PetugasChatPageState extends State<PetugasChatPage> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  late final List<_Pesan> _pesan;

  @override
  void initState() {
    super.initState();
    _pesan = _percakapan.putIfAbsent(widget.job.id, () {
      final awal = <_Pesan>[];
      // Pesan pertama = catatan yang ditulis pelanggan saat memesan.
      if (widget.job.catatan.isNotEmpty) {
        awal.add(
          _Pesan(
            widget.job.catatan,
            dariPetugas: false,
            waktu: widget.job.dibuat,
          ),
        );
      }
      return awal;
    });
    _ctrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _jam(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}.${t.minute.toString().padLeft(2, '0')}';

  String _tgl(DateTime t) => '${t.day} ${kBulan[t.month - 1]} ${t.year}';

  bool _sama(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String get _nama =>
      widget.job.pelanggan.isEmpty ? 'Pelanggan' : widget.job.pelanggan;

  String get _inisial {
    final kata = _nama.split(' ').where((k) => k.isNotEmpty).take(2).toList();
    return kata.map((k) => k[0].toUpperCase()).join();
  }

  void _kirim() {
    final teks = _ctrl.text.trim();
    if (teks.isEmpty) return;
    setState(() {
      _pesan.add(_Pesan(teks, dariPetugas: true, waktu: DateTime.now()));
      _ctrl.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _gelembung(_Pesan p) {
    final petugas = p.dariPetugas;
    return Align(
      alignment: petugas ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.72,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
        decoration: BoxDecoration(
          color: petugas ? AppColors.green : const Color(0xFFE9F1EA),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              p.teks,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.35,
                color: petugas ? Colors.white : AppColors.green,
              ),
            ),
            if (p.waktu != null) ...[
              const SizedBox(height: 4),
              Text(
                _jam(p.waktu!),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: petugas ? Colors.white70 : AppColors.textMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final anak = <Widget>[];
    DateTime? hariTerakhir;
    for (final p in _pesan) {
      final w = p.waktu;
      if (w != null && (hariTerakhir == null || !_sama(hariTerakhir, w))) {
        anak.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Center(
              child: Text(
                _tgl(w),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ),
        );
        hariTerakhir = w;
      }
      anak.add(_gelembung(p));
    }

    final bisaKirim = _ctrl.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          TabHeader(
            section: 'PESANAN #${widget.job.id} / PERCAKAPAN',
            title: 'Chat pelanggan',
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Column(
                children: [
                  // Kartu pelanggan
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.greenSoft,
                          child: Text(
                            _inisial,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.green,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _nama,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.green,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.job.kos,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Isi percakapan
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: anak.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                'Belum ada pesan. Tulis pesan pertama untuk pelanggan.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: AppColors.textMuted),
                              ),
                            ),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: anak,
                          ),
                  ),
                ],
              ),
            ),
          ),

          // Balas pesan + Kembali
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Balas pesan',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.green,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _ctrl,
                          minLines: 3,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Tulis balasan...',
                            hintStyle: const TextStyle(
                              color: AppColors.textMuted,
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF7FAF8),
                            contentPadding: const EdgeInsets.all(14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: AppColors.green,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton(
                            onPressed: bisaKirim ? _kirim : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.green,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.greenSoft,
                              disabledForegroundColor: AppColors.textMuted,
                              minimumSize: const Size(150, 46),
                              shape: const StadiumBorder(),
                            ),
                            child: const Text(
                              'Kirim balasan',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.greenSoft,
                      foregroundColor: AppColors.green,
                      minimumSize: const Size.fromHeight(54),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Kembali',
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
