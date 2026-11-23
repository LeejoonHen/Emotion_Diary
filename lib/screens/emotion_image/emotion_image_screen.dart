import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/core/date_utils.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/models/emotion.dart';
import 'package:emotion_diary/screens/nfc/nfc_send_screen.dart';
import 'package:emotion_diary/services/diary_repository.dart';
import 'package:emotion_diary/widgets/buttons.dart';
import 'package:emotion_diary/widgets/common_app_bar.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

class EmotionImageScreen extends StatefulWidget {
  final EmotionResult result;
  final Emotion? initialEmotion;
  final bool showGenerating;

  const EmotionImageScreen({
    super.key,
    required this.result,
    this.initialEmotion,
    this.showGenerating = true,
  });

  @override
  State<EmotionImageScreen> createState() => _EmotionImageScreenState();
}

class _EmotionImageScreenState extends State<EmotionImageScreen> {
  final _cardKey = GlobalKey();
  late Emotion _selected = widget.initialEmotion ?? widget.result.primary;
  late bool _generating = widget.showGenerating;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    if (_generating) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _generating = false);
      });
    }
  }

  /// 감정 선택 → 캘린더 대표 이미지에도 반영
  void _select(Emotion e) {
    setState(() => _selected = e);
    final repo = DiaryRepository.instance;
    final date = widget.result.entry.date;
    final record = repo.recordOf(date);
    if (record != null && record.content == widget.result.entry.content) {
      repo.updateSelectedEmotion(date, e);
    }
  }

  Future<Uint8List?> _captureImage() async {
    final boundary =
        _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData?.buffer.asUint8List();
  }

  Future<void> _send() async {
    setState(() => _capturing = true);
    final bytes = await _captureImage();
    if (!mounted) return;
    setState(() => _capturing = false);

    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이미지를 만들지 못했어요. 다시 시도해주세요.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NfcSendScreen(
          imageBytes: bytes,
          result: widget.result,
          emotion: _selected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;

    return Scaffold(
      appBar: buildAppBar(context, '오늘의 감정 이미지'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 0.92,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: _generating
                          ? const _GeneratingPlaceholder()
                          : RepaintBoundary(
                              key: _cardKey,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.cream,
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        child: EmotionImage(
                                          key: ValueKey(_selected),
                                          emotion: _selected,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${formatDotDate(r.entry.date)}  ·  '
                                      '${_selected.emoji} ${_selected.label}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF8A7A4A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!_generating && r.scores.length > 1)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in r.scores)
                      ChoiceChip(
                        label: Text('${s.emotion.emoji} ${s.emotion.label}'),
                        selected: _selected == s.emotion,
                        selectedColor: s.emotion.color.withOpacity(0.3),
                        onSelected: (_) => _select(s.emotion),
                      ),
                  ],
                ),
              const SizedBox(height: 16),
              OutlinePillButton(
                label: '이미지 전송',
                width: 170,
                loading: _capturing,
                onPressed: _generating ? null : _send,
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: AppColors.skyCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.skyBorder),
                ),
                child: Text(
                  _generating
                      ? '감정 이미지를\n만들고 있어요...'
                      : '오늘의 감정이\n이미지로 완성되었어요!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600, height: 1.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GeneratingPlaceholder extends StatelessWidget {
  const _GeneratingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFFFFC928)),
            SizedBox(height: 16),
            Text('✨ 이미지 생성 중...', style: TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}