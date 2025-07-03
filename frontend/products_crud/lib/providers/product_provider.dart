import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> get products => _products;

  final String baseUrl = 'http://10.0.2.2:3000/products';

  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCount = 0;
  final int _limit = 4;
  String _search = '';
  String? _sortField;
  String? _sortOrder;
  Timer? _debounce;

  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;

  Future<void> fetchProducts({int? page}) async {
    _currentPage = page ?? _currentPage;

    final queryParams = {
      'page': _currentPage.toString(),
      'limit': _limit.toString(),
      if (_search.isNotEmpty) 'search': _search,
      if (_sortField != null) 'sortField': _sortField!,
      if (_sortOrder != null) 'sortOrder': _sortOrder!,
    };
    final uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      _products =
          (decoded['products'] as List)
              .map((e) => Product.fromJson(e))
              .toList();
      _totalPages = decoded['totalPages'] ?? 1;
      _totalCount = decoded['totalCount'] ?? _products.length;
      notifyListeners();
    } else {
      throw Exception('Failed to fetch products');
    }
  }

  void updateSearch(String value) {
    _search = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _currentPage = 1;
      fetchProducts();
    });
  }

  void updateSort(String field, String order) {
    _sortField = field;
    _sortOrder = order;
    _currentPage = 1;
    fetchProducts();
  }

  void goToPage(int page) {
    fetchProducts(page: page);
  }

  // GET /products/:id
  Future<Product?> getProductById(int id) async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/$id'));
      if (res.statusCode == 200) {
        return Product.fromJson(json.decode(res.body));
      }
    } catch (e) {
      print("Get by ID error: $e");
    }
    return null;
  }

  // POST /products
  Future<void> addProduct(String name, double price, int stock) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'PRODUCTNAME': name, 'PRICE': price, 'STOCK': stock}),
      );

      if (response.statusCode == 201) {
        final newProduct = Product.fromJson(jsonDecode(response.body));
        _products.add(newProduct);
        notifyListeners();
      } else {
        print('Add failed: ${response.statusCode}');
      }
    } catch (e) {
      print("Add error: $e");
    }
  }

  // PUT /products/:id
  Future<void> updateProduct(
    int id,
    String name,
    double price,
    int stock,
  ) async {
    try {
      final updatedProduct = {
        'PRODUCTNAME': name,
        'PRICE': price,
        'STOCK': stock,
      };

      final res = await http.put(
        Uri.parse('$baseUrl/$id'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(updatedProduct),
      );

      if (res.statusCode == 200) {
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          _products[index] = Product.fromJson(json.decode(res.body));
          notifyListeners();
        }
      }
    } catch (e) {
      print("Update error: $e");
    }
  }

  // DELETE /products/:id
  Future<void> deleteProduct(int id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/$id'));
      if (res.statusCode == 200) {
        _products.removeWhere((p) => p.id == id);
        notifyListeners();
      }
    } catch (e) {
      print("Delete error: $e");
    }
  }
}
