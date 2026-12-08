// 서버와 통하는 유일한 문: 화면과 컨트롤러는 http 를 직접 부르지 않고 여기 메서드만 씁니다.
// 웹의 web/src/lib/api.ts 와 같은 주소를 같은 이름으로 부릅니다. (주소 목록: docs/api.md)
// 새 서버 주소를 쓰려면 docs/api.md 를 먼저 고치고 이 파일에 메서드를 하나 더하세요.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/care.dart';
import '../models/chat.dart';
import '../models/spot.dart';
import '../models/wellness.dart';

/// 서버가 오류를 돌려줬을 때(또는 서버에 닿지 못했을 때) 던지는 오류.
/// 화면은 [statusCode] 로 지금 언어의 문구를 고릅니다(errorText 참고).
class ApiException implements Exception {
  final String message;
  final int? statusCode; // 서버에 닿지 못했으면 null
  final String? code; // 서버가 detail.code 로 알려 준 까닭 (예: 챗봇의 free_limit)

  const ApiException(this.message, {this.statusCode, this.code});

  /// 없는 번호(404) 또는 숫자가 아닌 번호(422) → "찾을 수 없어요" 화면
  bool get isMissing => statusCode == 404 || statusCode == 422;

  @override
  String toString() => message;
}

class ApiClient {
  final http.Client _client;
  final String baseUrl;

  /// [client] 를 밖에서 넣을 수 있게 해 두면 테스트에서 가짜 서버를 꽂을 수 있습니다.
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? Config.apiUrl;

  // ---- 관광지 ----

  /// 관광지 목록 (GET /spots). 홈의 '지금 가기 좋은 관광지' 줄과 탐색 화면에서 씁니다.
  Future<PageList<Spot>> listSpots({int size = 50}) async =>
      PageList.fromJson(await _get('/spots', {'size': '$size'}), Spot.fromJson);

  Future<Spot> getSpot(int id) async => Spot.fromJson(await _get('/spots/$id'));

  // ---- 내 주제: 제주 웰니스 ----

  /// 공식 출처 주소 · 학습용 안내
  Future<WellnessMeta> getWellnessMeta() async => WellnessMeta.fromJson(await _get('/wellness/meta'));

  /// 웰니스 프로그램 목록. 계절은 '사계절' 프로그램도 함께 옵니다.
  Future<PageList<WellnessProgram>> listWellness({
    String? category,
    String? season,
    String? party,
    String? intensity,
  }) async =>
      PageList.fromJson(
        await _get('/wellness', _query({'category': category, 'season': season, 'party': party, 'intensity': intensity})),
        WellnessProgram.fromJson,
      );

  Future<WellnessProgram> getWellness(int id) async => WellnessProgram.fromJson(await _get('/wellness/$id'));

  Future<PageList<WellnessStay>> listStays({String? category, String? party}) async => PageList.fromJson(
        await _get('/wellness/stays', _query({'category': category, 'party': party})),
        WellnessStay.fromJson,
      );

  /// 숙소 하나 + 운영하는 프로그램(programs)
  Future<WellnessStay> getStay(int id) async => WellnessStay.fromJson(await _get('/wellness/stays/$id'));

  /// 웰니스 카페 · 식당 (kind: cafe · restaurant)
  Future<PageList<WellnessPlace>> listPlaces({String? kind, String? party}) async => PageList.fromJson(
        await _get('/wellness/places', _query({'kind': kind, 'party': party})),
        WellnessPlace.fromJson,
      );

  /// 뷰티 · 스파 (마사지 · 에스테틱 · 피부 관리, 종류 · 혼자/단체로 거르기)
  Future<PageList<WellnessBeauty>> listBeauty({String? kind, String? party}) async => PageList.fromJson(
        await _get('/wellness/beauty', _query({'kind': kind, 'party': party, 'size': '50'})),
        WellnessBeauty.fromJson,
      );

  /// 지도(카카오맵)에서 실시간으로 찾은 제주 에스테틱 · 피부관리 (저장 안 함, 15개씩 1~3쪽)
  Future<LivePlaceList> listBeautyLive({int page = 1}) async =>
      LivePlaceList.fromJson(await _get('/wellness/beauty/live', {'page': '$page'}));

  /// 집에서 이어 가는 웰니스 제품 (효과로 거르기). 커서 페이지네이션: 앞 응답의 nextCursor 를 [cursor] 로
  Future<PageList<WellnessProduct>> listProducts({String? benefit, int? cursor, int limit = 20}) async =>
      PageList.fromJson(
        // _query 는 page/size 목록용(size=50 을 붙임)이라 쓰지 않습니다
        await _get('/wellness/products', {
          if (benefit != null && benefit.isNotEmpty) 'benefit': benefit,
          if (cursor != null) 'cursor': '$cursor',
          'limit': '$limit',
        }),
        WellnessProduct.fromJson,
      );

  /// 나에게 필요한 쉼 찾기. 답변은 서버에 저장되지 않습니다.
  Future<NeedsResult> findNeeds(NeedsRequest request) async =>
      NeedsResult.fromJson(await _send('POST', '/wellness/needs', body: request.toJson()));

