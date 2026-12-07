import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:emotion_diary/services/etag/etag_2in7.dart';

/// 감정 카드 PNG를 2.7인치 태그(264x176, 흑백)에 맞게 변환.
/// 비율을 유지해 가운데에 놓고(남는 곳은 흰색) Floyd-Steinberg 디더링으로 흑백화.
/// 반환값은 행 우선 픽셀이며 흰색이면 true.
List<bool> prepareEtagImage(Uint8List png) {
  const w = Etag2in7.width, h = Etag2in7.height;
  final src = img.decodeImage(png);
  if (src == null) throw const FormatException('이미지를 읽지 못했어요');

  final scale = (w / src.width) < (h / src.height) ? w / src.width : h / src.height;
  final fitted = img.copyResize(
    src,
    width: (src.width * scale).round().clamp(1, w),
    height: (src.height * scale).round().clamp(1, h),
    interpolation: img.Interpolation.average,
  );
  final left = (w - fitted.width) ~/ 2, top = (h - fitted.height) ~/ 2;

  // 밝기 (0~255), 투명한 부분은 흰색
  final lum = List<double>.filled(w * h, 255);
  for (var y = 0; y < fitted.height; y++) {
    for (var x = 0; x < fitted.width; x++) {
      final p = fitted.getPixel(x, y);
      final a = p.aNormalized;
      final l = 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;
      lum[(top + y) * w + left + x] = l * a + 255 * (1 - a);
    }
  }

  final white = List<bool>.filled(w * h, false);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      final old = lum[i];
      final isWhite = old >= 128;
      white[i] = isWhite;
      final err = old - (isWhite ? 255 : 0);
      if (x + 1 < w) lum[i + 1] += err * 7 / 16;
      if (y + 1 < h) {
        if (x > 0) lum[i + w - 1] += err * 3 / 16;
        lum[i + w] += err * 5 / 16;
        if (x + 1 < w) lum[i + w + 1] += err * 1 / 16;
      }
    }
  }
  return white;
}
