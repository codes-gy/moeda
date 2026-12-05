# 동작 없는 알림 버튼, 적용되지 않는 글꼴, 안 쓰는 코드, 추적되는 CLAUDE.md를 정리했어요

## 문제(왜 중요했나)

- 대시보드 알림 버튼(`lib/main.dart:558`)은 `onPressed: () {}`라 눌러도 아무 일이 없었어요. 사용자는 고장으로 느껴요.
- `ThemeData.fontFamily: 'Pretendard'`(`lib/main.dart:51`)는 pubspec에 글꼴 asset이 없어 적용되지 않았어요. 코드를 읽는 사람이 Pretendard를 쓴다고 오해해요.
- `AppColors`(`lib/main.dart:1138`)는 어디서도 쓰이지 않았고, `pubspec.yaml:2` 설명은 템플릿 문구('A new Flutter project.')였어요.
- `CLAUDE.md`는 `.gitignore:49`에 있으면서도 공개 저장소에 커밋돼 있었고, 이 파일이 읽으라는 `PROGRESS.md`는 무시돼 저장소에 없었어요.

## 분석

- `git grep -n "AppColors\|Pretendard" -- lib test`: 정의·설정 외 참조 0건.
- 알림 기능은 구현이 없어 버튼을 살리려면 새 기능이 필요해요. 이번에는 버튼을 지웠어요(카테고리 관리 버튼이 그 자리에 들어감).
- 글꼴은 asset을 넣는 대신 설정을 지웠어요. 글꼴 파일 라이선스·용량을 따로 정해야 하기 때문이에요.
- CLAUDE.md는 `.gitignore` 의도대로 `git rm --cached`로 추적에서만 뺐어요(로컬 파일은 유지).

## 조치

- `lib/main.dart`: 알림 버튼, `fontFamily`, `AppColors` 제거. `flutter analyze`의 유일한 지적(`prefer_const_constructors`, `LedgerView()`)도 `const`로 수정
- `pubspec.yaml`: description을 앱 설명으로 변경
- `CLAUDE.md`: 저장소 추적 제외
- 테스트: `test/widget_test.dart`에 알림 아이콘·Pretendard 설정이 없는지 확인하는 위젯 테스트 추가

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| 새 위젯 테스트 | 실패 (알림 아이콘 1개 발견) | 통과 |
| `flutter analyze` | 1 issue (info, `lib/main.dart:1084`) | No issues found |
| 저장소에 추적되는 CLAUDE.md | 있음 | 없음 |

측정 방법: Docker Flutter 3.44.0에서 `flutter test test/widget_test.dart`, `flutter analyze`를 수정 전(1차 브랜치)·후로 실행했어요.
