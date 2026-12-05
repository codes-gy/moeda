import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/category.dart';
import '../services/category_service.dart';

final categoryServiceProvider = Provider((ref) => CategoryService());

class CategoryController extends StateNotifier<List<Category>> {
  final CategoryService _service;

  CategoryController(this._service) : super([]) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    final categories = await _service.fetchCategories();
    state = categories;
  }

  // CategoryType 파라미터 추가
  Future<void> addCategory(String name, CategoryType type) async {
    final newCategory = await _service.addCategory(name, type: type);
    state = [...state, newCategory];
  }

  /// 삭제한 카테고리도 state에 남겨(isActive=false) 과거 내역의 이름 조회에 쓴다.
  Future<void> deleteCategory(int id) async {
    await _service.deleteCategory(id);
    state = [
      for (final item in state)
        item.id == id ? item.copyWith(isActive: false, updatedAt: DateTime.now()) : item,
    ];
  }
}

final categoryProvider = StateNotifierProvider<CategoryController, List<Category>>((ref) {
  final service = ref.watch(categoryServiceProvider);
  return CategoryController(service);
});

/// 삭제(숨김)되지 않은 카테고리만. 관리 화면 목록과 새 내역의 카테고리 선택에 쓴다.
final activeCategoriesProvider = Provider<List<Category>>((ref) {
  return ref.watch(categoryProvider).where((c) => c.isActive).toList();
});