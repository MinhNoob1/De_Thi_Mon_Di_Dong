import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../models/product.dart';
import '../utils/logger_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _items = []; // Danh sách dùng để hiển thị lên UI
  List<Product> _originalItems = []; // Danh sách gốc lưu giữ toàn bộ dữ liệu từ API
  List<String> _categories = [];
  final Dio _dio = Dio();

  List<Product> get items => [..._items];
  List<String> get categories => [..._categories];

  Future<void> fetchCategories() async {
    try {
      final response = await _dio.get('https://fakestoreapi.com/products/categories');
      if (response.statusCode == 200) {
        _categories = List<String>.from(response.data);
        notifyListeners();
      }
    } catch (e) {
      logger.e("Lỗi lấy danh mục:", error: e);
    }
  }

  Future<void> fetchProducts([String? category]) async {
    try {
      String url = 'https://fakestoreapi.com/products';
      if (category != null && category != 'All') {
        url = 'https://fakestoreapi.com/products/category/$category';
      }

      final response = await _dio.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        final loadedProducts = data.map((json) => Product.fromJson(json)).toList();
        
        // Cập nhật cả 2 danh sách
        _originalItems = loadedProducts;
        _items = [..._originalItems]; 
        
        notifyListeners();
      }
    } catch (e) {
      ("Lỗi tải sản phẩm: $e");
      rethrow;
    }
  }

  // --- HÀM TÌM KIẾM MỚI ---
  void search(String query) {
    if (query.isEmpty) {
      // Nếu ô tìm kiếm rỗng -> Trả lại toàn bộ danh sách gốc
      _items = [..._originalItems];
    } else {
      // Lọc danh sách gốc xem tên sản phẩm có chứa từ khóa không (không phân biệt hoa thường)
      _items = _originalItems.where((prod) => 
        prod.title.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
    notifyListeners(); // Báo UI vẽ lại
  }
}