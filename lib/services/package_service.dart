import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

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
  static const apiUrl = '';

  static const _bawaan = [
    CleaningPackage(
      id: 1,
      name: 'Bersih rutin',
      description: 'Sapu, pel & rapikan kamar',
      price: 45000,
      icon: 'sparkle',
      tagline: 'Kamar rapi tanpa repot',
      summary: 'Untuk perawatan harian kamar kosmu.',
      includes: [
        'Menyapu & mengepel lantai',
        'Membersihkan debu meja dan rak',
        'Merapikan tempat tidur',
        'Membuang sampah kamar',
      ],
      minutes: 60,
      note: 'Tidak termasuk cuci pakaian dan barang pribadi. Alat kebersihan dibawa petugas.',
    ),
    CleaningPackage(
      id: 2,
      name: 'Bersih menyeluruh',
      description: 'Kamar + kamar mandi lebih detail',
      price: 85000,
      icon: 'deep',
      tagline: 'Bersih sampai ke sudut',
      summary: 'Perawatan lebih detail untuk kamar dan kamar mandi.',
      includes: [
        'Semua layanan Bersih rutin',
        'Menyikat lantai dan kamar mandi',
        'Membersihkan jendela dan kaca',
        'Merapikan lemari dan rak',
      ],
      minutes: 120,
      note: 'Tidak termasuk cuci pakaian dan barang pribadi. Alat kebersihan dibawa petugas.',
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
    } catch (e, st) {
      debugPrint('PackageService error: $e\n$st');
      throw const PackageException(
        'Gagal memuat paket. Periksa koneksi internet',
      );
    }
  }
}
