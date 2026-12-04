// 대시보드에서 카테고리 관리 화면(CategoryView)을 열 수 있는지 확인한다.
// 예전에는 CategoryView를 어디서도 열지 않아 기본 카테고리 두 개 말고는 추가할 방법이 없었다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:moeda/features/asset/controllers/asset_controller.dart';
import 'package:moeda/features/asset/models/asset.dart';
import 'package:moeda/features/asset/services/asset_service.dart';
import 'package:moeda/features/budget/controllers/budget_controller.dart';
import 'package:moeda/features/budget/models/budget.dart';
import 'package:moeda/features/budget/services/budget_service.dart';
import 'package:moeda/features/category/controllers/category_controller.dart';
import 'package:moeda/features/category/models/category.dart';
import 'package:moeda/features/category/services/category_service.dart';
import 'package:moeda/features/category/views/category_view.dart';
import 'package:moeda/features/goal/controllers/goal_controller.dart';
import 'package:moeda/features/goal/models/goal.dart';
import 'package:moeda/features/goal/services/goal_service.dart';
import 'package:moeda/features/ledger/controllers/ledger_controller.dart';
import 'package:moeda/features/ledger/models/ledger.dart';
import 'package:moeda/features/ledger/services/ledger_service.dart';
import 'package:moeda/main.dart';

class _StubCategoryService extends CategoryService {
  final List<Category> store = [];

  @override
  Future<List<Category>> fetchCategories() async => List.of(store);

  @override
  Future<Category> addCategory(
    String name, {
    CategoryType type = CategoryType.expense,
    String? parentId,
    String? colorHex,
    String? iconName,
  }) async {
    final created = Category(
      id: store.length + 1,
      name: name,
      type: type,
      displayOrder: store.length,
      createdAt: DateTime(2026, 12, 1),
      updatedAt: DateTime(2026, 12, 1),
    );
    store.add(created);
    return created;
  }
}

class _StubLedgerService extends LedgerService {
  @override
  Future<List<Ledger>> fetchLedgers() async => [];
}

class _StubBudgetService extends BudgetService {
  @override
  Future<List<Budget>> fetchBudgets() async => [];
}

class _StubGoalService extends GoalService {
  @override
  Future<List<Goal>> fetchGoals() async => [];
}

class _StubAssetService extends AssetService {
  @override
  Future<List<Asset>> fetchAssets() async => [];
}

void main() {
  testWidgets('대시보드 AppBar에서 카테고리 관리 화면을 열고 카테고리를 추가할 수 있다', (tester) async {
    final categoryService = _StubCategoryService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryServiceProvider.overrideWithValue(categoryService),
          ledgerServiceProvider.overrideWithValue(_StubLedgerService()),
          budgetServiceProvider.overrideWithValue(_StubBudgetService()),
          goalServiceProvider.overrideWithValue(_StubGoalService()),
          assetServiceProvider.overrideWithValue(_StubAssetService()),
        ],
        child: const AssetManagerApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('카테고리 관리'));
    await tester.pumpAndSettle();

    expect(find.byType(CategoryView), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '교통비');
    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();

    expect(find.text('교통비'), findsOneWidget);
    expect(categoryService.store.single.name, '교통비');
  });
}
