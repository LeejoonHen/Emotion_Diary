import 'package:flutter/material.dart';

import 'package:emotion_diary/core/app_colors.dart';
import 'package:emotion_diary/models/emotion.dart';
import 'package:emotion_diary/screens/calendar/calendar_screen.dart';
import 'package:emotion_diary/screens/home/home_screen.dart';
import 'package:emotion_diary/widgets/emotion_image.dart';

/// 하단 탭: 홈 / 캘린더
class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _index = 0;
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 감정 이미지를 미리 불러와서 화면 전환 시 깜빡임 방지
    if (!_precached) {
      _precached = true;
      for (final e in Emotion.values) {
        precacheImage(AssetImage(e.asset), context, onError: (_, __) {});
        precacheImage(
          ResizeImage(AssetImage(e.asset), width: kAvatarCacheWidth),
          context,
          onError: (_, __) {},
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onOpenCalendar: () => setState(() => _index = 1)),
          const CalendarScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.subText,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: '홈',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              activeIcon: Icon(Icons.calendar_month),
              label: '캘린더',
            ),
          ],
        ),
      ),
    );
  }
}