// 대시보드 맨 위 '총 순자산' 카드가 자산·부채 현황의 순자산(자산 - 부채)과
// 같은 값을 보여 주는지 확인한다. 수입·지출 내역 합계(netWorthProvider)를
// 순자산으로 표시하던 버그의 회귀 테스트.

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
import 'package:moeda/features/goal/controllers/goal_controller.dart';
import 'package:moeda/features/goal/models/goal.dart';
import 'package:moeda/features/goal/services/goal_service.dart';
import 'package:moeda/features/ledger/controllers/ledger_controller.dart';
import 'package:moeda/features/ledger/models/ledger.dart';
import 'package:moeda/features/ledger/services/ledger_service.dart';
import 'package:moeda/main.dart';

class _StubCategoryService extends CategoryService {
  @override
  Future<List<Category>> fetchCategories() async => [];
}

class _StubLedgerService extends LedgerService {
  _StubLedgerService(this.initial);
  final List<Ledger> initial;

  @override
  Future<List<Ledger>> fetchLedgers() async => initial;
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
  _StubAssetService(this.initial);
  final List<Asset> initial;

  @override
  Future<List<Asset>> fetchAssets() async => initial;
}

Asset _asset({required int id, required String type, required double amount}) {
  return Asset(
    id: id,
    name: '$type-$id',
    type: type,
    amount: amount,
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );
}

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required List<Asset> assets,
  required List<Ledger> ledgers,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        categoryServiceProvider.overrideWithValue(_StubCategoryService()),
        ledgerServiceProvider.overrideWithValue(_StubLedgerService(ledgers)),
        budgetServiceProvider.overrideWithValue(_StubBudgetService()),
        goalServiceProvider.overrideWithValue(_StubGoalService()),
        assetServiceProvider.overrideWithValue(_StubAssetService(assets)),
      ],
      child: const AssetManagerApp(),
    ),
  );
  await tester.pumpAndSettle();
}

String _netWorthText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('netWorthAmount'))).data!;

void main() {
  final now = DateTime.now();

  testWidgets('총 순자산 카드는 수입·지출 합계가 아니라 자산 - 부채를 보여 준다', (tester) async {
    await _pumpDashboard(
      tester,
      assets: [
        _asset(id: 1, type: Asset.typeAsset, amount: 3000000),
        _asset(id: 2, type: Asset.typeLiability, amount: 1000000),
      ],
      ledgers: [
        Ledger(id: 'l1', amount: 500000, title: '월급', date: now, categoryId: 1),
      ],
    );

    expect(find.text('총 순자산 (자산 - 부채)'), findsOneWidget);
    expect(_netWorthText(tester), '₩ 2,000,000');
  });

  testWidgets('부채가 더 많으면 총 순자산은 음수로 표시된다', (tester) async {
    await _pumpDashboard(
      tester,
      assets: [
        _asset(id: 1, type: Asset.typeAsset, amount: 1000000),
        _asset(id: 2, type: Asset.typeLiability, amount: 4000000),
      ],
      ledgers: [
        Ledger(id: 'l1', amount: 9000000, title: '보너스', date: now, categoryId: 1),
      ],
    );

    expect(_netWorthText(tester), '-₩ 3,000,000');
  });
}
