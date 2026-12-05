import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:emotion_diary/services/etag/etag_2in7.dart';

/// fixtures/etag_2in7_frames.json: etag.py(Waveshare 앱 재구현)가 같은 이미지로 보내는 프레임.
/// IsoDep 데이터 프레임은 etag.py가 257바이트 버퍼를 통째로 보내므로 `5 + Lc`로 잘라 비교함.
void main() {
  final input = img.decodePng(
      File('test/fixtures/etag_2in7_input.png').readAsBytesSync())!;
  final white = [
    for (var y = 0; y < Etag2in7.height; y++)
      for (var x = 0; x < Etag2in7.width; x++) input.getPixel(x, y).b > 128,
  ];
  final expected = (jsonDecode(
          File('test/fixtures/etag_2in7_frames.json').readAsStringSync())
      as Map<String, dynamic>);

  List<String> trimIsoDep(List<String> frames) => [
        for (final f in frames)
          f.startsWith('749a000e') && f.length > 10
              ? f.substring(0, (5 + int.parse(f.substring(8, 10), radix: 16)) * 2)
              : f,
      ];

  Future<List<String>> record({required bool nfca}) async {
    final sent = <String>[];
    final tag = Etag2in7(
      nfca: nfca,
      sleep: (_) async {},
      transceive: (f) async {
        final hex = f.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
        sent.add(hex);
        if (nfca) {
          return Uint8List.fromList(
              hex.startsWith('cd0a') || hex.startsWith('fffe') ? [0xFF, 0x00] : [0x00, 0x00]);
        }
        if (hex.startsWith('749b')) return Uint8List.fromList([0x00, 0x90, 0x00]);
        if (hex.startsWith('74b3')) return Uint8List.fromList([0x6A, 0x00]);
        return Uint8List.fromList([0x90, 0x00]);
      },
    );
    await tag.writeImage(white);
    return sent;
  }

  test('IsoDep 프레임이 etag.py와 같다', () async {
    expect(await record(nfca: false),
        trimIsoDep(List<String>.from(expected['isodep'] as List)));
  });

  test('NfcA 프레임이 etag.py와 같다', () async {
    expect(await record(nfca: true), List<String>.from(expected['nfca'] as List));
  });

  test('비밀번호가 걸린 태그는 멈춘다', () async {
    final tag = Etag2in7(
      nfca: false,
      sleep: (_) async {},
      transceive: (_) async => Uint8List.fromList([0x6A, 0x02]),
    );
    expect(() => tag.writeImage(white), throwsA(isA<EtagException>()));
  });
}
