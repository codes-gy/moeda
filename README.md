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
| 카테고리 관리 화면을 여는 경로가 없어 기본 카테고리 2개만 쓸 수 있었음 | 대시보드 AppBar에 '카테고리 관리' 버튼 추가 | [문제 해결 기록](docs/troubleshooting/category-view-unreachable.md) |
| 테스트가 모두 Stub이라 실제 SQLite 읽기/쓰기와 v1→v3 마이그레이션이 검증되지 않았음 | sqflite_common_ffi로 실제 SQLite 파일 테스트 추가 ([ADR 0007](docs/adr/0007-sqlite-ffi-service-tests.md)) | [문제 해결 기록](docs/troubleshooting/db-layer-untested.md) |
| 카테고리를 지우면 과거 내역이 '미분류'로 바뀌었음 | 행을 지우지 않고 isActive=false로 숨김 ([ADR 0006](docs/adr/0006-category-soft-delete.md)) | [문제 해결 기록](docs/troubleshooting/category-hard-delete.md) |
| 통계 화면에서 지난달을 봐도 '이번 달 지출 내역이 없습니다'로 나옴 | 선택한 연·월을 문구에 표시 | [문제 해결 기록](docs/troubleshooting/stats-empty-month-label.md) |
| 눌러도 반응 없는 알림 버튼, 적용되지 않는 글꼴 설정, 안 쓰는 코드 | 제거하고 `flutter analyze` 지적 0건으로 정리 | [문제 해결 기록](docs/troubleshooting/dead-ui-and-repo-cleanup.md) |
| 숨긴 카테고리를 되살릴 수 없고, 같은 이름으로 다시 만들면 통계에서 두 줄로 나뉨 | 숨긴 카테고리 화면에서 되살리기, 같은 이름·유형 재추가는 되살리기로 처리 ([ADR 0008](docs/adr/0008-restore-hidden-categories.md)) | [문제 해결 기록](docs/troubleshooting/hidden-category-duplicate-on-readd.md) |
| 우리 PR 브랜치에 CI가 없어 쌓인 PR이 검증되지 않음 | 로컬과 같은 Flutter 이미지로 analyze·test CI, Dependabot·CodeQL(actions) 추가 ([ADR 0009](docs/adr/0009-security-automation.md)) | [문제 해결 기록](docs/troubleshooting/stacked-pr-ci-missing.md) |

## 주요 기능

- **대시보드**: 총 순자산(총자산 - 총부채), 이번 달 수입/지출, 예산 잔액·진행률, 지출 속도 경고 배지를 한 화면에서 확인
- **내역 관리**: 수입/지출 추가·수정·삭제, 카테고리 연동
- **카테고리**: 대시보드 AppBar의 '카테고리 관리' 버튼에서 수입/지출/이체 카테고리 추가·삭제. 삭제는 숨김 처리라 과거 내역에는 원래 이름이 남고, '숨긴 카테고리' 화면에서 되살릴 수 있음 (이체 카테고리는 만들 수 있지만 내역 입력 화면은 수입/지출만 고를 수 있어요)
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
flutter analyze
flutter test
```

Flutter SDK가 없으면 Docker 이미지로 돌릴 수 있습니다.

```bash
docker run --rm -v "$PWD:/app" -w /app ghcr.io/cirruslabs/flutter:stable \
  bash -c "flutter pub get && flutter analyze && flutter test"
```

2026-12-05 기준 결과(Docker `ghcr.io/cirruslabs/flutter:stable`, Flutter 3.44.0 / Dart 3.12.0, Docker Desktop 12 CPU): `flutter analyze` No issues found, `flutter test` 57건 모두 통과.

PR과 `main` push마다 GitHub Actions(`.github/workflows/ci.yml`)가 같은 이미지(`ghcr.io/cirruslabs/flutter:3.44.0`)로 `flutter pub get --enforce-lockfile`, `flutter analyze`, `flutter test`를 돌립니다.

- `test/features/*` — 도메인별 Controller·파생 Provider 단위 테스트 (Service를 인메모리 Stub으로 `override`)
- `test/core/database/*` — `sqflite_common_ffi`로 실제 SQLite 파일에 붙인 서비스 읽기/쓰기, v1·v2→v3 마이그레이션 테스트
- `test/features/category/*` — 카테고리 관리 화면 진입, Soft Delete·되살리기(실제 SQLite), 숨긴 카테고리 화면
- `test/features/stats/stats_view_test.dart` — 통계 빈 상태 문구에 선택한 월 표시
- `test/features/dashboard/net_worth_card_test.dart` — 대시보드 '총 순자산' 카드가 자산 - 부채를 보여 주는지 확인
- `test/widget_test.dart` — 대시보드 스모크 테스트, 앱 제목 확인, 동작 없는 알림 버튼·Pretendard 설정이 없는지, AppBar 아이콘 버튼마다 tooltip이 있는지 확인

## 알려진 한계와 다음 계획

- 스크린샷이 아직 없습니다.
- 데이터는 기기 안에만 있어서 백업·기기 간 동기화가 없습니다.
- 수입·지출 내역과 자산/부채 항목은 서로 연결되지 않습니다. 내역을 기록해도 자산 금액은 바뀌지 않으므로 자산/부채 항목은 직접 갱신해야 합니다.
- AI 기반 소비 분석 같은 기능은 없습니다. 넣는다면 별도 설계(ADR)부터 필요합니다.
- 카테고리 이름·색상 수정 기능이 없습니다.
- 이체 유형 카테고리는 관리 화면에서 만들 수 있지만, 내역 추가·수정 화면은 수입/지출 카테고리만 보여 줘서 이체 내역을 기록할 수 없습니다.
- 알림 기능은 없습니다(동작하지 않던 알림 버튼은 제거했습니다).
- 앱 글꼴은 시스템 기본 글꼴입니다. 별도 글꼴을 쓰려면 글꼴 파일을 asset으로 넣어야 합니다.
- 실제 SQLite 테스트는 `AppDatabase.instance` 싱글턴의 경로를 테스트에서 바꾸는 방식이라, Service에 DB를 직접 주입하는 구조는 아닙니다([ADR 0007](docs/adr/0007-sqlite-ffi-service-tests.md)).
- 화면 테스트는 위젯 테스트까지만 있고, 실제 기기에서 도는 `integration_test`는 없습니다.
- CodeQL은 Dart를 지원하지 않아 workflow 파일(`actions`)만 분석합니다([ADR 0009](docs/adr/0009-security-automation.md)).
- 열린 PR #3·#4·#5와의 merge 순서와 충돌 해결 방법은 [docs/MERGE_PLAN.md](docs/MERGE_PLAN.md)에 있습니다.

## 라이선스

[MIT](LICENSE)
