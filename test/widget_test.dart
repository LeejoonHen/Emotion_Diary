// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:emotion_diary/main.dart';

void main() {
  testWidgets('일기 화면이 표시된다', (tester) async {
    await tester.pumpWidget(const EmotionDiaryApp());
    expect(find.text('오늘의 일기'), findsOneWidget);
  });
}
