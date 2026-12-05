import 'package:flutter/material.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/screens/emotion_image/emotion_image_screen.dart';
import 'package:emotion_diary/widgets/buttons.dart';
import 'package:emotion_diary/widgets/common_app_bar.dart';
import 'package:emotion_diary/widgets/emotion_cards.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

class EmotionScreen extends StatelessWidget {
  final EmotionResult result;
  const EmotionScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final primary = result.primary;

    return Scaffold(
      appBar: buildAppBar(context, '오늘의 감정'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutBack,
                      builder: (_, v, child) =>
                          Transform.scale(scale: v, child: child),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          width: 220,
                          height: 220,
                          child: EmotionImage(emotion: primary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: primary.color.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '오늘의 대표 감정 · ${primary.label}',
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  EmotionScoreRow(
                      emotion: result.primary,
                      title: '주 감정',
                      intensity: result.intensity),
                  const SizedBox(height: 18),
                  EmotionScoreRow(emotion: result.secondary, title: '부 감정'),
                  const SizedBox(height: 18),
                  SummaryCard(summary: result.summary),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded,
                          size: 16, color: AppColors.primary),
                      SizedBox(width: 6),
                      Text('캘린더에 감정이 기록되었어요',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.subText)),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: GradientButton(
                label: '감정 이미지 만들기',
                icon: Icons.palette_outlined,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EmotionImageScreen(result: result),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}