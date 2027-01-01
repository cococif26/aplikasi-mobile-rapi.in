import 'package:flutter/foundation.dart';

import '../models/cleaning_order.dart';
import '../models/kos_address.dart';

/// Data yang dipakai bersama oleh semua tab.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  static const _alamatAwal = KosAddress(
    kos: 'Kos Melati · Kamar 12',
    alamat: 'Jl. Melati No. 8, Bandung',
  );

  KosAddress address = _alamatAwal;
  CleaningOrder? activeOrder;

  // Profil yang diubah pengguna di dalam aplikasi
  String? name;
  String phone = '';

  /// Nama yang dipakai di tampilan (nama hasil ubah profil, atau nama akun).
  String nameOr(String fallback) =>
      (name == null || name!.trim().isEmpty) ? fallback : name!;

  void setAddress(KosAddress a) {
    address = a;
    notifyListeners();
  }

  void setActiveOrder(CleaningOrder? o) {
    activeOrder = o;
    notifyListeners();
  }

  void setProfile({required String name, required String phone}) {
    this.name = name;
    this.phone = phone;
    notifyListeners();
  }

  /// Dipanggil saat keluar dari akun.
  void reset() {
    address = _alamatAwal;
    activeOrder = null;
    name = null;
    phone = '';
    notifyListeners();
  }
}
