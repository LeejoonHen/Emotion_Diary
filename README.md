# emotion_diary

오늘의 감정을 기록하고 나만의 감정 이미지를 만드는 iOS 앱입니다. 일기를 쓰면 감정 분석 서버가 플루치크 8감정(기쁨·신뢰·공포·놀람·슬픔·혐오·분노·기대) 중 주 감정과 부 감정, 강도, 합성 감정을 판독하고, 해양이 캐릭터 이미지와 함께 캘린더에 기록합니다.

## 실행 방법

### 준비

- Flutter SDK (Dart 3)
- Xcode와, Xcode가 요구하는 iOS 플랫폼 (Xcode > Settings > Components에서 설치)
- 감정 분석 서버 앱 토큰: 권찬희에게 받거나, GCP 프로젝트 권한이 있으면 아래 명령으로 확인

```bash
gcloud secrets versions access latest --secret app-token --project moodi-analyzer-4b9904
```

### 실행

```bash
flutter pub get
open -a Simulator   # 또는 실제 iPhone 연결
flutter run --dart-define=APP_TOKEN=<토큰>
```

토큰 없이 실행하면 서버가 요청을 거부해 "감정 분석에 실패했어요" 메시지가 나옵니다.

### 분석 서버

앱은 Cloud Run에 배포된 서버(`https://moodi-analyzer-1069765214480.asia-northeast3.run.app/analyze`)에 일기를 보냅니다. 서버 코드와 실행·배포 방법은 [reading_mood_with_text](https://github.com/Chanhee03/reading_mood_with_text#분석-서버)에 있습니다.

다른 서버를 쓰려면 주소를 바꿔 실행합니다.

```bash
flutter run --dart-define=ANALYZE_URL=https://<서버 주소>/analyze --dart-define=APP_TOKEN=<토큰>
```

iOS는 기본적으로 `http://` 주소(예: 로컬 서버)로의 요청을 막으므로, 로컬 서버에 붙이려면 `ios/Runner/Info.plist`에 `NSAppTransportSecurity` > `NSAllowsLocalNetworking` 예외를 추가해야 합니다.

### 테스트

```bash
flutter test
```
