import 'dart:typed_data';

/// Waveshare 2.7인치 흑백 NFC 전자잉크 태그 프로토콜 (264x176).
///
/// Waveshare 공식 안드로이드 앱(NFC_ETag.apk)을 다시 구현한 etag.py의 size 6 경로를 옮김.
/// 태그 종류에 따라 두 방식 중 하나로 통신함:
///   * IsoDep: CLA 0x74 APDU
///   * NfcA:   0xCD로 시작하는 원시 프레임
///
/// etag.py와 다른 점: IsoDep 데이터 프레임은 원래 앱처럼 257바이트 버퍼를 통째로 보내지 않고
/// `5 + 데이터 길이`로 잘라 보냄. iOS는 형식이 맞는 APDU만 보낼 수 있기 때문.
class Etag2in7 {
  static const width = 264;
  static const height = 176;

  /// 태그와 프레임 하나를 주고받음
  final Future<Uint8List> Function(Uint8List frame) transceive;

  /// true면 NfcA 방식, false면 IsoDep 방식
  final bool nfca;

  /// 대기 (테스트에서 바꿔 끼움)
  final Future<void> Function(int ms) sleep;

  /// 진단 로그
  final void Function(String line)? log;

  Etag2in7({
    required this.transceive,
    required this.nfca,
    Future<void> Function(int ms)? sleep,
    this.log,
  }) : sleep = sleep ??
            ((ms) => Future<void>.delayed(Duration(milliseconds: ms)));

  static const _isoDepAuth = [
    0x74, 0xB1, 0x00, 0x00, 0x08, 0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77,
  ];

  /// EPD 컨트롤러 초기화 (명령, 데이터). 정수만 있으면 대기(ms).
  static const List<Object> _isoDepInit = [
    [0x21, [0x48, 0x00]], [0x18, [0x80]], [0x22, [0xB1]], [0x20, null], 100,
    [0x1A, [0x64, 0x00]], [0x45, [0x00, 0x00, 0x07, 0x01]], [0x4F, [0x00, 0x00]],
    [0x11, [0x03]], [0x22, [0x91]], [0x20, null], 100,
  ];

  /// 흰색 = true인 width*height 픽셀(행 우선)을 태그 형식으로 묶음.
  /// 앱처럼 반시계 방향으로 90도 돌린 뒤 8픽셀씩 MSB부터 채움. IsoDep은 비트를 뒤집음.
  static Uint8List pack(List<bool> white, {required bool nfca}) {
    assert(white.length == width * height);
    final out = Uint8List(width * height ~/ 8);
    var i = 0;
    // 회전한 이미지: 가로 height, 세로 width. (x', y') ← 원본 (width-1-y', x')
    for (var y = 0; y < width; y++) {
      for (var x = 0; x < height; x++) {
        if (white[x * width + (width - 1 - y)]) out[i >> 3] |= 0x80 >> (i & 7);
        i++;
      }
    }
    if (!nfca) {
      for (var k = 0; k < out.length; k++) {
        out[k] ^= 0xFF;
      }
    }
    return out;
  }

  /// 이미지를 보내고 화면 갱신이 끝날 때까지 기다림
  Future<void> writeImage(List<bool> white) async {
    await _checkPassword();
    final data = pack(white, nfca: nfca);
    if (nfca) {
      await _writeNfcA(data);
    } else {
      await _writeIsoDep(data);
    }
  }

  Future<Uint8List> _tx(List<int> frame) async {
    final resp = await transceive(Uint8List.fromList(frame));
    log?.call('${_hex(frame, 8)} → ${_hex(resp, 8)}');
    return resp;
  }

  Future<void> _ok(List<int> frame) async {
    final resp = await _tx(frame);
    final expected = nfca ? [0x00, 0x00] : [0x90, 0x00];
    if (resp.length < 2 || resp[0] != expected[0] || resp[1] != expected[1]) {
      throw EtagException('태그가 명령을 거부했어요 (${_hex(frame, 4)} → ${_hex(resp, 4)})');
    }
  }

  /// 비밀번호가 걸린 태그는 지원하지 않음
  Future<void> _checkPassword() async {
    final resp = nfca
        ? await _tx([0xFF, 0xFE, 0xFA])
        : await _tx([0x74, 0xB3, 0x00, 0x00, 0x01, 0x00]);
    final locked = nfca
        ? resp.length >= 2 && resp[0] == 0xFF && resp[1] == 0xEE
        : resp.length >= 2 && resp[0] == 0x6A && resp[1] == 0x02;
    if (locked) throw EtagException('비밀번호가 설정된 태그예요');
  }

  Future<void> _cmd(int cmd) => _ok([0x74, 0x99, 0x00, 0x0D, 0x01, cmd]);

  Future<void> _data(List<int> data) =>
      _ok([0x74, 0x9A, 0x00, 0x0E, data.length, ...data]);

  Future<void> _writeIsoDep(Uint8List data) async {
    await _tx(_isoDepAuth); // 앱도 이 응답은 보지 않음
    await _ok([0x74, 0x97, 0x01, 0x08, 0x00]);
    await sleep(50);
    await _ok([0x74, 0x97, 0x00, 0x08, 0x00]);
    await sleep(50);
    await _ok([0x74, 0x97, 0x01, 0x08, 0x00]);
    await sleep(10);

    for (final step in _isoDepInit) {
      if (step is int) {
        await sleep(step);
        continue;
      }
      final s = step as List;
      await _cmd(s[0] as int);
      if (s[1] != null) await _data(s[1] as List<int>);
    }

    await _cmd(0x24);
    for (var off = 0; off < data.length; off += 250) {
      final end = off + 250 < data.length ? off + 250 : data.length;
      await _data(data.sublist(off, end));
    }

    await _cmd(0x22);
    await _data([0xC7]);
    await _cmd(0x20);
    await sleep(1000);
    // 갱신 중에는 0이 아닌 값
    while ((await _tx([0x74, 0x9B, 0x00, 0x0F, 0x01]))[0] != 0) {
      await sleep(250);
    }
  }

  Future<void> _writeNfcA(Uint8List data) async {
    await _ok([0xCD, 0x0D]);
    await _ok([0xCD, 0x00, 16]); // 2.7인치 EPD 종류
    await sleep(50);
    for (final op in [0x01, 0x02, 0x03, 0x05]) {
      await _ok([0xCD, op]);
      await sleep(20);
    }
    await _ok([0xCD, 0x06]);
    await sleep(10);

    await _ok([0xCD, 0x07, 0x00]);
    await _ok([0xCD, 0x18]);
    await sleep(100);
    for (var k = 0; k < 48; k++) {
      await _ok([0xCD, 0x19, 121, ...data.sublist(k * 121, (k + 1) * 121)]);
      await sleep(2);
    }
    await sleep(100);
    await sleep(200);
    await _ok([0xCD, 0x09]);
    await sleep(1300);
    while (true) {
      final r = await _tx([0xCD, 0x0A]);
      if (r.length >= 2 && r[0] == 0xFF && r[1] == 0x00) break;
      await sleep(25);
    }
    await _ok([0xCD, 0x04]);
  }

  static String _hex(List<int> b, int max) {
    final s = b
        .take(max)
        .map((x) => x.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
    return b.length > max ? '$s…(${b.length}B)' : s;
  }
}

class EtagException implements Exception {
  final String message;
  EtagException(this.message);

  @override
  String toString() => message;
}
