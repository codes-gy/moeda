# 쌓인 PR(#6, #7)에서 CI가 한 번도 돌지 않았어요

## 문제(왜 중요했나)

1차 PR(#6)은 Flutter SDK 없이 만들어져 테스트를 돌리지 못했고, 2차 PR(#7)은 로컬 Docker로만 확인했어요. 우리 브랜치에는 `.github/workflows`가 없어서 GitHub에서는 아무 검증도 돌지 않았어요.
CI가 있는 열린 PR #3의 workflow는 #3 브랜치에만 있어서, base가 `improve/high-findings-docs`인 #7에는 적용되지 않아요.

## 분석

- 원인: 우리 브랜치(`main`에서 갈라짐)에 workflow 파일이 없음. `main`에도 없음.
- 추가로 찾은 것: #6 브랜치 단독으로 `flutter analyze`를 돌리면 `lib/main.dart:1084` `prefer_const_constructors` info 1건으로 종료 코드 1. CI를 넣으면 바로 실패할 상태였어요(#7에서는 고쳐져 있었음).
- 선택: 가장 아래 브랜치(#6)에 workflow를 넣고 위로 merge. `pull_request`에 branches 제한을 두지 않아 base가 어떤 브랜치든 돌게 했어요. Flutter 버전은 로컬 검증과 같은 Docker 이미지로 맞췄어요([ADR 0009](../adr/0009-security-automation.md)).

## 조치

- `.github/workflows/ci.yml` 추가(#6 브랜치, 커밋 `d5790af`), `const LedgerView()` 수정(커밋 `1c2bacc`), #7로 merge
- 4차 PR: `flutter pub get --enforce-lockfile`로 강화

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| #6 CI | 없음 | `analyze-and-test` pass (1m26s) |
| #7 CI | 없음 | `analyze-and-test` pass (1m27s) |
| #6 단독 `flutter analyze` | 1 issue (EXIT=1) | No issues found |

측정 방법: `gh pr checks 6`, `gh pr checks 7` (2026-12-05). analyze는 Docker Flutter 3.44.0에서 수정 전·후 실행.
