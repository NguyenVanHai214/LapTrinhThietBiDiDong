import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = false;
  String _selectedCategory = 'all';

  List<Product> get products => _filteredProducts;
  List<Product> get allProducts => _allProducts; // ✅ THÊM DÒNG NÀY
  bool get isLoading => _isLoading;
  String get selectedCategory => _selectedCategory;

  // ================= LOAD PRODUCT FROM API =================
  Future<void> getProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allProducts = await ApiService.fetchProducts();

      _filteredProducts = List.from(_allProducts);
      _selectedCategory = 'all';

      debugPrint('Load API thành công: ${_allProducts.length} sản phẩm');
    } catch (e) {
      debugPrint('Lỗi load product từ API: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // ================= FILTER =================
  void filterByCategory(String categoryId) {
    _selectedCategory = categoryId;

    if (categoryId == 'all') {
      _filteredProducts = List.from(_allProducts);
    } else {
      _filteredProducts = _allProducts
          .where((p) => p.category == categoryId)
          .toList();
    }

    notifyListeners();
  }

  void search(String query) {
    List<Product> baseList;

    if (_selectedCategory == 'all') {
      baseList = _allProducts;
    } else {
      baseList = _allProducts
          .where((p) => p.category == _selectedCategory)
          .toList();
    }

    if (query.isEmpty) {
      _filteredProducts = baseList;
    } else {
      _filteredProducts = baseList
          .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    notifyListeners();
  }
}
