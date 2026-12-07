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

  test('회색은 디더링되어 흑백이 반씩 섞인다', () {
    final gray = img.Image(width: 264, height: 176)
      ..clear(img.ColorRgb8(128, 128, 128));
    final white = prepareEtagImage(img.encodePng(gray));
    final ratio = white.where((w) => w).length / white.length;
    expect(ratio, closeTo(0.5, 0.05));
  });
}
