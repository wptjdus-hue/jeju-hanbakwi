// 뷰티 · 스파 (웹 /beauty 와 같은 흐름): 홈 줄 → 전체 보기 → 종류 칩을 누르면 그 조건으로 서버에 묻는다.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jeju_hanbakwi/models/wellness.dart';
import 'package:jeju_hanbakwi/widgets/state_views.dart';

import 'support.dart';

void main() {
  test('서버 응답 → WellnessBeauty', () {
    final b = WellnessBeauty.fromJson(beautyJson());
    expect(b.kind, 'massage');
    expect(b.price, 120000);
    expect(b.duration, '90분');
    expect(b.party, ['solo', 'group']);
    expect(beautyKinds, ['massage', 'esthetic', 'skincare']);
  });

  testWidgets('홈의 뷰티 · 스파 줄에서 전체 보기 → 에스테틱 칩', (tester) async {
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

    await tester.tap(find.text('에스테틱').first);
    await settle(tester);
    expect(server.calls('/wellness/beauty').last.url.queryParameters['kind'], 'esthetic');
  });
}
