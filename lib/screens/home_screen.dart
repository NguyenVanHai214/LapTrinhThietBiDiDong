import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import 'dart:async';
import 'package:lottie/lottie.dart';

// Import các file trong dự án của bạn
import '../constants.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../widgets/farm_product_item.dart';
import '../widgets/empty_state.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- MÀU CHỦ ĐẠO (ĐỎ TẾT) ---
  final Color _tetColor = Color(0xFFC91218);

  // 👇 THÊM ĐOẠN NÀY VÀO 👇
  // Giả lập trạng thái đăng nhập (true: đã đăng nhập, false: chưa)
  bool _isLoggedIn = false;
  // Link ảnh đại diện (nếu có)
  String? _userAvatar = "https://i.pravatar.cc/300";
  // 👆 ------------------ 👆

  // --- MỚI THÊM: Biến lưu địa chỉ ---
  String _currentAddress = "77 Nguyễn Huệ, Huế";

  // Biến cho thanh tìm kiếm
  String _searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  // Biến cho Banner Slider
  int _currentBannerIndex = 0;
  final PageController _pageController = PageController();
  Timer? _bannerTimer;

  final List<String> _bannerImages = [
    "assets/images/banner1.jpg",
    "assets/images/banner2.jpg",
    "assets/images/banner3.jpg",
    "assets/images/banner4.jpg",
  ];

  final List<Map<String, String>> _categories = [
    {'id': 'all', 'title': 'Tất cả', 'image': 'assets/images/all.png'},
    {'id': 'thit', 'title': 'Thịt Sạch', 'image': 'assets/images/thit.png'},
    {'id': 'rau', 'title': 'Rau Củ', 'image': 'assets/images/rau.png'},
    {
      'id': 'traicay',
      'title': 'Trái Cây',
      'image': 'assets/images/traicay.png',
    },
    {'id': 'haisan', 'title': 'Hải Sản', 'image': 'assets/images/haisan.png'},
    {'id': 'gao', 'title': 'Gạo - Bột', 'image': 'assets/images/gao.png'},
    {'id': 'mi', 'title': 'Mì - Phở', 'image': 'assets/images/mi.png'},
    {'id': 'sua', 'title': 'Sữa - Bơ', 'image': 'assets/images/sua.png'},
    {'id': 'dauan', 'title': 'Dầu Ăn', 'image': 'assets/images/dauan.png'},
    {
      'id': 'banhkeo',
      'title': 'Bánh Kẹo',
      'image': 'assets/images/banhkeo.jpg',
    },
    {'id': 'douong', 'title': 'Đồ Uống', 'image': 'assets/images/douong.png'},
    {'id': 'giadung', 'title': 'Đồ Dùng', 'image': 'assets/images/giadung.png'},
  ];

  @override
  void initState() {
    super.initState();

    // Load sản phẩm ngay khi vào màn hình
    Future.microtask(() {
      Provider.of<ProductProvider>(context, listen: false).getProducts();
    });

    // Auto slide banner
    _bannerTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (_pageController.hasClients) {
        int nextPage = _currentBannerIndex + 1;
        if (nextPage >= _bannerImages.length) {
          nextPage = 0;
        }

        _pageController.animateToPage(
          nextPage,
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // --- MỚI THÊM: HÀM XỬ LÝ ĐỊA CHỈ ---

  // 1. Hiển thị Menu chọn
  void _showLocationPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Text(
                  "Chọn phương thức nhập vị trí",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: Icon(Icons.map, color: _tetColor),
                title: Text('Chọn từ Google Maps'),
                subtitle: Text('Định vị chính xác trên bản đồ'),
                onTap: () {
                  Navigator.pop(context); // Đóng menu
                  _openGoogleMapPicker(); // Gọi hàm mở map
                },
              ),
              ListTile(
                leading: Icon(Icons.edit, color: _tetColor),
                title: Text('Nhập địa chỉ thủ công'),
                subtitle: Text('Nhập số nhà, tên đường...'),
                onTap: () {
                  Navigator.pop(context); // Đóng menu
                  _showManualInputDialog(context); // Gọi hàm nhập tay
                },
              ),
              SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  // 2. Nhập tay
  void _showManualInputDialog(BuildContext context) {
    final TextEditingController _addrController = TextEditingController(
      text: _currentAddress,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Nhập địa chỉ nhận hàng"),
        content: TextField(
          controller: _addrController,
          decoration: InputDecoration(
            hintText: "Ví dụ: 123 Đường Nguyễn Huệ...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Hủy", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _tetColor),
            onPressed: () {
              if (_addrController.text.isNotEmpty) {
                setState(() {
                  _currentAddress = _addrController.text;
                });
              }
              Navigator.pop(context);
            },
            child: Text("Lưu", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // 3. Mở Google Maps (Placeholder)
  Future<void> _openGoogleMapPicker() async {
    // TODO: Tích hợp Google Maps tại đây
    // 1. Navigator.push đến màn hình MapScreen
    // 2. MapScreen trả về chuỗi địa chỉ khi pop
    // 3. SetState cập nhật _currentAddress

    // Ví dụ giả lập:
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Chức năng đang phát triển: Mở Google Map")),
    );
  }
  // -------------------------------------

  void _showAllCategoriesBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                    Expanded(
                      child: Text(
                        "Tất cả danh mục",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(width: 48), // Placeholder để cân bằng title
                  ],
                ),
              ),
              Divider(height: 1),
              Expanded(
                child: GridView.builder(
                  padding: EdgeInsets.all(15),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 15,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    return InkWell(
                      onTap: () {
                        Provider.of<ProductProvider>(
                          context,
                          listen: false,
                        ).filterByCategory(cat['id']!);
                        Navigator.of(ctx).pop();
                      },
                      child: Column(
                        children: [
                          Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(color: Colors.black12, blurRadius: 4),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(10),
                              child: Image.asset(
                                cat['image']!,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            cat['title']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final products = productProvider.products;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          // 1. HEADER (APP BAR)
          SliverAppBar(
            pinned: true,
            backgroundColor: _tetColor,
            expandedHeight: 250.0,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    "assets/images/bannertett.png",
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          _tetColor.withOpacity(0.8),
                          _tetColor,
                        ],
                        stops: [0.0, 0.5, 0.85, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            leading: IconButton(
              icon: Icon(Icons.menu, color: Colors.white),
              onPressed: () {},
            ),
            // --- MỚI CHỈNH SỬA: Title hiển thị địa chỉ động ---
            title: InkWell(
              onTap: () => _showLocationPicker(context),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4.0,
                  vertical: 4.0,
                ),
                child: Row(
                  mainAxisSize:
                      MainAxisSize.min, // Chỉ chiếm không gian cần thiết
                  children: [
                    Icon(Icons.location_on, size: 18, color: Colors.white),
                    SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        _currentAddress, // Dùng biến thay vì text cứng
                        style: TextStyle(fontSize: 14, color: Colors.white),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    Icon(Icons.arrow_drop_down, color: Colors.white70),
                  ],
                ),
              ),
            ),
            // --------------------------------------------------
            actions: [
              // --- CODE MỚI: KIỂM TRA ĐĂNG NHẬP ---
              // --- BẮT ĐẦU COPY TỪ ĐÂY ĐÈ VÀO CHỖ _isLoggedIn CŨ ---
              _isLoggedIn
                  ? Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      // Sửa: Dùng GestureDetector thay vì InkWell để nhạy hơn
                      child: GestureDetector(
                        onTap: () async {
                          // 1. Thêm từ khóa 'await' để chờ ProfileScreen đóng lại
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ProfileScreen()),
                          );

                          // 2. Kiểm tra nếu ProfileScreen trả về false (nghĩa là đã bấm Đăng xuất)
                          if (result == false) {
                            setState(() {
                              _isLoggedIn =
                                  false; // Cập nhật lại giao diện Home thành chưa đăng nhập
                            });
                          }
                        },
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 16,
                            // Sửa: Dùng biến _userAvatar thay vì link cứng
                            backgroundImage: AssetImage(
                              'assets/images/avatar.jpg',
                            ),
                            onBackgroundImageError: (_, __) {},
                          ),
                        ),
                      ),
                    )
                  : IconButton(
                      icon: Icon(Icons.person_outline, color: Colors.white),
                      onPressed: () async {
                        // Logic đăng nhập
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ProfileScreen()),
                        );

                        // Nếu đăng nhập thành công (trả về true)
                        if (result == true) {
                          setState(() {
                            _isLoggedIn = true;
                          });
                        }
                      },
                    ),
              // --- KẾT THÚC ĐOẠN CODE ---
              SizedBox(width: 5),
              // -------------------------------------
            ],
            bottom: PreferredSize(
              preferredSize: Size.fromHeight(65),
              child: Container(
                margin: EdgeInsets.fromLTRB(15, 0, 15, 10),
                height: 45,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                    productProvider.search(value);
                  },

                  decoration: InputDecoration(
                    hintText: 'Tìm sản phẩm',
                    prefixIcon: Icon(Icons.search, color: Colors.grey),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchQuery = "");
                              productProvider.search("");
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.only(top: 8),
                  ),
                ),
              ),
            ),
          ),

          // 2. CỤM BANNER SLIDER VÀ DANH MỤC
          SliverToBoxAdapter(
            child: Stack(
              children: [
                // Background đỏ nối tiếp
                Container(
                  height: 240,
                  decoration: BoxDecoration(
                    color: _tetColor,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20),
                    // A. Banner Slider
                    Container(
                      height: 150,
                      child: PageView(
                        controller: _pageController,
                        onPageChanged: (index) =>
                            setState(() => _currentBannerIndex = index),
                        children: _bannerImages
                            .map((imagePath) => _buildBannerImage(imagePath))
                            .toList(),
                      ),
                    ),
                    // Indicator Banner
                    SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _bannerImages.length,
                        (index) => Container(
                          margin: EdgeInsets.symmetric(horizontal: 3),
                          width: _currentBannerIndex == index ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentBannerIndex == index
                                ? Colors.white
                                : Colors.white.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),

                    // B. Danh mục nổi bật (Card màu kem)
                    SizedBox(height: 15),
                    Container(
                      margin: EdgeInsets.symmetric(horizontal: 15),
                      padding: EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(
                        color: Color.fromARGB(255, 245, 231, 186),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 8,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Danh mục nổi bật",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () =>
                                      _showAllCategoriesBottomSheet(context),
                                  child: Text(
                                    "Xem thêm >",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 15),
                          SizedBox(
                            height: 95,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(horizontal: 15),
                              itemCount: _categories.length > 6
                                  ? 6
                                  : _categories.length,
                              itemBuilder: (context, index) {
                                final cat = _categories[index];
                                return _buildCategoryItem(
                                  cat['title']!,
                                  cat['id']!,
                                  cat['image']!,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ],
            ),
          ),

          // 3. TIÊU ĐỀ DANH SÁCH SẢN PHẨM
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                // Thêm dòng này để icon và chữ căn giữa theo trục dọc (thẳng hàng)
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // --- THAY ICON BẰNG LOTTIE ---
                  Lottie.asset(
                    'assets/animations/Fire.json', // Đảm bảo tên file và đường dẫn đúng
                    width:
                        30, // Chỉnh kích thước icon to hơn text một chút (text size 18 thì icon tầm 28-30 là đẹp)
                    height: 30,
                    fit: BoxFit.contain,
                  ),

                  // -----------------------------
                  SizedBox(width: 8), // Tăng khoảng cách lên 8 cho thoáng
                  // Dùng Padding đẩy text xuống 2px nếu thấy chưa thẳng hàng (tuỳ chỉnh)
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Text(
                      "Sản phẩm giá tốt",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        height:
                            1.0, // Quan trọng: set height = 1 để bỏ khoảng trắng thừa của font
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. DANH SÁCH SẢN PHẨM (Xử lý Loading/Empty/List)
          if (productProvider.isLoading)
            SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: _tetColor)),
            )
          else if (products.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                title: "Không tìm thấy sản phẩm",
                message: "Thử tìm từ khóa khác xem sao nhé!",
                icon: Icons.search_off,
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.only(bottom: 20, left: 10, right: 10),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (ctx, i) => FarmProductItem(product: products[i]),
                  childCount: products.length,
                ),
              ),
            ),

          // Spacer dưới cùng để tránh bị che bởi BottomNav
          SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),

      // BOTTOM NAVIGATION BAR
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Container(
            height: 65,
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildNavItem(
                        Icons.home,
                        "Trang chủ",
                        true,
                        onTap: () {},
                      ),
                      _buildNavItem(
                        Icons.category_outlined,
                        "Danh mục",
                        false,
                        onTap: () {
                          _showAllCategoriesBottomSheet(context);
                        },
                      ),
                      _buildNavItem(
                        Icons.chat_bubble_outline,
                        "Hỗ trợ",
                        false,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Consumer<CartProvider>(
                    builder: (ctx, cart, child) => Row(
                      children: [
                        InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CartScreen()),
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: badges.Badge(
                              position: badges.BadgePosition.topEnd(
                                top: -8,
                                end: -5,
                              ),
                              badgeContent: Text(
                                '${cart.itemCount}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              showBadge: cart.itemCount > 0,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.shopping_basket_outlined,
                                    color: Colors.grey[700],
                                    size: 24,
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    "Giỏ hàng",
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 5),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CartScreen()),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: _tetColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              alignment: Alignment.center,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Đặt mua (${cart.itemCount})",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    "${cart.totalAmount.toStringAsFixed(0)}đ",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- CÁC WIDGET CON (Helper Methods) ---

  Widget _buildBannerImage(String imagePath) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(image: AssetImage(imagePath), fit: BoxFit.cover),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 3)),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(String title, String id, String imagePath) {
    final productProvider = Provider.of<ProductProvider>(context);
    final isSelected = productProvider.selectedCategory == id;

    return GestureDetector(
      onTap: () {
        Provider.of<ProductProvider>(
          context,
          listen: false,
        ).filterByCategory(id);
      },
      child: SizedBox(
        width: 74,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: Duration(milliseconds: 250),
              curve: Curves.easeOut,
              height: isSelected ? 56 : 52,
              width: isSelected ? 56 : 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: isSelected ? _tetColor : Colors.transparent,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? _tetColor.withOpacity(0.25)
                        : Colors.black.withOpacity(0.12),
                    blurRadius: isSelected ? 8 : 4,
                  ),
                ],
              ),
              child: AnimatedScale(
                scale: isSelected ? 1.05 : 1.0,
                duration: Duration(milliseconds: 250),
                child: Image.asset(
                  imagePath,
                  width: 30,
                  height: 30,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 28,
              child: AnimatedDefaultTextStyle(
                duration: Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? _tetColor : Colors.black87,
                  height: 1.2,
                ),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    bool isSelected, {
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? _tetColor : Colors.grey, size: 24),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isSelected ? _tetColor : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
