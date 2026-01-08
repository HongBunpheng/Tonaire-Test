import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductProvider extends ChangeNotifier {
  List<Product> products = [];
  bool loading = false;
  bool hasMore = true;

  String search = '';
  int page = 1;
  final int limit = 20;

  String sortBy = 'name'; // name | price
  int? categoryId;

  Timer? _debounce;

  // ================= FETCH =================
  Future<void> fetchProducts({bool loadMore = false}) async {
    if (loading) return;

    loading = true;
    notifyListeners();

    if (!loadMore) {
      page = 1;
      products.clear();
      hasMore = true;
    }

    String url =
        '/products?page=$page&limit=$limit&sort_by=$sortBy&search=$search';

    if (categoryId != null) {
      url += '&category_id=$categoryId';
    }

    final res = await ApiService.get(url);

    if (res.success) {
      final List list = res.data;

      final fetched = list.map((e) => Product.fromJson(e)).toList();

      if (fetched.length < limit) {
        hasMore = false;
      }

      products.addAll(fetched);
      page++;
    }

    loading = false;
    notifyListeners();
  }

  // ================= SEARCH (DEBOUNCE) =================
  void onSearchChanged(String value) {
    search = value;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      fetchProducts();
    });
  }

  // ================= SORT =================
  void updateSort(String value) {
    sortBy = value;
    fetchProducts();
  }

  // ================= CATEGORY FILTER =================
  void filterByCategory(int? id) {
    categoryId = id;
    fetchProducts();
  }

  // ================= DELETE =================
  Future<void> deleteProduct(int id) async {
    await ApiService.delete('/products/$id');
    fetchProducts();
  }
}
