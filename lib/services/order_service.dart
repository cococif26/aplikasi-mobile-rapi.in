import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cleaning_order.dart';
import 'order_repository.dart';

class OrderException implements Exception {
  final String message;
  const OrderException(this.message);

  @override
  String toString() => message;
}

class OrderService {
  // Isi dengan endpoint backend, contoh: 'http://10.0.2.2:3000/orders'
  // (POST, body JSON dari CleaningOrder.toJson, balasan boleh berisi {"id": ...}).
  // Selama kosong, pesanan hanya tersimpan di dalam aplikasi.
  static const apiUrl = '';

  static String _localId() =>
      'RPI-${(DateTime.now().millisecondsSinceEpoch % 100000).toString().padLeft(5, '0')}';

  static Future<CleaningOrder> create(CleaningOrder draft, String token) async {
    if (apiUrl.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 800));
      final order = draft.withId(_localId());
      try {
        await OrderRepository.save(order);
      } on ApiException catch (e) {
        throw OrderException(e.message);
      }
      return order;
    }

    try {
      final res = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              'Content-Type': 'application/json',
              if (token.isNotEmpty) 'Authorization': 'Bearer $token',
            },
            body: jsonEncode(draft.toJson()),
          )
          .timeout(const Duration(seconds: 15));

      if (res.statusCode != 200 && res.statusCode != 201) {
        throw OrderException('Gagal membuat pesanan (${res.statusCode})');
      }

      String? id;
      try {
        final data = jsonDecode(res.body);
        if (data is Map) id = data['id']?.toString();
      } catch (_) {}
      return draft.withId(id ?? _localId());
    } on OrderException {
      rethrow;
    } on TimeoutException {
      throw const OrderException('Server tidak merespons, coba lagi');
    } catch (_) {
      throw const OrderException(
        'Gagal membuat pesanan. Periksa koneksi internet',
      );
    }
  }
}
