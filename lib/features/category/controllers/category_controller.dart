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
  /// 같은 이름·유형의 숨긴 카테고리가 있으면 새 행을 만들지 않고 그 카테고리를 되살린다.
  /// (새 행을 만들면 같은 이름이 통계에 두 줄로 나뉘어 보인다.)
  Future<void> addCategory(String name, CategoryType type) async {
    final trimmed = name.trim();
    final hidden = state.where((c) => !c.isActive && c.type == type && c.name == trimmed);
    if (hidden.isNotEmpty) {
      await restoreCategory(hidden.first.id);
      return;
    }
    final newCategory = await _service.addCategory(trimmed, type: type);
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

  /// 숨긴 카테고리를 다시 활성화한다. id와 과거 내역 연결은 그대로다.
  Future<void> restoreCategory(int id) async {
    await _service.restoreCategory(id);
    state = [
      for (final item in state)
        item.id == id ? item.copyWith(isActive: true, updatedAt: DateTime.now()) : item,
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

/// 삭제(숨김)한 카테고리만. 숨긴 카테고리 화면에서 되살릴 목록으로 쓴다.
final hiddenCategoriesProvider = Provider<List<Category>>((ref) {
  return ref.watch(categoryProvider).where((c) => !c.isActive).toList();
});