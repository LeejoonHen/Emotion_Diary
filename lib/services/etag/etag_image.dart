import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:emotion_diary/services/etag/etag_2in7.dart';

/// 감정 카드 PNG를 2.7인치 태그(264x176, 흑백)에 맞게 변환.
/// 태그를 세로로 들고 보도록 세로 화면(176x264)에 비율을 유지해 가운데에 놓고
/// (남는 곳은 흰색) Floyd-Steinberg 디더링으로 흑백화한 뒤, 시계 방향으로 90도 돌려
/// 태그의 가로 화면에 맞춤. 세로 이미지의 위쪽이 가로 화면의 오른쪽에 옴.
/// 반환값은 264x176 행 우선 픽셀이며 흰색이면 true.
List<bool> prepareEtagImage(Uint8List png) {
  const w = Etag2in7.height, h = Etag2in7.width; // 세로 화면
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
      // 채널 깊이(8/16비트)와 상관없이 0~1로 읽음. 아이폰 캡처는 16비트일 수 있음
      final l = 255 *
          (0.299 * p.rNormalized + 0.587 * p.gNormalized + 0.114 * p.bNormalized)
              .clamp(0.0, 1.0);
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

  // 세로 (px, py) → 가로 (x, y) = (h - 1 - py, px)
  final out = List<bool>.filled(w * h, true);
  for (var py = 0; py < h; py++) {
    for (var px = 0; px < w; px++) {
      out[px * h + (h - 1 - py)] = white[py * w + px];
    }
  }
  return out;
}
