import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/models/wellness.dart';

import 'support.dart';

void main() {
  late FakeServer server;
  setUp(() => server = FakeServer());

  test('목록: 값이 있는 조건만 보내고, 한 번에 50개', () async {
    await server.api.listWellness(category: 'forest', season: null, party: '');
    final q = server.requests.single.url.queryParameters;
    expect(q, {'category': 'forest', 'size': '50'});
  });

  test('목록 응답을 자료 모양으로 읽는다', () async {
    final list = await server.api.listWellness();
    expect(list.total, 2);
    expect(list.items.first.sourceId, 'JW001');
    expect(list.items.first.seasons, ['봄', '여름']);
  });

  test('숙소 상세는 운영하는 프로그램을 함께 읽는다', () async {
    final stay = await server.api.getStay(1);
    expect(stay.programs.single.title, '사려니숲길 숲 명상 걷기');
    expect(stay.pricePerNight, 120000);
  });

  test('쉼 찾기: 답을 JSON 으로 POST 하고 결과를 읽는다', () async {
    final result = await server.api.findNeeds(NeedsRequest.defaults.copyWith(season: '겨울'));
    final req = server.requests.single;
    expect(req.method, 'POST');
    expect(jsonDecode(req.body), containsPair('season', '겨울'));
    expect(jsonDecode(req.body), containsPair('mood', 2));
    expect(result.typeId, 'body');
    expect(result.solo.single.reasonParams['benefit'], '몸 이완');
    expect(result.products.single.item.title, '제주 녹차 티백');
    expect(result.care, isFalse);
  });

  test('코스: 빈 번역 코드는 null 로 (한국어 문장을 그대로 보여 주기 위해)', () async {
    final course = await server.api.makeCourse(const CourseRequest());
    expect(course.steps.first.reasonCode, 'reason.gentle');
    expect(course.steps.last.reasonCode, isNull);
    expect(course.meals.single.whenCode, 'meal.lunch');
    expect(jsonDecode(server.requests.single.body)['mobility'], 'normal');
  });

  test('마음 돌봄: GET /care 를 한 번에 읽고, 주소 · 좌표가 없는 센터는 null 로', () async {
    final care = await server.api.getCare();
    expect(server.requests.single.url.path, '/care');
    expect(care.hotlines.map((h) => h.number), ['119', '109', '1577-0199', '1388']);
    expect(care.centers.first.sourceId, 'C001');
    expect(care.centers.last.lat, isNull);
    expect(care.verifiedOn, '2026-12-02');
  });

  test('404 는 statusCode 를 담은 ApiException (isMissing)', () async {
    server.overrides['/wellness/99'] = (404, {'detail': '웰니스 프로그램을 찾을 수 없습니다.'});
    await expectLater(
      server.api.getWellness(99),
      throwsA(isA<ApiException>().having((e) => e.isMissing, 'isMissing', true).having((e) => e.statusCode, 'status', 404)),
    );
  });

  test('서버가 꺼져 있으면 statusCode 없는 ApiException', () async {
    server.down = true;
    await expectLater(server.api.listSpots(), throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', null)));
  });
}
