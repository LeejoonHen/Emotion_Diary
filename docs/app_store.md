# App Store 출시 가이드

## 앱 정보

| 항목 | 값 |
| --- | --- |
| 이름 | 무디 (이미 있으면 "무디 - 감정 일기") |
| 부제 (30자) | 일기로 읽는 오늘의 감정 |
| 번들 ID | `com.chanhee03.moodi` |
| SKU | `moodi` |
| 기본 언어 | 한국어 |
| 카테고리 | 라이프스타일 (보조: 생산성) |
| 가격 | 무료 |
| 지원 기기 | iPhone 전용, iOS 15.0 이상 |
| 개인정보처리방침 URL | https://chanhee03.github.io/reading_mood_with_text/privacy |
| 지원 URL | https://github.com/Chanhee03/reading_mood_with_text/issues |

### 설명

```
오늘 하루를 적으면, 무디가 일기 속 감정을 읽어드려요.

• 감정 분석: 플루치크의 8가지 기본 감정(기쁨·신뢰·공포·놀람·슬픔·혐오·분노·기대) 중 주 감정과 부 감정, 감정의 강도를 알려줘요. 두 감정이 섞인 합성 감정(예: 기쁨 + 슬픔 = 씁쓸함)도 보여줘요.
• 해양이 캐릭터: 감정마다 다른 해양이 이미지로 오늘의 감정을 표현해요.
• 감정 캘린더: 매일의 감정이 캘린더에 스티커처럼 쌓여요.
• 대응 코멘트: 힘든 감정이 강하게 나타난 날엔 지금 해볼 수 있는 작은 방법을 건네요.
• NFC 전자잉크: 감정 이미지를 무디 NFC 전자잉크 키링(Waveshare 2.7인치)으로 보내 들고 다닐 수 있어요.

일기는 기기에만 저장돼요. 분석할 때만 일기 내용이 AI(OpenAI)로 전송되며, 처음 분석할 때 동의를 받아요.
무디는 의료 서비스가 아니며, 감정 분석 결과는 참고용이에요.
```

### 키워드 (100자)

```
감정일기,일기,감정,감정분석,무드,기분,다이어리,마음,감정기록,AI일기,캘린더,NFC
```

## 앱 개인정보 (App Privacy)

App Store Connect > 앱 개인정보에서 아래처럼 답합니다. `ios/Runner/PrivacyInfo.xcprivacy`와 같은 내용입니다.

- 데이터 수집: **예**
- 수집 항목: **사용자 콘텐츠 > 기타 사용자 콘텐츠** (일기 내용)
  - 사용 목적: 앱 기능
  - 사용자와 연결: 아니요 (계정이 없음)
  - 추적에 사용: 아니요

## 연령 등급

모든 질문에 "없음"으로 답하면 4+입니다. 일기에 사용자가 직접 쓰는 내용은 "사용자 생성 콘텐츠"가 아닙니다(다른 사용자와 공유되지 않음).

## 심사 메모 (App Review Information > Notes)

```
무디는 일기를 쓰면 AI(OpenAI)가 감정을 분석해 보여주는 앱입니다. 로그인은 없습니다.

[테스트 방법]
1. 홈에서 "오늘 일기 쓰기"를 누르고 일기를 쓴 뒤 "분석하기"를 누릅니다.
2. 처음 분석할 때 AI 전송 동의 창이 뜹니다. "동의하고 분석"을 누르면 결과가 나옵니다.
3. "감정 이미지 만들기"에서 감정 카드를 볼 수 있습니다.

[NFC 전송]
"이미지 전송"은 Waveshare 2.7인치 NFC 전자잉크 태그(전원 없이 NFC로 구동)에 감정 이미지를 보내는 기능입니다. 실물 기기가 있어야 해서, 동작 영상을 첨부합니다: <영상 링크>
```

NFC는 심사자가 직접 확인할 수 없으므로, 실제 아이폰으로 전송하는 화면을 녹화해 링크(YouTube 미등록 영상 등)를 넣습니다.

## 빌드와 업로드

1. Xcode > Settings > Components에서 Xcode가 요구하는 iOS 플랫폼을 설치합니다.
2. Xcode > Settings > Accounts에 Apple 개발자 계정으로 로그인합니다.
3. `ios/Runner.xcworkspace`를 열고 Runner 타깃 > Signing & Capabilities에서 Team을 고릅니다. NFC Tag Reading capability가 보여야 합니다(`Runner.entitlements`).
4. App Store Connect에서 번들 ID `com.chanhee03.moodi`로 새 앱을 만듭니다.
5. 빌드합니다. 앱 토큰은 저장소에 없으므로 빌드할 때 넣습니다.

   ```bash
   flutter build ipa --dart-define=APP_TOKEN=$(gcloud secrets versions access latest --secret app-token --project moodi-analyzer-4b9904)
   ```

6. `build/ios/archive/Runner.xcarchive`를 Xcode Organizer에서 열어 Distribute App > App Store Connect로 업로드합니다.
7. TestFlight에서 실기기로 분석과 NFC 전송을 확인한 뒤 심사에 제출합니다.

## 스크린샷

6.9인치(1320 × 2868) 아이폰 스크린샷이 필요합니다. iPhone 16 Pro Max 시뮬레이터에서 찍으면 이 크기입니다. 홈, 일기 쓰기, 분석 결과, 캘린더, 감정 이미지 화면을 추천합니다.

## 버전 올리기

`pubspec.yaml`의 `version: 1.0.0+1`에서 `+` 뒤 빌드 번호는 업로드할 때마다 1씩 올립니다.
