import 'package:emotion_diary/core/date_utils.dart';
import 'package:emotion_diary/models/emotion.dart';

/// 작성한 일기
class DiaryEntry {
  final DateTime date;
  final String content;
  const DiaryEntry({required this.date, required this.content});

  Map<String, dynamic> toJson() => {
        'date': dateKey(date),
        'content': content,
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) => DiaryEntry(
        date: DateTime.parse(json['date'] as String),
        content: json['content'] as String? ?? '',
      );
}

/// 감정 하나의 점수
class EmotionScore {
  final Emotion emotion;
  final int percent;
  const EmotionScore({required this.emotion, required this.percent});

  Map<String, dynamic> toJson() => {
        'emotion': emotion.name,
        'percent': percent,
      };

  static EmotionScore? tryFromJson(Map<String, dynamic> json) {
    final e = emotionFromName(json['emotion'] as String?);
    if (e == null) return null;
    return EmotionScore(emotion: e, percent: (json['percent'] as num).toInt());
  }
}

/// 감정 분석 결과
class EmotionResult {
  final DiaryEntry entry;
  final List<EmotionScore> scores;
  final String summary;
  const EmotionResult({
    required this.entry,
    required this.scores,
    required this.summary,
  });

  /// 가장 큰 감정
  Emotion get primary => scores.first.emotion;

  Map<String, dynamic> toJson() => {
        'entry': entry.toJson(),
        'scores': [for (final s in scores) s.toJson()],
        'summary': summary,
      };

  factory EmotionResult.fromJson(Map<String, dynamic> json) {
    final scores = (json['scores'] as List)
        .map((e) => EmotionScore.tryFromJson(Map<String, dynamic>.from(e as Map)))
        .whereType<EmotionScore>()
        .toList();
    if (scores.isEmpty) throw const FormatException('감정 점수가 없습니다');
    return EmotionResult(
      entry: DiaryEntry.fromJson(Map<String, dynamic>.from(json['entry'] as Map)),
      scores: scores,
      summary: json['summary'] as String? ?? '',
    );
  }
}

/// 캘린더에 저장되는 하루 기록
class DiaryRecord {
  final EmotionResult result;

  /// 사용자가 최종으로 고른 감정 이미지 (캘린더와 홈에 표시)
  final Emotion selectedEmotion;
  final DateTime updatedAt;

  const DiaryRecord({
    required this.result,
    required this.selectedEmotion,
    required this.updatedAt,
  });

  factory DiaryRecord.fromResult(EmotionResult result) => DiaryRecord(
        result: result,
        selectedEmotion: result.primary,
        updatedAt: DateTime.now(),
      );

  DateTime get date => result.entry.date;
  String get content => result.entry.content;

  DiaryRecord copyWith({Emotion? selectedEmotion}) => DiaryRecord(
        result: result,
        selectedEmotion: selectedEmotion ?? this.selectedEmotion,
        updatedAt: DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'result': result.toJson(),
        'selected': selectedEmotion.name,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DiaryRecord.fromJson(Map<String, dynamic> json) {
    final result =
        EmotionResult.fromJson(Map<String, dynamic>.from(json['result'] as Map));
    return DiaryRecord(
      result: result,
      selectedEmotion:
          emotionFromName(json['selected'] as String?) ?? result.primary,
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}