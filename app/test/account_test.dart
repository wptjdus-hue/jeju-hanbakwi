// 로그인한 사람의 찜 · 장바구니 (웹 hooks/useAccountSaves.test.ts 와 같은 흐름).
// 진짜 서버 대신 가짜 서버(MockClient)를 꽂아 "어느 주소를 부르는지 · 실패하면 되돌리는지"를 봅니다.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/auth/auth_service.dart';
import 'package:jeju_hanbakwi/controllers/account_controller.dart';
import 'package:jeju_hanbakwi/controllers/cart_controller.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 가짜 서버: 받은 요청을 적어 두고, merge 에는 [saves] 를, 나머지에는 [status] 를 돌려줍니다.
class FakeServer {
  FakeServer({this.saves = const {'favorites': [], 'cart': {}}});
  Map<String, Object> saves;
  int status = 200;
  bool down = false;
  final requests = <http.Request>[];

  ApiClient api() => ApiClient(
        baseUrl: 'http://api.test',
        client: MockClient((request) async {
          requests.add(request);
          if (down) throw http.ClientException('down');
          if (request.url.path == '/me/saves/merge') return http.Response(jsonEncode(saves), 200);
          if (status == 204 || request.method == 'DELETE' || request.url.path.startsWith('/me/favorites')) {
            return http.Response(status == 200 ? '' : '{}', status == 200 ? 204 : status);
          }
          return http.Response(jsonEncode({'product_id': 'x', 'qty': 1}), status);
        }),
      );
}

