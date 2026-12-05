import 'package:flutter/material.dart';

/// 플루치크 8가지 기본 감정과 해양이 이미지 연결 (분석 서버의 감정과 이름이 같음)
enum Emotion {
  anticipation(
    label: '기대',
    emoji: '🤩',
    color: Color(0xFFFFC928),
    asset: 'assets/images/emotion_anticipation.png',
  ),
  joy(
    label: '기쁨',
    emoji: '😆',
    color: Color(0xFFFF8FA3),
    asset: 'assets/images/emotion_joy.png',
  ),
  trust(
    label: '신뢰',
    emoji: '🤝',
    color: Color(0xFF51CF66),
    asset: 'assets/images/emotion_trust.png',
  ),
  surprise(
    label: '놀람',
    emoji: '😲',
    color: Color(0xFFFF922B),
    asset: 'assets/images/emotion_surprise.png',
  ),
  fear(
    label: '공포',
    emoji: '😨',
    color: Color(0xFFB197FC),
    asset: 'assets/images/emotion_fear.png',
  ),
  sadness(
    label: '슬픔',
    emoji: '😢',
    color: Color(0xFF5DA9E9),
    asset: 'assets/images/emotion_sadness.png',
  ),
  anger(
    label: '분노',
    emoji: '😤',
    color: Color(0xFFFF6B6B),
    asset: 'assets/images/emotion_anger.png',
  ),
  disgust(
    label: '혐오',
    emoji: '🤢',
    color: Color(0xFF82C91E),
    asset: 'assets/images/emotion_disgust.png',
  );

  const Emotion({
    required this.label,
    required this.emoji,
    required this.color,
    required this.asset,
  });

  final String label;
  final String emoji;
  final Color color;
  final String asset;
}

/// 이름("joy" 또는 서버 응답의 "JOY")으로 감정 복원 (없으면 null)
Emotion? emotionFromName(String? name) {
  for (final e in Emotion.values) {
    if (e.name == name?.toLowerCase()) return e;
  }
  return null;
}