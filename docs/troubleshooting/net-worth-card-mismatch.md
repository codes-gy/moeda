# 대시보드 '총 순자산' 카드가 실제 순자산(자산 - 부채)이 아닌 수입·지출 합계를 보여 줬어요

## 문제(왜 중요했나)

대시보드 맨 위 '총 순자산 (Net Asset)' 카드와 아래 '자산 · 부채 현황'의 '순자산'이 서로 다른 값을 보여 줬어요.
예를 들어 자산 3,000,000원, 부채 1,000,000원, 수입 내역 500,000원이 있으면 맨 위 카드는 ₩ 500,000, 아래 카드는 ₩ 2,000,000을 보여 줘요.
가계부 앱의 첫 화면 숫자가 틀리면 사용자는 다른 숫자도 믿기 어려워요.

## 분석

- 원인: `lib/main.dart:606`에서 카드가 `netWorthProvider`를 읽었어요. 이 Provider(`lib/features/ledger/controllers/ledger_stats_provider.dart:12`)는 모든 내역 금액의 합(수입 +, 지출 -)이라 현금 흐름 합계예요.
  아래 카드(`lib/main.dart:928`)는 `netAssetLiabilityProvider`(총자산 - 총부채)를 써요.
- 재현 방법: 자산 항목 1개(3,000,000), 부채 항목 1개(1,000,000), 수입 내역 1개(500,000)를 넣고 대시보드를 열면 두 '순자산' 값이 달라요.
- 대안 비교: 라벨만 바꾸기 / 자산 - 부채로 통일 / 두 값을 합산 / 내역-자산 자동 연동. 자세한 비교는 [ADR 0004](../adr/0004-net-worth-from-asset-liability.md)를 보세요.
- 선택: 맨 위 카드를 자산 - 부채로 통일했어요.

## 조치

- `lib/main.dart`: 카드 금액을 `netAssetLiabilityProvider`로 변경, 라벨을 '총 순자산 (자산 - 부채)'로 변경, 금액 Text에 `Key('netWorthAmount')` 추가, 배지 문구를 '순수입 전월 대비'로 명확화
- `lib/features/ledger/controllers/ledger_stats_provider.dart`: `netWorthProvider` 주석을 '누적 수입-지출 합계(순자산 아님)'로 정정
- 테스트: `test/features/dashboard/net_worth_card_test.dart` 추가(위 재현 시나리오 + 음수 순자산), `test/widget_test.dart` 라벨 갱신
- 커밋: 5d46119, PR: improve/high-findings-docs 브랜치의 PR

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 재현 시나리오에서 맨 위 카드 금액 (코드상 기대값) | ₩ 500,000 | ₩ 2,000,000 |
| `net_worth_card_test.dart` 2건 | 2건 실패 (수정 전 코드 `23289cd`) | 2건 통과 (`₩ 2,000,000`, `-₩ 3,000,000` 확인) |
| 전체 `flutter test` (1차 브랜치) | - | 37건 모두 통과 |

측정 방법: 2026-12-05, Docker `ghcr.io/cirruslabs/flutter:stable`(Flutter 3.44.0, Dart 3.12.0)에서 실행했어요.
- 수정 후: 1차 브랜치(`improve/high-findings-docs`) 그대로 `flutter test` → `+37: All tests passed!`
- 수정 전: 커밋 `23289cd` 코드에 이 테스트 파일만 넣고 실행 → 2건 실패. 실패 이유는 '총 순자산 (자산 - 부채)' 라벨이 없어서였어요(수정 전 라벨은 '총 순자산 (Net Asset)'). 즉 수정 전 실패는 금액 비교까지 가기 전에 났어요.
- 맨 위 표의 수정 전 금액(₩ 500,000)은 코드로 계산한 값이고 실행 결과가 아니에요.

> 1차 작업 때는 이 PC에 Flutter SDK가 없어 '미측정'으로 남겼고, 2차 작업에서 Docker로 실제 결과를 채웠어요.
