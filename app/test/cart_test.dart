// 장바구니 시험: 계산 · 기기에 저장 (웹 cart.test.ts 와 같은 규칙)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/cart.dart';
import 'package:jeju_hanbakwi/controllers/cart_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('계산', () {
    test('깨진 글 · 틀린 수량은 버린다', () {
      expect(parseCart(null), isEmpty);
      expect(parseCart('{깨짐'), isEmpty);
      expect(parseCart('[1,2]'), isEmpty);
      expect(parseCart('{"a":2,"b":0,"c":1.5,"d":"3","e":100,"f":99}'), {'a': 2, 'f': 99});
    });

    test('addToCart: 없으면 1, 있으면 +1, 99개가 끝', () {
      final one = addToCart({}, 'p1');
      expect(one, {'p1': 1});
      expect(addToCart(one, 'p1'), {'p1': 2});
      expect(addToCart({'p1': 99}, 'p1'), {'p1': 99});
    });

    test('setQty: 바꾸고, 0 이하면 뺀다', () {
      expect(setQty({'a': 1, 'b': 2}, 'a', 5), {'a': 5, 'b': 2});
      expect(setQty({'a': 1, 'b': 2}, 'a', 0), {'b': 2});
      expect(setQty({'a': 1}, 'a', 500), {'a': 99});
    });

    test('cartCount · cartTotal: 요금 모르는 것은 합계에서 빠진다', () {
      expect(cartCount({'a': 2, 'b': 3}), 5);
      expect(cartTotal([(price: 1000, qty: 2), (price: null, qty: 1), (price: 500, qty: 1)]), (total: 2500, unknown: 1));
      expect(cartTotal([]), (total: 0, unknown: 0));
    });
  });

  group('기기에 저장', () {
    test('담으면 저장되고, 다시 켜도 남아 있고, 빼면 지워진다', () async {
      final a = CartController();
      await a.add('p1');
      await a.add('p1');
      await a.add('p2');
      expect(a.count, 3);

      final b = CartController();
      await b.load();
      expect(b.cart, {'p1': 2, 'p2': 1});

      await b.change('p1', 0);
      await b.change('p2', 0);
      final c = CartController();
      await c.load();
      expect(c.cart, isEmpty);
      expect((await SharedPreferences.getInstance()).getString(cartKey), isNull);
    });
  });
}