Future<void> login(AccountController account, {List<String> fav = const [], Map<String, int> cart = const {}}) =>
    account.start('tok', 'user-1', localFavorites: fav, localCart: cart, clearLocal: () {});

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ApiClient /me', () {
    test('합치기: 토큰 머리글 · 이 기기 것을 보내고 결과를 읽는다', () async {
      final server = FakeServer(saves: {'favorites': ['stay:1'], 'cart': {'A': 2}});
      final saves = await server.api().mergeMySaves('tok', favorites: ['stay:1'], cart: {'A': 2});
      final r = server.requests.single;
      expect(r.method, 'POST');
      expect(r.url.toString(), 'http://api.test/me/saves/merge');
      expect(r.headers['Authorization'], 'Bearer tok');
      expect(jsonDecode(r.body), {'favorites': ['stay:1'], 'cart': {'A': 2}});
      expect(saves.favorites, ['stay:1']);
      expect(saves.cart, {'A': 2});
    });

    test('찜 PUT · DELETE (204 본문 없음), 키의 : 와 / 는 주소용으로', () async {
      final server = FakeServer();
      final api = server.api();
      await api.setMyFavorite('tok', 'place:a/b', on: true);
      await api.setMyFavorite('tok', 'stay:3', on: false);
      expect(server.requests[0].method, 'PUT');
      expect(server.requests[0].url.toString(), 'http://api.test/me/favorites/place%3Aa%2Fb');
      expect(server.requests[1].method, 'DELETE');
    });

    test('장바구니 수량은 PUT 본문 qty', () async {
      final server = FakeServer();
      await server.api().setMyCartQty('tok', 'A', 0);
      expect(server.requests.single.url.path, '/me/cart/A');
      expect(jsonDecode(server.requests.single.body), {'qty': 0});
    });
  });

  group('AccountController', () {
    test('로그인하면 합치고, 성공하면 계정 값 · 이 기기 것 비우기', () async {
      final server = FakeServer(saves: {'favorites': ['stay:1', 'program:2'], 'cart': {'A': 3}});
      final account = AccountController(server.api());
      var cleared = 0;
      final done = account.start('tok', 'user-1', localFavorites: ['program:2'], localCart: {'A': 1}, clearLocal: () => cleared++);
      expect(account.status, AccountStatus.loading);
      await done;
      expect(account.status, AccountStatus.ready);
      expect(account.favorites, ['stay:1', 'program:2']);
      expect(account.cart, {'A': 3});
      expect(cleared, 1);
    });

    test('서버가 꺼져 있으면 error — 이 기기 것은 그대로, 이 기기 저장으로 계속', () async {
      final server = FakeServer()..down = true;
      final account = AccountController(server.api());
      var cleared = 0;
      await account.start('tok', 'user-1', localFavorites: ['stay:1'], localCart: {}, clearLocal: () => cleared++);
      expect(account.status, AccountStatus.error);
      expect(account.inUse, isFalse);
      expect(cleared, 0);
    });

    test('같은 사람의 토큰만 바뀌면 다시 합치지 않고 새 토큰으로 저장', () async {
      final server = FakeServer();
      final account = AccountController(server.api());
      await login(account);
      await account.start('tok-2', 'user-1', localFavorites: [], localCart: {}, clearLocal: () {});
      await account.toggleFavorite('stay:2');
      expect(server.requests.where((r) => r.url.path == '/me/saves/merge'), hasLength(1));
      expect(server.requests.last.headers['Authorization'], 'Bearer tok-2');
    });

    test('찜 저장이 실패하면 되돌리고 saveFailed', () async {
      final server = FakeServer(saves: {'favorites': ['stay:1'], 'cart': {}});
      final account = AccountController(server.api());
      await login(account);
      server.status = 500;
      await account.toggleFavorite('program:9');
      expect(account.favorites, ['stay:1']);
      expect(account.saveFailed, isTrue);
    });

    test('장바구니: 담기 +1 · 실패하면 원래 수량', () async {
      final server = FakeServer(saves: {'favorites': [], 'cart': {'A': 2}});
      final account = AccountController(server.api());
      await login(account);
      await account.add('A');
      expect(account.cart, {'A': 3});
      expect(jsonDecode(server.requests.last.body), {'qty': 3});
      server.down = true;
      await account.change('A', 9);
      expect(account.cart, {'A': 3});
      expect(account.saveFailed, isTrue);
    });

    test('로그아웃하면 비우고, 바꾸기는 서버를 부르지 않는다', () async {
      final server = FakeServer(saves: {'favorites': ['stay:1'], 'cart': {'A': 1}});
      final account = AccountController(server.api());
      await login(account);
      account.stop();
      expect(account.status, AccountStatus.off);
      expect(account.favorites, isEmpty);
      final before = server.requests.length;
      await account.toggleFavorite('stay:2');
      await account.add('B');
      expect(server.requests.length, before);
    });
  });

  group('찜 · 장바구니 컨트롤러가 로그인에 따라 저장소를 바꾼다', () {
    test('로그인 전 이 기기 → 로그인 뒤 계정 → 로그아웃 뒤 다시 이 기기', () async {
      final server = FakeServer(saves: {'favorites': ['program:2'], 'cart': {'A': 1}});
      final account = AccountController(server.api());
      final favorites = FavoritesController(account);
      final cart = CartController(account);
      await favorites.toggle('stay', 1); // 로그인 전: 이 기기
      await cart.add('B');
      expect(favorites.list, ['stay:1']);
      expect(server.requests, isEmpty);

      await account.start('tok', 'user-1',
          localFavorites: favorites.localList, localCart: cart.localCart, clearLocal: () {
        favorites.clearLocal();
        cart.clearLocal();
      });
      expect(jsonDecode(server.requests.single.body), {'favorites': ['stay:1'], 'cart': {'B': 1}});
      expect(favorites.usesAccount, isTrue);
      expect(favorites.list, ['program:2']); // 계정 값 (가짜 서버가 돌려준 것)
      expect(cart.count, 1);

      await favorites.toggle('stay', 5); // 로그인 뒤: 서버로
      expect(server.requests.last.url.path, '/me/favorites/stay%3A5');
      expect(favorites.isFavorite('stay', 5), isTrue);

      account.stop();
      expect(favorites.list, isEmpty); // 합칠 때 이 기기 것은 비웠음
      expect((await SharedPreferences.getInstance()).getString('gyulmeong.favorites'), isNull);
    });
  });

  test('로그인 뒤 돌아올 주소: 웹은 지금 주소, 앱은 딥링크', () {
    expect(loginRedirectUrl(isWeb: true, base: Uri.parse('https://app.example.com/?a=1#x')), 'https://app.example.com/');
    expect(loginRedirectUrl(isWeb: false, base: Uri.parse('http://localhost')), appLoginCallback);
  });
}
