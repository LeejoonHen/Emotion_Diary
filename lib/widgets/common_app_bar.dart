import 'package:flutter/material.dart';

/// 뒤로가기 + 제목 + (추가 버튼) + 홈 버튼
PreferredSizeWidget buildAppBar(
  BuildContext context,
  String title, {
  List<Widget> actions = const [],
}) {
  return AppBar(
    leading: IconButton(
      icon: const Icon(Icons.arrow_back_ios_new, size: 20),
      onPressed: () => Navigator.maybePop(context),
    ),
    title: Text(title),
    actions: [
      ...actions,
      IconButton(
        icon: const Icon(Icons.home_outlined, size: 26),
        onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
      ),
      const SizedBox(width: 4),
    ],
  );
}

/// 탭 화면용 상단 바 (뒤로가기 없음)
PreferredSizeWidget buildTabAppBar(String title, {List<Widget> actions = const []}) {
  return AppBar(
    automaticallyImplyLeading: false,
    title: Text(title),
    actions: actions,
  );
}