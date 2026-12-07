import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:emotion_diary/services/etag/etag_2in7.dart';
import 'package:emotion_diary/services/etag/etag_image.dart';

void main() {
  test('정사각형 카드는 가운데에 놓이고 양옆은 흰색', () {
    final card = img.Image(width: 300, height: 300)
      ..clear(img.ColorRgb8(0, 0, 0));
    final white = prepareEtagImage(img.encodePng(card));
    expect(white.length, Etag2in7.width * Etag2in7.height);
    // 176x176으로 줄어 가로 44~219에 놓임
    expect(white[88 * Etag2in7.width + 10], isTrue);
    expect(white[88 * Etag2in7.width + 132], isFalse);
  });

  test('세로 카드의 위쪽이 태그 화면의 오른쪽에 온다', () {
    // 176x264 카드, 위쪽 절반만 검은색
    final card = img.Image(width: 176, height: 264)
      ..clear(img.ColorRgb8(255, 255, 255));
    img.fillRect(card,
        x1: 0, y1: 0, x2: 175, y2: 131, color: img.ColorRgb8(0, 0, 0));
    final white = prepareEtagImage(img.encodePng(card));
    expect(white[88 * Etag2in7.width + 250], isFalse); // 오른쪽 = 카드 위쪽
    expect(white[88 * Etag2in7.width + 10], isTrue); // 왼쪽 = 카드 아래쪽
  });

  test('회색은 디더링되어 흑백이 반씩 섞인다', () {
    final gray = img.Image(width: 176, height: 264)
      ..clear(img.ColorRgb8(128, 128, 128));
    final white = prepareEtagImage(img.encodePng(gray));
    final ratio = white.where((w) => w).length / white.length;
    expect(ratio, closeTo(0.5, 0.05));
  });

  test('16비트 PNG(아이폰 넓은 색역 캡처)도 회색을 반씩 섞는다', () {
    final card = img.Image(
        width: 176, height: 264, format: img.Format.uint16, numChannels: 4);
    for (final p in card) {
      p.setRgba(32768, 32768, 32768, 65535);
    }
    final white = prepareEtagImage(img.encodePng(card));
    final ratio = white.where((w) => w).length / white.length;
    expect(ratio, closeTo(0.5, 0.05));
  });
}
