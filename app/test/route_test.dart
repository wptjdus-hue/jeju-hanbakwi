// 찜 일정 만들기 시험 (웹 route.test.ts 와 같은 규칙)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/route.dart';

RouteInput at(String key, double? lat, double? lng, {int? price, String kind = 'program'}) =>
    RouteInput(key: key, kind: kind, title: key, lat: lat, lng: lng, price: price);

void main() {
  test('직선거리를 km 로 잰다 (제주시 ↔ 서귀포는 30km 안팎)', () {
    final km = distanceKm(33.5, 126.53, 33.25, 126.56);
    expect(km, greaterThan(25));
    expect(km, lessThan(30));
    expect(distanceKm(33.5, 126.5, 33.5, 126.5), 0);
  });

  test('처음 찜한 곳에서 시작해 가까운 곳 순서로 잇는다', () {
    final plan = planRoute([at('a', 33.5, 126.5), at('b', 33.3, 126.5), at('c', 33.49, 126.5)]);
    expect(plan.stops.map((s) => s.input.key), ['a', 'c', 'b']);
    expect(plan.stops.map((s) => s.order), [1, 2, 3]);
    expect(plan.stops.first.moveKm, 0);
    expect(plan.totalKm, closeTo(plan.stops.fold(0.0, (s, x) => s + x.moveKm), 0.2));
  });

  test('위치를 모르는 곳은 순서에서 빼고 따로 돌려준다', () {
    final plan = planRoute([at('a', 33.5, 126.5), at('x', null, null)]);
    expect(plan.stops.map((s) => s.input.key), ['a']);
    expect(plan.noCoords.map((s) => s.key), ['x']);
  });

  test('비용: 모르는 곳은 합계에서 빼고 개수를 알려 주며, 숙소는 합계 대신 1박 요금으로 따로', () {
    final plan = planRoute([
      at('p', 33.5, 126.5, price: 10000),
      at('q', 33.49, 126.5),
      at('f', 33.48, 126.5, price: 0),
      at('s', 33.47, 126.5, price: 80000, kind: 'stay'),
    ]);
    expect(plan.totalPrice, 10000);
    expect(plan.priceUnknown, 1);
    expect(plan.stayPerNight, [80000]);
  });

  test('빈 목록은 빈 일정', () {
    final plan = planRoute([]);
    expect(plan.stops, isEmpty);
    expect(plan.totalKm, 0);
    expect(plan.totalPrice, 0);
  });
}
