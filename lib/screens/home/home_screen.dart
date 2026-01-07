import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../../providers/product_provider.dart';
import 'components/product_item.dart';
import '../notification/notification_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future _productsFuture;
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();
  // 2. Tạo Key để quản lý Scaffold
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Danh sách ảnh banner
  final List<String> _bannerImages = [
    'assets/images/banner/jack_bo_con.jpg',
    'assets/images/banner/skibidi-toilet-1.jpg',
    'assets/images/banner/villager.jpg',
  ];

  Map<String, dynamic> _getCategoryStyle(String category) {
    switch (category) {
      case 'electronics':
        return {'icon': Icons.devices, 'color': Colors.blue};
      case 'jewelery':
        return {'icon': Icons.diamond, 'color': Colors.purple};
      case "men's clothing":
        return {'icon': Icons.man, 'color': Colors.green};
      case "women's clothing":
        return {'icon': Icons.woman, 'color': Colors.pink};
      case 'All':
        return {'icon': Icons.apps, 'color': Colors.deepOrange};
      default:
        return {'icon': Icons.category, 'color': Colors.orange};
    }
  }

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<ProductProvider>(context, listen: false);
    if (provider.categories.isEmpty) {
      provider.fetchCategories();
    }
    _productsFuture = provider.fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
      _searchController.clear();
      Provider.of<ProductProvider>(context, listen: false).search('');
      _productsFuture = Provider.of<ProductProvider>(
        context,
        listen: false,
      ).fetchProducts(category);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Lấy màu nền của Scaffold để làm nền cho phần ghim
    final backgroundColor = Theme.of(context).scaffoldBackgroundColor;

return Scaffold(
      key: _scaffoldKey, // 3. Gán Key vào Scaffold
      appBar: AppBar(
        title: const Text('Shop App'),
        actions: [
          // 4. Sửa nút thông báo
          IconButton(
            onPressed: () {
              // Mở Drawer bên phải
              _scaffoldKey.currentState!.openEndDrawer();
            },
            icon: Stack(
              children: [
                const Icon(Icons.notifications_none),
                // Chấm đỏ báo hiệu có tin mới
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    constraints: const BoxConstraints(minWidth: 6, minHeight: 6),
                  ),
                )
              ],
            ),
          ),
        ],
      ),

      // 5. Thêm endDrawer (Drawer trượt từ phải sang)
      endDrawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.85, // Chiếm 85% màn hình
        child: Column(
          children: [
            // Header của Drawer
            Container(
              height: 100,
              padding: const EdgeInsets.only(top: 40, left: 20, bottom: 10),
              width: double.infinity,
              color: Colors.deepOrange,
              child: const Row(
                children: [
                  Icon(Icons.notifications, color: Colors.white),
                  SizedBox(width: 10),
                  Text(
                    "Thông báo mới",
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            // Danh sách thông báo
            const Expanded(
              child: NotificationList(isDrawer: true),
            ),
            // Nút "Đánh dấu tất cả đã đọc" ở dưới cùng
            TextButton(
              onPressed: () {},
              child: const Text("Đánh dấu tất cả đã đọc"),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),

      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // 1. BANNER (Sẽ trôi đi khi cuộn)
            if (_bannerImages.isNotEmpty) SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.only(top: 10),
                  child: CarouselSlider(
                    options: CarouselOptions(
                      height: 150.0,
                      autoPlay: true,
                      enlargeCenterPage: true,
                      aspectRatio: 16 / 9,
                      viewportFraction: 0.9,
                      autoPlayInterval: const Duration(seconds: 4),
                    ),
                    items: _bannerImages.map((imagePath) {
                      return Builder(
                        builder: (BuildContext context) {
                          return Container(
                            width: MediaQuery.of(context).size.width,
                            margin: const EdgeInsets.symmetric(horizontal: 5.0),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                              image: DecorationImage(
                                image: AssetImage(imagePath),
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
              ),

            // 2. SEARCH & CATEGORY (Sẽ GHIM lại khi chạm đỉnh)
            SliverPersistentHeader(
              pinned: true, // <--- QUAN TRỌNG: Giữ header lại
              delegate: _StickyHeaderDelegate(
                minHeight: 145.0, // Chiều cao tối thiểu (Search + Category)
                maxHeight: 145.0, // Chiều cao tối đa
                child: Container(
                  color: backgroundColor, // Đặt màu nền để che nội dung trôi bên dưới
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // Thanh tìm kiếm
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            Provider.of<ProductProvider>(context, listen: false).search(value);
                          },
                          decoration: InputDecoration(
                            hintText: 'Tìm kiếm sản phẩm...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      Provider.of<ProductProvider>(context, listen: false).search('');
                                      setState(() {});
                                    },
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          ),
                        ),
                      ),

                      // Danh mục
                      SizedBox(
                        height: 50,
                        child: Consumer<ProductProvider>(
                          builder: (context, provider, _) {
                            final categories = ['All', ...provider.categories];
                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: categories.length,
                              itemBuilder: (ctx, i) {
                                final cat = categories[i];
                                final isSelected = _selectedCategory == cat;
                                final style = _getCategoryStyle(cat);
                                final Color themeColor = style['color'];
                                final IconData iconData = style['icon'];

                                return GestureDetector(
                                  onTap: () => _onCategorySelected(cat),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    margin: const EdgeInsets.only(right: 10),
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isSelected ? themeColor : Colors.white,
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: isSelected ? themeColor : Colors.grey.shade300,
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        if (isSelected)
                                          BoxShadow(
                                            color: themeColor.withValues(alpha: 0.4),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          iconData,
                                          size: 18,
                                          color: isSelected ? Colors.white : themeColor,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          cat == 'All' ? 'Tất cả' : cat.toUpperCase(),
                                          style: TextStyle(
                                            color: isSelected ? Colors.white : Colors.black87,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ),

            // 3. LƯỚI SẢN PHẨM (Cuộn bên dưới)
            FutureBuilder(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(50),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                } else if (snapshot.error != null) {
                  return SliverToBoxAdapter(
                    child: Center(child: Text("Lỗi: ${snapshot.error}")),
                  );
                } else {
                  return Consumer<ProductProvider>(
                    builder: (ctx, productProvider, _) {
                      if (productProvider.items.isEmpty) {
                        return const SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(top: 50),
                            child: Column(
                              children: [
                                Icon(Icons.search_off, size: 50, color: Colors.grey),
                                SizedBox(height: 10),
                                Text("Không tìm thấy sản phẩm nào!"),
                              ],
                            ),
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        sliver: SliverGrid(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.7,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return ProductItem(product: productProvider.items[index]);
                            },
                            childCount: productProvider.items.length,
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          
          ],
        ),
      ),
    );
  }
}

// --- Class Delegate để xử lý việc Ghim Header ---
class _StickyHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double minHeight;
  final double maxHeight;

  _StickyHeaderDelegate({
    required this.child,
    required this.minHeight,
    required this.maxHeight,
  });

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return SizedBox.expand(child: child);
  }

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  bool shouldRebuild(_StickyHeaderDelegate oldDelegate) {
    return maxHeight != oldDelegate.maxHeight ||
        minHeight != oldDelegate.minHeight ||
        child != oldDelegate.child;
  }
}