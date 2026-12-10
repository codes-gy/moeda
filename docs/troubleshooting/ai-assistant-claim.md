# README와 앱 제목에 'AI 자산관리 비서'라고 적혀 있지만 AI 기능이 없었어요

## 문제(왜 중요했나)

README 첫 줄과 앱 제목(작업 전환 화면, AppBar)에 'AI 비서'라고 적혀 있었어요. 실제로는 AI 기능이 없어서,
사용자나 리뷰어가 기능을 찾다가 신뢰를 잃을 수 있었어요.

## 분석

- 원인 위치: `README.md:3`, `lib/main.dart:43`(`MaterialApp.title`), `lib/main.dart:543`(AppBar 제목)
- 확인 방법: `pubspec.yaml` 의존성은 `flutter_riverpod`, `sqflite`, `path`, `cupertino_icons`뿐이고, `lib/` 전체에 HTTP 호출이나 AI 관련 코드가 없어요.
  대시보드 지표(예산 진행률, 오늘의 권장 지출액, 지출 속도 경고)는 모두 규칙 기반 계산이에요.
- 대안 비교: 설명 수정 / AI 기능 구현 / 그대로 두기. 자세한 비교는 [ADR 0005](../adr/0005-describe-app-without-ai-claim.md)를 보세요.
- 선택: AI 기능을 넣지 않고 설명을 실제 기능에 맞췄어요.

## 조치

- `lib/main.dart`: `MaterialApp.title`, AppBar 제목을 `moeda`로 변경
- `README.md`: 한 줄 설명을 로컬 SQLite 기반 개인 가계부(AI 기능 없음)로 수정
- 테스트: `test/widget_test.dart`에 앱 제목이 `moeda`이고 화면에 'AI'·'비서' 문구가 없는지 확인하는 위젯 테스트 추가
- 커밋: 15a7e75, PR: improve/high-findings-docs 브랜치의 PR

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| `lib/` 안의 'AI 비서' 문구 (`git grep -n 비서 -- lib`) | 2곳 (`23289cd`) | 0곳 |
| README 한 줄 설명(`README.md:3`)의 AI 주장 | 있음 | 없음 |
| 위젯 테스트 (`앱 제목에 구현되지 않은 AI 비서 문구가 없다`) | 실패 (`Expected: 'moeda'`, `Actual: 'AI 자산관리 비서'`, 커밋 `23289cd`) | 통과 |

측정 방법: 문구 개수는 수정 전 커밋(`23289cd`)과 수정 후 작업 트리에서 `git grep -n 비서 -- lib`로 직접 확인했어요. README '핵심 문제와 해결' 표에는 문제 설명으로 이 문구가 남아 있어요. 위젯 테스트는 Flutter SDK 3.44 이상 환경에서 `flutter test test/widget_test.dart`로 실행해요.
2026-12-05, Docker `ghcr.io/cirruslabs/flutter:stable`(Flutter 3.44.0)에서 실제로 실행했어요. 수정 전 결과는 커밋 `23289cd` 코드에 1차 브랜치의 `test/widget_test.dart`를 넣어 돌린 값이에요.
(1차 작업 때는 Flutter SDK가 없어 '미측정'이었어요.)
