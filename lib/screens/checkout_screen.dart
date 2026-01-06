import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

// Đảm bảo import đúng đường dẫn các file của bạn
import '../constants.dart';
import '../providers/cart_provider.dart';
import '../providers/user_provider.dart';
import '../providers/order_provider.dart'; // Cần cái này để lưu lịch sử
import 'success_screen.dart'; // Hoặc HistoryScreen tùy bạn

class CheckoutScreen extends StatefulWidget {
  // --- THÊM PHẦN NÀY ĐỂ NHẬN DỮ LIỆU TỪ CART ---
  final List<MapEntry<String, CartItem>> selectedItems;
  final double totalAmount;

  const CheckoutScreen({
    Key? key,
    required this.selectedItems,
    required this.totalAmount,
  }) : super(key: key);
  // ---------------------------------------------

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // 1: COD, 2: QR
  int _selectedPaymentMethod = 1;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<UserProvider>(context, listen: false);
    // Điền sẵn thông tin nếu có
    if (user.phone.isNotEmpty) {
      _nameController.text = user.name; // Hoặc user.name nếu có
      _phoneController.text = user.phone;
      _addressController.text = user.address; // Hoặc user.address nếu có
    }

    _controller = AnimationController(
      duration: Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutQuad));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String _formatPrice(double price) {
    if (price == 0) return "0";
    return price.toInt().toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);

    // SỬ DỤNG DỮ LIỆU ĐƯỢC TRUYỀN QUA (thay vì lấy toàn bộ cart)
    final double subtotal = widget.totalAmount;
    final double shippingFee = 0;
    final double finalTotal = subtotal + shippingFee;

    return Scaffold(
      backgroundColor: Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Thanh toán",
          style: GoogleFonts.poppins(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),

      // BOTTOM BAR
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: Offset(0, -5),
            ),
          ],
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Tổng thanh toán",
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                    SizedBox(height: 2),
                    Text(
                      "${_formatPrice(finalTotal)}đ",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: kPrimaryColor,
                        fontFamily: GoogleFonts.poppins().fontFamily,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    if (_selectedPaymentMethod == 1) {
                      _processOrder(cart); // Xử lý COD
                    } else {
                      _showQRDialog(context, cart); // Xử lý QR
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Vui lòng kiểm tra lại thông tin giao hàng",
                        ),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        margin: EdgeInsets.all(20),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 5,
                  shadowColor: kPrimaryColor.withOpacity(0.4),
                ),
                child: Text(
                  "ĐẶT HÀNG",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- 1. GIAO HÀNG ---
                  _buildSectionTitle(
                    "Thông tin giao hàng",
                    Icons.fmd_good_outlined,
                  ),
                  SizedBox(height: 15),
                  _buildModernInput(
                    "Họ và tên",
                    Icons.person_outline_rounded,
                    _nameController,
                    "Vui lòng nhập họ tên",
                  ),
                  SizedBox(height: 12),
                  _buildModernInput(
                    "Số điện thoại",
                    Icons.phone_outlined,
                    _phoneController,
                    "SĐT là bắt buộc",
                    isNumber: true,
                  ),
                  SizedBox(height: 12),
                  _buildModernInput(
                    "Địa chỉ nhận hàng",
                    Icons.home_outlined,
                    _addressController,
                    "Địa chỉ không được để trống",
                  ),

                  SizedBox(height: 30),

                  // --- 2. CHI TIẾT ĐƠN HÀNG ---
                  _buildSectionTitle(
                    "Chi tiết đơn hàng (${widget.selectedItems.length} món)",
                    Icons.receipt_long_rounded,
                  ),
                  SizedBox(height: 15),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: _boxDecoration(),
                    child: Column(
                      children: [
                        // Hiển thị danh sách món ăn rút gọn
                        ...widget.selectedItems
                            .map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 8.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        "${e.value.title} x${e.value.quantity}",
                                        style: TextStyle(fontSize: 14),
                                      ),
                                    ),
                                    Text(
                                      "${_formatPrice(e.value.price * e.value.quantity)}đ",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                        Divider(height: 20),
                        _buildSummaryRow("Tiền hàng", subtotal),
                        SizedBox(height: 12),
                        _buildSummaryRow(
                          "Phí vận chuyển",
                          shippingFee,
                          isFree: true,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          child: Divider(height: 1, color: Colors.grey[200]),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Tổng cộng",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              "${_formatPrice(finalTotal)}đ",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: kPrimaryColor,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),

                  // --- 3. PHƯƠNG THỨC THANH TOÁN ---
                  _buildSectionTitle(
                    "Phương thức thanh toán",
                    Icons.account_balance_wallet_outlined,
                  ),
                  SizedBox(height: 15),
                  _buildAnimatedPaymentCard(
                    value: 1,
                    title: "Thanh toán khi nhận hàng (COD)",
                    icon: Icons.local_shipping_outlined,
                    color: Colors.orange,
                  ),
                  SizedBox(height: 12),
                  _buildAnimatedPaymentCard(
                    value: 2,
                    title: "Chuyển khoản Ngân hàng (QR)",
                    icon: Icons.qr_code_2_rounded,
                    color: Colors.blue,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- LOGIC XỬ LÝ QUAN TRỌNG ĐÃ ĐƯỢC SỬA ---
  void _processOrder(CartProvider cart) {
    // 1. Lấy Provider
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);

    // 2. Chuẩn bị dữ liệu tên sản phẩm
    final productNames = widget.selectedItems
        .map((e) => "${e.value.title} (x${e.value.quantity})")
        .toList();

    // 3. LƯU VÀO LỊCH SỬ (QUAN TRỌNG)
    orderProvider.addOrder(
      _phoneController.text, // Lấy số điện thoại từ ô nhập liệu
      productNames,
      widget.totalAmount,
    );

    // 4. Chỉ xóa những món ĐÃ CHỌN khỏi giỏ hàng
    for (var entry in widget.selectedItems) {
      cart.removeItem(entry.key);
    }

    // 5. Chuyển sang màn hình thành công
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => SuccessScreen()),
      (route) => route
          .isFirst, // Quay về màn hình đầu tiên để tránh back lại trang thanh toán
    );
  }

  void _showQRDialog(BuildContext context, CartProvider cart) {
    // Sử dụng widget.totalAmount thay vì cart.totalAmount
    final amount = widget.totalAmount.toInt();
    final qrUrl =
        "https://img.vietqr.io/image/$kBankId-$kAccountNo-$kTemplateQR.png?amount=$amount&addInfo=ThanhToan&accountName=$kAccountName";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Quét mã thanh toán",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 15)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    qrUrl,
                    width: 220,
                    height: 220,
                    fit: BoxFit.cover,
                    loadingBuilder: (_, child, p) => p == null
                        ? child
                        : Container(
                            height: 220,
                            width: 220,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 220,
                      width: 220,
                      child: Center(
                        child: Text(
                          "Lỗi tải mã QR",
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                "${_formatPrice(widget.totalAmount)}đ",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Nội dung: ThanhToan",
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _processOrder(cart); // Gọi hàm xử lý chung
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    "Xác nhận đã chuyển",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text("Để sau", style: TextStyle(color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= CÁC WIDGET CON (GIỮ NGUYÊN) =================
  Widget _buildModernInput(
    String hint,
    IconData icon,
    TextEditingController controller,
    String errorMsg, {
    bool isNumber = false,
  }) {
    return FormField<String>(
      validator: (val) {
        String text = controller.text.trim();
        if (text.isEmpty) return errorMsg;
        if (isNumber && text.length < 9) return "Số điện thoại không hợp lệ";
        return null;
      },
      builder: (FormFieldState<String> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFE0E5EC).withOpacity(0.5),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: state.hasError ? Colors.redAccent : Colors.transparent,
                  width: state.hasError ? 1.0 : 0.0,
                ),
              ),
              child: TextField(
                controller: controller,
                keyboardType: isNumber
                    ? TextInputType.phone
                    : TextInputType.text,
                onChanged: (text) => state.didChange(text),
                style: TextStyle(fontSize: 15, color: Colors.black87),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                  prefixIcon: Icon(icon, color: Colors.grey[400], size: 22),
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 20,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
            if (state.hasError)
              Padding(
                padding: const EdgeInsets.only(top: 6.0, left: 16.0),
                child: Text(
                  state.errorText!,
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: kPrimaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: kPrimaryColor),
        ),
        SizedBox(width: 12),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  BoxDecoration _boxDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Color(0xFFE0E5EC),
          blurRadius: 20,
          offset: Offset(0, 10),
        ),
      ],
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isFree = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 14)),
        Text(
          isFree ? "Miễn phí" : "${_formatPrice(value)}đ",
          style: TextStyle(
            fontWeight: isFree ? FontWeight.w600 : FontWeight.w500,
            color: isFree ? Colors.green : Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedPaymentCard({
    required int value,
    required String title,
    required IconData icon,
    required Color color,
  }) {
    bool isSelected = _selectedPaymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = value),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey[400], size: 28),
            SizedBox(width: 15),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.black87 : Colors.grey[600],
                  fontSize: 15,
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color, size: 22),
          ],
        ),
      ),
    );
  }
}
