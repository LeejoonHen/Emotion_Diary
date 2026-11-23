import 'package:flutter/material.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/models/emotion.dart';

/// 작은 아이콘용 이미지는 축소해서 메모리를 절약
const int kAvatarCacheWidth = 256;

/// 감정 이미지 (파일이 없으면 이모지로 대체)
class EmotionImage extends StatelessWidget {
  final Emotion emotion;
  final BoxFit fit;
  final int? cacheWidth;

  const EmotionImage({
    super.key,
    required this.emotion,
    this.fit = BoxFit.contain,
    this.cacheWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      emotion.asset,
      fit: fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.cream,
        alignment: Alignment.center,
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emotion.emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 4),
                Text(
                  '${emotion.asset}\n파일을 확인해주세요',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: AppColors.subText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 원형 감정 아이콘 (얼굴 부분 확대)
class EmotionAvatar extends StatelessWidget {
  final Emotion emotion;
  final double size;
  const EmotionAvatar({super.key, required this.emotion, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cream,
        border: Border.all(color: emotion.color, width: 2),
      ),
      child: ClipOval(
        child: Transform.scale(
          scale: 1.35,
          alignment: const Alignment(0, -0.35),
          child: EmotionImage(
            emotion: emotion,
            fit: BoxFit.cover,
            cacheWidth: kAvatarCacheWidth,
          ),
        ),
      ),
    );
  }
}