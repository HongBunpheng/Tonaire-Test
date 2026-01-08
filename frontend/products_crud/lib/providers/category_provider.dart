import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CategoryProvider extends ChangeNotifier {
  List<Map<String, dynamic>> categories = [];
  bool loading = false;

  String search = '';
  Timer? _debounce;

  // ================= FETCH =================

  Future<void> fetchCategories() async {
    loading = true;
    notifyListeners();

    String url = '/categories';
    if (search.isNotEmpty) {
      url += '?search=$search';
    }

    final res = await ApiService.get(url);

    if (res.success) {
      categories = List<Map<String, dynamic>>.from(res.data);
    }

    loading = false;
    notifyListeners();
  }

  // ================= SEARCH (DEBOUNCE) =================

  void onSearchChanged(String value) {
    search = value;

    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      fetchCategories();
    });
  }

  // ================= CREATE =================

  Future<void> createCategory({
    required String name,
    String? description,
  }) async {
    if (name.isEmpty) return;

    await ApiService.post('/categories', {
      'name': name,
      'description': description,
    });

    fetchCategories();
  }

  // ================= UPDATE =================

  Future<void> updateCategory({
    required int id,
    required String name,
    String? description,
  }) async {
    await ApiService.put('/categories/$id', {
      'name': name,
      'description': description,
    });

    fetchCategories();
  }

  // ================= DELETE =================

  Future<void> deleteCategory(int id) async {
    await ApiService.delete('/categories/$id');
    fetchCategories();
  }
}
