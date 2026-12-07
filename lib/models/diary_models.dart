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

/// 감정 분석 결과 (분석 서버 /analyze 응답)
class EmotionResult {
  final DiaryEntry entry;

  /// 가장 두드러진 감정
  final Emotion primary;

  /// 함께 나타나는 감정
  final Emotion secondary;

  /// 주 감정의 강도 (1~9)
  final int intensity;

  /// 주 감정 판독에 대해 모델이 스스로 매긴 확신도 (0~1)
  final double confidence;

  /// 주·부 감정 조합의 플루치크 합성 감정 (예: 씁쓸함)
  final String? composite;

  /// 부정적인 감정이 강할 때(강도 7 이상)의 대응 코멘트
  final String? advice;

  const EmotionResult({
    required this.entry,
    required this.primary,
    required this.secondary,
    required this.intensity,
    required this.confidence,
    this.composite,
    this.advice,
  });

  String get summary => [
        composite != null
            ? '합성 감정: $composite (${primary.label} + ${secondary.label})'
            : '오늘의 감정: ${primary.label}',
        if (advice != null) advice!,
      ].join('\n');

  Map<String, dynamic> toJson() => {
        'entry': entry.toJson(),
        'primary': primary.name,
        'secondary': secondary.name,
        'intensity': intensity,
        'confidence': confidence,
        'composite': composite,
        'advice': advice,
      };

  /// 서버 응답이나 저장된 기록에서 결과를 만듦
  factory EmotionResult.fromAnalysis(DiaryEntry entry, Map<String, dynamic> json) {
    final primary = emotionFromName(json['primary'] as String?);
    final secondary = emotionFromName(json['secondary'] as String?);
    if (primary == null || secondary == null) {
      throw const FormatException('감정 판독 결과가 없습니다');
    }
    return EmotionResult(
      entry: entry,
      primary: primary,
      secondary: secondary,
      intensity: (json['intensity'] as num).toInt(),
      confidence: (json['confidence'] as num).toDouble(),
      composite: json['composite'] as String?,
      advice: json['advice'] as String?,
    );
  }

  factory EmotionResult.fromJson(Map<String, dynamic> json) =>
      EmotionResult.fromAnalysis(
        DiaryEntry.fromJson(Map<String, dynamic>.from(json['entry'] as Map)),
        json,
      );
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