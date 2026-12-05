# 구조

moeda는 서버 없이 기기 안 SQLite만 쓰는 Flutter 앱이에요. 기능(도메인) 단위로 폴더를 나누고, 각 도메인은 같은 4계층을 따라요.

## 데이터 흐름

```
View (ConsumerWidget, lib/main.dart 대시보드 / features/*/views)
  │ ref.watch / ref.read(...notifier)
  ▼
Controller (StateNotifier<List<Model>>, features/*/controllers/*_controller.dart)
  │ 생성 시 load, 추가·수정·삭제 후 state 갱신
  ▼
Service (features/*/services/*_service.dart)
  │ AppDatabase.instance.database
  ▼
SQLite moeda.db (lib/core/database/app_database.dart, 스키마 버전 3)
```

파생 값(합계·진행률 등)은 Controller 상태를 `ref.watch`하는 읽기 전용 `Provider`로 따로 계산해요.

| 도메인 | 상태 Provider | 파생 Provider |
| --- | --- | --- |
| ledger (수입/지출) | `ledgerProvider` | `monthlyIncomeProvider`, `monthlyExpenseProvider`, `monthlyNetProvider`, `lastMonthNetProvider`, `netWorthProvider`(누적 수입-지출, 순자산 아님) |
| asset (자산/부채) | `assetProvider` | `totalAssetsProvider`, `totalLiabilitiesProvider`, `netAssetLiabilityProvider`(순자산 = 총자산 - 총부채) |
| budget (예산) | `budgetProvider` | `currentMonthBudgetProvider` |
| goal (저축 목표) | `goalProvider` | - |
| category (카테고리) | `categoryProvider` (숨긴 카테고리 포함) | `activeCategoriesProvider` (isActive만, 선택 목록용), `hiddenCategoriesProvider` (숨긴 것만, 되살리기 화면용) |
| stats (통계) | `selectedStatsMonthProvider` | `categoryExpenseBreakdownProvider`, `monthlyTrendProvider` |

## 테스트 전략

각 Controller는 `*ServiceProvider`로 Service를 주입받아요. 테스트에서는 `ProviderScope`/`ProviderContainer`의 `overrides`로
인메모리 Stub Service를 넣어 SQLite 없이 Controller·파생 Provider·위젯을 검증해요.

Service와 마이그레이션은 `sqflite_common_ffi`로 실제 SQLite 파일에 붙여 검증해요. `test/helpers/sqlite_test_db.dart`가
`AppDatabase.instance.useDatabasePathForTesting(임시 경로)`로 테스트마다 새 파일을 쓰게 해요([ADR 0007](adr/0007-sqlite-ffi-service-tests.md)).

## 알아 둘 점

- 수입·지출 내역(ledger)과 자산/부채(asset)는 연결되어 있지 않아요. 대시보드 '총 순자산'은 자산/부채 항목만으로 계산해요([ADR 0004](adr/0004-net-worth-from-asset-liability.md)).
- 대시보드 화면은 아직 `lib/main.dart` 한 파일(`MainDashboardScreen`)에 있어요. 카테고리 관리(`CategoryView`)와 통계(`StatsView`)는 대시보드 AppBar 버튼으로 열어요.
- 카테고리 삭제는 행을 지우지 않고 `isActive=0`으로 숨겨요. 과거 내역은 원래 카테고리 이름을 계속 보여 줘요([ADR 0006](adr/0006-category-soft-delete.md)). 카테고리 관리 → '숨긴 카테고리'(`HiddenCategoryView`)에서 되살려요([ADR 0008](adr/0008-restore-hidden-categories.md)).
