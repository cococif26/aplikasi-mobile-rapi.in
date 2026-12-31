import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cleaning_package.dart';

class PackageException implements Exception {
  final String message;
  const PackageException(this.message);

  @override
  String toString() => message;
}

class PackageService {
  // Isi dengan URL endpoint GET dari dummyjson.com/custom-response.
  // Kosongkan ('') untuk memakai data bawaan di bawah.
  static const apiUrl = 'https://dummyjson.com/c/6f12-e7d0-4cd6-896a';

  static const _bawaan = [
    CleaningPackage(
      id: 1,
      name: 'Bersih rutin',
      description: 'Sapu, pel & rapikan kamar',
      price: 45000,
      icon: 'sparkle',
    ),
    CleaningPackage(
      id: 2,
      name: 'Bersih menyeluruh',
      description: 'Kamar + kamar mandi lebih detail',
      price: 85000,
      icon: 'deep',
    ),
  ];

  static Future<List<CleaningPackage>> fetch() async {
    if (apiUrl.isEmpty) {
      await Future.delayed(const Duration(milliseconds: 400));
      return _bawaan;
    }

    try {
      final res = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw PackageException('Gagal memuat paket (${res.statusCode})');
      }
      final data = jsonDecode(res.body);
      final list = (data is Map ? data['packages'] : data) as List;
      return list
          .map(
            (e) =>
                CleaningPackage.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } on PackageException {
      rethrow;
    } on TimeoutException {
      throw const PackageException('Server tidak merespons, coba lagi');
    } catch (_) {
      throw const PackageException(
        'Gagal memuat paket. Periksa koneksi internet',
      );
    }
  }
}
