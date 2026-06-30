import 'package:pocketbase/pocketbase.dart';
import 'pocketbase_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  final pb = PocketBaseService().pb;
  final String authCollection = 'users';
  final String profileCollection = 'users';
  Future<RecordModel> register(
    String username,
    String email,
    String password,
  ) async {
    try {
      final record = await pb
          .collection(authCollection)
          .create(
            body: {
              'username': username.trim(),
              'email': email.trim(),
              'password': password,
              'passwordConfirm': password,
              'User_name': username.trim().isEmpty ? 'N/A' : username.trim(),
              'Email': email.trim().isEmpty ? 'N/A' : email.trim(),
            },
          );

      return record;
    } catch (e) {
      String message = 'Đăng ký thất bại';
      final err = e.toString().toLowerCase();
      if (err.contains('email already exists'))
        message = 'Email đã được sử dụng';
      if (err.contains('username already exists'))
        message = 'Tên người dùng đã tồn tại';
      if (err.contains('validation failed')) message = 'Thông tin không hợp lệ';
      throw Exception(message);
    }
  }

  Future<RecordAuth> login(String email, String password) async {
    try {
      final authData = await pb
          .collection(authCollection)
          .authWithPassword(email.trim(), password);
      return authData;
    } catch (e) {
      final err = e.toString().toLowerCase();
      if (err.contains('missing or invalid auth collection') ||
          err.contains('status: 404')) {
        throw Exception('Server chưa cấu hình collection ');
      }
      if (err.contains('failed to authenticate') ||
          err.contains('status: 400')) {
        throw Exception('Email hoặc mật khẩu không đúng');
      }
      throw Exception('Đăng nhập thất bại');
    }
  }

  Future<void> logout() async {
    pb.authStore.clear();
  }

  bool get isLoggedIn => pb.authStore.isValid;

  Future<Map<String, dynamic>?> getProfile() async {
    if (!isLoggedIn) return null;
    final userId = pb.authStore.model?.id;
    if (userId == null) return null;

    try {
      final profile = await pb.collection(profileCollection).getOne(userId);
      return profile.data;
    } catch (e) {
      return null;
    }
  }

  Future<void> sendResetEmail(String email) async {
    try {
      final lowerEmail = email.trim().toLowerCase();
      print('Đang gửi email reset đến: $lowerEmail');

      await pb.collection('users').requestPasswordReset(lowerEmail);

      print('Yêu cầu gửi email reset thành công!');
    } catch (e) {
      print('Lỗi khi gửi email reset: $e');
      throw Exception('Không gửi được email: ${e.toString()}');
    }
  }
}
