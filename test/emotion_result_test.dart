import 'package:flutter_test/flutter_test.dart';

import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';

void main() {
  final entry = DiaryEntry(date: DateTime(2026, 12, 5), content: '옛날 사진을 보니 그립다');

  test('서버 응답을 읽고, 저장했다가 다시 불러와도 같다', () {
    final result = EmotionResult.fromAnalysis(entry, {
      'primary': 'SADNESS',
      'secondary': 'JOY',
      'composite': '씁쓸함',
      'intensity': 6,
      'confidence': 0.87,
      'advice': null,
      'evidence_words': ['그립다'],
      'neologisms': [],
    });
    expect(result.primary, Emotion.sadness);
    expect(result.secondary, Emotion.joy);
    expect(result.summary, '합성 감정: 씁쓸함 (슬픔 + 기쁨)');

    final restored = EmotionResult.fromJson(result.toJson());
    expect(restored.primary, Emotion.sadness);
    expect(restored.intensity, 6);
    expect(restored.confidence, 0.87);
    expect(restored.summary, result.summary);
  });

  test('모르는 감정이면 FormatException', () {
    expect(
      () => EmotionResult.fromAnalysis(entry, {
        'primary': 'CALM',
        'secondary': 'JOY',
        'intensity': 3,
        'confidence': 0.5,
      }),
      throwsFormatException,
    );
  });
}
