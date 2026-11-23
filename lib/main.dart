import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() => runApp(const EmotionDiaryApp());

// ============================================================================
// 색상
// ============================================================================
class AppColors {
  static const primary = Color(0xFF4D9BFF);
  static const primaryLight = Color(0xFF7CC0FF);
  static const text = Color(0xFF222222);
  static const subText = Color(0xFF9A9A9A);
  static const border = Color(0xFFE8E8E8);
  static const barBg = Color(0xFFF0F0F0);
  static const lavender = Color(0xFFF4F1FF);
  static const lavenderBorder = Color(0xFFE3DCFF);
  static const skyCard = Color(0xFFEAF5FF);
  static const skyBorder = Color(0xFFD3E9FF);
  static const cream = Color(0xFFFDF5E1); // 캐릭터 이미지 배경색과 맞춤
}

// ============================================================================
// 감정 정의 — 8가지 감정과 이미지 연결
// ============================================================================
enum Emotion {
  anticipation(
    label: '기대',
    emoji: '🤩',
    color: Color(0xFFFFC928),
    positive: true,
    asset: 'assets/images/emotion_anticipation.png',
    keywords: ['기대', '설레', '신나', '도전', '새로운', '처음', '목표', '계획', '두근'],
    feeling: '새로운 도전에 대한 기대감',
    advice: '그 설렘을 원동력 삼아 힘차게 나아가요!',
  ),
  joy(
    label: '기쁨',
    emoji: '😆',
    color: Color(0xFFFF8FA3),
    positive: true,
    asset: 'assets/images/emotion_joy.png',
    keywords: ['행복', '기쁘', '기뻤', '좋았', '즐거', '재밌', '웃', '최고', '축하', '맛있'],
    feeling: '마음 가득한 행복감',
    advice: '이 행복한 순간을 오래오래 기억해요!',
  ),
  calm(
    label: '평온',
    emoji: '😌',
    color: Color(0xFF51CF66),
    positive: true,
    asset: 'assets/images/emotion_calm.png',
    keywords: ['평범', '평온', '편안', '여유', '쉬었', '산책', '고마', '감사', '따뜻'],
    feeling: '잔잔한 평온함',
    advice: '이런 잔잔한 하루도 정말 소중해요!',
  ),
  surprise(
    label: '놀람',
    emoji: '😲',
    color: Color(0xFFFF922B),
    positive: true,
    asset: 'assets/images/emotion_surprise.png',
    keywords: ['놀랐', '놀라', '깜짝', '갑자기', '예상', '대박', '헐'],
    feeling: '예상치 못한 일에 대한 놀라움',
    advice: '놀란 마음을 천천히 가라앉히고, 오늘을 특별한 추억으로 남겨봐요!',
  ),
  anxiety(
    label: '불안',
    emoji: '😰',
    color: Color(0xFFB197FC),
    positive: false,
    asset: 'assets/images/emotion_anxiety.png',
    keywords: ['걱정', '불안', '긴장', '떨리', '떨렸', '초조', '무서', '두려'],
    feeling: '결과에 대한 불안함',
    advice: '너무 걱정하지 말고, 지금도 충분히 잘하고 있어요!',
  ),
  sadness(
    label: '슬픔',
    emoji: '😢',
    color: Color(0xFF5DA9E9),
    positive: false,
    asset: 'assets/images/emotion_sadness.png',
    keywords: ['슬프', '슬펐', '우울', '눈물', '울었', '힘들', '외로', '지쳤', '서운'],
    feeling: '마음 한편의 슬픔',
    advice: '오늘은 스스로를 토닥여 주세요. 내일은 더 괜찮을 거예요!',
  ),
  anger(
    label: '분노',
    emoji: '😤',
    color: Color(0xFFFF6B6B),
    positive: false,
    asset: 'assets/images/emotion_anger.png',
    keywords: ['화나', '화가', '짜증', '답답', '억울', '열받'],
    feeling: '쌓여 있던 답답함',
    advice: '잠시 숨을 고르고, 좋아하는 일로 마음을 풀어보세요!',
  ),
  disgust(
    label: '혐오',
    emoji: '🤢',
    color: Color(0xFF82C91E),
    positive: false,
    asset: 'assets/images/emotion_disgust.png',
    keywords: ['싫', '역겨', '더러', '불쾌', '징그', '최악', '냄새'],
    feeling: '불쾌한 감정',
    advice: '싫은 일은 훌훌 털어버리고, 나를 위한 시간을 가져봐요!',
  );

  const Emotion({
    required this.label,
    required this.emoji,
    required this.color,
    required this.positive,
    required this.asset,
    required this.keywords,
    required this.feeling,
    required this.advice,
  });

  final String label;
  final String emoji;
  final Color color;
  final bool positive;
  final String asset;
  final List<String> keywords;
  final String feeling;
  final String advice;
}

// ============================================================================
// 앱
// ============================================================================
class EmotionDiaryApp extends StatelessWidget {
  const EmotionDiaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '감정 일기',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColors.primary,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          foregroundColor: AppColors.text,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
      ),
      home: const DiaryScreen(),
    );
  }
}

