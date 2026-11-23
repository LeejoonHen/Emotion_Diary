import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';

/// 키워드 기반 감정 분석기 (나중에 AI API로 교체 가능)
class EmotionAnalyzer {
  static Future<EmotionResult> analyze(DiaryEntry entry) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    final text = entry.content;
    final counts = <Emotion, int>{};
    for (final e in Emotion.values) {
      var c = 0;
      for (final k in e.keywords) {
        c += k.allMatches(text).length;
      }
      if (c > 0) counts[e] = c;
    }

    if (counts.isEmpty) {
      counts[Emotion.calm] = 2;
      counts[Emotion.anticipation] = 1;
    }

    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(2).toList();
    final total = top.fold<int>(0, (sum, e) => sum + e.value);

    final percents = top.map((e) => (e.value / total * 100).round()).toList();
    percents[0] += 100 - percents.fold<int>(0, (a, b) => a + b);

    return EmotionResult(
      entry: entry,
      scores: [
        for (var i = 0; i < top.length; i++)
          EmotionScore(emotion: top[i].key, percent: percents[i]),
      ],
      summary: _buildSummary(top.map((e) => e.key).toList()),
    );
  }

  static String _buildSummary(List<Emotion> list) {
    final a = list.first;
    if (list.length == 1) {
      return '${a.feeling}이 가득한 하루예요. ${a.advice}';
    }
    final b = list[1];
    final negative = list.firstWhere((e) => !e.positive, orElse: () => a);
    final body = a.positive != b.positive
        ? '${a.feeling}이 크지만, 동시에 ${b.feeling}도 느낀 하루예요.'
        : '${a.feeling}이 크고, ${b.feeling}도 함께한 하루예요.';
    return '$body ${negative.advice}';
  }
}