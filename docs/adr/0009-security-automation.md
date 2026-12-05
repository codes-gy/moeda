# 0009. Dependabot·CodeQL(actions)·비밀값 스캔으로 보안 점검을 자동화하고, CI는 로컬 Docker와 같은 Flutter 이미지로 돌린다

- 상태: 승인됨
- 날짜: 2026-12-05

## 맥락

이 저장소의 우리 PR 브랜치에는 CI가 없었고, 의존성 업데이트·코드 스캔·비밀값 스캔도 꺼져 있었습니다(`gh api repos/codes-gy/moeda`의 `secret_scanning: disabled`).
로컬 검증은 Docker `ghcr.io/cirruslabs/flutter:stable`(Flutter 3.44.0 / Dart 3.12.0)로 하고 있었는데, 열린 PR #3의 CI는 `subosito/flutter-action`으로 Flutter 3.47.9를 받아서 로컬과 CI의 Flutter 버전이 달랐습니다.
앱 코드는 Dart이고, CodeQL은 Dart를 지원하지 않습니다. 네이티브 코드는 Flutter 템플릿 그대로인 `MainActivity.kt`(Kotlin), `AppDelegate.swift`(Swift)뿐입니다.

## 결정

- CI(`.github/workflows/ci.yml`): job을 `ghcr.io/cirruslabs/flutter:3.44.0` 컨테이너에서 돌리고 `flutter pub get --enforce-lockfile` → `flutter analyze` → `flutter test`. `pull_request`에 branches 제한을 두지 않아 쌓인 PR에서도 돕니다. 배포 job은 없습니다.
- Dependabot(`.github/dependabot.yml`): pub(`/`), gradle(`/android`), github-actions(`/`), 주 1회(월요일 09:00 KST), PR 수 제한 5. pub·gradle 블록은 열린 PR #4와 같게 맞췄습니다.
- CodeQL(`.github/workflows/codeql.yml`): `actions` 언어만(빌드 없음), PR·main push·주 1회(월요일).
- 저장소 설정: secret scanning, push protection, private vulnerability reporting을 켰습니다(`gh api`, 2026-12-05).

## 검토한 대안

| 대안 | 장점 | 단점 | 고르지 않은 이유 |
| --- | --- | --- | --- |
| CodeQL `java-kotlin`/`swift` 추가 | 네이티브 코드도 스캔 | Flutter Android/iOS 빌드가 필요(iOS는 macOS 러너). 스캔할 코드는 템플릿 몇 줄 | 비용에 비해 얻는 것이 거의 없음 |
| CodeQL default setup(저장소 설정) | workflow 파일 불필요 | 고급 workflow와 함께 못 씀. 언어 선택이 java-kotlin·swift로 잡혀 빌드 필요 | 위와 같은 이유 |
| CI에서 `subosito/flutter-action` + 버전 지정 | 캐시 설정이 쉬움 | 로컬 Docker 이미지와 설치 경로가 달라 버전을 두 군데서 맞춰야 함 | 같은 이미지를 쓰면 "로컬에선 되는데 CI에선 안 됨"이 줄어듦 |
| `flutter pub get`(잠금 파일 강제 안 함) | Flutter 버전이 달라도 통과 | 잠금 파일이 조용히 다시 풀려도 모름 | 2차 PR에서 잠금 파일을 3.44.0 기준으로 맞춰 두었으니 강제할 수 있음 |

## 결과

- Dart 코드는 CodeQL 대상이 아니라서, Dart 쪽 보안 점검은 `flutter analyze`와 Dependabot(pub)에 기댑니다.
- Flutter를 올릴 때는 `ci.yml`의 이미지 태그, README의 Docker 명령, `pubspec.lock`을 함께 바꿔야 합니다(`--enforce-lockfile`이 어긋나면 실패시킴).
- secret scanning·push protection은 공개 저장소라 켤 수 있었습니다.
