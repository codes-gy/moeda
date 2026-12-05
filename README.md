# moeda (모으다)

> 수입·지출, 예산, 저축 목표, 자산/부채를 기기 안(SQLite)에 기록하고 한 대시보드에서 보는 개인 가계부 앱 (AI 기능 없음)

![Flutter](https://img.shields.io/badge/Flutter-3.44%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12%2B-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-6f42c1)
![SQLite](https://img.shields.io/badge/DB-SQLite-003B57?logo=sqlite&logoColor=white)
![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20Android-lightgrey)

**moeda**는 수입·지출 기록부터 예산 관리, 저축 목표, 자산/부채 현황, 카테고리별·기간별 통계까지 한눈에 관리할 수 있는 가계부 앱입니다.
모든 데이터는 기기의 SQLite(`moeda.db`)에만 저장되고, 서버나 외부 API를 부르지 않습니다. 대시보드의 지표(예산 진행률, 오늘의 권장 지출액, 지출 속도 경고 등)는 모두 규칙 기반 계산입니다.

## 시연

<!-- TODO: 실제 실행 화면 스크린샷 추가 (대시보드 | 통계 | 내역) -->

## 맡은 부분

저장소 커밋 기준 1인 개발입니다. 기획, Flutter UI, Riverpod 상태 관리, SQLite 스키마·마이그레이션, 단위/위젯 테스트를 모두 맡았습니다.

## 핵심 문제와 해결

| 문제 | 해결 | 결과 |
| --- | --- | --- |
| 대시보드 '총 순자산' 카드가 수입·지출 합계를 보여 줘서 같은 화면의 순자산(자산 - 부채)과 값이 달랐음 | 카드를 자산 - 부채 기준으로 통일 ([ADR 0004](docs/adr/0004-net-worth-from-asset-liability.md)) | [문제 해결 기록](docs/troubleshooting/net-worth-card-mismatch.md) |
| README·앱 제목에 'AI 자산관리 비서'라고 적혀 있었지만 AI 기능이 없었음 | AI 기능을 넣지 않고 설명을 실제 기능에 맞춤 ([ADR 0005](docs/adr/0005-describe-app-without-ai-claim.md)) | [문제 해결 기록](docs/troubleshooting/ai-assistant-claim.md) |

## 주요 기능

- **대시보드**: 총 순자산(총자산 - 총부채), 이번 달 수입/지출, 예산 잔액·진행률, 지출 속도 경고 배지를 한 화면에서 확인
- **내역 관리**: 수입/지출 추가·수정·삭제, 카테고리 연동
- **카테고리**: 수입/지출 항목 분류
- **예산**: 월별 예산 설정, 잔액·진행률·오늘의 권장 지출액 자동 계산
- **저축 목표**: 목표 금액 대비 진행률 관리, 추가·수정·삭제
- **자산/부채**: 보유 자산·부채 항목 관리, 총자산/총부채/순자산 요약
- **통계**: 카테고리별 지출 비중, 최근 6개월 수입/지출 추이 차트

## 기술 스택과 고른 이유

| 영역 | 선택 | 이유 |
| --- | --- | --- |
| Framework | Flutter | 한 코드로 iOS·Android를 함께 지원 |
| State Management | [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) (`StateNotifier` 패턴) | 파생 값(합계·진행률)을 `Provider`로 나누고, 테스트에서 Service를 `override`해 DB 없이 검증할 수 있음 |
| Local Persistence | [sqflite](https://pub.dev/packages/sqflite) (SQLite) | 개인 가계부 데이터를 서버 없이 기기 안에만 저장 |

## 프로젝트 구조

기능(도메인) 단위로 폴더를 나누는 Feature-first 구조를 따릅니다. 자세한 데이터 흐름은 [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)를 보세요.

```
lib/
├── main.dart            # 앱 진입점 + 대시보드 화면
├── core/
│   └── database/        # 데이터베이스
└── features/
    ├── ledger/           # 수입/지출 내역
    ├── category/         # 카테고리
    ├── budget/           # 월별 예산
    ├── goal/              # 저축 목표
    ├── asset/             # 자산/부채
    └── stats/             # 통계 화면
```

각 도메인은 다음 계층으로 구성됩니다.

- `models/` — 데이터 모델
- `services/` — SQLite 접근 (`AppDatabase.instance` 경유)
- `controllers/` — Riverpod `StateNotifier` 기반 상태·비즈니스 로직
- `views/` — `ConsumerWidget` 기반 UI

## 시작하기

### 요구 사항

- Flutter SDK 3.44 이상 (Dart 3.12 이상, `pubspec.lock`의 `sdks` 기준)
- iOS 시뮬레이터 또는 Android 에뮬레이터/실기기

> `pubspec.yaml`의 `environment.sdk`는 `>=3.1.5`로 적혀 있지만, 잠긴 의존성(`pubspec.lock`)이 실제로 요구하는 최소 버전은 Dart 3.12 / Flutter 3.44입니다.

### 실행 방법

```bash
flutter pub get
flutter run
```

환경변수나 API 키는 필요 없습니다.

## 테스트 실행 방법

```bash
flutter test
```

- `test/features/*` — 도메인별 Controller·파생 Provider 단위 테스트 (Service를 인메모리 Stub으로 `override`)
- `test/features/dashboard/net_worth_card_test.dart` — 대시보드 '총 순자산' 카드가 자산 - 부채를 보여 주는지 확인
- `test/widget_test.dart` — 대시보드 스모크 테스트, 앱 제목 확인

## 알려진 한계와 다음 계획

- 스크린샷이 아직 없습니다.
- 데이터는 기기 안에만 있어서 백업·기기 간 동기화가 없습니다.
- 수입·지출 내역과 자산/부채 항목은 서로 연결되지 않습니다. 내역을 기록해도 자산 금액은 바뀌지 않으므로 자산/부채 항목은 직접 갱신해야 합니다.
- AI 기반 소비 분석 같은 기능은 없습니다. 넣는다면 별도 설계(ADR)부터 필요합니다.

## 라이선스

[MIT](LICENSE)
