// 화면 시험: 가짜 서버로 앱 전체를 띄워 웹과 같은 흐름이 되는지 봅니다.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

import 'package:jeju_hanbakwi/widgets/state_views.dart';

import 'support.dart';

void main() {
  late FakeServer server;
  setUp(() => server = FakeServer());

  /// 홈의 세로 목록 (가로로 넘기는 카드 줄과 구분)
  final homeList = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;

  /// 하단 탭 누르기
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
    await settle(tester);
  }

  testWidgets('홈: 표지 · 만든 사람 · 관광지 줄 · 웰니스 줄이 보인다', (tester) async {
    await pumpApp(tester, server);
    expect(find.text('숨 고르러, 제주'), findsOneWidget);
    expect(find.textContaining('Seoyeon'), findsOneWidget);
    // 웹과 같은 순서: 내 주제(웰니스)가 먼저, 제주 관광지는 그 아래
    expect(find.text('제주 웰니스 프로그램'), findsOneWidget);
    expect(find.text('사려니숲길 숲 명상 걷기'), findsWidgets);
    await tester.scrollUntilVisible(find.text('지금 가기 좋은 관광지'), 300, scrollable: homeList);
    await settle(tester);
    expect(find.text('성산일출봉'), findsWidgets);
  });

  testWidgets('서버가 꺼져 있어도 홈이 죽지 않고 안내와 다시 시도 버튼을 보여 준다', (tester) async {
    server.down = true;
    await pumpApp(tester, server);
    expect(find.text('숨 고르러, 제주'), findsOneWidget);
    expect(find.textContaining('서버에 연결하지 못했어요'), findsWidgets);
    expect(find.text('다시 시도'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('언어를 English 로 바꾸면 탭 이름과 문구가 바뀐다', (tester) async {
    await pumpApp(tester, server);
    await tester.tap(find.text('한국어'));
    await settle(tester);
    await tester.tap(find.text('English').last);
    await settle(tester);
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Jeju wellness programs'), 300, scrollable: homeList);
    await settle(tester);
    expect(find.text('Saryeoni Forest Trail Meditation Walk'), findsWidgets);
  });

  testWidgets('일본어로 바꿔도 하단 탭 이름이 칸 안에 들어간다 (휴대폰 폭 411)', (tester) async {
    await pumpApp(tester, server, size: const Size(411, 900));
    await tester.tap(find.text('한국어'));
    await settle(tester);
    await tester.tap(find.text('日本語').last);
    await settle(tester);
    // 가장 긴 탭 이름: 'おすすめコース'. 글자가 실제로 필요한 폭이 탭 한 칸(화면 폭 / 5)보다 작아야 잘리지 않습니다.
    // (위젯 크기는 칸에 맞춰 줄어들 뿐이라, 글자 자체가 필요한 폭을 잽니다)
    final label = find.descendant(of: find.byType(NavigationBar), matching: find.text('おすすめコース'));
    expect(label, findsOneWidget);
    final needed = tester.renderObject<RenderParagraph>(label).getMaxIntrinsicWidth(double.infinity);
    expect(needed, lessThanOrEqualTo(411 / 5));
  });

  testWidgets('탐색: 홈의 검색창에서 열고, 테마 칩으로 거르기', (tester) async {
    await pumpApp(tester, server);
    // 탐색은 하단 탭이 아니라 홈의 검색 · 테마에서 여는 화면 (하단 탭 자리는 귤멍)
    expect(find.descendant(of: find.byType(NavigationBar), matching: find.text('탐색')), findsNothing);
    await tester.scrollUntilVisible(find.byType(SearchPill), 300, scrollable: homeList);
    await settle(tester);
    final search = find.descendant(of: find.byType(SearchPill), matching: find.byType(TextField));
    await tester.enterText(search, '');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    expect(find.text('총 2곳'), findsOneWidget);
    final chip = find.widgetWithText(ChoiceChip, '역사').last;
    await tester.ensureVisible(chip);
    await settle(tester);
    await tester.tap(chip);
    await settle(tester);
    expect(find.text('총 1곳'), findsOneWidget);
    expect(find.text('만장굴'), findsWidgets);
  });

  testWidgets('웰니스: 분류 칩을 누르면 그 조건으로 서버에 묻는다', (tester) async {
    await pumpApp(tester, server);
    await tapTab(tester, '웰니스');
    expect(find.text('제주 웰니스 체험 프로그램'), findsOneWidget);
    expect(find.text('총 2개 프로그램'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '바다').last);
    await settle(tester);
    expect(server.calls('/wellness').last.url.queryParameters['category'], 'sea');
  });

  testWidgets('쉼 찾기 → 결과 → 이 결과로 하루 코스 만들기', (tester) async {
    await pumpApp(tester, server);
    await tapTab(tester, '쉼 찾기');
    final find1 = find.text('나에게 필요한 쉼 찾기');
    await tester.ensureVisible(find1);
    await settle(tester);
    await tester.tap(find1);
    await settle(tester);
    expect(find.textContaining('몸을 풀어 줄 때예요'), findsOneWidget);

    final toCourse = find.text('이 결과로 하루 코스 만들기');
    await tester.ensureVisible(toCourse);
    await settle(tester);
    await tester.tap(toCourse);
    await settle(tester);
    expect(find.textContaining('미리 채워 두었어요'), findsOneWidget);
  });

  testWidgets('맞춤 코스: 만들기를 누르면 코스가 타임라인으로 나온다', (tester) async {
    await pumpApp(tester, server);
    await tapTab(tester, '맞춤 코스');
    final make = find.text('나만의 코스 만들기');
    await tester.ensureVisible(make);
    await settle(tester);
    await tester.tap(make);
    await settle(tester);
    expect(find.text('추천 코스 2곳'), findsOneWidget);
    expect(server.calls('/wellness/course').length, 1);
  });

  testWidgets('없는 프로그램 번호면 "찾을 수 없어요" 화면', (tester) async {
    server.overrides['/wellness/1'] = (404, {'detail': '없음'});
    await pumpApp(tester, server);
    await tapTab(tester, '웰니스');
    final card = find.text('사려니숲길 숲 명상 걷기').first;
    await tester.ensureVisible(card);
    await settle(tester);
    await tester.tap(card);
    await settle(tester);
    expect(find.text('이 프로그램을 찾을 수 없어요'), findsOneWidget);
  });

  testWidgets('넓은 화면(웹 · 태블릿)은 왼쪽 메뉴, 화면마다 넘침 없이 그려진다', (tester) async {
    await pumpApp(tester, server, size: const Size(1280, 900));
    expect(find.byType(NavigationRail), findsOneWidget);
    for (final label in ['귤멍', '쉼 찾기', '웰니스', '맞춤 코스', '홈']) {
      await tester.tap(find.descendant(of: find.byType(NavigationRail), matching: find.text(label)));
      await settle(tester);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('제품 화면: 12개씩 보이고 더 보기로 커서 다음 쪽을 잇는다', (tester) async {
    server.productCount = 13;
    await pumpApp(tester, server);
    final title = find.text('집에서 이어 가는 웰니스');
    await tester.ensureVisible(title);
    await settle(tester);
    await tester.tap(find.descendant(of: find.ancestor(of: title, matching: find.byType(Row)).first, matching: find.text('전체 보기')));
    await settle(tester);
    expect(find.text('12개 보는 중'), findsOneWidget);
    final more = find.text('더 보기');
    await tester.ensureVisible(more);
    await settle(tester);
    await tester.tap(more);
    await settle(tester);
    expect(find.text('13개 보는 중'), findsOneWidget);
    expect(more, findsNothing); // 마지막 쪽
    expect(server.calls('/wellness/products').last.url.queryParameters['cursor'], '12');
  });

  testWidgets('숙소 · 카페/식당 · 제품 · 지도 화면이 열린다', (tester) async {
    await pumpApp(tester, server);
    Future<void> openAndBack(String seeAllTitle, String expectText) async {
      final title = find.text(seeAllTitle);
      await tester.ensureVisible(title);
      await settle(tester);
      // 그 줄의 '전체 보기'
      final seeAll = find.descendant(
        of: find.ancestor(of: title, matching: find.byType(Row)).first,
        matching: find.text('전체 보기'),
      );
      await tester.tap(seeAll);
      await settle(tester);
      expect(find.text(expectText), findsWidgets);
      await tester.pageBack();
      await settle(tester);
    }

    await openAndBack('웰니스 숙소', '총 1곳');
    await openAndBack('웰니스 카페 · 식당', '총 1곳 · 카드를 누르면 구글 지도로 열려요');
    await openAndBack('집에서 이어 가는 웰니스', '1개 보는 중');

    final full = find.text('크게 보기');
    await tester.scrollUntilVisible(full, 200, scrollable: homeList);
    // 맨 위 머리줄 밑에 걸리지 않게 조금 내려서 화면 가운데쯤에 둡니다
    await tester.drag(homeList, const Offset(0, 200));
    await settle(tester);
    await tester.tap(full);
    await settle(tester);
    expect(find.text('제주 웰니스 지도'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
