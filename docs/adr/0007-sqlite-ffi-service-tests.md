# 0007. 서비스·마이그레이션 테스트는 sqflite_common_ffi로 실제 SQLite 파일에 붙여 돌린다

- 상태: 승인됨
- 날짜: 2026-12-05

## 맥락

기존 테스트는 모두 Service를 메모리 Stub으로 바꿔 Controller·Provider·위젯만 확인했습니다(`test/features/asset/asset_controller_test.dart:7` 등).
그래서 실제 SQL, `map['amount'] as double` 같은 형 변환(`lib/features/asset/services/asset_service.dart:10`),
`onUpgrade`의 v1→v3 경로(`lib/core/database/app_database.dart:83`)는 한 번도 실행되지 않았습니다.
Service들은 `AppDatabase.instance`를 직접 쓰고, `AppDatabase`는 경로를 `getDatabasesPath()`로만 정해서 테스트에서 DB를 바꿔 끼울 방법이 없었습니다.

## 결정

- dev_dependencies에 `sqflite_common_ffi`를 추가하고, 테스트에서 `databaseFactory = databaseFactoryFfi`로 바꿉니다.
- `AppDatabase`에 `@visibleForTesting useDatabasePathForTesting(path)`를 추가해 테스트마다 임시 파일 DB를 쓰게 합니다. 앱 동작(기본 경로 `moeda.db`)은 그대로입니다.
- 스키마 버전을 `AppDatabase.schemaVersion` 상수로 뺍니다.
- 마이그레이션 테스트는 v1/v2 스키마를 테스트 안에 그대로 적어 파일을 만든 뒤 `AppDatabase`로 다시 엽니다.

## 검토한 대안

| 대안 | 장점 | 단점 | 고르지 않은 이유 |
| --- | --- | --- | --- |
| A. ffi + 테스트용 경로 주입 (선택) | Service 코드를 안 바꾸고 실제 SQL 실행. 변경이 `AppDatabase` 한 곳 | 싱글턴에 테스트 전용 메서드가 생김 | - |
| B. Service 생성자에 `Database`/`AppDatabase` 주입 | 의존성이 명확함 | 5개 Service와 Provider를 모두 고쳐야 함 | 이번 범위에서는 변경이 큼 |
| C. `integration_test`로 기기에서 실행 | 실제 플랫폼 플러그인 사용 | 에뮬레이터 필요, CI가 무거움 | Docker/CI에서 돌리기 어려움 |
| D. Stub 테스트만 유지 | 빠름 | DB 계층 회귀를 못 잡음 | 문제 자체가 해결되지 않음 |

## 결과

- 마이그레이션 3건, 서비스 6건, Soft Delete 2건이 실제 SQLite로 돕니다(Docker Flutter 3.44.0에서 통과).
- 테스트를 돌릴 때 sqlite3 네이티브 라이브러리가 필요합니다. `ghcr.io/cirruslabs/flutter:stable` 이미지에서는 추가 설치 없이 돌았습니다.
- `flutter pub add`가 Flutter 3.44.0 기준으로 `pubspec.lock`을 다시 풀면서 matcher·test_api·vector_math 등 일부 전이 의존성 버전이 내려갔습니다.
