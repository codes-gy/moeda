# 통계 화면에서 지난달을 봐도 '이번 달 지출 내역이 없습니다'라고 나왔어요

## 문제(왜 중요했나)

통계 화면은 월을 앞뒤로 넘길 수 있는데, '카테고리별 지출'의 빈 상태 문구가 `'이번 달 지출 내역이 없습니다.'`로 고정돼 있었어요(`lib/features/stats/views/stats_view.dart:99`).
지난달을 보고 있는데 '이번 달'이라고 나오면 사용자는 어느 달 데이터인지 헷갈려요.

## 분석

- 원인: 빈 상태 `Text`가 `const` 문자열이고 `selectedStatsMonthProvider`를 읽지 않음.
- 선택: 월 선택기와 같은 형식('YYYY년 M월')으로 선택한 월을 넣었어요.

## 조치

- `lib/features/stats/views/stats_view.dart`: `selectedStatsMonthProvider`를 읽어 `'${month.year}년 ${month.month}월 지출 내역이 없습니다.'`
- 테스트: `test/features/stats/stats_view_test.dart` (2026년 3월 → 이전 달 이동 시 2월 문구)

## 결과

| 지표 | 수정 전 | 수정 후 |
| --- | --- | --- |
| `stats_view_test.dart` | 실패 ('2026년 3월 …' 0건) | 통과 |

측정 방법: Docker Flutter 3.44.0에서 `flutter test test/features/stats/stats_view_test.dart`를 수정 전·후로 실행했어요.
