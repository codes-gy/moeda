// 숨긴(Soft Delete) 카테고리를 되살리는 기능을 확인한다.
// - 서비스·컨트롤러: 실제 SQLite(sqflite_common_ffi)로 isActive가 다시 1이 되는지
// - 같은 이름·유형으로 다시 추가하면 새 행을 만들지 않고 숨긴 카테고리를 되살리는지
// - 화면: 카테고리 관리 → 숨긴 카테고리 화면에서 '되살리기'를 누르면 목록으로 돌아오는지

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moeda/features/category/controllers/category_controller.dart';
import 'package:moeda/features/category/models/category.dart';
import 'package:moeda/features/category/services/category_service.dart';
import 'package:moeda/features/category/views/category_view.dart';
import 'package:moeda/features/category/views/hidden_category_view.dart';

import '../../helpers/sqlite_test_db.dart';

class _MemoryCategoryService extends CategoryService {
  _MemoryCategoryService(this.store);

  final List<Category> store;

  @override
  Future<List<Category>> fetchCategories() async => List.of(store);

  @override
  Future<void> deleteCategory(int id) async => _setActive(id, false);

  @override
  Future<void> restoreCategory(int id) async => _setActive(id, true);

  void _setActive(int id, bool active) {
    final i = store.indexWhere((c) => c.id == id);
    store[i] = store[i].copyWith(isActive: active);
  }
}

Category _category(int id, String name, CategoryType type, {bool isActive = true}) {
  return Category(
    id: id,
    name: name,
    type: type,
    displayOrder: id,
    isActive: isActive,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

void main() {
  group('실제 SQLite', () {
    late SqliteTestDb testDb;

    setUp(() async {
      testDb = await SqliteTestDb.create();
    });

    tearDown(() async {
      await testDb.dispose();
    });

    test('restoreCategory는 숨긴 카테고리의 isActive를 다시 true로 바꾼다', () async {
      final service = CategoryService();
      await service.deleteCategory(1);
      await service.restoreCategory(1);

      final food = (await service.fetchCategories()).firstWhere((c) => c.id == 1);
      expect(food.isActive, isTrue);
    });

    test('컨트롤러로 되살리면 선택 목록에 돌아오고 숨긴 목록에서 빠진다', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(categoryProvider.notifier);
      await controller.loadCategories();

      await controller.deleteCategory(1);
      expect(container.read(hiddenCategoriesProvider).map((c) => c.name), ['식비']);

      await controller.restoreCategory(1);
      expect(container.read(hiddenCategoriesProvider), isEmpty);
      expect(container.read(activeCategoriesProvider).map((c) => c.name), ['식비', '급여']);
      expect((await CategoryService().fetchCategories()).every((c) => c.isActive), isTrue);
    });

    test('숨긴 카테고리와 같은 이름·유형을 다시 추가하면 새 행 없이 되살린다', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(categoryProvider.notifier);
      await controller.loadCategories();

      await controller.deleteCategory(1);
      await controller.addCategory(' 식비 ', CategoryType.expense);

      final rows = await CategoryService().fetchCategories();
      expect(rows.map((c) => c.name), ['식비', '급여']);
      expect(rows.firstWhere((c) => c.id == 1).isActive, isTrue);
      expect(container.read(activeCategoriesProvider).map((c) => c.id), [1, 2]);
    });

    test('이름이 같아도 유형이 다르면 새 카테고리로 추가한다', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(categoryProvider.notifier);
      await controller.loadCategories();

      await controller.deleteCategory(1);
      await controller.addCategory('식비', CategoryType.income);

      final rows = await CategoryService().fetchCategories();
      expect(rows, hasLength(3));
      expect(rows.firstWhere((c) => c.id == 1).isActive, isFalse);
    });
  });

  testWidgets('카테고리 관리 화면에서 숨긴 카테고리를 열어 되살릴 수 있다', (tester) async {
    final store = [
      _category(1, '식비', CategoryType.expense, isActive: false),
      _category(2, '급여', CategoryType.income),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryServiceProvider.overrideWithValue(_MemoryCategoryService(store)),
        ],
        child: const MaterialApp(home: CategoryView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('식비'), findsNothing);

    await tester.tap(find.byTooltip('숨긴 카테고리'));
    await tester.pumpAndSettle();

    expect(find.byType(HiddenCategoryView), findsOneWidget);
    expect(find.text('식비'), findsOneWidget);
    expect(find.text('급여'), findsNothing);

    await tester.tap(find.byTooltip('되살리기'));
    await tester.pumpAndSettle();

    expect(find.text('식비'), findsNothing);
    expect(find.text('숨긴 카테고리가 없습니다.'), findsOneWidget);
    expect(store.first.isActive, isTrue);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(CategoryView), findsOneWidget);
    expect(find.text('식비'), findsOneWidget);
  });
}
