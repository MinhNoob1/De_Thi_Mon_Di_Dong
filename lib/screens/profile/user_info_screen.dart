import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../models/user_detail.dart';
import '../../utils/logger_service.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class UserInfoScreen extends StatefulWidget {
  const UserInfoScreen({super.key});

  @override
  State<UserInfoScreen> createState() => _UserInfoScreenState();
}

class _UserInfoScreenState extends State<UserInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;
  UserDetail? _user; // Biến chứa thông tin user

  // Các Controller để quản lý text trong ô nhập liệu
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  // 1. Hàm lấy dữ liệu từ API
  Future<void> _fetchUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Kiểm tra xem trong máy có lưu thông tin chưa
      if (prefs.containsKey('userProfile')) {
        final data = json.decode(prefs.getString('userProfile')!);
        // Load từ máy
        setState(() {
          _user = UserDetail(
            id: 1,
            email: data['email'],
            username: 'mor_2314',
            firstName: data['firstName'],
            lastName: data['lastName'],
            phone: data['phone'],
            city: '',
            street: '',
            number: '', // Giản lược địa chỉ cho demo
          );

          _firstNameController.text = data['firstName'];
          _lastNameController.text = data['lastName'];
          _emailController.text = data['email'];
          _phoneController.text = data['phone'];
          _addressController.text =
              data['address']; // Load địa chỉ từ field riêng
          _isLoading = false;
        });
        return;
      }

      // 2. Nếu chưa có trong máy thì mới gọi API
      final response = await Dio().get('https://fakestoreapi.com/users/1');
      if (response.statusCode == 200) {
        final userData = UserDetail.fromJson(response.data);
        setState(() {
          _user = userData;
          _isLoading = false;
          _firstNameController.text = userData.firstName;
          _lastNameController.text = userData.lastName;
          _emailController.text = userData.email;
          _phoneController.text = userData.phone;
          _addressController.text =
              '${userData.number}, ${userData.street}, ${userData.city}';
        });
      }
    } catch (e) {
      logger.e("Lỗi user", error: e);
      setState(() => _isLoading = false);
    }
  }

  // 2. Hàm xử lý Lưu (Mock)
  Future<void> _saveProfile() async {
    // Chuyển thành async
    if (!_formKey.currentState!.validate()) return;

    // Lưu vào SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final userData = {
      'firstName': _firstNameController.text,
      'lastName': _lastNameController.text,
      'email': _emailController.text,
      'phone': _phoneController.text,
      'address': _addressController.text,
    };

    await prefs.setString('userProfile', json.encode(userData));

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã lưu hồ sơ vào máy!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thông tin cá nhân")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _user == null
          ? const Center(child: Text("Không tải được thông tin"))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Avatar to ở giữa
                    Center(
                      child: Stack(
                        children: [
                          const CircleAvatar(
                            radius: 50,
                            backgroundImage: NetworkImage(
                              'https://i.pravatar.cc/300',
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.deepOrange,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Hàng: Họ và Tên
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            "Họ",
                            _firstNameController,
                            Icons.person,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            "Tên",
                            _lastNameController,
                            null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 15),

                    _buildTextField(
                      "Email",
                      _emailController,
                      Icons.email,
                      readOnly: true,
                    ), // Email thường không cho sửa
                    const SizedBox(height: 15),

                    _buildTextField(
                      "Số điện thoại",
                      _phoneController,
                      Icons.phone,
                      inputType: TextInputType.phone,
                    ),
                    const SizedBox(height: 15),

                    _buildTextField(
                      "Địa chỉ",
                      _addressController,
                      Icons.location_on,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 30),

                    // Nút Lưu
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        child: const Text(
                          "LƯU THAY ĐỔI",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // Widget con để vẽ ô nhập liệu cho gọn
  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData? icon, {
    bool readOnly = false,
    TextInputType inputType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: inputType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: readOnly ? Colors.grey[200] : Colors.white,
      ),
      validator: (value) => value!.isEmpty ? "Vui lòng nhập $label" : null,
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
