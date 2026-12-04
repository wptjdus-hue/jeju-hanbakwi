// 찜한 곳으로 하루 일정 만들기 — 화면 없이 시험하는 계산 (웹 lib/route.ts 와 같은 규칙, AI 없음).
// 처음 찜한 곳에서 시작해 가장 가까운 곳으로 이어 갑니다(가까운 이웃 순서).
import 'dart:math' as math;

/// 일정에 넣을 한 곳. 좌표가 없으면 순서를 정할 수 없어 따로 알려 줍니다.
/// price: 프로그램 · 뷰티 가격 / 카페 · 식당 평균 / 숙소는 1박 요금. 모르면 null.
class RouteInput {
  const RouteInput({required this.key, required this.kind, required this.title, this.lat, this.lng, this.price});
  final String key, kind, title; // key 는 favKey 와 같은 글자 (예: stay:3)
  final double? lat, lng;
  final int? price;

  bool get located => lat != null && lng != null;
}

class RouteStop {
  const RouteStop(this.input, this.order, this.moveKm);
  final RouteInput input;
  final int order;
  final double moveKm;
}

class RoutePlan {
  const RoutePlan({
    required this.stops,
    required this.noCoords,
    required this.totalKm,
    required this.totalPrice,
    required this.priceUnknown,
    required this.stayPerNight,
  });
  final List<RouteStop> stops;
  final List<RouteInput> noCoords; // 위치를 몰라 순서에서 뺀 곳
  final double totalKm;
  final int totalPrice; // 숙소를 뺀 합계(모르는 곳은 빠짐)
  final int priceUnknown; // 요금을 몰라 합계에서 빠진 곳 수 (숙소 제외)
  final List<int> stayPerNight; // 숙소 1박 요금들 (모르는 숙소는 빠짐)
}

/// 두 점 사이 직선거리(km), 소수 첫째 자리까지
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  double rad(double d) => d * math.pi / 180;
  final h = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(rad(lng2 - lng1) / 2), 2);
  return (2 * 6371 * math.asin(math.sqrt(h)) * 10).round() / 10;
}

/// 찜한 순서의 목록 → 가까운 순서로 이은 일정
RoutePlan planRoute(List<RouteInput> items) {
  final remaining = items.where((x) => x.located).toList();
  final noCoords = items.where((x) => !x.located).toList();

  final stops = <RouteStop>[];
  var totalKm = 0.0;
  while (remaining.isNotEmpty) {
    final prev = stops.isEmpty ? null : stops.last.input;
    var best = 0;
    if (prev != null) {
      var bestKm = double.infinity; // 같으면 먼저 찜한 곳
      for (var i = 0; i < remaining.length; i++) {
        final km = distanceKm(prev.lat!, prev.lng!, remaining[i].lat!, remaining[i].lng!);
        if (km < bestKm) {
          bestKm = km;
          best = i;
        }
      }
    }
    final next = remaining.removeAt(best);
    final move = prev == null ? 0.0 : distanceKm(prev.lat!, prev.lng!, next.lat!, next.lng!);
    totalKm += move;
    stops.add(RouteStop(next, stops.length + 1, move));
  }

  final all = [...stops.map((s) => s.input), ...noCoords];
  final notStay = all.where((x) => x.kind != 'stay');
  return RoutePlan(
    stops: stops,
    noCoords: noCoords,
    totalKm: (totalKm * 10).round() / 10,
    totalPrice: notStay.fold(0, (sum, x) => sum + (x.price ?? 0)),
    priceUnknown: notStay.where((x) => x.price == null).length,
    stayPerNight: [for (final x in all) if (x.kind == 'stay' && x.price != null) x.price!],
  );
}
