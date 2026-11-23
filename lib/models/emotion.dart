import 'package:flutter/material.dart';

/// 8가지 감정과 캐릭터 이미지 연결
enum Emotion {
  anticipation(
    label: '기대',
    emoji: '🤩',
    color: Color(0xFFFFC928),
    positive: true,
    asset: 'assets/images/emotion_anticipation.png',
    keywords: ['기대', '설레', '신나', '도전', '새로운', '처음', '목표', '계획', '두근'],
    feeling: '새로운 도전에 대한 기대감',
    advice: '그 설렘을 원동력 삼아 힘차게 나아가요!',
  ),
  joy(
    label: '기쁨',
    emoji: '😆',
    color: Color(0xFFFF8FA3),
    positive: true,
    asset: 'assets/images/emotion_joy.png',
    keywords: ['행복', '기쁘', '기뻤', '좋았', '즐거', '재밌', '웃', '최고', '축하', '맛있'],
    feeling: '마음 가득한 행복감',
    advice: '이 행복한 순간을 오래오래 기억해요!',
  ),
  calm(
    label: '평온',
    emoji: '😌',
    color: Color(0xFF51CF66),
    positive: true,
    asset: 'assets/images/emotion_calm.png',
    keywords: ['평범', '평온', '편안', '여유', '쉬었', '산책', '고마', '감사', '따뜻'],
    feeling: '잔잔한 평온함',
    advice: '이런 잔잔한 하루도 정말 소중해요!',
  ),
  surprise(
    label: '놀람',
    emoji: '😲',
    color: Color(0xFFFF922B),
    positive: true,
    asset: 'assets/images/emotion_surprise.png',
    keywords: ['놀랐', '놀라', '깜짝', '갑자기', '예상', '대박', '헐'],
    feeling: '예상치 못한 일에 대한 놀라움',
    advice: '놀란 마음을 천천히 가라앉히고, 오늘을 특별한 추억으로 남겨봐요!',
  ),
  anxiety(
    label: '불안',
    emoji: '😰',
    color: Color(0xFFB197FC),
    positive: false,
    asset: 'assets/images/emotion_anxiety.png',
    keywords: ['걱정', '불안', '긴장', '떨리', '떨렸', '초조', '무서', '두려'],
    feeling: '결과에 대한 불안함',
    advice: '너무 걱정하지 말고, 지금도 충분히 잘하고 있어요!',
  ),
  sadness(
    label: '슬픔',
    emoji: '😢',
    color: Color(0xFF5DA9E9),
    positive: false,
    asset: 'assets/images/emotion_sadness.png',
    keywords: ['슬프', '슬펐', '우울', '눈물', '울었', '힘들', '외로', '지쳤', '서운'],
    feeling: '마음 한편의 슬픔',
    advice: '오늘은 스스로를 토닥여 주세요. 내일은 더 괜찮을 거예요!',
  ),
  anger(
    label: '분노',
    emoji: '😤',
    color: Color(0xFFFF6B6B),
    positive: false,
    asset: 'assets/images/emotion_anger.png',
    keywords: ['화나', '화가', '짜증', '답답', '억울', '열받'],
    feeling: '쌓여 있던 답답함',
    advice: '잠시 숨을 고르고, 좋아하는 일로 마음을 풀어보세요!',
  ),
  disgust(
    label: '혐오',
    emoji: '🤢',
    color: Color(0xFF82C91E),
    positive: false,
    asset: 'assets/images/emotion_disgust.png',
    keywords: ['싫', '역겨', '더러', '불쾌', '징그', '최악', '냄새'],
    feeling: '불쾌한 감정',
    advice: '싫은 일은 훌훌 털어버리고, 나를 위한 시간을 가져봐요!',
  );

  const Emotion({
    required this.label,
    required this.emoji,
    required this.color,
    required this.positive,
    required this.asset,
    required this.keywords,
    required this.feeling,
    required this.advice,
  });

  final String label;
  final String emoji;
  final Color color;
  final bool positive;
  final String asset;
  final List<String> keywords;
  final String feeling;
  final String advice;
}

/// 저장된 이름("joy")으로 감정 복원 (없으면 null)
Emotion? emotionFromName(String? name) {
  for (final e in Emotion.values) {
    if (e.name == name) return e;
  }
  return null;
}