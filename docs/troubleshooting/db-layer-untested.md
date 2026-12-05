# DB(서비스) 계층과 마이그레이션이 한 번도 테스트되지 않았어요

## 문제(왜 중요했나)

모든 테스트가 Service를 메모리 Stub으로 바꿔 Controller만 확인했어요(`test/features/asset/asset_controller_test.dart:7`).
실제 SQL, `map['amount'] as double` 같은 형 변환(`lib/features/asset/services/asset_service.dart:10`), `onUpgrade`의 v1→v3 경로(`lib/core/database/app_database.dart:83`)가 깨져도 테스트는 통과했을 거예요.
업그레이드 경로가 틀리면 기존 사용자는 앱을 업데이트하는 순간 데이터를 못 읽게 돼요.

## 분석

- 원인: Service가 `AppDatabase.instance`를 직접 쓰고, `AppDatabase`가 경로를 `getDatabasesPath()`로만 정해서 테스트 DB를 끼울 수 없었어요.
- 대안 비교와 선택은 [ADR 0007](../adr/0007-sqlite-ffi-service-tests.md)을 보세요. `sqflite_common_ffi` + `AppDatabase` 테스트용 경로 주입을 골랐어요.
- 확인하고 싶었던 위험: REAL 컬럼에 정수가 들어갔을 때 `as double`이 실패하는지, v1·v2 파일에서 누락 테이블이 만들어지는지, 기존 행이 남는지.

## 조치

- `pubspec.yaml`: dev_dependencies에 `sqflite_common_ffi: ^2.4.7`
- `lib/core/database/app_database.dart`: `schemaVersion` 상수, `@visibleForTesting useDatabasePathForTesting(path)`
- `test/helpers/sqlite_test_db.dart`: 테스트마다 임시 파일 DB
- `test/core/database/app_database_legacy_upgrade_test.dart`(처음 이름은 `app_database_migration_test.dart`, PR #3의 같은 이름 파일과 겹치지 않게 4차에서 바꿈): 신규 설치 / v1→v3 / v2→v3
- `test/core/database/sqlite_services_test.dart`: Ledger·Asset·Budget·Goal·Category 읽기/쓰기, 정수 금액의 `as double`

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 실제 SQLite로 도는 테스트 수 | 0건 | 9건 (마이그레이션 3 + 서비스 6), 이후 Soft Delete 2건 추가 |
| v1→v3, v2→v3 업그레이드 | 검증 안 됨 | 통과 (테이블 5개, 기존 내역·예산·목표 유지) |
| 정수로 저장된 금액의 `as double` | 검증 안 됨 | 통과 (REAL 컬럼 affinity로 double로 읽힘) |

새 테스트로 기존 코드의 결함은 발견되지 않았어요. 앞으로 스키마나 형 변환을 바꿀 때 회귀를 잡는 용도예요.
측정 방법: Docker `ghcr.io/cirruslabs/flutter:stable`(Flutter 3.44.0)에서 `flutter test test/core`를 실행했어요(9건 통과).
