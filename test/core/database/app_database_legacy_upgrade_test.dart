// 실제 SQLite(sqflite_common_ffi)로 AppDatabase의 생성·업그레이드 경로를 확인한다.
// v1(categories, ledgers) / v2(+budgets, goals) 파일을 직접 만든 뒤
// AppDatabase로 다시 열어 현재 스키마(AppDatabase.schemaVersion)로 올라가고 기존 데이터가 남는지 본다.

import 'package:flutter_test/flutter_test.dart';
import 'package:moeda/core/database/app_database.dart';
import 'package:moeda/features/asset/services/asset_service.dart';
import 'package:moeda/features/budget/services/budget_service.dart';
import 'package:moeda/features/category/services/category_service.dart';
import 'package:moeda/features/goal/services/goal_service.dart';
import 'package:moeda/features/ledger/services/ledger_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/sqlite_test_db.dart';

const _v1Categories = '''
  CREATE TABLE categories (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    parentId TEXT,
    displayOrder INTEGER NOT NULL,
    colorHex TEXT,
    iconName TEXT,
    isSystem INTEGER NOT NULL,
    isActive INTEGER NOT NULL,
    createdAt TEXT NOT NULL,
    updatedAt TEXT NOT NULL
  )
''';

const _v1Ledgers = '''
  CREATE TABLE ledgers (
    id TEXT PRIMARY KEY,
    amount REAL NOT NULL,
    title TEXT NOT NULL,
    date TEXT NOT NULL,
    categoryId INTEGER NOT NULL
  )
''';

const _v2Budgets = '''
  CREATE TABLE budgets (
    id INTEGER PRIMARY KEY,
    yearMonth TEXT NOT NULL UNIQUE,
    amount REAL NOT NULL,
    createdAt TEXT NOT NULL,
    updatedAt TEXT NOT NULL
  )
''';

const _v2Goals = '''
  CREATE TABLE goals (
    id INTEGER PRIMARY KEY,
    title TEXT NOT NULL,
    targetAmount REAL NOT NULL,
    currentAmount REAL NOT NULL,
    createdAt TEXT NOT NULL,
    updatedAt TEXT NOT NULL
  )
''';

Future<void> _seedV1(Database db) async {
  await db.execute(_v1Categories);
  await db.execute(_v1Ledgers);
  await db.insert('categories', {
    'id': 1,
    'name': '식비',
    'type': 'expense',
    'parentId': null,
    'displayOrder': 0,
    'colorHex': null,
    'iconName': null,
    'isSystem': 0,
    'isActive': 1,
    'createdAt': '2026-01-01T00:00:00.000',
    'updatedAt': '2026-01-01T00:00:00.000',
  });
  // 정수 금액이 들어간 옛 데이터도 REAL 컬럼이라 double로 읽혀야 한다.
  await db.insert('ledgers', {
    'id': 'old-1',
    'amount': -12000,
    'title': '점심',
    'date': '2026-01-15T12:00:00.000',
    'categoryId': 1,
  });
}

Future<List<String>> _tables(Database db) async {
  final rows = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'android_%' ORDER BY name",
  );
  return rows.map((r) => r['name'] as String).toList();
}

void main() {
  late SqliteTestDb testDb;

  setUp(() async {
    testDb = await SqliteTestDb.create();
  });

  tearDown(() async {
    await testDb.dispose();
  });

  test('새로 설치하면 현재 스키마와 기본 카테고리 2개가 만들어진다', () async {
    final db = await AppDatabase.instance.database;

    expect(await db.getVersion(), AppDatabase.schemaVersion);
    expect(await _tables(db), ['assets', 'budgets', 'categories', 'goals', 'ledgers']);

    final categories = await CategoryService().fetchCategories();
    expect(categories.map((c) => c.name), ['식비', '급여']);
  });

  test('v1 DB를 열면 budgets·goals·assets 테이블이 추가되고 기존 내역은 남는다', () async {
    final v1 = await databaseFactoryFfi.openDatabase(
      testDb.path,
      options: OpenDatabaseOptions(version: 1, onCreate: (db, _) => _seedV1(db)),
    );
    await v1.close();

    final db = await AppDatabase.instance.database;
    expect(await db.getVersion(), AppDatabase.schemaVersion);
    expect(await _tables(db), ['assets', 'budgets', 'categories', 'goals', 'ledgers']);

    final ledgers = await LedgerService().fetchLedgers();
    expect(ledgers.single.title, '점심');
    expect(ledgers.single.amount, -12000.0);
    expect((await CategoryService().fetchCategories()).single.name, '식비');

    // 업그레이드로 생긴 테이블에 실제로 쓰고 읽을 수 있어야 한다.
    await BudgetService().setBudget('2026-01', 500000);
    await GoalService().addGoal('비상금', 1000000);
    await AssetService().addAsset('통장', 'asset', 2500000);
    expect((await BudgetService().fetchBudgets()).single.amount, 500000);
    expect((await GoalService().fetchGoals()).single.title, '비상금');
    expect((await AssetService().fetchAssets()).single.amount, 2500000);
  });

  test('v2 DB를 열면 assets 테이블만 추가되고 예산·목표는 그대로다', () async {
    final v2 = await databaseFactoryFfi.openDatabase(
      testDb.path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) async {
          await _seedV1(db);
          await db.execute(_v2Budgets);
          await db.execute(_v2Goals);
          await db.insert('budgets', {
            'id': 1,
            'yearMonth': '2026-02',
            'amount': 300000,
            'createdAt': '2026-02-01T00:00:00.000',
            'updatedAt': '2026-02-01T00:00:00.000',
          });
          await db.insert('goals', {
            'id': 1,
            'title': '여행',
            'targetAmount': 2000000,
            'currentAmount': 150000,
            'createdAt': '2026-02-01T00:00:00.000',
            'updatedAt': '2026-02-01T00:00:00.000',
          });
        },
      ),
    );
    await v2.close();

    final db = await AppDatabase.instance.database;
    expect(await db.getVersion(), AppDatabase.schemaVersion);
    expect(await _tables(db), contains('assets'));

    final budget = (await BudgetService().fetchBudgets()).single;
    expect(budget.yearMonth, '2026-02');
    expect(budget.amount, 300000.0);

    final goal = (await GoalService().fetchGoals()).single;
    expect(goal.title, '여행');
    expect(goal.currentAmount, 150000.0);
    expect(goal.progress, closeTo(0.075, 1e-9));

    expect(await AssetService().fetchAssets(), isEmpty);
  });
}
