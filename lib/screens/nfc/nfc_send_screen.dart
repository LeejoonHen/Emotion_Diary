import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';
import 'package:emotion_diary/services/nfc_service.dart';
import 'package:emotion_diary/widgets/buttons.dart';
import 'package:emotion_diary/widgets/common_app_bar.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

enum NfcState { waiting, done, error }

class NfcSendScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final EmotionResult result;
  final Emotion emotion;

  const NfcSendScreen({
    super.key,
    required this.imageBytes,
    required this.result,
    required this.emotion,
  });

  @override
  State<NfcSendScreen> createState() => _NfcSendScreenState();
}

class _NfcSendScreenState extends State<NfcSendScreen>
    with TickerProviderStateMixin {
  /// 실패 원인을 알 수 있도록 태그 종류와 주고받은 프레임을 모아 둠
  final _log = <String>[];
  late final NfcService _nfc = EtagNfcService(log: _log.add);

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  late final AnimationController _check = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  NfcState _state = NfcState.waiting;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _startSend();
  }

  Future<void> _startSend() async {
    _log.clear();
    setState(() => _state = NfcState.waiting);
    if (!_pulse.isAnimating) _pulse.repeat();
    try {
      await _nfc.send(widget.imageBytes, widget.result, widget.emotion);
      if (!mounted) return;
      setState(() => _state = NfcState.done);
      _pulse.stop();
      _check.forward(from: 0);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _state = NfcState.error;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _nfc.cancel();
    _pulse.dispose();
    _check.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, '디바이스에 전송'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              const Spacer(flex: 2),
              SizedBox(height: 150, child: Center(child: _buildIcon())),
              const SizedBox(height: 28),
              Text(
                switch (_state) {
                  NfcState.waiting => '전송 대기 중',
                  NfcState.done => '전송 완료',
                  NfcState.error => '전송 실패',
                },
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Text(
                switch (_state) {
                  NfcState.waiting => '기기에 가까이 대주세요!',
                  NfcState.done =>
                    '오늘의 ${widget.emotion.label} 이미지가 전송되었어요!',
                  NfcState.error => _errorMessage,
                },
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 17),
              ),
              const Spacer(flex: 3),
              if (_state != NfcState.waiting)
                TextButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _log.join('\n')));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('진단 로그를 복사했어요')),
                    );
                  },
                  child: const Text('진단 로그 복사'),
                ),
              if (_state == NfcState.error) ...[
                const SizedBox(height: 4),
                GradientButton(label: '다시 시도', onPressed: _startSend),
                const SizedBox(height: 12),
              ],
              OutlinePillButton(
                label: _state == NfcState.waiting ? '취소' : '확인',
                width: double.infinity,
                height: 56,
                onPressed: () {
                  if (_state == NfcState.waiting) {
                    _nfc.cancel();
                    Navigator.pop(context);
                  } else {
                    // 홈 탭 화면으로 돌아감
                    Navigator.popUntil(context, (r) => r.isFirst);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon() {
    switch (_state) {
      case NfcState.waiting:
        return AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) {
            return Stack(
              alignment: Alignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Builder(builder: (_) {
                    final t = (_pulse.value + i / 3) % 1.0;
                    return Opacity(
                      opacity: (1 - t) * 0.5,
                      child: Container(
                        width: 96 + 54 * t,
                        height: 96 + 54 * t,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    );
                  }),
                EmotionAvatar(emotion: widget.emotion, size: 96),
              ],
            );
          },
        );
      case NfcState.done:
        return ScaleTransition(
          scale: CurvedAnimation(parent: _check, curve: Curves.elasticOut),
          child: Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1E90FF),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E90FF).withOpacity(0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child:
                const Icon(Icons.check_rounded, color: Colors.white, size: 64),
          ),
        );
      case NfcState.error:
        return Container(
          width: 100,
          height: 100,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFFF6B6B),
          ),
          child: const Icon(Icons.close_rounded, color: Colors.white, size: 64),
        );
    }
  }
}