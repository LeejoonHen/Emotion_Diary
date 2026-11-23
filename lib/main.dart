import 'package:flutter/material.dart';

import 'package:emotion_diary/app.dart';
import 'package:emotion_diary/services/diary_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 앱 시작 전에 저장된 일기 기록을 불러옴
  await DiaryRepository.instance.load();
  runApp(const EmotionDiaryApp());
}