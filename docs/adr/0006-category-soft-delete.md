# 0006. 카테고리 삭제는 행을 지우지 않고 isActive=false로 숨긴다

- 상태: 승인됨
- 날짜: 2026-12-05

## 맥락

`Category.isActive` 주석(`lib/features/category/models/category.dart:33`)은 "삭제 시 실제 레코드를 지우면 과거 지출 내역과의 연결이 깨지므로 false로 바꿔 숨긴다"고 적고 있었지만,
`CategoryService.deleteCategory`(`lib/features/category/services/category_service.dart:79`)는 `DELETE`로 행을 지웠습니다.
`ledgers.categoryId`에는 외래 키가 없어서, 지운 카테고리를 쓰던 내역은 대시보드·내역 화면·통계에서 모두 '미분류'로 보였습니다.

## 결정

- `deleteCategory`는 `isActive = 0`, `updatedAt`만 갱신합니다.
- `categoryProvider`는 숨긴 카테고리도 들고 있어 과거 내역의 이름 조회에 씁니다.
- 새로 고를 수 있는 목록(카테고리 관리 화면, 새 내역 추가 다이얼로그)은 `activeCategoriesProvider`(활성만)를 씁니다.
- 내역 수정 다이얼로그는 활성 카테고리 + 그 내역이 이미 쓰는 카테고리를 보여 줍니다(드롭다운 초기값이 목록에 없어 생기는 오류 방지).

## 검토한 대안

| 대안 | 장점 | 단점 | 고르지 않은 이유 |
| --- | --- | --- | --- |
| A. Soft Delete (선택) | 스키마 변경 없음(isActive 컬럼이 이미 있음). 과거 내역 이름 유지 | 숨긴 카테고리를 되살리는 UI가 아직 없음 | - |
| B. 그대로 Hard Delete, 주석만 고치기 | 코드 변경 최소 | 과거 내역이 '미분류'로 바뀌는 문제가 남음 | 사용자 데이터 표시가 깨짐 |
| C. 삭제 시 연결된 내역도 함께 삭제(CASCADE) | 데이터 일관성 | 사용자가 모르는 사이에 내역이 사라짐 | 가계부에서 기록 손실은 받아들이기 어려움 |
| D. 내역이 있으면 삭제 금지 | 연결이 깨지지 않음 | 안 쓰는 카테고리를 정리할 수 없음 | 사용성이 떨어짐 |

## 결과

- 지운 카테고리를 쓰던 내역은 원래 이름으로 보입니다(`test/features/category/category_soft_delete_test.dart`).
- 같은 이름으로 다시 추가하면 새 id의 카테고리가 생깁니다. 숨긴 카테고리 복원 기능은 없습니다. (4차에서 [ADR 0008](0008-restore-hidden-categories.md)로 바뀜: 되살리기 화면 추가, 같은 이름·유형 재추가는 되살리기)
- `addCategory`의 `displayOrder`는 숨긴 행을 포함한 개수로 정해집니다(정렬 순서에만 영향).

## 다른 PR·이슈와의 관계

- 이슈 #2의 제안 1번(소프트 삭제)을 이 결정으로 처리합니다. 제안 2~4번(스키마 v5에서 고아 내역 재할당, `ledgers.categoryId` 외래 키, `PRAGMA foreign_keys = ON`)은 하지 않았습니다.
- 열린 PR #5의 ADR 0003("카테고리 소프트 삭제 전까지 외래 키를 걸지 않는다")은 "카테고리 삭제는 지금 하드 삭제"라는 전제로 쓰여 있습니다. 이 PR이 먼저 merge되면 그 전제 문장은 이 ADR 기준으로 고쳐야 하고, 외래 키를 걸지 않는다는 결정 자체는 그대로 유효합니다(docs/MERGE_PLAN.md).
