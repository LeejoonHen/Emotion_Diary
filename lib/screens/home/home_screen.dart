import 'package:flutter/material.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/core/date_utils.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';
import 'package:emotion_diary/screens/calendar/diary_detail_screen.dart';
import 'package:emotion_diary/screens/diary/diary_screen.dart';
import 'package:emotion_diary/services/diary_repository.dart';
import 'package:emotion_diary/widgets/buttons.dart';
import 'package:emotion_diary/widgets/common_app_bar.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

/// 홈 탭: 오늘의 감정 캐릭터 + 오늘 일기 쓰기
class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenCalendar;
  const HomeScreen({super.key, required this.onOpenCalendar});

  void _openDiary(BuildContext context, DiaryRecord? record) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DiaryScreen(
          initialDate: today(),
          initialContent: record?.content, // 기록이 있으면 수정 모드
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = DiaryRepository.instance;

    return Scaffold(
      appBar: buildTabAppBar('감정 일기'),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final now = today();
            final record = repo.recordOf(now);

            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    children: [
                      Text(
                        formatKoreanDate(now),
                        style: const TextStyle(
                            fontSize: 15, color: AppColors.subText),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        record == null
                            ? '오늘 하루는 어땠나요?'
                            : '오늘은 ${record.selectedEmotion.label}의 하루였어요',
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 20),
                      _TodayEmotionCard(
                        record: record,
                        onTap: record == null
                            ? null
                            : () => DiaryDetailScreen.openDate(context, now),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              icon: '🔥',
                              title: '연속 기록',
                              value: '${repo.currentStreak}일',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              icon: '📅',
                              title: '${now.month}월 기록',
                              value:
                                  '${repo.recordsInMonth(now.year, now.month).length}일',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _WeekStrip(repo: repo, onOpenCalendar: onOpenCalendar),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  child: GradientButton(
                    label: record == null ? '오늘 일기 쓰기' : '오늘 일기 수정하기',
                    icon: Icons.edit_note_rounded,
                    onPressed: () => _openDiary(context, record),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 오늘의 감정 캐릭터 카드
class _TodayEmotionCard extends StatelessWidget {
  final DiaryRecord? record;
  final VoidCallback? onTap;
  const _TodayEmotionCard({required this.record, this.onTap});

  static const _grayscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final r = record;
    final emotion = r?.selectedEmotion ?? Emotion.anticipation;

    final image = SizedBox(
      height: 230,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: EmotionImage(key: ValueKey(r?.selectedEmotion), emotion: emotion),
      ),
    );

    return Material(
      color: AppColors.cream,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
          child: Column(
            children: [
              // 기록이 없으면 흐린 회색 캐릭터
              r == null
                  ? Opacity(
                      opacity: 0.45,
                      child: ColorFiltered(colorFilter: _grayscale, child: image),
                    )
                  : image,
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: r == null
                      ? Colors.white
                      : emotion.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  r == null
                      ? '일기를 쓰면 오늘의 감정 캐릭터가 나타나요!'
                      : '오늘의 감정 · ${emotion.label}',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
              if (r != null) ...[
                const SizedBox(height: 10),
                Text(
                  r.result.summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 14, height: 1.5, color: Color(0xFF6B6B6B)),
                ),
                const SizedBox(height: 6),
                const Text(
                  '자세히 보기 ›',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 작은 통계 카드
class _StatCard extends StatelessWidget {
  final String icon;
  final String title;
  final String value;
  const _StatCard({required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.subText)),
                const SizedBox(height: 2),
                Text(value,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 최근 7일 감정
class _WeekStrip extends StatelessWidget {
  final DiaryRepository repo;
  final VoidCallback onOpenCalendar;
  const _WeekStrip({required this.repo, required this.onOpenCalendar});

  @override
  Widget build(BuildContext context) {
    final now = today();
    final days = [
      for (var i = 6; i >= 0; i--) DateTime(now.year, now.month, now.day - i)
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Text('최근 7일',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
              const Spacer(),
              TextButton(
                onPressed: onOpenCalendar,
                child: const Text('캘린더 보기 ›'),
              ),
            ],
          ),
          Row(
            children: [
              for (final d in days)
                Expanded(child: _MiniDay(date: d, record: repo.recordOf(d))),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniDay extends StatelessWidget {
  final DateTime date;
  final DiaryRecord? record;
  const _MiniDay({required this.date, required this.record});

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDate(date, today());
    final color = isToday
        ? AppColors.primary
        : date.weekday == DateTime.sunday
            ? AppColors.sunday
            : date.weekday == DateTime.saturday
                ? AppColors.saturday
                : AppColors.subText;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => DiaryDetailScreen.openDate(context, date),
      child: Column(
        children: [
          Text(koreanWeekday(date),
              style: TextStyle(
                  fontSize: 12, color: color, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          record != null
              ? EmotionAvatar(emotion: record!.selectedEmotion, size: 36)
              : Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.barBg,
                    border: isToday
                        ? Border.all(color: AppColors.primary, width: 1.5)
                        : null,
                  ),
                  child: isToday
                      ? const Icon(Icons.add, size: 18, color: AppColors.primary)
                      : null,
                ),
          const SizedBox(height: 4),
          Text('${date.day}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                color: isToday ? AppColors.primary : AppColors.text,
              )),
        ],
      ),
    );
  }
}