import 'dart:async';
import 'dart:typed_data';

import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';

/// NFC 전송 인터페이스
abstract class NfcService {
  Future<void> send(Uint8List imageBytes, EmotionResult result, Emotion emotion);
  void cancel();
}

/// 시뮬레이션용 NFC 서비스 (3초 후 전송 성공)
class MockNfcService implements NfcService {
  Timer? _timer;
  Completer<void>? _completer;

  @override
  Future<void> send(
      Uint8List imageBytes, EmotionResult result, Emotion emotion) {
    _completer = Completer<void>();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!(_completer?.isCompleted ?? true)) _completer!.complete();
    });
    return _completer!.future;
  }

  @override
  void cancel() {
    _timer?.cancel();
    if (!(_completer?.isCompleted ?? true)) {
      _completer!.completeError(Exception('취소됨'));
    }
  }
}