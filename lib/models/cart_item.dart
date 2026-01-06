class CartItem {
  final String id; // ✅ ĐỔI SANG STRING
  final String title;
  final double price;
  final String image;
  final int quantity;

  CartItem({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.quantity = 1,
  });
}
