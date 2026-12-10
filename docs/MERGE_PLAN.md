# Merge 계획

2026-12-05 기준 열린 PR과 권장 merge 순서, 예상 충돌, 해결 방법을 정리했어요.
충돌 목록은 로컬 임시 브랜치에서 실제로 `git merge`를 돌려 확인한 결과예요(push하지 않았어요).

## 열린 PR

| PR | 브랜치 → base | 내용 |
| --- | --- | --- |
| #3 | `fix/advancement-2026-11` → `main` | `lib/main.dart` 대시보드를 feature별 views로 분리, 금액 REAL → INTEGER(스키마 v4), README AI 문구 정정, CI(Flutter 3.47.9), CLAUDE.md 삭제 |
| #4 | `chore/dependabot` → `main` | `.github/dependabot.yml` (pub, gradle) |
| #5 | `docs/agent-domain-docs` → `fix/advancement-2026-11` | GLOSSARY.md, ADR 0001~0003 (#3 위에 쌓임) |
| #6 | `improve/high-findings-docs` → `main` | 순자산 카드(자산 - 부채), 앱 제목 정정, 문서, CI(Flutter 3.44.0 컨테이너) |
| #7 | `improve/phase2` → `improve/high-findings-docs` | 카테고리 화면 진입·Soft Delete, 실제 SQLite 테스트, UI 정리, CLAUDE.md 추적 제외 |
| 4차 | `improve/phase4` → `improve/phase2` | 숨긴 카테고리 되살리기, Dependabot·CodeQL |

## 권장 순서

**#3 → #5 → #4 → #6 → #7 → 4차 PR**