// ============================================================================
// 모델
// ============================================================================
class DiaryEntry {
  final DateTime date;
  final String content;
  const DiaryEntry({required this.date, required this.content});
}

class EmotionScore {
  final Emotion emotion;
  final int percent;
  const EmotionScore({required this.emotion, required this.percent});
}

class EmotionResult {
  final DiaryEntry entry;
  final List<EmotionScore> scores;
  final String summary;
  const EmotionResult({
    required this.entry,
    required this.scores,
    required this.summary,
  });

  /// 가장 큰 감정 (대표 이미지)
  Emotion get primary => scores.first.emotion;
}

// ============================================================================
// 감정 분석기 (키워드 기반 예시 — 실제 서비스에서는 AI API로 교체 가능)
// ============================================================================
class EmotionAnalyzer {
  static Future<EmotionResult> analyze(DiaryEntry entry) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    final text = entry.content;
    final counts = <Emotion, int>{};
    for (final e in Emotion.values) {
      var c = 0;
      for (final k in e.keywords) {
        c += k.allMatches(text).length;
      }
      if (c > 0) counts[e] = c;
    }

    // 감지된 감정이 없으면 기본값
    if (counts.isEmpty) {
      counts[Emotion.calm] = 2;
      counts[Emotion.anticipation] = 1;
    }

    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(2).toList();
    final total = top.fold<int>(0, (sum, e) => sum + e.value);

    // 퍼센트 계산 (합이 100이 되도록 보정)
    final percents = top.map((e) => (e.value / total * 100).round()).toList();
    percents[0] += 100 - percents.fold<int>(0, (a, b) => a + b);

    return EmotionResult(
      entry: entry,
      scores: [
        for (var i = 0; i < top.length; i++)
          EmotionScore(emotion: top[i].key, percent: percents[i]),
      ],
      summary: _buildSummary(top.map((e) => e.key).toList()),
    );
  }

  static String _buildSummary(List<Emotion> list) {
    final a = list.first;
    if (list.length == 1) {
      return '${a.feeling}이 가득한 하루예요. ${a.advice}';
    }
    final b = list[1];
    final negative = list.firstWhere((e) => !e.positive, orElse: () => a);
    final body = a.positive != b.positive
        ? '${a.feeling}이 크지만, 동시에 ${b.feeling}도 느낀 하루예요.'
        : '${a.feeling}이 크고, ${b.feeling}도 함께한 하루예요.';
    return '$body ${negative.advice}';
  }
}

// ============================================================================
// 공통 위젯 / 유틸
// ============================================================================
String formatKoreanDate(DateTime d) {
  const week = ['월', '화', '수', '목', '금', '토', '일'];
  return '${d.year}년 ${d.month}월 ${d.day}일 (${week[d.weekday - 1]})';
}

String formatDotDate(DateTime d) =>
    '${d.year}.${d.month.toString().padLeft(2, '0')}.${d.day.toString().padLeft(2, '0')}';

PreferredSizeWidget buildAppBar(BuildContext context, String title) {
  return AppBar(
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
      onPressed: () => Navigator.maybePop(context),
    ),
    title: Text(title),
    actions: [
      IconButton(
        icon: const Icon(Icons.home_outlined, size: 26),
        onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
      ),
      const SizedBox(width: 4),
    ],
  );
}

