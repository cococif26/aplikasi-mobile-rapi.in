import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/cleaning_order.dart' show formatHariTanggal;
import '../state/petugas_nav.dart';
import '../state/petugas_state.dart';
import '../theme.dart';
import '../widgets/app_buttom_nav.dart';
import 'petugas_chat_page.dart';

class PetugasOrderDetailPage extends StatefulWidget {
  final String jobId;
  const PetugasOrderDetailPage({super.key, required this.jobId});

  @override
  State<PetugasOrderDetailPage> createState() => _PetugasOrderDetailPageState();
}

class _PetugasOrderDetailPageState extends State<PetugasOrderDetailPage> {
  // Titik tujuan dan rute (koordinat tetap, belum dari GPS sungguhan).
  static const _tujuan = LatLng(-6.91760, 107.61910);
  static const _rute = <LatLng>[
    LatLng(-6.92040, 107.61460),
    LatLng(-6.92040, 107.61690),
    LatLng(-6.91760, 107.61690),
    LatLng(-6.91760, 107.61910),
  ];
  static const _hitung = Distance();

  static const _daftarKerja = [
    'Sapu & pel lantai',
    'Bersihkan kamar mandi',
    'Lap meja & permukaan',
    'Buang sampah',
  ];

  late final double _totalM;
  Timer? _timer;
  double _progress = 0; // 0..1 sepanjang rute
  bool _jalan = false;

  bool get _tiba => _progress >= 1;

