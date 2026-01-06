import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mini_mart_v2/screens/checkout_screen.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../constants.dart';
import '../providers/cart_provider.dart';
import '../widgets/empty_state.dart';

// --- 1. THÊM CÁC IMPORT CẦN THIẾT ---
import '../providers/user_provider.dart';
import '../providers/order_provider.dart';
import 'history_screen.dart'; // Import màn hình lịch sử để chuyển hướng sau khi mua
// ------------------------------------

class CartScreen extends StatefulWidget {
  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  Set<String> _selectedItemIds = {};
  bool _isInit = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isInit) {
      final cart = Provider.of<CartProvider>(context, listen: false);
      _selectedItemIds = cart.items.keys.toSet();
      _isInit = false;
    }
  }

  String formatCurrency(double price) {
    return price.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  double get selectedTotalAmount {
    final cart = Provider.of<CartProvider>(context, listen: false);
    double total = 0.0;
    cart.items.forEach((key, item) {
      if (_selectedItemIds.contains(key)) {
        total += item.price * item.quantity;
      }
    });
    return total;
  }

  // --- HÀM XỬ LÝ ĐẶT HÀNG ---
  void _placeOrder(CartProvider cart) {
    // 1. Lấy thông tin User và Order Provider
    final user = Provider.of<UserProvider>(context, listen: false);
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    // 2. Kiểm tra đăng nhập
    if (!user.isLoggedIn) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Bạn cần đăng nhập để đặt hàng!")));
      return;
    }

    // 3. Lọc ra danh sách tên sản phẩm ĐƯỢC CHỌN mua
    final selectedProducts = cart.items.entries
        .where((entry) => _selectedItemIds.contains(entry.key))
        .map((entry) => "${entry.value.title} (x${entry.value.quantity})")
        .toList();

    // 4. GỌI HÀM TẠO ĐƠN HÀNG
    orderProvider.addOrder(
      user.phone, // Số điện thoại người mua
      selectedProducts, // Danh sách món
      selectedTotalAmount, // Tổng tiền
    );

    // 5. Xóa những món đã mua khỏi giỏ hàng
    for (var id in _selectedItemIds) {
      cart.removeItem(id);
    }

    // Reset lại danh sách chọn
    setState(() {
      _selectedItemIds.clear();
    });

    // 6. Thông báo và chuyển hướng
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("🎉 Đặt hàng thành công!"),
        backgroundColor: Colors.green,
      ),
    );

    // Chuyển sang màn hình lịch sử để xem đơn vừa đặt
    // (Nếu bạn chưa có route, hãy đảm bảo import file history_screen.dart đúng chỗ)
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (ctx) => OrderHistoryScreen()));
  }
  // ---------------------------

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final cartItems = cart.items.values.toList();
    final cartKeys = cart.items.keys.toList();
    bool isAllSelected =
        cart.items.isNotEmpty && _selectedItemIds.length == cart.items.length;

    return Scaffold(
      backgroundColor: Color(0xFFF5F5FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Giỏ hàng',
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        actions: [
          if (cart.items.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() {
                  if (isAllSelected) {
                    _selectedItemIds.clear();
                  } else {
                    _selectedItemIds = cart.items.keys.toSet();
                  }
                });
              },
              child: Text(
                isAllSelected ? "Bỏ chọn" : "Chọn tất cả",
                style: TextStyle(
                  color: kPrimaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),

      body: cartItems.isEmpty
          ? EmptyState(
              title: "Giỏ hàng đang buồn hiu",
              message: "Chưa có món ngon nào được chọn.\nĐi chợ ngay thôi!",
              icon: Icons.shopping_bag_outlined,
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.all(16),
                    itemCount: cartItems.length,
                    separatorBuilder: (ctx, i) => SizedBox(height: 16),
                    itemBuilder: (ctx, i) {
                      final item = cartItems[i];
                      final productId = cartKeys[i];
                      final isSelected = _selectedItemIds.contains(productId);

                      return Dismissible(
                        key: Key(productId),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 20),
                          child: Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 30,
                          ),
                        ),
                        onDismissed: (direction) {
                          cart.removeItem(productId);
                          _selectedItemIds.remove(productId);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Đã xoá ${item.title} khỏi giỏ"),
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 15,
                                offset: Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Row(
                              children: [
                                // Checkbox
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (isSelected) {
                                        _selectedItemIds.remove(productId);
                                      } else {
                                        _selectedItemIds.add(productId);
                                      }
                                    });
                                  },
                                  child: Container(
                                    margin: EdgeInsets.only(right: 12),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? kPrimaryColor
                                          : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected
                                            ? kPrimaryColor
                                            : Colors.grey[300]!,
                                        width: 2,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2.0),
                                      child: isSelected
                                          ? Icon(
                                              Icons.check,
                                              size: 14,
                                              color: Colors.white,
                                            )
                                          : SizedBox(width: 14, height: 14),
                                    ),
                                  ),
                                ),

                                // Ảnh
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: CachedNetworkImage(
                                    imageUrl: item.image,
                                    width: 85,
                                    height: 85,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(width: 15),

                                // Thông tin
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          height: 1.2,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "${formatCurrency(item.price)}đ",
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            "${formatCurrency(item.price * 1.2)}đ",
                                            style: TextStyle(
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              color: Colors.grey[400],
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 10),

                                      // Bộ đếm
                                      Row(
                                        children: [
                                          _buildIconBtn(Icons.remove, () {
                                            cart.removeSingleItem(productId);
                                            if (item.quantity == 1)
                                              _selectedItemIds.remove(
                                                productId,
                                              );
                                          }),
                                          Container(
                                            constraints: BoxConstraints(
                                              minWidth: 35,
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              "${item.quantity}",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          _buildIconBtn(Icons.add, () {
                                            cart.addItem(
                                              productId,
                                              item.title,
                                              item.price,
                                              item.image,
                                            );
                                          }),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Bar
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(25),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 20,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ... Phần mã giảm giá giữ nguyên ...
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 15, 20, 5),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 15),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.confirmation_number_outlined,
                                  color: Colors.orange,
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: "Nhập mã giảm giá",
                                      border: InputBorder.none,
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {},
                                  child: Text(
                                    "Áp dụng",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        Divider(height: 25, thickness: 0.5),

                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Tổng thanh toán",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "${formatCurrency(selectedTotalAmount)}đ",
                                    style: TextStyle(
                                      color: kPrimaryColor,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      fontFamily:
                                          GoogleFonts.poppins().fontFamily,
                                    ),
                                  ),
                                ],
                              ),

                              // --- SỬA NÚT MUA HÀNG TẠI ĐÂY ---
                              ElevatedButton(
                                onPressed: selectedTotalAmount > 0
                                    ? () {
                                        // 1. Lọc ra danh sách các item ĐƯỢC CHỌN từ giỏ hàng
                                        // Dùng cart.items.entries để lấy cả ID (key) và thông tin (value)
                                        final selectedEntries = cart
                                            .items
                                            .entries
                                            .where(
                                              (entry) => _selectedItemIds
                                                  .contains(entry.key),
                                            )
                                            .toList();

                                        // 2. Chuyển sang CheckoutScreen và MANG THEO DỮ LIỆU
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => CheckoutScreen(
                                              selectedItems:
                                                  selectedEntries, // Truyền danh sách món
                                              totalAmount:
                                                  selectedTotalAmount, // Truyền tổng tiền
                                            ),
                                          ),
                                        );
                                      }
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimaryColor,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 40,
                                    vertical: 15,
                                  ),
                                  elevation: 5,
                                  shadowColor: kPrimaryColor.withOpacity(0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  "Mua Hàng (${_selectedItemIds.length})",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              // --------------------------------
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildIconBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Icon(icon, size: 16, color: Colors.black54),
      ),
    );
  }
}
