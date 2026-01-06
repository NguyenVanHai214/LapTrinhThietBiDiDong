import 'package:flutter/material.dart';

// --- 1. MODEL CART ITEM (Để ngay đây cho gọn, không cần file riêng) ---
class CartItem {
  final String id;
  final String title;
  final int quantity;
  final double price;
  final String image;

  CartItem({
    required this.id,
    required this.title,
    required this.quantity,
    required this.price,
    required this.image,
  });
}

// --- 2. PROVIDER QUẢN LÝ GIỎ HÀNG ---
class CartProvider with ChangeNotifier {
  // Map lưu trữ: Key là ID sản phẩm -> Value là thông tin chi tiết
  Map<String, CartItem> _items = {};

  // Getter lấy danh sách items
  Map<String, CartItem> get items {
    return {..._items};
  }

  // Đếm tổng số lượng sản phẩm (để hiện badge đỏ trên icon giỏ hàng)
  int get itemCount {
    return _items.length;
  }

  // Tính tổng tiền thanh toán
  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.price * cartItem.quantity;
    });
    return total;
  }

  // --- HÀM QUAN TRỌNG: THÊM VÀO GIỎ (Hỗ trợ số lượng tuỳ chọn) ---
  void addItem(
    String productId,
    String title,
    double price,
    String image, {
    int quantity = 1, // Mặc định là 1 nếu không truyền
  }) {
    if (_items.containsKey(productId)) {
      // TRƯỜNG HỢP 1: Sản phẩm đã có trong giỏ -> Cộng thêm số lượng mới
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          title: existingCartItem.title,
          price: existingCartItem.price,
          image: existingCartItem.image,
          quantity: existingCartItem.quantity + quantity, // Cộng dồn số lượng
        ),
      );
    } else {
      // TRƯỜNG HỢP 2: Sản phẩm chưa có -> Thêm mới
      _items.putIfAbsent(
        productId,
        () => CartItem(
          id: productId, // Dùng ID sản phẩm làm ID item luôn
          title: title,
          price: price,
          image: image,
          quantity: quantity,
        ),
      );
    }
    notifyListeners(); // Báo cập nhật UI
  }

  // Giảm 1 đơn vị (Dùng cho nút - trong giỏ hàng)
  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }
    if (_items[productId]!.quantity > 1) {
      // Nếu > 1 thì trừ đi 1
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          title: existingCartItem.title,
          price: existingCartItem.price,
          image: existingCartItem.image,
          quantity: existingCartItem.quantity - 1,
        ),
      );
    } else {
      // Nếu còn 1 thì xoá luôn
      _items.remove(productId);
    }
    notifyListeners();
  }

  // Xoá hẳn sản phẩm khỏi giỏ (Nút thùng rác)
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  // Xoá sạch giỏ hàng (Sau khi thanh toán xong)
  void clear() {
    _items = {};
    notifyListeners();
  }
}
