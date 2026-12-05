// 통계 화면의 '카테고리별 지출' 빈 상태 문구가 선택한 월을 보여 주는지 확인한다.
// 예전에는 지난달로 넘겨도 '이번 달 지출 내역이 없습니다'로 고정돼 있었다.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moeda/features/category/controllers/category_controller.dart';
import 'package:moeda/features/category/models/category.dart';
import 'package:moeda/features/category/services/category_service.dart';
import 'package:moeda/features/ledger/controllers/ledger_controller.dart';
import 'package:moeda/features/ledger/models/ledger.dart';
import 'package:moeda/features/ledger/services/ledger_service.dart';
import 'package:moeda/features/stats/controllers/stats_provider.dart';
import 'package:moeda/features/stats/views/stats_view.dart';

class _StubCategoryService extends CategoryService {
  @override
  Future<List<Category>> fetchCategories() async => [];
}

class _StubLedgerService extends LedgerService {
  @override
  Future<List<Ledger>> fetchLedgers() async => [];
}

void main() {
  testWidgets('지출이 없으면 빈 상태 문구에 선택한 연·월이 나온다', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          categoryServiceProvider.overrideWithValue(_StubCategoryService()),
          ledgerServiceProvider.overrideWithValue(_StubLedgerService()),
          selectedStatsMonthProvider.overrideWith((ref) => DateTime(2026, 3)),
        ],
        child: const MaterialApp(home: StatsView()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2026년 3월 지출 내역이 없습니다.'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left));
    await tester.pumpAndSettle();

    expect(find.text('2026년 2월 지출 내역이 없습니다.'), findsOneWidget);
    expect(find.textContaining('이번 달'), findsNothing);
  });
}
