import 'dart:convert'; // Để mã hóa JSON
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // Để lưu vào máy
import '../models/cart_item.dart';
import '../models/order_item.dart';

class OrderProvider with ChangeNotifier {
  List<OrderItem> _orders = [];

  List<OrderItem> get orders {
    return [..._orders];
  }

  // 1. HÀM LOAD ĐƠN HÀNG TỪ MÁY (Gọi khi mở app)
  Future<void> fetchAndSetOrders() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('orderData')) return;

    // Lấy chuỗi JSON ra
    final extractedData = json.decode(prefs.getString('orderData')!) as List<dynamic>;
    
    final List<OrderItem> loadedOrders = [];
    for (var orderJson in extractedData) {
      loadedOrders.add(OrderItem(
        id: orderJson['id'],
        amount: orderJson['amount'],
        dateTime: DateTime.parse(orderJson['dateTime']),
        name: orderJson['name'],
        phone: orderJson['phone'],
        address: orderJson['address'],
        status: orderJson['status'],
        // Cần map lại danh sách sản phẩm trong đơn hàng
        products: (orderJson['products'] as List<dynamic>).map((item) {
          return CartItem(
            id: item['id'],
            title: item['title'],
            quantity: item['quantity'],
            price: item['price'],
            imageUrl: item['imageUrl'],
          );
        }).toList(),
      ));
    }
    _orders = loadedOrders;
    notifyListeners();
  }

  // 2. HÀM THÊM ĐƠN VÀ LƯU LUÔN
  Future<void> addOrder(List<CartItem> cartProducts, double total, String name, String phone, String address) async {
    final newOrder = OrderItem(
      id: 'OD${DateTime.now().millisecondsSinceEpoch}',
      amount: total,
      products: cartProducts,
      dateTime: DateTime.now(),
      name: name,
      phone: phone,
      address: address,
      status: 'Đang xử lý',
    );
    
    _orders.insert(0, newOrder);
    notifyListeners();
    
    // Gọi hàm lưu ngay lập tức
    _saveToStorage();
  }

  // 3. HÀM LƯU XUỐNG MÁY
  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Biến đổi Object thành JSON để lưu
    final data = _orders.map((ord) => {
      'id': ord.id,
      'amount': ord.amount,
      'dateTime': ord.dateTime.toIso8601String(),
      'name': ord.name,
      'phone': ord.phone,
      'address': ord.address,
      'status': ord.status,
      'products': ord.products.map((cp) => {
        'id': cp.id,
        'title': cp.title,
        'quantity': cp.quantity,
        'price': cp.price,
        'imageUrl': cp.imageUrl,
      }).toList(),
    }).toList();

    prefs.setString('orderData', json.encode(data));
  }
}