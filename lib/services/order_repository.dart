import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/cleaning_order.dart';

/// Alamat server Laragon.
/// - Chrome / Windows : localhost
/// - Emulator Android : 10.0.2.2
/// - HP asli          : ganti dengan IP laptop, mis. http://192.168.1.10/rapiin-api
String get kApiBase {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2/rapiin-api';
  }
  return 'http://localhost/rapiin-api';
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  @override
  String toString() => message;
}

class OrderRepository {
  OrderRepository._();

  /// Diisi saat customer masuk (lihat Tahap 5).
  static String customerEmail = '';
  static String customerName = '';

  static Uri _u(String file, [Map<String, String>? q]) =>
      Uri.parse('$kApiBase/$file').replace(queryParameters: q);

  static String _tgl(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static dynamic _decode(http.Response res) {
    dynamic data;
    try {
      data = jsonDecode(res.body);
    } catch (_) {
      throw ApiException('Respon server tidak valid (${res.statusCode})');
    }
    if (res.statusCode >= 400) {
      final msg = data is Map && data['error'] != null
          ? '${data['error']}'
          : 'Server error (${res.statusCode})';
      throw ApiException(msg);
    }
    return data;
  }

  static Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on ApiException {
      rethrow;
    } catch (e) {
      debugPrint('API error: $e');
      throw ApiException(
        'Tidak bisa terhubung ke server. Pastikan Laragon (Apache & MySQL) menyala.',
      );
    }
  }

  /// Simpan pesanan baru (status awal "menunggu").
  static Future<void> save(CleaningOrder o) => _guard(() async {
    final res = await http.post(
      _u('orders.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': o.id,
        'kos': '${o.kos}',
        'layanan': o.packageName,
        'alamat': '${o.alamat}',
        'jam': '${o.jam}',
        'tanggal': _tgl(o.date),
        'total': o.total,
        'customer_email': customerEmail,
        'customer_name': customerName,
        'detail': {...o.toJson(), 'catatan': '${o.note ?? ''}'},
      }),
    );
    _decode(res);
  });

  /// terjadwal (terima) / selesai / dibatalkan.
  static Future<void> setStatus(String id, String status, {String? petugas}) =>
      _guard(() async {
        final res = await http.post(
          _u('orders.php', {'action': 'status'}),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'id': id, 'status': status, 'petugas': petugas}),
        );
        _decode(res);
      });

  static Future<void> batalkan(String id) => setStatus(id, 'dibatalkan');

  static Future<List<Map<String, dynamic>>> fetchForPetugas(String kode) =>
      _guard(() async {
        final res = await http.get(_u('orders.php', {'petugas': kode}));
        return List<Map<String, dynamic>>.from(_decode(res) as List);
      });

  static Future<List<Map<String, dynamic>>> fetchForCustomer(String email) =>
      _guard(() async {
        final res = await http.get(_u('orders.php', {'email': email}));
        return List<Map<String, dynamic>>.from(_decode(res) as List);
      });
}
