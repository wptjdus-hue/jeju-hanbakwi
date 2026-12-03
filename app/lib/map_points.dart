// 지도에 그릴 핀 만들기. 프로그램 · 숙소 · 카페/식당 · 관광지 · 상담센터를 한 모양(MapPoint)으로 모읍니다.
// 웹의 web/src/lib/mapPoints.ts 와 같은 규칙입니다. 순수 함수라서 test/map_points_test.dart 에서 시험합니다.

import 'models/care.dart';
import 'models/spot.dart';
import 'models/wellness.dart';

enum MapKind { program, stay, place, beauty, spot, care }

/// 처음에 켜 두는 종류. 상담센터는 웰니스 지도에 늘 보이기보다, 필요한 사람이 켜서 보도록 꺼 둡니다(웹과 같음).
const defaultShown = {MapKind.program, MapKind.stay, MapKind.place, MapKind.beauty, MapKind.spot};

class MapPoint {
  final String key; // 지도 안에서 겹치지 않는 이름 (예: program-3)
  final MapKind kind;
  final int id;
  final String title;
  final double lat;
  final double lng;

  const MapPoint({required this.key, required this.kind, required this.id, required this.title, required this.lat, required this.lng});
}

/// 이름 고르기: 지금 언어의 이름을 돌려주면 됩니다. (kind, id 또는 source_id, 원래 이름)
typedef Namer = String Function(MapKind kind, String id, String title);

String _sameName(MapKind kind, String id, String title) => title;

/// 위치(lat · lng)가 있는 것만 핀으로. 0 도 숫자이므로 null 인지로만 가립니다.
List<MapPoint> toMapPoints({
  List<WellnessProgram> programs = const [],
  List<WellnessStay> stays = const [],
  List<WellnessPlace> places = const [],
  List<WellnessBeauty> beauty = const [],
  List<Spot> spots = const [],
  List<CareCenter> care = const [],
  Namer name = _sameName,
}) {
  final points = <MapPoint>[];
  void add(MapKind kind, int id, String nameId, String title, double? lat, double? lng) {
    if (lat == null || lng == null) return;
    points.add(MapPoint(key: '${kind.name}-$id', kind: kind, id: id, title: name(kind, nameId, title), lat: lat, lng: lng));
  }

  for (final p in programs) {
    add(MapKind.program, p.id, p.sourceId, p.title, p.lat, p.lng);
  }
  for (final s in stays) {
    add(MapKind.stay, s.id, s.sourceId, s.title, s.lat, s.lng);
  }
  for (final p in places) {
    add(MapKind.place, p.id, p.sourceId, p.title, p.lat, p.lng);
  }
  for (final b in beauty) {
    add(MapKind.beauty, b.id, b.sourceId, b.title, b.lat, b.lng);
  }
  for (final s in spots) {
    add(MapKind.spot, s.id, '${s.id}', s.title, s.lat, s.lng);
  }
  for (final c in care) {
    add(MapKind.care, c.id, c.sourceId, c.title, c.lat, c.lng);
  }
  return points;
}

/// 켜 둔 종류만 남기기
List<MapPoint> filterPoints(List<MapPoint> points, Set<MapKind> shown) =>
    points.where((p) => shown.contains(p.kind)).toList();

/// 종류별 개수 (칩에 표시)
Map<MapKind, int> countByKind(List<MapPoint> points) {
  final counts = {for (final k in MapKind.values) k: 0};
  for (final p in points) {
    counts[p.kind] = counts[p.kind]! + 1;
  }
  return counts;
}
