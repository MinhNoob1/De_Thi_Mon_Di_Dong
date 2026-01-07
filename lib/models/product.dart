class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final double rating;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.rating = 0.0,
  });

  // --- THÊM HÀM NÀY ---
  // Hàm factory để chuyển đổi từ JSON (API) sang Object Dart
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(), // API trả về int, ta ép kiểu sang String
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      // Dùng (as num).toDouble() để an toàn cho cả int và double
      price: (json['price'] as num).toDouble(), 
      imageUrl: json['image'] ?? '',
      // Rating trong FakeStoreAPI là object: {rate: 3.9, count: 120}
      rating: json['rating'] != null 
          ? (json['rating']['rate'] as num).toDouble() 
          : 0.0,
    );
  }
}
