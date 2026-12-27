import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AppUser {
  final String name;
  final String email;
  final String token;

  const AppUser({required this.name, required this.email, required this.token});
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  // ====== UBAH DI SINI ======
  // true  = pakai DummyJSON (API tiruan, login pakai username)
  // false = pakai backend sendiri (login pakai email)
  static const useDummyJson = true;

  static const _dummyBaseUrl = 'https://dummyjson.com';
  // Backend sendiri. Emulator Android: http://10.0.2.2:3000 (bukan localhost)
  static const _ownBaseUrl = 'http://10.0.2.2:3000';
  // ===========================

  static Future<AppUser> login(String identifier, String password) async {
    final baseUrl = useDummyJson ? _dummyBaseUrl : _ownBaseUrl;
    final uri = Uri.parse('$baseUrl/auth/login');

    final body = useDummyJson
        ? {
            'username': identifier.trim(),
            'password': password,
            'expiresInMins': 30,
          }
        : {'email': identifier.trim().toLowerCase(), 'password': password};

    http.Response res;
    try {
      res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw const AuthException('Server tidak merespons, coba lagi');
    } catch (_) {
      throw const AuthException(
        'Tidak bisa terhubung. Periksa koneksi internet',
      );
    }

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {}

    if (res.statusCode == 200 || res.statusCode == 201) {
      // Mendukung dua bentuk respons: data langsung, atau dibungkus "user"
      final u = data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : data;

      return AppUser(
        name: (u['name'] ?? u['firstName'] ?? u['username'] ?? 'Pengguna')
            .toString(),
        email: (u['email'] ?? identifier).toString(),
        token: (data['accessToken'] ?? data['token'] ?? '').toString(),
      );
    }

    if (res.statusCode == 400 ||
        res.statusCode == 401 ||
        res.statusCode == 403 ||
        res.statusCode == 404) {
      throw AuthException(
        useDummyJson
            ? 'Username atau kata sandi salah'
            : 'Email atau kata sandi salah',
      );
    }

    throw AuthException('Terjadi kesalahan server (${res.statusCode})');
  }
}
