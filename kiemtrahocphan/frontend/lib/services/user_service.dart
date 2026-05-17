import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import 'auth_service.dart';

class UserService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Lấy danh sách tất cả users (Admin only)
  Future<List<UserModel>> getAllUsers() async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/users'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Không thể tải danh sách người dùng');
    }
  }

  // Lấy thông tin cá nhân
  Future<UserModel> getMyProfile() async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/users/me'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Không thể tải thông tin cá nhân');
    }
  }

  // Lấy thông tin user theo ID (Admin, Manager)
  Future<UserModel> getUserById(int id) async {
    final headers = await _authHeaders();
    final response = await http.get(
      Uri.parse('${AuthService.baseUrl}/users/$id'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Không tìm thấy người dùng');
    }
  }

  // Cập nhật role (Admin only)
  Future<void> updateUserRole(int userId, String newRole) async {
    final headers = await _authHeaders();
    final response = await http.put(
      Uri.parse('${AuthService.baseUrl}/users/$userId/role'),
      headers: headers,
      body: jsonEncode({'role': newRole}),
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Cập nhật role thất bại');
    }
  }

  // Xóa user (Admin only)
  Future<void> deleteUser(int userId) async {
    final headers = await _authHeaders();
    final response = await http.delete(
      Uri.parse('${AuthService.baseUrl}/users/$userId'),
      headers: headers,
    );

    if (response.statusCode != 200) {
      final error = jsonDecode(response.body);
      throw Exception(error['message'] ?? 'Xóa người dùng thất bại');
    }
  }
}
