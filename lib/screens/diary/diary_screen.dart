import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/core/date_utils.dart';
import 'package:emotion_diary/models/diary_models.dart';
import 'package:emotion_diary/screens/emotion/emotion_screen.dart';
import 'package:emotion_diary/services/diary_repository.dart';
import 'package:emotion_diary/services/emotion_analyzer.dart';
import 'package:emotion_diary/widgets/buttons.dart';
import 'package:emotion_diary/widgets/common_app_bar.dart';

class DiaryScreen extends StatefulWidget {
  final DateTime? initialDate;

  /// 값이 있으면 수정 모드
  final String? initialContent;

  const DiaryScreen({super.key, this.initialDate, this.initialContent});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  static const _maxLength = 500;
  late final _controller =
      TextEditingController(text: widget.initialContent ?? '');
  late DateTime _date = dateOnly(widget.initialDate ?? DateTime.now());
  bool _loading = false;

  /// 이 화면에서 이미 저장한 날짜 (다시 분석할 때 덮어쓰기 확인 생략)
  String? _savedKey;

  bool get _isEdit => widget.initialContent != null;

  bool get _isEditingSameDate =>
      _isEdit &&
      widget.initialDate != null &&
      isSameDate(widget.initialDate!, _date);

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// iOS 스타일 날짜 선택
  Future<void> _pickDate() async {
    final minDate = DateTime(2000);
    final maxDate = today();
    var temp = _date;

    final picked = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (ctx) => Container(
        height: 320,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('취소'),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                  CupertinoButton(
                    child: const Text('완료',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    onPressed: () => Navigator.pop(ctx, temp),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: _date.isBefore(minDate) ? minDate : _date,
                  minimumDate: minDate,
                  maximumDate: maxDate,
                  dateOrder: DatePickerDateOrder.ymd,
                  onDateTimeChanged: (d) => temp = d,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _date = dateOnly(picked));
  }

  Future<bool> _confirmOverwrite() async {
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('이미 작성한 일기가 있어요'),
        content: Text('${formatKoreanDate(_date)}의 일기를\n새로 작성한 내용으로 바꿀까요?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('취소'),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('바꾸기'),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    return ok == true;
  }

  static const _consentKey = 'ai_consent_v1';

  /// 일기를 외부 AI로 보내기 전에 한 번 동의를 받음 (App Store 가이드라인 5.1.2(i))
  Future<bool> _ensureConsent() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_consentKey) == true) return true;
    if (!mounted) return false;
    final ok = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('감정 분석을 위해\n일기를 AI에 보내요'),
        content: const Text(
          '\n분석하기를 누르면 일기 내용이 무디 분석 서버(Google Cloud, 서울)를 거쳐 '
          'OpenAI(미국)의 AI 모델로 전송돼요.\n\n'
          '무디 서버는 일기를 저장하지 않아요. OpenAI는 받은 내용을 모델 학습에 쓰지 않으며, '
          '오남용 확인을 위해 최대 30일간 보관할 수 있어요.\n\n'
          '일기와 분석 결과는 이 기기에만 저장돼요.',
          textAlign: TextAlign.left,
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('취소'),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('동의하고 분석'),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    await prefs.setBool(_consentKey, true);
    return true;
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('오늘 하루 이야기를 먼저 적어주세요 ✍️')),
      );
      return;
    }

    final repo = DiaryRepository.instance;
    final key = dateKey(_date);
    if (repo.hasRecord(_date) && !_isEditingSameDate && _savedKey != key) {
      if (!await _confirmOverwrite() || !mounted) return;
    }
    if (!await _ensureConsent() || !mounted) return;

    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    final EmotionResult result;
    try {
      result = await EmotionAnalyzer.analyze(
        DiaryEntry(date: _date, content: text),
      );
    } catch (e) {
      debugPrint('감정 분석 실패: $e');
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('감정 분석에 실패했어요. 잠시 후 다시 시도해주세요.')),
      );
      return;
    }
    await repo.save(DiaryRecord.fromResult(result)); // 캘린더에 저장
    _savedKey = key;

    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EmotionScreen(result: result)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasOther = DiaryRepository.instance.hasRecord(_date) &&
        !_isEditingSameDate &&
        _savedKey != dateKey(_date);

    return Scaffold(
      appBar: buildAppBar(context, _isEdit ? '일기 수정' : '오늘의 일기'),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              // 날짜 선택
              Material(
                color: Colors.white,
                shape: const StadiumBorder(
                  side: BorderSide(color: AppColors.border),
                ),
                elevation: 2,
                shadowColor: Colors.black12,
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: _pickDate,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_month_outlined, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          formatKoreanDate(_date),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.keyboard_arrow_down, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
              if (hasOther)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    '이 날짜에는 이미 일기가 있어요. 분석하면 새 내용으로 바뀌어요.',
                    style: TextStyle(fontSize: 12, color: AppColors.sunday),
                  ),
                ),
              const SizedBox(height: 20),

              // 일기 입력
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Stack(
                    children: [
                      TextField(
                        controller: _controller,
                        expands: true,
                        maxLines: null,
                        maxLength: _maxLength,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(fontSize: 16, height: 1.6),
                        decoration: const InputDecoration(
                          hintText: '오늘 하루 어떠셨나요 ?',
                          hintStyle: TextStyle(color: AppColors.subText),
                          border: InputBorder.none,
                          counterText: '',
                          contentPadding: EdgeInsets.fromLTRB(18, 18, 18, 36),
                        ),
                      ),
                      Positioned(
                        right: 14,
                        bottom: 12,
                        child: Text(
                          '${_controller.text.characters.length} / $_maxLength',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.subText),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 28),

              GradientButton(
                label: '분석하기',
                icon: Icons.auto_awesome,
                loading: _loading,
                loadingLabel: '감정 분석 중...',
                onPressed: _analyze,
              ),
            ],
          ),
        ),
      ),
    );
  }
}