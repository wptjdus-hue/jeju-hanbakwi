// 내 찜 화면의 '찜한 곳으로 하루 일정 만들기' 시험: 찜 2곳 → 버튼 → 순서 · 이동 거리
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/favorites.dart';
import 'package:jeju_hanbakwi/screens/favorites_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  testWidgets('찜 두 곳으로 일정을 만들면 번호 · 출발 · 총 이동이 나온다', (tester) async {
    SharedPreferences.setMockInitialValues({favoritesKey: encodeFavorites(['program:1', 'stay:1'])});
    final server = FakeServer();
    await pumpApp(tester, server);
    FavoritesScreen.open(tester.element(find.byType(Scaffold).first));
    await settle(tester);

    expect(find.text('찜한 곳으로 하루 일정 만들기'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '일정 만들기'));
    await settle(tester);

    expect(find.textContaining('출발'), findsOneWidget);
    expect(find.textContaining('앞 장소에서'), findsOneWidget);
    expect(find.textContaining('총 이동'), findsOneWidget);
  });

  testWidgets('위치를 아는 찜이 1곳뿐이면 버튼이 꺼지고 안내가 나온다', (tester) async {
    SharedPreferences.setMockInitialValues({favoritesKey: encodeFavorites(['program:1'])});
    final server = FakeServer();
    await pumpApp(tester, server);
    FavoritesScreen.open(tester.element(find.byType(Scaffold).first));
    await settle(tester);

    expect(find.textContaining('2곳 이상'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.widgetWithText(FilledButton, '일정 만들기'));
    expect(button.onPressed, isNull);
  });
}
