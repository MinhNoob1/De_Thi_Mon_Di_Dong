import 'dart:convert'; // 1. Để dùng json.encode/decode
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 2. Để lưu xuống máy
import '../models/product.dart';
import '../utils/logger_service.dart'; // Để in log kiểm tra

class WishlistProvider with ChangeNotifier {
  Map<String, Product> _items = {};

  List<Product> get items => _items.values.toList();

  bool isFavorite(String id) {
    return _items.containsKey(id);
  }

  // --- HÀM 1: Load danh sách từ máy khi mở App ---
  Future<void> fetchAndSetWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey('wishlistData')) {
        return;
      }

      // Lấy chuỗi JSON từ bộ nhớ
      final extractedData = json.decode(prefs.getString('wishlistData')!) as Map<String, dynamic>;
      
      final Map<String, Product> loadedItems = {};

      extractedData.forEach((prodId, prodData) {
        // Tái tạo lại đối tượng Product từ dữ liệu đã lưu
        loadedItems[prodId] = Product(
          id: prodData['id'],
          title: prodData['title'],
          description: prodData['description'],
          price: (prodData['price'] as num).toDouble(),
          imageUrl: prodData['imageUrl'],
          rating: (prodData['rating'] as num).toDouble(),
        );
      });

      _items = loadedItems;
      notifyListeners();
      
      logger.i("Đã tải ${_items.length} sản phẩm yêu thích từ bộ nhớ.");
    } catch (error) {
      logger.e("Lỗi tải Wishlist", error: error);
    }
  }

  // --- HÀM 2: Lưu danh sách xuống máy ---
  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Chuyển Map<String, Product> thành Map<String, Map<String, dynamic>> để encode được
      final dataToSave = _items.map((key, product) {
        return MapEntry(key, {
          'id': product.id,
          'title': product.title,
          'description': product.description,
          'price': product.price,
          'imageUrl': product.imageUrl,
          'rating': product.rating,
        });
      });

      // Lưu đè key 'wishlistData'
      await prefs.setString('wishlistData', json.encode(dataToSave));
    } catch (error) {
      logger.e("Lỗi lưu Wishlist", error: error);
    }
  }

  // --- HÀM 3: Toggle (Thêm/Xóa) và gọi hàm Lưu ---
  Future<void> toggleFavorite(Product product) async {
    if (_items.containsKey(product.id)) {
      _items.remove(product.id);
    } else {
      _items.putIfAbsent(product.id, () => product);
    }
    
    notifyListeners();
    
    // Gọi hàm lưu ngay sau khi thay đổi danh sách
    _saveToStorage(); 
  }
}