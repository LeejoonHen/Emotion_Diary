import 'package:flutter/material.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/core/date_utils.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';
import 'package:emotion_diary/screens/calendar/diary_detail_screen.dart';
import 'package:emotion_diary/services/diary_repository.dart';
import 'package:emotion_diary/widgets/buttons.dart';
import 'package:emotion_diary/widgets/common_app_bar.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

/// 캘린더 탭: 날짜별 감정 기록
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _month = DateTime(today().year, today().month);
  late DateTime _selected = today();

  /// 다음 달이 미래면 이동 불가
  bool get _canGoNext =>
      !DateTime(_month.year, _month.month + 1).isAfter(today());

  void _changeMonth(int delta) {
    if (delta > 0 && !_canGoNext) return;
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  void _goToday() {
    final t = today();
    setState(() {
      _month = DateTime(t.year, t.month);
      _selected = t;
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = DiaryRepository.instance;

    return Scaffold(
      appBar: buildTabAppBar(
        '감정 캘린더',
        actions: [
          TextButton(onPressed: _goToday, child: const Text('오늘')),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                // 월 이동
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded, size: 30),
                      onPressed: () => _changeMonth(-1),
                    ),
                    SizedBox(
                      width: 140,
                      child: Text(
                        formatMonth(_month),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded, size: 30),
                      onPressed: _canGoNext ? () => _changeMonth(1) : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // 달력 (좌우로 밀어서 월 이동)
                GestureDetector(
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v < -250) _changeMonth(1);
                    if (v > 250) _changeMonth(-1);
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const _WeekdayHeader(),
                        const SizedBox(height: 6),
                        _MonthGrid(
                          month: _month,
                          selected: _selected,
                          repo: repo,
                          onSelect: (d) => setState(() => _selected = d),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                _SelectedDayPanel(
                  date: _selected,
                  record: repo.recordOf(_selected),
                ),
                const SizedBox(height: 16),

                _MonthSummary(
                  month: _month,
                  records: repo.recordsInMonth(_month.year, _month.month),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 일 ~ 토 요일 표시
class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader();

  @override
  Widget build(BuildContext context) {
    const labels = ['일', '월', '화', '수', '목', '금', '토'];
    return Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Center(
              child: Text(
                labels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: i == 0
                      ? AppColors.sunday
                      : i == 6
                          ? AppColors.saturday
                          : AppColors.subText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// 날짜 격자
class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime selected;
  final DiaryRepository repo;
  final ValueChanged<DateTime> onSelect;

  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.repo,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final leading = first.weekday % 7; // 일요일 시작
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cellCount = ((leading + daysInMonth) / 7).ceil() * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: cellCount,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.72,
        mainAxisSpacing: 4,
      ),
      itemBuilder: (_, i) {
        final day = i - leading + 1;
        if (day < 1 || day > daysInMonth) return const SizedBox.shrink();
        final date = DateTime(month.year, month.month, day);
        return _DayCell(
          date: date,
          record: repo.recordOf(date),
          isSelected: isSameDate(date, selected),
          onTap: () => onSelect(date),
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final DiaryRecord? record;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.record,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final now = today();
    final isToday = isSameDate(date, now);
    final isFuture = date.isAfter(now);

    Color numberColor;
    if (isToday) {
      numberColor = Colors.white;
    } else if (isFuture) {
      numberColor = AppColors.subText.withOpacity(0.5);
    } else if (date.weekday == DateTime.sunday) {
      numberColor = AppColors.sunday;
    } else if (date.weekday == DateTime.saturday) {
      numberColor = AppColors.saturday;
    } else {
      numberColor = AppColors.text;
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.skyCard : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: LayoutBuilder(
          builder: (context, c) {
            // 화면 폭에 맞춰 아바타 크기 자동 조절 (iPhone SE ~ Pro Max)
            final size = (c.maxWidth * 0.78).clamp(24.0, 38.0);
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: isToday
                      ? BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        )
                      : null,
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                      color: numberColor,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                record != null
                    ? EmotionAvatar(
                        emotion: record!.selectedEmotion, size: size)
                    : Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              isFuture ? Colors.transparent : AppColors.barBg,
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

/// 선택한 날짜의 기록
class _SelectedDayPanel extends StatelessWidget {
  final DateTime date;
  final DiaryRecord? record;
  const _SelectedDayPanel({required this.date, required this.record});

  @override
  Widget build(BuildContext context) {
    final r = record;
    final isFuture = date.isAfter(today());

    final decoration = BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    );

    // 기록 있음
    if (r != null) {
      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => DiaryDetailScreen.openDate(context, date),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: decoration.copyWith(color: Colors.transparent),
            child: Row(
              children: [
                EmotionAvatar(emotion: r.selectedEmotion, size: 60),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formatKoreanDate(date),
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.subText)),
                      const SizedBox(height: 2),
                      Text('${r.selectedEmotion.label}의 하루',
                          style: const TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        r.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: Color(0xFF6B6B6B)),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.subText),
              ],
            ),
          ),
        ),
      );
    }

    // 기록 없음
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: decoration,
      child: Column(
        children: [
          Text(formatKoreanDate(date),
              style: const TextStyle(fontSize: 13, color: AppColors.subText)),
          const SizedBox(height: 6),
          Text(
            isFuture ? '아직 오지 않은 날이에요 🌱' : '이 날은 기록이 없어요',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          if (!isFuture) ...[
            const SizedBox(height: 14),
            OutlinePillButton(
              label: '이 날 일기 쓰기',
              width: 170,
              onPressed: () => DiaryDetailScreen.openDate(context, date),
            ),
          ],
        ],
      ),
    );
  }
}

/// 이번 달 감정 요약
class _MonthSummary extends StatelessWidget {
  final DateTime month;
  final List<DiaryRecord> records;
  const _MonthSummary({required this.month, required this.records});

  @override
  Widget build(BuildContext context) {
    final counts = <Emotion, int>{};
    for (final r in records) {
      counts[r.selectedEmotion] = (counts[r.selectedEmotion] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${month.month}월의 감정',
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(
            records.isEmpty
                ? '아직 기록이 없어요. 오늘부터 시작해볼까요?'
                : '${records.length}일 기록 · 가장 많이 느낀 감정: ${sorted.first.key.label}',
            style: const TextStyle(fontSize: 14, color: Color(0xFF8A7A4A)),
          ),
          if (sorted.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 10,
              children: [
                for (final e in sorted)
                  Column(
                    children: [
                      EmotionAvatar(emotion: e.key, size: 44),
                      const SizedBox(height: 4),
                      Text('${e.key.label} ${e.value}',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}