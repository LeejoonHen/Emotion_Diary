import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/core/date_utils.dart';
import 'package:emotion_diary/screens/diary/diary_screen.dart';
import 'package:emotion_diary/screens/emotion_image/emotion_image_screen.dart';
import 'package:emotion_diary/services/diary_repository.dart';
import 'package:emotion_diary/widgets/buttons.dart';
import 'package:emotion_diary/widgets/common_app_bar.dart';
import 'package:emotion_diary/widgets/emotion_cards.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

/// 날짜별 기록 상세 화면
class DiaryDetailScreen extends StatelessWidget {
  final DateTime date;
  const DiaryDetailScreen({super.key, required this.date});

  /// 날짜를 열기: 기록이 있으면 상세 화면, 없으면 일기 작성 화면 (미래는 무시)
  static void openDate(BuildContext context, DateTime date) {
    final repo = DiaryRepository.instance;
    if (repo.hasRecord(date)) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DiaryDetailScreen(date: date)),
      );
    } else if (!date.isAfter(today())) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DiaryScreen(initialDate: date)),
      );
    }
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('기록을 삭제할까요?'),
        content: Text('${formatKoreanDate(date)}의 일기와\n감정 기록이 삭제돼요.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('취소'),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('삭제'),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    Navigator.pop(context);
    await DiaryRepository.instance.delete(date);
  }

  @override
  Widget build(BuildContext context) {
    final repo = DiaryRepository.instance;

    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final record = repo.recordOf(date);
        if (record == null) {
          return Scaffold(
            appBar: buildAppBar(context, '감정 기록'),
            body: const Center(child: Text('기록이 없어요')),
          );
        }
        final emotion = record.selectedEmotion;

        return Scaffold(
          appBar: buildAppBar(
            context,
            '감정 기록',
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => _delete(context),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    children: [
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            width: 220,
                            height: 220,
                            color: AppColors.cream,
                            child: EmotionImage(emotion: emotion),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: emotion.color.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${formatKoreanDate(date)} · ${emotion.label}',
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      EmotionScoreRow(
                          emotion: record.result.primary,
                          title: '주 감정',
                          intensity: record.result.intensity),
                      const SizedBox(height: 18),
                      EmotionScoreRow(
                          emotion: record.result.secondary, title: '부 감정'),
                      const SizedBox(height: 18),
                      SummaryCard(summary: record.result.summary),
                      const SizedBox(height: 16),

                      // 일기 원문
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Text('📝', style: TextStyle(fontSize: 20)),
                                SizedBox(width: 10),
                                Text('그날의 일기',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(record.content,
                                style:
                                    const TextStyle(fontSize: 15, height: 1.6)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: Column(
                    children: [
                      GradientButton(
                        label: '감정 이미지 보기',
                        icon: Icons.image_outlined,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EmotionImageScreen(
                              result: record.result,
                              initialEmotion: record.selectedEmotion,
                              showGenerating: false,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinePillButton(
                        label: '일기 수정하기',
                        width: double.infinity,
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DiaryScreen(
                              initialDate: date,
                              initialContent: record.content,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}