import 'package:de_thi/screens/profile/user_info_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../providers/auth_provider.dart';
import '../order/orders_screen.dart';
import '../notification/notification_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Lấy thông tin user từ Provider
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. HEADER (Avatar + Tên)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, bottom: 20),
              decoration: BoxDecoration(
                color: Colors.deepOrange,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepOrange.withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Avatar
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: const CircleAvatar(
                      radius: 50,
                      // Avatar cũng cần cache
                      backgroundImage: CachedNetworkImageProvider(
                        'https://i.pravatar.cc/300',
                      ),
                    ),
                  ),
                  // Tên người dùng
                  Text(
                    auth.username.toUpperCase(), // Hiện tên lấy từ AuthProvider
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Text(
                    "Thành viên Vàng",
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 2. MENU CHỨC NĂNG
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  // Mục Đơn hàng
                  _buildProfileItem(
                    icon: Icons.shopping_bag_outlined,
                    text: "Đơn hàng của tôi",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const OrdersScreen()),
                      );
                    },
                  ),
                  // Mục Thông báo
                  _buildProfileItem(
                    icon: Icons.notifications_outlined,
                    text: "Thông báo",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NotificationScreen(),
                        ),
                      );
                    },
                  ),

                  // Mục Thông tin cá nhân (Demo)
                  _buildProfileItem(
                    icon: Icons.person_outline,
                    text: "Thông tin cá nhân",
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const UserInfoScreen(),
                        ),
                      );
                    },
                  ),

                  // Mục Địa chỉ (Demo)
                  _buildProfileItem(
                    icon: Icons.location_on_outlined,
                    text: "Sổ địa chỉ",
                    onTap: () {},
                  ),

                  // Mục Cài đặt (Demo)
                  _buildProfileItem(
                    icon: Icons.settings_outlined,
                    text: "Cài đặt",
                    onTap: () {},
                  ),

                  const SizedBox(height: 20),

                  // Nút Đăng xuất
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Hiện hộp thoại xác nhận trước khi thoát
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Đăng xuất"),
                            content: const Text(
                              "Bạn có chắc chắn muốn đăng xuất?",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Hủy"),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  auth.logout();
                                },
                                child: const Text(
                                  "Đồng ý",
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[50], // Nền đỏ nhạt
                        foregroundColor: Colors.red, // Chữ đỏ
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout),
                          SizedBox(width: 10),
                          Text(
                            "Đăng xuất",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget con để vẽ từng dòng menu cho gọn code
  Widget _buildProfileItem({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.05),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.deepOrange.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.deepOrange),
        ),
        title: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
