// 쉼 전후 기분 기록 시험: 계산 · 기기에 저장 · 귤멍 탭 화면 흐름 (웹 /rest 와 같은지)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/mood_controller.dart';
import 'package:jeju_hanbakwi/mood.dart';
import 'package:jeju_hanbakwi/screens/rest_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

MoodRecord rec(int before, int after, [String at = '2026-12-03T10:00:00']) =>
    MoodRecord(at: at, before: before, after: after);

/// 귤멍 탭 목록을 위 · 아래로 굴려 칸을 찾고, 떠 있는 '쉼 도우미' 버튼에 가리지 않을 만큼 올린 뒤 누릅니다
Future<void> showAndTap(WidgetTester tester, Finder target, {double delta = 200}) async {
  final list = find.descendant(of: find.byType(RestScreen), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(target, delta, scrollable: list);
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  if (tester.getCenter(target).dy > height - 200) {
    await tester.drag(list, const Offset(0, -150));
  }
  await settle(tester);
  await tester.tap(target);
  await settle(tester);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('계산', () {
    test('깨진 글 · 모양이 틀린 기록은 버린다', () {
      expect(parseMoodLog(null), isEmpty);
      expect(parseMoodLog('{깨짐'), isEmpty);
      final raw = '[{"at":"2026-12-03T10:00:00","before":2,"after":4},{"at":"x","before":9,"after":1}]';
      expect(parseMoodLog(raw).single.lift, 2);
      expect(parseMoodLog(encodeMoodLog([rec(1, 5)])).single.after, 5);
    });

    test('30개까지만 기억하고, 그래프는 최근 7개', () {
      var log = <MoodRecord>[];
      for (var i = 0; i < 35; i++) {
        log = addMoodRecord(log, rec(1, 2, 't$i'));
      }
      expect(log, hasLength(maxMoodRecords));
      expect(log.first.at, 't5');
      expect(recentMoods(log).map((r) => r.at), ['t28', 't29', 't30', 't31', 't32', 't33', 't34']);
    });

    test('평균 · 결과 문장 · 얼굴 · 날짜', () {
      expect(moodSummary(const []), (count: 0, avgLift: 0.0));
      expect(moodSummary([rec(2, 4), rec(3, 3), rec(1, 3)]), (count: 3, avgLift: 1.3));
      expect(liftKey(2, 4), 'mood.result.up');
      expect(liftKey(3, 3), 'mood.result.same');
      expect(liftKey(4, 2), 'mood.result.down');
      expect(faceOf(9), '😊');
      expect(shortDate('2026-12-03T10:00:00'), '12/3');
      expect(formatLift(3.0), '3');
      expect(formatLift(1.3), '1.3');
    });
  });

  test('컨트롤러: 쉬기 전 없이는 기록하지 않고, 남긴 기록은 다시 열어도 남는다', () async {
    final mood = MoodController();
    await mood.load();
    await mood.finish(5);
    expect(mood.log, isEmpty);

    mood.setBefore(2);
    await mood.finish(5, now: DateTime(2026, 12, 3, 9));
    expect(mood.before, isNull);
    expect(mood.done!.lift, 3);

    final again = MoodController();
    await again.load();
    expect(again.log.single.after, 5);
    mood.dispose();
    again.dispose();
  });

  testWidgets('귤멍 탭: 쉬기 전 → 쉬고 난 뒤 → 결과 · 기록, 무거워지면 마음 돌봄', (tester) async {
    await pumpApp(tester, FakeServer());
    await tester.tap(find.text('귤멍').last);
    await settle(tester);

    expect(find.text('위에서 쉬기 전 기분을 먼저 골라 주세요.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mood-before-2')));
    await settle(tester);
    expect(find.textContaining('시작할 때 기분: 😔 지침'), findsOneWidget);

    await showAndTap(tester, find.byKey(const Key('mood-after-5')));
    expect(find.text('😔 → 😊, 3만큼 가벼워졌어요. 잘 쉬었어요.'), findsOneWidget);
    expect(find.text('1번 쉬고, 평균 +3만큼 가벼워졌어요.'), findsOneWidget);

    // 한 번 더: 위로 올라가 쉬기 전 '아주 좋음' → 아래에서 '많이 지침'
    await tester.tap(find.text('한 번 더 기록하기'));
    await settle(tester);
    await showAndTap(tester, find.byKey(const Key('mood-before-5')), delta: -300);
    await showAndTap(tester, find.byKey(const Key('mood-after-1')));
    expect(find.text('마음 돌봄 상담센터 보기'), findsOneWidget);
    expect(find.text('2번 쉬었어요. 쉬는 시간을 낸 것만으로도 잘했어요.'), findsOneWidget);
  });
}
