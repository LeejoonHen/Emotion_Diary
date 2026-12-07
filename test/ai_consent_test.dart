import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emotion_diary/screens/diary/diary_screen.dart';
import 'package:emotion_diary/services/diary_repository.dart';

void main() {
  Future<void> openAndAnalyze(WidgetTester tester) async {
    await tester.runAsync(() => DiaryRepository.instance.load());
    await tester.pumpWidget(const MaterialApp(home: DiaryScreen()));
    await tester.enterText(find.byType(TextField), '오늘은 좋은 하루였다');
    await tester.tap(find.text('분석하기'));
    await tester.pumpAndSettle();
  }

  testWidgets('처음 분석할 때 동의를 묻고, 취소하면 분석하지 않는다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openAndAnalyze(tester);
    expect(find.text('동의하고 분석'), findsOneWidget);

    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(find.text('감정 분석 중...'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('ai_consent_v1'), isNull);
  });

  testWidgets('이미 동의했으면 다시 묻지 않는다', (tester) async {
    SharedPreferences.setMockInitialValues({'ai_consent_v1': true});
    await openAndAnalyze(tester);
    expect(find.text('동의하고 분석'), findsNothing);
  });
}
