import 'package:flutter/material.dart';
import '../models/cart_item.dart';

class CartProvider with ChangeNotifier {
  // Key là productID, Value là CartItem
  Map<String, CartItem> _items = {};

  Map<String, CartItem> get items {
    return {..._items};
  }

  // Đếm tổng số lượng sản phẩm để hiện lên badge (icon đỏ nhỏ)
  int get itemCount {
    return _items.length;
  }

  // Tính tổng tiền
  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  // Thêm vào giỏ
  void addItem(String productId, double price, String title, String imageUrl) {
    if (_items.containsKey(productId)) {
      // Nếu đã có -> Tăng số lượng
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          title: existingCartItem.title,
          price: existingCartItem.price,
          imageUrl: existingCartItem.imageUrl,
          quantity: existingCartItem.quantity + 1,
        ),
      );
    } else {
      // Nếu chưa có -> Thêm mới
      _items.putIfAbsent(
        productId,
        () => CartItem(
          id: DateTime.now().toString(),
          title: title,
          price: price,
          imageUrl: imageUrl,
          quantity: 1,
        ),
      );
    }
    notifyListeners(); // Báo cho UI cập nhật ngay lập tức
  }

  // Giảm 1 đơn vị số lượng
void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }
    
    if (_items[productId]!.quantity > 1) {
      // Nếu số lượng > 1 thì trừ đi 1
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          title: existingCartItem.title,
          price: existingCartItem.price,
          imageUrl: existingCartItem.imageUrl,
          quantity: existingCartItem.quantity - 1,
        ),
      );
    } else {
      // Nếu số lượng là 1 thì xóa luôn khỏi giỏ
      _items.remove(productId);
    }
    notifyListeners();
  }

  // Xóa một item
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Xóa giỏ hàng (khi đặt hàng xong)
  void clear() {
    _items = {};
    notifyListeners();
  }
}