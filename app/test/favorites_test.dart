// 찜(하트) 시험: 계산 · 기기에 저장 (웹 favorites.test.ts 와 같은 규칙)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:jeju_hanbakwi/favorites.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('계산', () {
    test('favKey 는 종류:번호', () {
      expect(favKey('stay', 3), 'stay:3');
      expect(favKey('place', 'KT1'), 'place:KT1');
    });

    test('깨진 글 · 틀린 모양 · 중복은 버린다', () {
      expect(parseFavorites(null), isEmpty);
      expect(parseFavorites('{깨짐'), isEmpty);
      expect(parseFavorites('{"a":1}'), isEmpty);
      expect(parseFavorites('["stay:1","stay:1","bogus:2",5,"place:","beauty:KT9"]'), ['stay:1', 'beauty:KT9']);
    });

    test('toggleFavorite: 없으면 더하고 있으면 뺀다', () {
      final one = toggleFavorite([], 'stay:1');
      expect(one, ['stay:1']);
      expect(toggleFavorite(one, 'program:2'), ['stay:1', 'program:2']);
      expect(toggleFavorite(one, 'stay:1'), isEmpty);
    });

    test('idsOf: 한 종류만 찜한 순서대로', () {
      expect(idsOf(['stay:1', 'place:KT1', 'stay:7'], 'stay'), ['1', '7']);
    });
  });

  group('기기에 저장', () {
    test('누르면 저장되고, 다시 켜도 남아 있고, 해제하면 지워진다', () async {
      final a = FavoritesController();
      await a.toggle('stay', 3);
      await a.toggle('place', 'KT1');
      expect(a.isFavorite('stay', 3), isTrue);

      final b = FavoritesController();
      await b.load();
      expect(b.list, ['stay:3', 'place:KT1']);

      await b.toggle('stay', 3);
      await b.toggle('place', 'KT1');
      final c = FavoritesController();
      await c.load();
      expect(c.list, isEmpty);
      expect((await SharedPreferences.getInstance()).getString(favoritesKey), isNull);
    });
  });
}
