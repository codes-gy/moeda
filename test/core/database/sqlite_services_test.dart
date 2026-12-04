// 각 Service를 실제 SQLite(sqflite_common_ffi) 파일에 붙여 읽기/쓰기와
// 형 변환(`as double`, `as int`)이 맞는지 확인한다. 컨트롤러 테스트는 Stub을 쓰므로
// 이 파일이 DB 계층의 유일한 검증이다.

import 'package:flutter_test/flutter_test.dart';
import 'package:moeda/core/database/app_database.dart';
import 'package:moeda/features/asset/models/asset.dart';
import 'package:moeda/features/asset/services/asset_service.dart';
import 'package:moeda/features/budget/services/budget_service.dart';
import 'package:moeda/features/category/models/category.dart';
import 'package:moeda/features/category/services/category_service.dart';
import 'package:moeda/features/goal/services/goal_service.dart';
import 'package:moeda/features/ledger/models/ledger.dart';
import 'package:moeda/features/ledger/services/ledger_service.dart';

import '../../helpers/sqlite_test_db.dart';

void main() {
  late SqliteTestDb testDb;

  setUp(() async {
    testDb = await SqliteTestDb.create();
  });

  tearDown(() async {
    await testDb.dispose();
  });

  group('LedgerService', () {
    test('추가·수정·삭제가 DB에 반영되고 날짜 내림차순으로 읽힌다', () async {
      final service = LedgerService();
      await service.addLedger(Ledger(
        id: 'a', amount: -8500.5, title: '커피', date: DateTime(2026, 3, 1), categoryId: 1,
      ));
      await service.addLedger(Ledger(
        id: 'b', amount: 3000000, title: '월급', date: DateTime(2026, 3, 25), categoryId: 2,
      ));

      var rows = await service.fetchLedgers();
      expect(rows.map((l) => l.id), ['b', 'a']);
      expect(rows.last.amount, -8500.5);
      expect(rows.last.date, DateTime(2026, 3, 1));

      await service.updateLedger(rows.last.copyWith(title: '라떼', amount: -6000));
      await service.deleteLedger('b');

      rows = await service.fetchLedgers();
      expect(rows.single.title, '라떼');
      expect(rows.single.amount, -6000.0);
    });
  });

  group('AssetService', () {
    test('추가·수정·삭제가 DB에 반영된다', () async {
      final service = AssetService();
      final card = await service.addAsset('카드값', Asset.typeLiability, 450000);
      await service.addAsset('예금', Asset.typeAsset, 1000000.75);

      await service.updateAsset(card.copyWith(amount: 300000));
      var rows = await service.fetchAssets();
      expect(rows.firstWhere((a) => a.id == card.id).amount, 300000.0);
      expect(rows.firstWhere((a) => a.name == '예금').amount, 1000000.75);

      await service.deleteAsset(card.id);
      rows = await service.fetchAssets();
      expect(rows.single.name, '예금');
      expect(rows.single.isAsset, isTrue);
    });

    test('정수로 저장된 금액도 REAL 컬럼이라 `as double` 변환이 실패하지 않는다', () async {
      final db = await AppDatabase.instance.database;
      await db.insert('assets', {
        'id': 1,
        'name': '현금',
        'type': Asset.typeAsset,
        'amount': 50000, // int
        'createdAt': '2026-01-01T00:00:00.000',
        'updatedAt': '2026-01-01T00:00:00.000',
      });

      final asset = (await AssetService().fetchAssets()).single;
      expect(asset.amount, isA<double>());
      expect(asset.amount, 50000.0);
    });
  });

  group('BudgetService', () {
    test('같은 달은 existing을 넘기면 새 행 없이 금액만 바뀐다', () async {
      final service = BudgetService();
      final created = await service.setBudget('2026-04', 700000);
      await service.setBudget('2026-04', 650000, existing: created);
      await service.setBudget('2026-05', 800000);

      final rows = await service.fetchBudgets();
      expect(rows.map((b) => b.yearMonth), ['2026-05', '2026-04']);
      expect(rows.last.amount, 650000.0);
      expect(rows.last.id, created.id);
    });
  });

  group('GoalService', () {
    test('추가 시 현재 금액은 0이고, 수정·삭제가 반영된다', () async {
      final service = GoalService();
      final goal = await service.addGoal('노트북', 2000000);
      expect((await service.fetchGoals()).single.currentAmount, 0.0);

      await service.updateGoal(goal.copyWith(currentAmount: 500000));
      final saved = (await service.fetchGoals()).single;
      expect(saved.currentAmount, 500000.0);
      expect(saved.progress, 0.25);

      await service.deleteGoal(goal.id);
      expect(await service.fetchGoals(), isEmpty);
    });
  });

  group('CategoryService', () {
    test('추가한 카테고리는 유형과 정렬 순서가 저장된다', () async {
      final service = CategoryService();
      final added = await service.addCategory('교통비', type: CategoryType.expense);

      final rows = await service.fetchCategories();
      expect(rows.map((c) => c.name), ['식비', '급여', '교통비']);
      expect(rows.last.id, added.id);
      expect(rows.last.type, CategoryType.expense);
      expect(rows.last.displayOrder, 2);
      expect(rows.last.isActive, isTrue);
    });
  });
}
