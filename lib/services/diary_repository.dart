import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emotion_diary/core/date_utils.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';

/// 일기 기록 저장소 (하루에 기록 1개)
/// 값이 바뀌면 홈과 캘린더 화면이 자동으로 새로고침됨
class DiaryRepository extends ChangeNotifier {
  DiaryRepository._();
  static final DiaryRepository instance = DiaryRepository._();

  static const _storageKey = 'diary_records_v1';
  final Map<String, DiaryRecord> _records = {};

  /// 저장된 기록 불러오기
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    _records.clear();
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        for (final item in list) {
          try {
            final r = DiaryRecord.fromJson(Map<String, dynamic>.from(item as Map));
            _records[dateKey(r.date)] = r;
          } catch (e) {
            debugPrint('기록 하나를 읽지 못했어요: $e');
          }
        }
      } catch (e) {
        debugPrint('저장 데이터를 읽지 못했어요: $e');
      }
    }
    notifyListeners();
  }

  DiaryRecord? recordOf(DateTime date) => _records[dateKey(date)];

  bool hasRecord(DateTime date) => _records.containsKey(dateKey(date));

  /// 특정 달의 기록 (날짜순)
  List<DiaryRecord> recordsInMonth(int year, int month) {
    return _records.values
        .where((r) => r.date.year == year && r.date.month == month)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// 연속 기록 일수 (오늘 또는 어제부터 거꾸로 셈)
  int get currentStreak {
    var day = today();
    if (!hasRecord(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (hasRecord(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  /// 저장 (같은 날짜가 있으면 덮어씀)
  Future<void> save(DiaryRecord record) async {
    _records[dateKey(record.date)] = record;
    notifyListeners();
    await _persist();
  }

  /// 대표 이미지 변경
  Future<void> updateSelectedEmotion(DateTime date, Emotion emotion) async {
    final r = recordOf(date);
    if (r == null || r.selectedEmotion == emotion) return;
    await save(r.copyWith(selectedEmotion: emotion));
  }

  Future<void> delete(DateTime date) async {
    if (_records.remove(dateKey(date)) != null) {
      notifyListeners();
      await _persist();
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_records.values.map((r) => r.toJson()).toList());
    await prefs.setString(_storageKey, data);
  }
}