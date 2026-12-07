import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_nfc_kit/flutter_nfc_kit.dart';

import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';
import 'package:emotion_diary/services/etag/etag_2in7.dart';
import 'package:emotion_diary/services/etag/etag_image.dart';

/// NFC 전송 인터페이스
abstract class NfcService {
  Future<void> send(EmotionResult result, Emotion emotion);
  void cancel();
}

/// Waveshare 2.7인치 흑백 NFC 전자잉크 태그로 전송
class EtagNfcService implements NfcService {
  /// 진단 로그 (태그 종류, 주고받은 프레임)
  final void Function(String line)? log;

  EtagNfcService({this.log});

  @override
  Future<void> send(EmotionResult result, Emotion emotion) async {
    final availability = await FlutterNfcKit.nfcAvailability;
    if (availability != NFCAvailability.available) {
      throw EtagException('이 기기에서는 NFC를 사용할 수 없어요');
    }
    // 화면 캡처 대신 감정 원본 이미지를 써야 태그 화면을 가득 채우고 선명함
    final asset = await rootBundle.load(emotion.asset);
    final white = prepareEtagImage(asset.buffer.asUint8List());

    final tag = await FlutterNfcKit.poll(
      timeout: const Duration(seconds: 30),
      iosAlertMessage: '아이폰 윗부분을 기기에 대주세요',
      readIso14443B: false,
      readIso15693: false,
    );
    // ISO 14443-4 태그는 IsoDep(APDU), 그 외는 NfcA 원시 프레임으로 통신
    final nfca = !tag.standard.contains('14443-4');
    log?.call('태그: ${tag.type.name} / ${tag.standard} / ${nfca ? 'NfcA' : 'IsoDep'}');

    try {
      await FlutterNfcKit.setIosAlertMessage('전송 중이에요. 떼지 말고 기다려주세요');
      await Etag2in7(
        nfca: nfca,
        log: log,
        transceive: (f) =>
            FlutterNfcKit.transceive(f, timeout: const Duration(seconds: 5)),
      ).writeImage(white);
      await FlutterNfcKit.finish(iosAlertMessage: '전송 완료');
    } catch (e) {
      log?.call('실패: $e');
      await FlutterNfcKit.finish(iosErrorMessage: '전송 실패');
      rethrow;
    }
  }

  @override
  void cancel() {
    FlutterNfcKit.finish().ignore();
  }
}
