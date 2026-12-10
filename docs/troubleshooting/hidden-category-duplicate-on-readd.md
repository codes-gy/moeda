# 숨긴 카테고리를 같은 이름으로 다시 만들면 통계에서 두 줄로 나뉘었어요

## 문제(왜 중요했나)

2차 PR에서 카테고리 삭제를 숨김(`isActive = 0`)으로 바꿨지만 되살리는 화면이 없었어요. 실수로 '식비'를 지운 사용자가 '식비'를 다시 만들면 새 id가 생겨,
같은 달 통계의 '카테고리별 지출'에 옛 '식비'(숨긴 id로 기록된 내역)와 새 '식비'가 따로 보여요. 합계는 맞아도 사용자는 어느 쪽이 무엇인지 알 수 없어요.

## 분석

- 원인: `CategoryController.addCategory`(`lib/features/category/controllers/category_controller.dart:22`, 수정 전)가 숨긴 카테고리를 보지 않고 항상 `CategoryService.addCategory`로 새 행을 넣음. 통계(`stats_provider.dart`)는 categoryId로 묶음.
- 재현: 실제 SQLite에서 `deleteCategory(1)` 뒤 `addCategory(' 식비 ', expense)` → categories 이름이 `['식비', '급여', ' 식비 ']` (컨트롤러는 공백도 지우지 않았어요. 화면은 trim 후 넘겨서 앱에서는 `'식비'`가 하나 더 생겨요).
- 대안 비교와 선택: [ADR 0008](../adr/0008-restore-hidden-categories.md). 되살리기 화면을 만들고, 같은 이름·유형 재추가는 되살리기로 처리했어요.

## 조치

- `CategoryService.restoreCategory`, `CategoryController.restoreCategory`, `hiddenCategoriesProvider`, `HiddenCategoryView` 추가
- `addCategory`: 이름 trim, 같은 이름·유형의 숨긴 카테고리가 있으면 되살림
- PR: 4차 PR(`improve/phase4`)

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 숨긴 '식비'를 다시 추가한 뒤 categories 행 | 3개 (`식비`, `급여`, `식비`) | 2개 (id 1 '식비'가 다시 활성) |
| 숨긴 카테고리를 되살리는 경로 | 없음 | 카테고리 관리 → '숨긴 카테고리' → '되살리기' |
| `category_restore_test.dart` | 컴파일 실패(기능 없음) | 5건 통과 |

측정 방법: 2026-12-05, Docker `ghcr.io/cirruslabs/flutter:stable`(Flutter 3.44.0). 수정 전 행 수는 `improve/phase2` 코드에 재추가 테스트 1건만 넣어 돌린 결과(`Actual: ['식비', '급여', ' 식비 ']`)예요. 수정 후 전체 `flutter test` 57건 통과.
