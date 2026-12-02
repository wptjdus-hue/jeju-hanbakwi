// 움직임을 줄지 정하는 순수 함수 테스트 (웹 motion.test.ts 와 같은 경우들)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/motion.dart';
import 'package:jeju_hanbakwi/widgets/motion.dart';

void main() {
  group('shouldReveal', () {
    test('화면 아래에 있는 덩어리는 떠오르기를 씁니다', () {
      expect(shouldReveal(top: 900, viewportHeight: 800, reducedMotion: false), isTrue);
    });
    test('처음부터 보이는 덩어리는 숨기지 않습니다', () {
      expect(shouldReveal(top: 300, viewportHeight: 800, reducedMotion: false), isFalse);
    });
    test('움직임 줄이기를 켜면 쓰지 않습니다', () {
      expect(shouldReveal(top: 900, viewportHeight: 800, reducedMotion: true), isFalse);
    });
  });

  test('쉼 찾기 막대는 0.15초씩 늦게 차오릅니다', () {
    expect(gaugeDelay(0), Duration.zero);
    expect(gaugeDelay(2), const Duration(milliseconds: 300));
  });

  double barValue(WidgetTester tester) => tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value!;
  Widget bar({bool reduce = false}) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduce),
          child: const Scaffold(
            body: GaugeBar(value: 0.6, delay: Duration(milliseconds: 300), color: Colors.green, background: Colors.grey),
          ),
        ),
      );

  testWidgets('쉼 찾기 막대: 기다렸다가 0 에서 제 값까지 차오른다', (tester) async {
    await tester.pumpWidget(bar());
    expect(barValue(tester), 0);
    await tester.pump(const Duration(milliseconds: 250)); // 아직 기다리는 중
    expect(barValue(tester), 0);
    await tester.pump(const Duration(milliseconds: 700)); // 차오르는 중
    expect(barValue(tester), allOf(greaterThan(0), lessThan(0.6)));
    await tester.pumpAndSettle();
    expect(barValue(tester), closeTo(0.6, 1e-9));
  });

  testWidgets('움직임 줄이기를 켜면 막대가 처음부터 제 값이다', (tester) async {
    await tester.pumpWidget(bar(reduce: true));
    expect(barValue(tester), closeTo(0.6, 1e-9));
  });
}
