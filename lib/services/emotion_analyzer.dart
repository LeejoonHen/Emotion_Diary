import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:emotion_diary/models/diary_models.dart';

/// 감정 분석 서버(capstone/server.py)에 일기를 보내 감정을 판독
class EmotionAnalyzer {
  /// 빌드할 때 --dart-define=ANALYZE_URL=... 로 바꿀 수 있음
  static const _url = String.fromEnvironment(
    'ANALYZE_URL',
    defaultValue: 'https://moodi-analyzer-1069765214480.asia-northeast3.run.app/analyze',
  );

  /// 서버에 APP_TOKEN을 설정했다면 --dart-define=APP_TOKEN=... 로 같은 값을 넣음
  static const _token = String.fromEnvironment('APP_TOKEN');

  static Future<EmotionResult> analyze(DiaryEntry entry) async {
    final res = await http
        .post(
          Uri.parse(_url),
          headers: {
            'Content-Type': 'application/json',
            if (_token.isNotEmpty) 'X-App-Token': _token,
          },
          body: jsonEncode({'text': entry.content}),
        )
        .timeout(const Duration(seconds: 30));
    if (res.statusCode != 200) {
      throw Exception('감정 분석 서버 오류 (${res.statusCode})');
    }
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return EmotionResult.fromAnalysis(entry, json);
  }
}
