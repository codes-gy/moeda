// 카테고리 삭제는 행을 지우지 않고 isActive=false로 숨긴다(Category.isActive 주석과 일치).
// 지운 카테고리를 쓰던 과거 내역은 '미분류'가 아니라 원래 이름으로 보여야 한다.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moeda/features/category/controllers/category_controller.dart';
import 'package:moeda/features/category/services/category_service.dart';
import 'package:moeda/features/ledger/controllers/ledger_controller.dart';
import 'package:moeda/features/ledger/models/ledger.dart';
import 'package:moeda/features/ledger/services/ledger_service.dart';
import 'package:moeda/features/stats/controllers/stats_provider.dart';

import '../../helpers/sqlite_test_db.dart';

void main() {
  late SqliteTestDb testDb;

  setUp(() async {
    testDb = await SqliteTestDb.create();
  });

  tearDown(() async {
    await testDb.dispose();
  });

  test('deleteCategory는 행을 남기고 isActive만 false로 바꾼다', () async {
    final service = CategoryService();
    await service.deleteCategory(1);

    final rows = await service.fetchCategories();
    final food = rows.firstWhere((c) => c.id == 1);
    expect(food.name, '식비');
    expect(food.isActive, isFalse);
  });

  test('삭제한 카테고리는 선택 목록에서 빠지지만 과거 내역 통계에는 원래 이름으로 남는다', () async {
    final month = DateTime(2026, 6);
    await LedgerService().addLedger(Ledger(
      id: 'x', amount: -20000, title: '저녁', date: DateTime(2026, 6, 3), categoryId: 1,
    ));

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(selectedStatsMonthProvider.notifier).state = month;

    final controller = container.read(categoryProvider.notifier);
    await controller.loadCategories();
    await container.read(ledgerProvider.notifier).loadLedgers();

    await controller.deleteCategory(1);

    expect(container.read(activeCategoriesProvider).map((c) => c.name), ['급여']);
    expect(
      container.read(categoryExpenseBreakdownProvider).single.category.name,
      '식비',
    );
  });
}
