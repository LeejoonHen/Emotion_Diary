const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

String _two(int n) => n.toString().padLeft(2, '0');

/// 2026년 11월 17일 (화)
String formatKoreanDate(DateTime d) =>
    '${d.year}년 ${d.month}월 ${d.day}일 (${_weekdays[d.weekday - 1]})';

/// 2026.11.17
String formatDotDate(DateTime d) => '${d.year}.${_two(d.month)}.${_two(d.day)}';

/// 2026년 11월
String formatMonth(DateTime d) => '${d.year}년 ${d.month}월';

/// 화
String koreanWeekday(DateTime d) => _weekdays[d.weekday - 1];

/// 저장용 키: 2026-11-17
String dateKey(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// 시간 정보를 제거한 날짜
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// 오늘 날짜 (시간 제외)
DateTime today() => dateOnly(DateTime.now());

bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;