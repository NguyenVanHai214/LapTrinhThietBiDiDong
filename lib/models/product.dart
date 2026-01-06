class Product {
  final String id;
  final String title;
  final double price;
  final String description;
  final String image;
  final String category;
  final int sold;
  final double ratingRate;
  final int ratingCount;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.image,
    required this.category,
    required this.sold,
    required this.ratingRate,
    required this.ratingCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '', // 🔥 BẮT BUỘC KHÔNG NULL
      title: json['title'] ?? '',
      price: (json['price'] as num).toDouble(),
      description: json['description'] ?? '',
      image: json['image'] ?? '',
      category: json['category'] ?? 'khac',
      sold: json['sold'] ?? 0,
      ratingRate: (json['rating_rate'] as num?)?.toDouble() ?? 0,
      ratingCount: json['rating_count'] ?? 0,
    );
  }
}
