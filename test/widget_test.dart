import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emotion_diary/app.dart';
import 'package:emotion_diary/services/diary_repository.dart';

void main() {
  testWidgets('홈 화면에 오늘 일기 쓰기 버튼이 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() => DiaryRepository.instance.load());
    await tester.pumpWidget(const EmotionDiaryApp());
    expect(find.text('오늘 일기 쓰기'), findsOneWidget);
  });
}