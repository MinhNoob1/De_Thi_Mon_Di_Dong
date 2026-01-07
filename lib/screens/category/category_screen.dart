import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/product_provider.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  
  // Hàm này giúp chọn Icon và Màu sắc dựa trên tên danh mục API trả về
  Map<String, dynamic> _getCategoryStyle(String category) {
    switch (category) {
      case 'electronics':
        return {
          'icon': Icons.devices,
          'color': Colors.blue,
          'label': 'Điện tử'
        };
      case 'jewelery':
        return {
          'icon': Icons.diamond,
          'color': Colors.purple,
          'label': 'Trang sức'
        };
      case "men's clothing":
        return {
          'icon': Icons.man,
          'color': Colors.green,
          'label': 'Thời trang Nam'
        };
      case "women's clothing":
        return {
          'icon': Icons.woman,
          'color': Colors.pink,
          'label': 'Thời trang Nữ'
        };
      default:
        return {
          'icon': Icons.category,
          'color': Colors.orange,
          'label': category.toUpperCase()
        };
    }
  }

  @override
  void initState() {
    super.initState();
    // Gọi API lấy danh mục nếu chưa có
    final provider = Provider.of<ProductProvider>(context, listen: false);
    if (provider.categories.isEmpty) {
      provider.fetchCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<ProductProvider>(context).categories;

    return Scaffold(
      appBar: AppBar(title: const Text("Danh mục sản phẩm")),
      body: categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 cột
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.1, // Hình hơi vuông
              ),
              itemCount: categories.length,
              itemBuilder: (ctx, i) {
                final catName = categories[i];
                final style = _getCategoryStyle(catName);

                return GestureDetector(
                  onTap: () {
                    // Khi bấm vào thì chuyển về Home nhưng lọc theo danh mục này
                    // Vì Home đang dùng chung Logic, cách đơn giản nhất là 
                    // thông báo cho User biết (hoặc bạn có thể viết 1 màn hình lọc riêng)
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Bạn chọn: ${style['label']}")),
                    );
                    
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: style['color'].withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        )
                      ],
                      border: Border.all(
                        color: style['color'].withOpacity(0.2), 
                        width: 1
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Vòng tròn nền Icon
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: style['color'].withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            style['icon'],
                            size: 40,
                            color: style['color'],
                          ),
                        ),
                        const SizedBox(height: 15),
                        Text(
                          style['label'],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: style['color'],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}