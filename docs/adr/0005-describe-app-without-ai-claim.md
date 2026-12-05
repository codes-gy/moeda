# 0005. AI 기능을 새로 넣지 않고 앱 설명을 실제 기능(로컬 가계부)에 맞춘다

- 상태: 승인됨
- 날짜: 2026-12-04

## 맥락

README 첫 줄(`README.md:3`)과 앱 제목(`lib/main.dart:43` `MaterialApp.title`, `lib/main.dart:543` AppBar)에
'AI 자산관리 비서'라고 적혀 있었습니다. 하지만 의존성은 `flutter_riverpod`, `sqflite`, `path`(+ `cupertino_icons`)뿐이고
(`pubspec.yaml:30` 부근), AI 모델이나 외부 API를 부르는 코드가 없습니다. 대시보드 지표는 모두 규칙 기반 계산입니다.

## 결정

AI 기능을 새로 만들지 않고, 설명을 실제 동작에 맞춥니다.

- `MaterialApp.title`과 AppBar 제목을 `moeda`로 바꿉니다(Android `android:label="moeda"`, iOS `CFBundleDisplayName`=`Moeda`와 맞춤).
- README 한 줄 설명을 '기기 안(SQLite)에 기록하는 개인 가계부 앱 (AI 기능 없음)'으로 고칩니다.

## 검토한 대안

| 대안 | 장점 | 단점 | 고르지 않은 이유 |
| --- | --- | --- | --- |
| A. 설명을 실제 기능에 맞춤 (선택) | 변경이 작고 거짓 주장이 바로 사라짐 | 'AI'라는 홍보 문구가 없어짐 | - |
| B. LLM API를 붙여 AI 비서 기능 구현 | 문구와 기능이 맞게 됨 | API 키 관리, 개인 금융 데이터의 외부 전송, 비용, 오프라인 동작 상실 | 지금 앱의 로컬 전용 성격과 충돌하고, 설계 없이 넣을 기능이 아님 |
| C. 규칙 기반 지표를 'AI'라고 계속 부름 | 변경 없음 | 사실이 아닌 주장 | 포트폴리오·사용자 모두에게 오해를 줌 |

## 결과

- README, 앱 제목, 실제 기능이 일치합니다.
- AI 기능이 필요해지면 데이터 전송·키 관리 방식을 포함한 새 ADR부터 작성해야 합니다.
