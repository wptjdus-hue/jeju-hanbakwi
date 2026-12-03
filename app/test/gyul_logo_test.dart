// 귤멍 로고: 위쪽 막대(로고 + 이름)와 하단 '귤멍' 탭에 로고 그림이 보이는지 봅니다.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jeju_hanbakwi/widgets/gyul_logo.dart';

import 'support.dart';

void main() {
  testWidgets('위쪽 막대에 로고 + 이름(귤 · 멍 두 색), 하단 귤멍 탭에 로고 그림', (tester) async {
    await pumpApp(tester, FakeServer());

    final bar = find.byType(AppBar);
    expect(find.descendant(of: bar, matching: find.byType(GyulWordmark)), findsOneWidget);
    expect(find.descendant(of: bar, matching: find.text('귤멍', findRichText: true)), findsOneWidget);
    // 하단 탭의 귤멍 칸은 아이콘 대신 로고 그림
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.byType(GyulLogo)), findsWidgets);
  });

  testWidgets('로고 그림은 주어진 크기로 그려진다', (tester) async {
    await tester.pumpWidget(const Directionality(textDirection: TextDirection.ltr, child: Center(child: GyulLogo(size: 40))));
    expect(tester.getSize(find.byType(GyulLogo)), const Size(40, 40));
  });
}
