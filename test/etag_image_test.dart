import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:emotion_diary/services/etag/etag_2in7.dart';
import 'package:emotion_diary/services/etag/etag_image.dart';

void main() {
  test('정사각형 이미지는 화면을 가득 채우고 양옆이 잘린다', () {
    // 왼쪽 절반 흰색, 오른쪽 절반 검은색
    final card = img.Image(width: 300, height: 300)
      ..clear(img.ColorRgb8(255, 255, 255));
    img.fillRect(card,
        x1: 150, y1: 0, x2: 299, y2: 299, color: img.ColorRgb8(0, 0, 0));
    final white = prepareEtagImage(img.encodePng(card));
    expect(white.length, Etag2in7.width * Etag2in7.height);
    // 세로 화면 264로 키우면 가로 264 중 가운데 176만 남음 → 여백 없이 흑백 반반
    final ratio = white.where((w) => w).length / white.length;
    expect(ratio, closeTo(0.5, 0.02));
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

  test('밝기 보정 후 중간 회색은 디더링되어 흑백이 반씩 섞인다', () {
    // 133은 밝기 보정(30~235 → 0~255) 후 128
    final gray = img.Image(width: 176, height: 264)
      ..clear(img.ColorRgb8(133, 133, 133));
    final white = prepareEtagImage(img.encodePng(gray));
    final ratio = white.where((w) => w).length / white.length;
    expect(ratio, closeTo(0.5, 0.05));
  });

  test('16비트 PNG(아이폰 넓은 색역 캡처)도 회색을 반씩 섞는다', () {
    final card = img.Image(
        width: 176, height: 264, format: img.Format.uint16, numChannels: 4);
    for (final p in card) {
      p.setRgba(34181, 34181, 34181, 65535);
    }
    final white = prepareEtagImage(img.encodePng(card));
    final ratio = white.where((w) => w).length / white.length;
    expect(ratio, closeTo(0.5, 0.05));
  });
}
