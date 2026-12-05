# 카테고리 관리 화면을 열 방법이 없어 기본 카테고리 2개만 쓸 수 있었어요

## 문제(왜 중요했나)

`CategoryView`(`lib/features/category/views/category_view.dart:8`)는 만들어져 있었지만 앱 어디에서도 import하거나 `Navigator.push`하지 않았어요.
그래서 사용자는 처음 들어 있는 '식비', '급여' 말고는 카테고리를 추가할 수 없었고, README의 '카테고리' 기능은 실제로 쓸 수 없었어요.

## 분석

- 원인: `lib/main.dart`의 import 목록과 대시보드 AppBar `actions`에 카테고리 화면으로 가는 경로가 없음. `git grep CategoryView -- lib`로 정의 파일 외 참조가 0건임을 확인했어요.
- 재현: 앱을 열면 AppBar에는 통계·알림 버튼만 있고, 내역 추가 다이얼로그의 카테고리 드롭다운에는 기본 2개만 나와요.
- 대안: AppBar 아이콘 / 하단 탭 도입 / 내역 추가 다이얼로그 안에 '새 카테고리' 항목. 하단 탭은 대시보드 구조를 크게 바꿔야 하고, 다이얼로그 안 추가는 삭제 경로가 없어요.
- 선택: 통계 버튼과 같은 방식으로 AppBar에 '카테고리 관리' 아이콘 버튼을 추가했어요.

## 조치

- `lib/main.dart`: AppBar에 `Icons.category_outlined` 버튼(tooltip '카테고리 관리') → `CategoryView`로 이동
- 테스트: `test/features/category/category_entry_test.dart` (버튼 탭 → 화면 열림 → '교통비' 추가 → 목록·서비스 반영)
- PR: `improve/phase2` 브랜치의 PR

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| `category_entry_test.dart` | 실패 (`find.byTooltip('카테고리 관리')` 0건) | 통과 |
| 앱에서 CategoryView로 가는 경로 | 0개 | 1개 (대시보드 AppBar) |

측정 방법: Docker `ghcr.io/cirruslabs/flutter:stable`(Flutter 3.44.0, Dart 3.12.0)에서 `flutter test test/features/category/category_entry_test.dart`를 수정 전·후로 실행했어요.
