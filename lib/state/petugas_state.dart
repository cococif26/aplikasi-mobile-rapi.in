import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../services/order_repository.dart';

enum JobStatus { menunggu, terjadwal, selesai }

enum LiburStatus { menunggu, disetujui }

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String statusText(JobStatus s) {
  switch (s) {
    case JobStatus.menunggu:
      return 'Menunggu';
    case JobStatus.terjadwal:
      return 'Terjadwal';
    case JobStatus.selesai:
      return 'Selesai';
  }
}

class PetugasJob {
  final String id;
  final String kos;
  final String layanan;
  final String alamat;
  final String jam;
  final DateTime date;
  final JobStatus status;
  final String pelanggan;
  final String catatan;
  final DateTime? dibuat;

  const PetugasJob({
    required this.id,
    required this.kos,
    required this.layanan,
    required this.alamat,
    required this.jam,
    required this.date,
    required this.status,
    this.pelanggan = '',
    this.catatan = '',
    this.dibuat,
  });
}

/// Pekerjaan petugas, diambil dari server (Laragon).
class PetugasState extends ChangeNotifier {
  PetugasState._();
  static final PetugasState instance = PetugasState._();

  static const kodePetugas = 'PTG-008';
  static const kota = 'Bandung';

  List<PetugasJob> jobs = const [];
  String? lastError;
  Timer? _timer;

  // Libur masih di memori (belum ke server).
  final Map<DateTime, LiburStatus> libur = {};

  /// Mulai mengambil data dan memperbaruinya tiap 5 detik.
  void start() {
    refresh();
    _timer ??= Timer.periodic(const Duration(seconds: 5), (_) => refresh());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  PetugasJob? _fromRow(Map<String, dynamic> m) {
    final t = DateTime.tryParse('${m['tanggal']}');
    if (t == null) return null;
    final st = '${m['status']}';

    // Catatan pelanggan tersimpan di kolom "detail" (JSON).
    var catatan = '';
    try {
      final raw = m['detail'];
      final det = (raw is String && raw.isNotEmpty) ? jsonDecode(raw) : raw;
      if (det is Map) catatan = '${det['catatan'] ?? ''}'.trim();
    } catch (_) {}

    return PetugasJob(
      id: '${m['id']}',
      kos: '${m['kos']}',
      layanan: '${m['layanan']}',
      alamat: '${m['alamat']}',
      jam: '${m['jam']}',
      date: dayOnly(t),
      status: switch (st) {
        'terjadwal' => JobStatus.terjadwal,
        'selesai' => JobStatus.selesai,
        _ => JobStatus.menunggu,
      },
      pelanggan: '${m['customer_name'] ?? ''}'.trim(),
      catatan: catatan,
      dibuat: DateTime.tryParse('${m['dibuat']}'.replaceFirst(' ', 'T')),
    );
  }

  Future<void> refresh() async {
    try {
      final rows = await OrderRepository.fetchForPetugas(kodePetugas);
      final list = <PetugasJob>[];
      for (final r in rows) {
        final j = _fromRow(r);
        if (j != null) list.add(j);
      }
      jobs = list;
      lastError = null;
    } catch (e) {
      lastError = '$e';
      debugPrint('Gagal memuat pesanan: $e');
    }
    notifyListeners();
  }

  int get jumlahAktif =>
      jobs.where((j) => j.status != JobStatus.selesai).length;
  int get jumlahSelesai =>
      jobs.where((j) => j.status == JobStatus.selesai).length;
  bool get adaMenunggu => jobs.any((j) => j.status == JobStatus.menunggu);

  List<PetugasJob> jobsOn(DateTime d) {
    final list = jobs.where((j) => dayOnly(j.date) == dayOnly(d)).toList()
      ..sort((a, b) => a.jam.compareTo(b.jam));
    return list;
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> setStatus(String id, JobStatus s) async {
    final nama = s == JobStatus.selesai ? 'selesai' : 'terjadwal';
    String? err;
    try {
      await OrderRepository.setStatus(id, nama, petugas: kodePetugas);
    } catch (e) {
      err = '$e';
    }
    await refresh();
    return err;
  }

  void ajukanLibur(DateTime d) {
    libur[dayOnly(d)] = LiburStatus.menunggu;
    notifyListeners();
  }

  void batalkanLibur(DateTime d) {
    libur.remove(dayOnly(d));
    notifyListeners();
  }
}