  @override
  void initState() {
    super.initState();
    var total = 0.0;
    for (var i = 0; i < _rute.length - 1; i++) {
      total += _hitung.as(LengthUnit.Meter, _rute[i], _rute[i + 1]);
    }
    _totalM = total;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ---------- Rute ----------
  LatLng _posisi(double t) {
    final target = _totalM * t;
    var acc = 0.0;
    for (var i = 0; i < _rute.length - 1; i++) {
      final seg = _hitung.as(LengthUnit.Meter, _rute[i], _rute[i + 1]);
      if (acc + seg >= target) {
        final f = seg == 0 ? 0.0 : (target - acc) / seg;
        return LatLng(
          _rute[i].latitude + (_rute[i + 1].latitude - _rute[i].latitude) * f,
          _rute[i].longitude +
              (_rute[i + 1].longitude - _rute[i].longitude) * f,
        );
      }
      acc += seg;
    }
    return _rute.last;
  }

  String _fmtJarak(double m) {
    if (m >= 1000) {
      return '${(m / 1000).toStringAsFixed(1).replaceAll('.', ',')} km';
    }
    return '${(m / 10).round() * 10} m';
  }

  int _menit(double m) => math.max(1, (m / 200).ceil()); // ±12 km/jam

  void _togglePerjalanan() {
    if (_jalan) {
      _timer?.cancel();
      setState(() => _jalan = false);
      return;
    }
    setState(() => _jalan = true);
    _timer = Timer.periodic(const Duration(milliseconds: 120), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _progress = math.min(1.0, _progress + 0.012);
        if (_progress >= 1) {
          _jalan = false;
          t.cancel();
        }
      });
    });
  }

  // ---------- Data ----------
  int _durasiMenit(String jam) {
    final m = RegExp(r'(\d{1,2})[.:](\d{2})\s*[–\-]\s*(\d{1,2})[.:](\d{2})')
        .firstMatch(jam);
    if (m != null) {
      final a = int.parse(m[1]!) * 60 + int.parse(m[2]!);
      final b = int.parse(m[3]!) * 60 + int.parse(m[4]!);
      if (b > a) return b - a;
    }
    return 60;
  }

  Color _warnaStatus(JobStatus s) =>
      s == JobStatus.menunggu ? const Color(0xFF9A6B00) : AppColors.green;

  void _snack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _updateStatus(PetugasJob job) async {
    JobStatus? next;
    if (job.status == JobStatus.menunggu) next = JobStatus.terjadwal;
    if (job.status == JobStatus.terjadwal) next = JobStatus.selesai;
    if (next == null) return;

    final terima = next == JobStatus.terjadwal;
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          terima ? 'Terima pesanan ini?' : 'Tandai pekerjaan selesai?',
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.green,
          ),
        ),
        content: Text(
          terima
              ? 'Pesanan #${job.id} akan masuk ke jadwal kerjamu.'
              : 'Pastikan semua pekerjaan di kamar sudah selesai.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(c).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.green),
            child: Text(terima ? 'Terima pesanan' : 'Tandai selesai'),
          ),
        ],
      ),
    );
    if (ya != true || !mounted) return;

    final err = await PetugasState.instance.setStatus(job.id, next);
    if (!mounted) return;
    _snack(
      err ??
          (next == JobStatus.selesai
              ? 'Pekerjaan ditandai selesai'
              : 'Pesanan diterima'),
    );
  }

  // ---------- Potongan UI ----------
  Widget _kartu({
    required Widget child,
    Color color = Colors.white,
    Color? border,
  }) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: border ?? AppColors.border),
    ),
    child: child,
  );

  Widget _chip(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 4)],
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: AppColors.green,
      ),
    ),
  );

  Widget _peta(String namaKos) {
    final posisi = _posisi(_progress);
    return Container(
      height: 240,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: FlutterMap(
          options: MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: LatLngBounds(_rute.first, _tujuan),
              padding: const EdgeInsets.all(56),
            ),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'apk_rapiin_mobile',
            ),
            PolylineLayer(
              polylines: [
                Polyline(points: _rute, strokeWidth: 5, color: AppColors.green),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _tujuan,
                  width: 130,
                  height: 130,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(top: 0, child: _chip(namaKos)),
                      Transform.translate(
                        offset: const Offset(0, -20),
                        child: const Icon(
                          Icons.location_on,
                          size: 40,
                          color: AppColors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                Marker(
                  point: posisi,
                  width: 120,
                  height: 90,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Color(0x332F80ED),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F80ED),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.5),
                        ),
                      ),
                      Positioned(top: 58, child: _chip('Posisi petugas')),
                    ],
                  ),
                ),
              ],
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartuRute() {
    final sisa = _totalM * (1 - _progress);
    final label = _tiba
        ? 'RUTE · SUDAH TIBA'
        : _jalan
        ? 'RUTE · DALAM PERJALANAN'
        : 'RUTE · SIAP DIMULAI';
    final utama = _tiba
        ? 'Sudah tiba di lokasi'
        : '${_fmtJarak(sisa)} · ±${_menit(sisa)} menit';
    final ket = _tiba
        ? 'Petugas berada di lokasi kos pelanggan'
        : 'Dari posisi petugas ke lokasi kos pelanggan';

    return Column(
      children: [
        _kartu(
          color: AppColors.greenSoft,
          border: AppColors.greenSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                utama,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ket,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        FilledButton(
          onPressed: _tiba ? null : _togglePerjalanan,
          style: FilledButton.styleFrom(
            backgroundColor: _jalan ? AppColors.greenSoft : AppColors.green,
            foregroundColor: _jalan ? AppColors.green : Colors.white,
            disabledBackgroundColor: AppColors.greenSoft,
            disabledForegroundColor: AppColors.textMuted,
            minimumSize: const Size.fromHeight(54),
            shape: const StadiumBorder(),
          ),
          child: Text(
            _tiba
                ? 'Sudah tiba'
                : _jalan
                ? 'Hentikan perjalanan'
                : 'Mulai perjalanan',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _header() => Container(
    width: double.infinity,
    color: AppColors.green,
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back, size: 14, color: Colors.white70),
                  SizedBox(width: 6),
                  Text(
                    'Kembali ke beranda',
                    style: TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Detail pesanan',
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
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AppBottomNav(
        index: 0,
        onTap: (i) {
          PetugasNav.tab.value = i;
          Navigator.of(context).pop();
        },
        icons: const [
          Icons.home_outlined,
          Icons.access_time,
          Icons.person_outline,
        ],
        labels: const ['Beranda', 'Riwayat', 'Profil'],
      ),
      body: ListenableBuilder(
        listenable: PetugasState.instance,
        builder: (context, _) {
          PetugasJob? job;
          for (final j in PetugasState.instance.jobs) {
            if (j.id == widget.jobId) job = j;
          }

          if (job == null) {
            return Column(
              children: [
                _header(),
                const Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'Pesanan ini sudah tidak tersedia. Mungkin dibatalkan atau diambil petugas lain.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          final selesai = job.status == JobStatus.selesai;

          return Column(
            children: [
              _header(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'PESANAN #${job.id}',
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
                              color: _warnaStatus(job.status),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        job.layanan,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${formatHariTanggal(job.date)} • ${job.jam}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Lokasi & pelanggan
                      _kartu(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Lokasi & pelanggan',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              job.kos,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              job.alamat,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Titik GPS  ${_tujuan.latitude.toStringAsFixed(5)}, ${_tujuan.longitude.toStringAsFixed(5)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.green,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Pelanggan',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                Flexible(
                                  child: Text(
                                    job.pelanggan.isEmpty ? '-' : job.pelanggan,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.green,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            FilledButton.icon(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => PetugasChatPage(job: job!),
                                ),
                              ),
                              icon: const Icon(
                                Icons.chat_bubble_outline,
                                size: 18,
                              ),
                              label: const Text(
                                'Chat pelanggan',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.green,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(52),
                                shape: const StadiumBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Peta & rute (dulu halaman "Lokasi pesanan")
                      _peta(job.kos),
                      _kartuRute(),

                      // Yang perlu dikerjakan
                      _kartu(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Yang perlu dikerjakan',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                            const SizedBox(height: 10),
                            for (final t in _daftarKerja)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  '• $t',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF4F5F56),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),

                      // Catatan pelanggan
                      if (job.catatan.isNotEmpty)
                        _kartu(
                          color: const Color(0xFFF0F0DA),
                          border: const Color(0xFFF0F0DA),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Catatan pelanggan',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.green,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '“${job.catatan}”',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  color: Color(0xFF4F5F56),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Estimasi durasi
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimasi durasi',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            Text(
                              '${_durasiMenit(job.jam)} menit',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      FilledButton(
                        onPressed: selesai ? null : () => _updateStatus(job!),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.greenSoft,
                          disabledForegroundColor: AppColors.textMuted,
                          minimumSize: const Size.fromHeight(56),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(
                          selesai
                              ? 'Pekerjaan selesai'
                              : 'Update status kerjaan',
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
          );
        },
      ),
    );
  }
}
