import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_response.dart';

class AuthService {
  // Flutter Web  → localhost
  // Android Emulator → 10.0.2.2
  // Thiết bị thật  → IP máy tính, ví dụ: 192.168.1.x
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:5041/api';
    return 'http://10.0.2.2:5041/api';
  }

  static const String _tokenKey = 'auth_token';
  static const String _roleKey = 'auth_role';
  static const String _fullNameKey = 'auth_fullName';
  static const String _emailKey = 'auth_email';
  static const String _userIdKey = 'auth_userId';

  // ─── Đăng nhập ──────────────────────────────────────────────────────────────
  Future<AuthResponse> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final authResponse = AuthResponse.fromJson(data);
      await _saveSession(authResponse);
      return authResponse;
    } else {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Đăng nhập thất bại');
    }
  }

  // ─── Đăng ký ────────────────────────────────────────────────────────────────
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String role = 'User',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
      }),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Đăng ký thất bại');
    }
  }

  // ─── Lưu session ────────────────────────────────────────────────────────────
  Future<void> _saveSession(AuthResponse auth) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, auth.token);
    await prefs.setString(_roleKey, auth.role);
    await prefs.setString(_fullNameKey, auth.fullName);
    await prefs.setString(_emailKey, auth.email);
    await prefs.setInt(_userIdKey, auth.userId);
  }

  // ─── Lấy thông tin session ───────────────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  Future<String?> getFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fullNameKey);
  }

  Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ─── Đăng xuất ──────────────────────────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_roleKey);
    await prefs.remove(_fullNameKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_userIdKey);
  }
}
