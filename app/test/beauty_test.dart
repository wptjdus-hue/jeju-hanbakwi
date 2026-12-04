// 뷰티 · 스파 (웹 /beauty 와 같은 흐름): 홈 줄 → 전체 보기 → 종류 칩을 누르면 그 조건으로 서버에 묻는다.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jeju_hanbakwi/models/wellness.dart';
import 'package:jeju_hanbakwi/widgets/state_views.dart';

import 'support.dart';

void main() {
  test('서버 응답 → WellnessBeauty', () {
    final b = WellnessBeauty.fromJson(beautyJson());
    expect(b.kind, 'spa');
    expect(b.price, 120000);
    expect(b.duration, '90분');
    expect(b.party, ['solo', 'group']);
    expect(beautyKinds, ['spa', 'stay']);
  });

  testWidgets('홈의 뷰티 · 스파 줄에서 전체 보기 → 스파 숙소 칩', (tester) async {
    final server = FakeServer();
    await pumpApp(tester, server);
    final homeList = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    await tester.scrollUntilVisible(find.text('뷰티 · 스파'), 300, scrollable: homeList);
    await settle(tester);
    expect(find.text('바당 현무암 스톤 테라피'), findsWidgets);

    // 줄 제목 옆 '전체 보기'
    final title = find.ancestor(of: find.text('뷰티 · 스파').first, matching: find.byType(SectionTitle));
    await tester.tap(find.descendant(of: title, matching: find.byType(TextButton)));
    await settle(tester);
    expect(find.text('제주 뷰티 · 스파'), findsOneWidget);

    await tester.tap(find.text('스파 숙소').first);
    await settle(tester);
    expect(server.calls('/wellness/beauty').last.url.queryParameters['kind'], 'stay');
  });

  testWidgets('뷰티 화면 아래 \'지도에서 찾은 근처 에스테틱\' 섹션: 1쪽 → 더 보기 → 2쪽', (tester) async {
    final server = FakeServer();
    await pumpApp(tester, server);
    final homeList = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    await tester.scrollUntilVisible(find.text('뷰티 · 스파'), 300, scrollable: homeList);
    await settle(tester);
    final title = find.ancestor(of: find.text('뷰티 · 스파').first, matching: find.byType(SectionTitle));
    await tester.tap(find.descendant(of: title, matching: find.byType(TextButton)));
    await settle(tester);

    final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last;
    await tester.scrollUntilVisible(find.text('제주 한결 에스테틱'), 300, scrollable: list);
    await settle(tester);
    expect(find.text('064-000-0000'), findsOneWidget);
    expect(find.text('카카오맵에서 보기'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('더 보기'), 300, scrollable: list);
    await tester.tap(find.text('더 보기'));
    await settle(tester);
    expect(find.text('서귀포 숲결 피부관리'), findsOneWidget);
    expect(find.text('제주 한결 에스테틱'), findsOneWidget); // 1쪽도 그대로
    expect(server.calls('/wellness/beauty/live').last.url.queryParameters['page'], '2');
  });
}