/// 감정 이미지 (파일이 없으면 이모지로 대체 표시)
class EmotionImage extends StatelessWidget {
  final Emotion emotion;
  final BoxFit fit;
  const EmotionImage({super.key, required this.emotion, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      emotion.asset,
      fit: fit,
      errorBuilder: (_, __, ___) => Container(
        color: AppColors.cream,
        alignment: Alignment.center,
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emotion.emoji, style: const TextStyle(fontSize: 48)),
                const SizedBox(height: 4),
                Text(
                  '${emotion.asset}\n파일을 확인해주세요',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, color: AppColors.subText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 원형 감정 아이콘 (얼굴 부분을 확대해서 표시)
class EmotionAvatar extends StatelessWidget {
  final Emotion emotion;
  final double size;
  const EmotionAvatar({super.key, required this.emotion, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.cream,
        border: Border.all(color: emotion.color, width: 2),
      ),
      child: ClipOval(
        child: Transform.scale(
          scale: 1.35,
          alignment: const Alignment(0, -0.35),
          child: EmotionImage(emotion: emotion, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

/// 파란 그라데이션 메인 버튼
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final String loadingLabel;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.loadingLabel = '처리 중...',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryLight, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: loading ? null : onPressed,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading)
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                else if (icon != null)
                  Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Text(
                  loading ? loadingLabel : label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 흰색 알약 모양 버튼
class OutlinePillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double? width;
  final double height;
  final bool loading;

  const OutlinePillButton({
    super.key,
    required this.label,
    this.onPressed,
    this.width,
    this.height = 50,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(height / 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.text,
          shape: const StadiumBorder(),
          side: const BorderSide(color: AppColors.border),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(label),
      ),
    );
  }
}

// ============================================================================
// 01. 일기 작성 화면
// ============================================================================
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  static const _maxLength = 500;
  final _controller = TextEditingController();
  DateTime _date = DateTime.now();
  bool _loading = false;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() => setState(() {}));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 8장의 감정 이미지를 미리 불러와서 이후 화면이 바로 표시되게 함
    if (!_precached) {
      _precached = true;
      for (final e in Emotion.values) {
        precacheImage(AssetImage(e.asset), context, onError: (_, __) {});
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _analyze() async {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('오늘 하루 이야기를 먼저 적어주세요 ✍️')),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    final result = await EmotionAnalyzer.analyze(
      DiaryEntry(date: _date, content: text),
    );

    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EmotionScreen(result: result)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildAppBar(context, '오늘의 일기'),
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
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.keyboard_arrow_down, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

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
                            fontSize: 12,
                            color: AppColors.subText,
                          ),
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

// ============================================================================
// 02. 감정 분석 결과 화면
// ============================================================================
class EmotionScreen extends StatelessWidget {
  final EmotionResult result;
  const EmotionScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final primary = result.primary;

    return Scaffold(
      appBar: buildAppBar(context, '오늘의 감정'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  // 대표 감정 이미지 (튀어나오는 애니메이션)
                  Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutBack,
                      builder: (_, v, child) =>
                          Transform.scale(scale: v, child: child),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          width: 220,
                          height: 220,
                          child: EmotionImage(emotion: primary),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: primary.color.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '오늘의 대표 감정 · ${primary.label}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 감정 막대
                  for (final s in result.scores) ...[
                    _EmotionRow(score: s),
                    const SizedBox(height: 18),
                  ],

                  // 요약 카드
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.lavender,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.lavenderBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Text('💡', style: TextStyle(fontSize: 20)),
                            SizedBox(width: 10),
                            Text(
                              '이런 하루였어요!',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          result.summary,
                          style: const TextStyle(fontSize: 15, height: 1.6),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: GradientButton(
                label: '감정 이미지 만들기',
                icon: Icons.palette_outlined,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EmotionImageScreen(result: result),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmotionRow extends StatelessWidget {
  final EmotionScore score;
  const _EmotionRow({required this.score});

  @override
  Widget build(BuildContext context) {
    final e = score.emotion;
    return Row(
      children: [
        EmotionAvatar(emotion: e),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    e.label,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    '${score.percent}%',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: score.percent / 100),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, value, __) => LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: AppColors.barBg,
                  valueColor: AlwaysStoppedAnimation(e.color),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 03. 감정 이미지 화면
// ============================================================================
class EmotionImageScreen extends StatefulWidget {
  final EmotionResult result;
  const EmotionImageScreen({super.key, required this.result});

  @override
  State<EmotionImageScreen> createState() => _EmotionImageScreenState();
}

class _EmotionImageScreenState extends State<EmotionImageScreen> {
  final _cardKey = GlobalKey();
  late Emotion _selected = widget.result.primary;
  bool _generating = true;
  bool _capturing = false;

  @override
  void initState() {
    super.initState();
    // 이미지 완성 연출
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _generating = false);
    });
  }

  /// 카드(이미지 + 날짜)를 PNG 바이트로 변환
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
              // 감정 이미지 카드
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

              // 감정이 2개 이상이면 이미지 선택 가능
              if (!_generating && r.scores.length > 1)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in r.scores)
                      ChoiceChip(
                        label: Text('${s.emotion.emoji} ${s.emotion.label}'),
                        selected: _selected == s.emotion,
                        selectedColor: s.emotion.color.withOpacity(0.3),
                        onSelected: (_) =>
                            setState(() => _selected = s.emotion),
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

              // 안내 카드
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
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.5,
                  ),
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

// ============================================================================
// 04. NFC 전송 화면
// ============================================================================

/// NFC 전송 인터페이스
abstract class NfcService {
  Future<void> send(Uint8List imageBytes, EmotionResult result, Emotion emotion);
  void cancel();
}

/// 시뮬레이션용 NFC 서비스 (3초 후 전송 성공)
class MockNfcService implements NfcService {
  Timer? _timer;
  Completer<void>? _completer;

  @override
  Future<void> send(
      Uint8List imageBytes, EmotionResult result, Emotion emotion) {
    _completer = Completer<void>();
    _timer = Timer(const Duration(seconds: 3), () {
      if (!(_completer?.isCompleted ?? true)) _completer!.complete();
    });
    return _completer!.future;
  }

  @override
  void cancel() {
    _timer?.cancel();
    if (!(_completer?.isCompleted ?? true)) {
      _completer!.completeError(Exception('취소됨'));
    }
  }
}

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
  // 실제 NFC를 사용할 땐 RealNfcService()로 교체
  final NfcService _nfc = MockNfcService();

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
              if (_state == NfcState.error) ...[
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
        // 퍼져나가는 파동 + 가운데 감정 캐릭터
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