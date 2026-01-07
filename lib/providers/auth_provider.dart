import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger_service.dart';


class AuthProvider with ChangeNotifier {
  String? _token;
  String? _username;
  final Dio _dio = Dio();

  // Kiểm tra xem đã đăng nhập chưa
  bool get isAuth {
    return _token != null;
  }

  String? get token => _token;
  String get username => _username ?? 'Người dùng';

  // --- HÀM MỚI: Tự động đăng nhập ---
  Future<bool> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Kiểm tra xem có key 'userData' không
    if (!prefs.containsKey('userData')) {
      return false;
    }

    // Lấy token ra
    final extractedToken = prefs.getString('userData');
    
    if (extractedToken == null) {
      return false;
    }

    // Cập nhật lại token cho Provider
    _token = extractedToken;
    _username = prefs.getString('username');
    logger.i("Auto Login thành công! Token: $_token");
    notifyListeners();
    return true;
  }

Future<void> login(String username, String password) async {
    try {
      final response = await _dio.post(
        'https://fakestoreapi.com/auth/login',
        data: {'username': username, 'password': password},
        options: Options(validateStatus: (status) => status! < 500),
      );

      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        
        _token = response.data['token'];
        _username = username;
        
        // --- 2. LƯU TOKEN VÀO MÁY ---
        final prefs = await SharedPreferences.getInstance();
        // Lưu chuỗi token với key là 'userData'
        prefs.setString('userData', _token!); 
        prefs.setString('username', _username!);

        logger.i("Đăng nhập & Lưu cache thành công! Token: $_token");
        notifyListeners();
      } else {
        throw Exception('Đăng nhập thất bại: ${response.statusCode}');
      }
    } catch (e) {
      logger.e("Lỗi đăng nhập", error: e);
      rethrow;
    }
  }

  Future<void> logout() async {
    _token = null;
    
    // --- 3. XÓA TOKEN KHỎI MÁY ---
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
    
    notifyListeners();
  }
}
