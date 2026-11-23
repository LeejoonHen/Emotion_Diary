import 'package:flutter/material.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

/// 감정 아이콘 + 이름 + % 막대
class EmotionScoreRow extends StatelessWidget {
  final EmotionScore score;
  const EmotionScoreRow({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final e = score.emotion;
    return Row(
      children: [
        EmotionAvatar(emotion: e),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Text(e.label,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  Text('${score.percent}%',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: score.percent / 100),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, value, __) => LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: AppColors.barBg,
                  valueColor: AlwaysStoppedAnimation(e.color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "이런 하루였어요!" 요약 카드
class SummaryCard extends StatelessWidget {
  final String summary;
  const SummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lavenderBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text('💡', style: TextStyle(fontSize: 20)),
              SizedBox(width: 10),
              Text('이런 하루였어요!',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          Text(summary, style: const TextStyle(fontSize: 15, height: 1.6)),
        ],
      ),
    );
  }
}