- #3을 먼저 넣어요. #5가 #3 위에 쌓여 있고, #3의 파일 분리(`main.dart` 1,112줄 삭제)를 우리 쪽 몇 줄짜리 수정 위로 다시 하는 것보다, 우리 수정을 분리된 파일로 옮기는 쪽이 훨씬 작아요.
- 순서를 반대로(#6·#7 먼저) 해도 충돌 파일 목록은 같아요(`ci.yml`, `README.md`, `app_database.dart`, `main.dart`, `pubspec.lock`). 그러면 #3 쪽에서 파일 분리를 다시 해야 해요.
- #4는 독립적이라 아무 때나 넣어도 돼요. 4차 PR의 `dependabot.yml`은 #4 내용에 `github-actions`만 더한 것이라, #4를 먼저 넣으면 4차 PR에서 add/add 충돌이 나고 4차 쪽 파일을 고르면 돼요(#4를 닫아도 돼요).

## 예상 충돌과 해결 방법 (#3·#5·#4가 main에 들어간 뒤)

### #6을 main에 맞출 때

| 파일 | 충돌 | 해결 |
| --- | --- | --- |
| `lib/main.dart` | content | **main(#3) 쪽 파일을 그대로 쓰고**, #6 수정은 #3이 만든 파일로 옮겨요. 아래 "조용히 빠지는 수정" 참고 |
| `.github/workflows/ci.yml` | add/add | #6 쪽을 써요. 둘 다 `pull_request`에 branches 제한이 없고 job 이름(`analyze-and-test`)도 같아요. #6은 로컬 Docker와 같은 `ghcr.io/cirruslabs/flutter:3.44.0` 컨테이너, #3은 `subosito/flutter-action` + 3.47.9예요 |
| `README.md` | content | #6의 템플릿 구조(핵심 문제와 해결 표 등)를 두고 #3의 사실을 합쳐요: 금액은 원 단위 INTEGER(스키마 v4), 구조 트리에 `core/utils`·`features/dashboard`, CI 배지. AI 문구는 둘 다 '없음'이라 하나만 남겨요. 요구 Dart 버전은 merge 뒤 `pubspec.lock`의 `sdks`를 보고 적어요 |
| `CLAUDE.md` | modify/delete | 삭제 쪽을 골라요(#7도 추적에서 빼요) |

**조용히 빠지는 수정 (충돌로 안 잡혀요)** — `main.dart`를 #3 쪽으로 고르면 아래 수정이 사라지는데 git은 알려 주지 않아요. 직접 옮겨야 해요.

| #6/#7 수정 | 옮길 곳(#3 구조) |
| --- | --- |
| 순자산 카드가 `netAssetLiabilityProvider` 사용, 라벨 '총 순자산 (자산 - 부채)', 배지 '순수입 전월 대비', 금액 `Key('netWorthAmount')` | `lib/features/dashboard/views/net_worth_card.dart` (`asset_stats_provider.dart` import 추가) |
| `MaterialApp`의 `fontFamily: 'Pretendard'` 삭제 | `lib/main.dart` |
| AppBar: 알림 버튼 삭제, '카테고리 관리' 버튼(tooltip) 추가, 통계 버튼 tooltip '통계' | `lib/features/dashboard/views/main_dashboard_screen.dart` (`category_view.dart` import 추가) |
| 새 내역 다이얼로그가 `activeCategoriesProvider` 사용 | `lib/features/ledger/views/add_ledger_dialog.dart` |
| 안 쓰는 `AppColors` 삭제 | `lib/core/theme/app_colors.dart` 파일 삭제(#3에서 옮겨 둔 곳, 참조 없음) |
| `const LedgerView()` | #3의 `recent_transactions_card.dart`에 이미 있어요 |

`test/features/dashboard/net_worth_card_test.dart`, `test/widget_test.dart`, `test/features/category/category_entry_test.dart`가 빠진 수정을 잡아 줘요. 하나라도 실패하면 위 표를 다시 보세요.

### #7을 맞출 때 (#6 다음)

| 파일 | 충돌 | 해결 |
| --- | --- | --- |
| `lib/core/database/app_database.dart` | content | **#3 쪽(v4, `onCreate`/`onUpgrade` static 분리)을 쓰고** #7의 `_pathOverride` 필드와 `useDatabasePathForTesting()`만 더해요. `_open()`의 경로는 `_pathOverride ?? join(await getDatabasesPath(), 'moeda.db')`로 바꿔요 |
| `pubspec.lock` | content | 아무 쪽이나 고른 뒤 Flutter 3.44.0에서 `flutter pub get`으로 다시 만들어요. 두 쪽 다 `sqflite_common_ffi: ^2.4.7`을 dev 의존성으로 넣어서 `pubspec.yaml`은 자동 merge돼요 |
| `lib/main.dart`, `README.md`, `ci.yml` | content/add-add | #6과 같은 방법 |

4차 작업에서 #7 쪽 테스트를 미리 고쳐 두어서(파일 이름 `app_database_legacy_upgrade_test.dart`로 변경, 버전 기대값 `AppDatabase.schemaVersion`, 금액을 정수 원으로), #3의 `app_database_migration_test.dart`와 add/add 충돌이 나지 않고 v4 반올림 때문에 실패하지도 않아요.

### #5와의 관계

- 파일 충돌은 없어요. ADR 번호는 #5가 0001~0003, 우리가 0004~0007, 4차가 0008·0009예요.
- #5의 ADR 0003은 "카테고리 삭제는 지금 하드 삭제"라는 전제로 쓰여 있어요. #7 merge 뒤 이 문장은 ADR 0006(Soft Delete) 기준으로 고쳐야 해요. 외래 키를 걸지 않는다는 결정은 그대로예요(이슈 #2의 2~4번은 아직 안 함).

### 시험 결과

`main` + #3 + #5 + #4 위에 #7(=#6 포함)을 merge하고 위 방법으로 풀었을 때, Docker `ghcr.io/cirruslabs/flutter:stable`(3.44.0)에서
`flutter analyze` No issues found, `flutter test` 55건 통과를 확인했어요(4차 테스트 정리 전 기준. 그때는 우리 테스트 4건이 v4 때문에 실패해서 기대값을 고쳐 돌렸고, 그 수정을 #7에 넣었어요).

## 배포 전 설정

이 앱은 서버나 배포 job이 없어요(스토어 배포 workflow 없음). merge 전후로 확인할 것:

- 브랜치 보호에서 필수 체크를 `analyze-and-test`(CI)로 두면 #3·#6 어느 workflow가 남아도 이름이 같아요.
- CodeQL(4차 PR)은 고급 설정 workflow예요. 저장소 Settings에서 CodeQL "default setup"을 켜면 고급 workflow와 같이 쓸 수 없으니 둘 중 하나만 써요.
- 환경변수·비밀값은 필요 없어요.
