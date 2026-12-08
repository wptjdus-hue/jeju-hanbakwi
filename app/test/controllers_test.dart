import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/course_controller.dart';
import 'package:jeju_hanbakwi/controllers/explore_controller.dart';
import 'package:jeju_hanbakwi/controllers/filtered_list_controller.dart';
import 'package:jeju_hanbakwi/controllers/home_controller.dart';
import 'package:jeju_hanbakwi/controllers/loader.dart';
import 'package:jeju_hanbakwi/controllers/needs_controller.dart';
import 'package:jeju_hanbakwi/controllers/wellness_map_controller.dart';
import 'package:jeju_hanbakwi/map_points.dart';
import 'package:jeju_hanbakwi/models/wellness.dart';

import 'support.dart';

void main() {
  late FakeServer server;
  setUp(() => server = FakeServer());

  group('Loader', () {
    test('늦게 온 옛 응답은 버린다', () async {
      final slow = Completer<String>();
      final loader = Loader<String>(() => slow.future);
      final first = loader.load();
      final second = loader.load(() async => '새 결과');
      await second;
      slow.complete('옛 결과');
      await first;
      expect(loader.data, '새 결과');
      expect(loader.loading, isFalse);
    });

    test('실패하면 error 를 남기고 data 를 비운다', () async {
      final loader = Loader<int>(() async => 1);
      await loader.load();
      await loader.load(() async => throw StateError('x'));
      expect(loader.data, isNull);
      expect(loader.error, isA<StateError>());
    });

    test('닫힌 뒤에 온 응답은 무시한다', () async {
      final slow = Completer<int>();
      final loader = Loader<int>(() => slow.future);
      final f = loader.load();
      loader.dispose();
      slow.complete(1);
      await f; // 오류 없이 끝나야 합니다
    });
  });

  test('FilteredListController: 칩을 바꾸면 그 조건으로 다시 묻는다', () async {
    final list = FilteredListController(
      (f) => server.api.listStays(category: f['category'], party: f['party']),
      initial: {'party': 'solo'},
    );
    await list.reload();
    await list.setFilter('category', 'sea');
    await list.setFilter('party', null);
    final queries = server.calls('/wellness/stays').map((r) => r.url.queryParameters).toList();
    expect(queries, [
      {'party': 'solo', 'size': '50'},
      {'category': 'sea', 'party': 'solo', 'size': '50'},
      {'category': 'sea', 'size': '50'},
    ]);
    expect(list.data!.items.single.title, '교래 숲속 쉼 스테이');
  });

  group('FilteredListController 커서 더 보기 (제품)', () {
    FilteredListController<WellnessProduct> products(FakeServer server) => FilteredListController<WellnessProduct>(
          (f) => server.api.listProducts(benefit: f['benefit'], limit: 2),
          fetchMore: (f, cursor) => server.api.listProducts(benefit: f['benefit'], cursor: cursor, limit: 2),
        );

    test('next_cursor 를 따라 겹침 없이 끝까지 잇고, 마지막 쪽이면 더 보기가 없다', () async {
      server.productCount = 5;
      final list = products(server);
      await list.reload();
      expect(list.data!.items.map((p) => p.id), [1, 2]);
      expect(list.canLoadMore, isTrue);
      await list.loadMore();
      await list.loadMore();
      expect(list.data!.items.map((p) => p.id), [1, 2, 3, 4, 5]);
      expect(list.data!.total, 5);
      expect(list.canLoadMore, isFalse);
      final cursors = server.calls('/wellness/products').map((r) => r.url.queryParameters['cursor']).toList();
      expect(cursors, [null, '2', '4']);
      await list.loadMore(); // 마지막 쪽에서는 서버에 묻지 않음
      expect(server.calls('/wellness/products').length, 3);
    });

    test('칩을 바꾸면 처음부터, 더 보기 실패는 목록을 지우지 않고 오류만', () async {
      server.productCount = 3;
      final list = products(server);
      await list.reload();
      await list.setFilter('benefit', '수면');
      expect(server.calls('/wellness/products').last.url.queryParameters, {'benefit': '수면', 'limit': '2'});
      server.down = true;
      await list.loadMore();
      expect(list.moreError, isNotNull);
      expect(list.data!.items.length, 2);
      expect(list.loadingMore, isFalse);
    });

    test('다시 불러오는 사이에 온 옛 더 보기 응답은 버린다', () async {
      server.productCount = 5;
      final list = products(server);
      await list.reload();
      final more = list.loadMore();
      final again = list.reload();
      await Future.wait([more, again]);
      expect(list.data!.items.map((p) => p.id), [1, 2]);
    });
  });

  group('HomeController', () {
    test('줄마다 따로 불러오고, 누구와를 바꾸면 세 줄만 다시', () async {
      final home = HomeController(server.api);
      await home.load();
      expect(home.spots.data!.length, 2);
      expect(home.products.data!.single.title, '제주 녹차 티백');
      await home.setParty('group');
      expect(server.calls('/wellness').last.url.queryParameters['party'], 'group');
      expect(server.calls('/wellness/places').last.url.queryParameters['party'], 'group');
      expect(server.calls('/wellness/products').length, 1); // 제품은 누구와와 상관없이
    });

    test('서버가 꺼져 있어도 각 줄이 오류만 가진다', () async {
      server.down = true;
      final home = HomeController(server.api);
      await home.load();
      for (final l in [home.spots, home.programs, home.stays, home.places, home.products]) {
        expect(l.error, isNotNull);
      }
    });
  });

  test('ExploreController: 한 번 받아 두고 검색어 · 테마로 거른다', () async {
    final explore = ExploreController(server.api);
    await explore.load();
    final s = testStrings();
    expect(explore.visible(s).length, 2);
    explore.setTheme('역사');
    expect(explore.visible(s).single.title, '만장굴');
    explore
      ..setTheme('')
      ..setQuery('성산');
    expect(explore.visible(s).single.id, 1);
    expect(server.calls('/spots').length, 1);
  });

  group('NeedsController', () {
    test('답을 바꾸고(1~5로 묶음) 보내면 결과', () async {
      final needs = NeedsController(server.api);
      needs.setAnswer('energy', 9);
      needs.setSeason('겨울');
      await needs.submit();
      expect(needs.answer('energy'), 5);
      expect(needs.result!.typeId, 'body');
      needs.reset();
      expect(needs.result, isNull);
      expect(needs.form.season, isNull);
      expect(needs.answer('energy'), 3);
    });

    test('서버 오류는 error 로', () async {
      server.down = true;
      final needs = NeedsController(server.api);
      await needs.submit();
      expect(needs.error, isNotNull);
      expect(needs.loading, isFalse);
    });
  });

  group('CourseController', () {
    test('쉼 찾기 결과로 시작하면 컨디션 · 좋아요가 채워진다', () {
      final course = CourseController(server.api)
        ..startFrom(const CourseHint(energy: 2, stress: 5, sleep: 1, prefer: ['forest']));
      expect(course.fromNeeds, isTrue);
      expect([course.form.energy, course.form.stress, course.form.sleep], [2, 5, 1]);
      expect(course.form.prefer, ['forest']);
      course.reset();
      expect(course.fromNeeds, isFalse);
      expect(course.form.prefer, isEmpty);
    });

    test('좋아요 / 빼기 칩 · 코스 만들기 · 공식 링크', () async {
      final course = CourseController(server.api);
      course.toggle('sea', prefer: true);
      course.toggle('sea', prefer: false);
      expect(course.form.prefer, isEmpty);
      expect(course.form.avoid, ['sea']);
      await course.loadMeta();
      await course.submit();
      expect(course.official, 'https://www.data.go.kr');
      expect(course.course!.steps.length, 2);
    });

    test('서버가 꺼져 있어도 공식 링크만 빠지고 멈추지 않는다', () async {
      server.down = true;
      final course = CourseController(server.api);
      await course.loadMeta();
      expect(course.official, isNull);
    });
  });

  test('WellnessMapController: 하나가 실패해도 나머지 핀은 올리고, 칩으로 켜고 끈다', () async {
    server.overrides['/wellness/stays'] = (500, {'detail': '오류'});
    final map = WellnessMapController(server.api);
    await map.load();
    expect(map.failed, isTrue);
    final all = map.allPoints((kind, id, title) => title);
    expect(countByKind(all), {MapKind.program: 2, MapKind.stay: 0, MapKind.place: 1, MapKind.beauty: 2, MapKind.spot: 2, MapKind.care: 1});
    map.toggle(MapKind.spot);
    expect(map.shown.contains(MapKind.spot), isFalse);
    map.toggle(MapKind.spot);
    expect(map.shown.contains(MapKind.spot), isTrue);
  });
}
