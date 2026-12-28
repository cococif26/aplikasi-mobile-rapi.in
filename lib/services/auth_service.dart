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

  static Future<http.Response> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final baseUrl = useDummyJson ? _dummyBaseUrl : _ownBaseUrl;
    try {
      return await http
          .post(
            Uri.parse('$baseUrl$path'),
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
  }

  static Map<String, dynamic> _decode(String body) {
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  static Future<AppUser> login(String identifier, String password) async {
    final body = useDummyJson
        ? {
            'username': identifier.trim(),
            'password': password,
            'expiresInMins': 30,
          }
        : {'email': identifier.trim().toLowerCase(), 'password': password};

    final res = await _post('/auth/login', body);
    final data = _decode(res.body);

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

  /// Mendaftarkan akun customer baru.
  /// Mode DummyJSON: hanya simulasi, akun tidak benar-benar tersimpan.
  static Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final cleanName = name.trim();
    final parts = cleanName.split(RegExp(r'\s+'));
    final firstName = parts.first;
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    final body = useDummyJson
        ? {
            'firstName': firstName,
            'lastName': lastName,
            'email': email.trim().toLowerCase(),
            'phone': phone.trim(),
            'password': password,
          }
        : {
            'name': cleanName,
            'email': email.trim().toLowerCase(),
            'phone': phone.trim(),
            'password': password,
          };

    final res = await _post(
      useDummyJson ? '/users/add' : '/auth/register',
      body,
    );

    if (res.statusCode == 200 || res.statusCode == 201) return;

    if (res.statusCode == 409 || res.statusCode == 422) {
      throw const AuthException('Email sudah terdaftar');
    }

    throw AuthException('Terjadi kesalahan server (${res.statusCode})');
  }
}
