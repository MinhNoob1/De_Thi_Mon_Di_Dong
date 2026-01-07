import 'package:de_thi/providers/order_provider.dart';
import 'package:de_thi/utils/logger_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/cart_provider.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>(); // Key để quản lý Form
  var _isLoading = false; // Trạng thái loading

  // Biến lưu dữ liệu người dùng nhập
  String _name = '';
  String _phone = '';
  String _address = '';

  // Hàm xử lý đặt hàng
  Future<void> _submitOrder(CartProvider cart) async {
    // 1. Kiểm tra validation (các trường có hợp lệ không?)
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // 2. Lưu form
    _formKey.currentState!.save();

    logger.i(
      "Thông tin đặt hàng:\n"
      "Tên: $_name\n"
      "SĐT: $_phone\n"
      "ĐC: $_address\n"
      "Tổng tiền: ${cart.totalAmount}",
    );

    setState(() {
      _isLoading = true;
    });

    // 3. Giả lập gửi API (delay 2 giây)
    await Future.delayed(const Duration(seconds: 2));

    // 4. Xử lý sau khi thành công
    if (!mounted) return;

    // Lưu đơn hàng vào OrderProvider (TRUYỀN ĐỦ THAM SỐ)
    Provider.of<OrderProvider>(context, listen: false).addOrder(
      cart.items.values.toList(),
      cart.totalAmount,
      _name, // <--- Thêm tên
      _phone, // <--- Thêm sđt
      _address, // <--- Thêm địa chỉ
    );

    // Xóa giỏ hàng
    cart.clear();

    setState(() {
      _isLoading = false;
    });

    // Hiện thông báo thành công
    showDialog(
      context: context,
      barrierDismissible: false, // Bắt buộc bấm nút để đóng
      builder: (ctx) => AlertDialog(
        title: const Text('Thành công!'),
        content: const Text(
          'Cảm ơn bạn đã đặt hàng. Đơn hàng đang được xử lý.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              // Sửa MyApp() thành MainScaffold()
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: const Text('Về trang chủ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text("Thông tin giao hàng")),
      body: SingleChildScrollView(
        // Cho phép cuộn khi bàn phím hiện lên
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tổng kết đơn hàng
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Tổng thanh toán:",
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      '${cart.totalAmount.toStringAsFixed(0)} đ',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Thông tin người nhận",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Input: Họ tên
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Họ và tên',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                textInputAction:
                    TextInputAction.next, // Nút Enter chuyển xuống dưới
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập họ tên';
                  }
                  return null;
                },
                onSaved: (value) => _name = value!,
              ),
              const SizedBox(height: 15),

              // Input: Số điện thoại
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Số điện thoại',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập số điện thoại';
                  }
                  if (value.length < 10) {
                    return 'Số điện thoại không hợp lệ';
                  }
                  return null;
                },
                onSaved: (value) => _phone = value!,
              ),
              const SizedBox(height: 15),

              // Input: Địa chỉ
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Địa chỉ giao hàng',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                maxLines: 3, // Cho phép nhập nhiều dòng
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Vui lòng nhập địa chỉ';
                  }
                  return null;
                },
                onSaved: (value) => _address = value!,
              ),
              const SizedBox(height: 30),

              // Nút Xác nhận
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : () => _submitOrder(cart),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "XÁC NHẬN ĐẶT HÀNG",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
