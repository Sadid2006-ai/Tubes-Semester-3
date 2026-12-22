import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  CategoryProvider({CategoryService? categoryService})
      : _categoryService = categoryService ?? CategoryService();

  final CategoryService _categoryService;

  List<CategoryModel> _categories = [];
  bool _loading = false;
  String? _error;

  List<CategoryModel> get categories => _categories;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchCategories({bool force = false}) async {
    if (_loading) return;
    if (!force && _categories.isNotEmpty) return;

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _categoryService.getCategories();
    } catch (e) {
      _error = ApiClient.parseError(e).message;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