  /// 컨디션 · 선호도로 나만의 웰니스 코스
  Future<Course> makeCourse(CourseRequest request) async =>
      Course.fromJson(await _send('POST', '/wellness/course', body: request.toJson()));

  /// 마음 돌봄: 공공 상담 전화 + 제주 공공 상담센터 (몇 곳뿐이라 쪽 나눔 없이 한 번에)
  Future<CareInfo> getCare() async => CareInfo.fromJson(await _get('/care'));

  // ---- 귤멍 쉼 도우미(챗봇) ----

  /// 쉼 도우미에게 묻기 (POST /chat). [clientId] 는 무료 횟수를 세는 기기 id, [ownKey] 는 있으면 본인 Gemini 키.
  Future<ChatReply> sendChat({
    required String message,
    required List<Map<String, String>> history,
    required String lang,
    required String clientId,
    String? ownKey,
  }) async =>
      ChatReply.fromJson(await _send(
        'POST',
        '/chat',
        body: {'message': message, 'history': history, 'lang': lang},
        headers: _chatHeaders(clientId, ownKey),
      ));

  /// 남은 무료 질문 수 (GET /chat/usage) — 키는 보내지 않습니다
  Future<ChatUsage> getChatUsage(String clientId) async =>
      ChatUsage.fromJson(await _send('GET', '/chat/usage', headers: _chatHeaders(clientId, null)));

  Map<String, String> _chatHeaders(String clientId, String? ownKey) => {
        'X-Client-Id': clientId,
        if (ownKey != null && ownKey.isNotEmpty) 'X-Gemini-Key': ownKey,
      };

  // ---- 공통 처리 ----

  /// 값이 있는 조건만 보내고, 목록은 한 번에 50개까지 받습니다(데이터가 20건 남짓이라 쪽을 나누지 않음 — 웹과 같음).
  Map<String, String> _query(Map<String, String?> params) => {
        for (final e in params.entries)
          if (e.value != null && e.value!.isNotEmpty) e.key: e.value!,
        'size': '50',
      };

  // ---- 로그인한 사람의 찜 · 장바구니 (/me) ----
  // token 은 구글 로그인으로 받은 Supabase 토큰입니다. 서버가 이 토큰으로 누구인지 확인합니다.

  /// 로그인 전 이 기기에 모은 찜 · 장바구니를 계정에 합치고, 합친 결과를 받습니다 (POST /me/saves/merge).
  Future<({List<String> favorites, Map<String, int> cart})> mergeMySaves(String token,
      {required List<String> favorites, required Map<String, int> cart}) async {
    final json = await _send('POST', '/me/saves/merge',
        headers: _bearer(token), body: {'favorites': favorites, 'cart': cart});
    return (
      favorites: [for (final k in json['favorites'] as List) k as String],
      cart: {for (final e in (json['cart'] as Map).entries) e.key as String: (e.value as num).toInt()},
    );
  }

  /// 찜 추가 · 빼기 (PUT · DELETE /me/favorites/{key}). key 예: "stay:3"
  Future<void> setMyFavorite(String token, String key, {required bool on}) =>
      _send(on ? 'PUT' : 'DELETE', '/me/favorites/${Uri.encodeComponent(key)}', headers: _bearer(token));

  /// 장바구니 수량 정하기 (PUT /me/cart/{id}). 0 이면 뺍니다.
  Future<void> setMyCartQty(String token, String productId, int qty) =>
      _send('PUT', '/me/cart/${Uri.encodeComponent(productId)}', headers: _bearer(token), body: {'qty': qty});

  static Map<String, String> _bearer(String token) => {'Authorization': 'Bearer $token'};

  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? query]) => _send('GET', path, query: query);

  Future<Map<String, dynamic>> _send(String method, String path,
      {Map<String, String>? query, Object? body, Map<String, String>? headers}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json'
      ..headers.addAll(headers ?? const {});
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(await _client.send(request).timeout(const Duration(seconds: 30)));
    } catch (_) {
      // 서버가 꺼져 있거나 주소가 틀린 경우. 앱이 죽지 않고 안내 문구를 보여 주게 합니다.
      throw const ApiException('서버에 연결하지 못했어요.');
    }

    // 한글이 깨지지 않도록 바이트를 직접 UTF-8 로 풉니다.
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (text.isEmpty) return const {}; // 204 처럼 본문이 없는 응답
      return jsonDecode(text) as Map<String, dynamic>;
    }
    throw ApiException('요청을 처리하지 못했어요. (오류 ${response.statusCode})',
        statusCode: response.statusCode, code: _detailCode(text));
  }

  /// 오류 본문 {"detail": {"code": ...}} 에서 code 만 (없거나 모양이 다르면 null)
  static String? _detailCode(String text) {
    try {
      final detail = (jsonDecode(text) as Map<String, dynamic>)['detail'];
      return detail is Map && detail['code'] is String ? detail['code'] as String : null;
    } catch (_) {
      return null;
    }
  }

  void close() => _client.close();
}
