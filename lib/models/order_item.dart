import 'cart_item.dart';

class OrderItem {
  final String id;
  final double amount;
  final List<CartItem> products;
  final DateTime dateTime;
  final String name;
  final String phone;
  final String address;
  final String status; // Ví dụ: "Đang xử lý", "Đang giao", "Hoàn thành"

  OrderItem({
    required this.id,
    required this.amount,
    required this.products,
    required this.dateTime,
    this.name = '',
    this.phone = '',
    this.address = '',
    this.status = 'Đang xử lý', // Mặc định khi mới tạo
  });
}