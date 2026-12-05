# 카테고리를 지우면 과거 내역이 '미분류'로 바뀌었어요

## 문제(왜 중요했나)

모델 주석(`lib/features/category/models/category.dart:33`)은 삭제 시 `isActive=false`로 숨긴다고 했지만,
`CategoryService.deleteCategory`(`lib/features/category/services/category_service.dart:79`)는 행을 지웠어요.
그래서 '식비'를 지우면 그동안 쌓인 식비 내역이 대시보드·내역·통계에서 모두 '미분류'로 보였어요.

## 분석

- 원인: `db.delete('categories', ...)`. `ledgers.categoryId`는 외래 키가 없어 내역은 남지만 이름을 찾을 행이 사라짐.
- 재현: 실제 SQLite에서 `deleteCategory(1)` 후 `fetchCategories()`에 id 1이 없음 → `categoryExpenseBreakdownProvider`가 '미분류'를 돌려줌.
- 대안 비교와 선택은 [ADR 0006](../adr/0006-category-soft-delete.md)을 보세요.

## 조치

- `CategoryService.deleteCategory`: `UPDATE ... isActive=0`
- `CategoryController.deleteCategory`: state에서 빼지 않고 `isActive=false`로 교체
- `activeCategoriesProvider` 추가, 카테고리 관리 화면과 새 내역 다이얼로그에서 사용
- 내역 수정 다이얼로그: 활성 카테고리 + 그 내역이 쓰는 카테고리
- 테스트: `test/features/category/category_soft_delete_test.dart` (실제 SQLite 2건)

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 삭제 후 categories 행 | 삭제됨 | 남음 (`isActive = 0`) |
| 삭제한 카테고리 내역의 통계 이름 | '미분류' (코드상) | '식비' (테스트 통과) |
| 관리 화면·새 내역 선택 목록 | 삭제한 항목 없음 | 삭제한 항목 없음 (유지) |

측정 방법: Docker Flutter 3.44.0에서 `flutter test test/features/category/category_soft_delete_test.dart` 2건 통과. 수정 전 상태는 새 Provider가 없어 컴파일 단계에서 실패했고, '미분류' 표시는 코드 경로로 확인한 값이에요.
