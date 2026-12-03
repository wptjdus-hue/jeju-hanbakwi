import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/map_points.dart';
import 'package:jeju_hanbakwi/models/spot.dart';
import 'package:jeju_hanbakwi/models/wellness.dart';

import 'support.dart';

void main() {
  final points = toMapPoints(
    programs: [WellnessProgram.fromJson(programJson()), WellnessProgram.fromJson(programJson(id: 2, lat: null))],
    stays: [WellnessStay.fromJson(stayJson())],
    places: [WellnessPlace.fromJson(placeJson())],
    spots: [Spot.fromJson(spotJson())],
    name: (kind, id, title) => '$id:$title',
  );

  test('위치가 있는 것만 핀이 된다', () {
    expect(points.map((p) => p.key), ['program-1', 'stay-1', 'place-1', 'spot-1']);
  });

  test('이름은 source_id(관광지는 id)로 고른다', () {
    expect(points.first.title, 'JW001:사려니숲길 숲 명상 걷기');
    expect(points.last.title, '1:성산일출봉');
  });

  test('켜 둔 종류만 · 종류별 개수', () {
    expect(filterPoints(points, {MapKind.stay}).single.kind, MapKind.stay);
    expect(countByKind(points), {MapKind.program: 1, MapKind.stay: 1, MapKind.place: 1, MapKind.beauty: 0, MapKind.spot: 1, MapKind.care: 0});
  });
}
