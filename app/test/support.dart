// 테스트가 함께 쓰는 것: 서버 응답 모양(JSON) · 가짜 서버 · 사전 읽기 · 앱 띄우기.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/i18n/strings.dart';

// ---------- 서버 응답 모양 (docs/api.md) ----------

Map<String, dynamic> spotJson({int id = 1, String title = '성산일출봉', List<String> tags = const ['바다', '오름']}) => {
      'id': id,
      'title': title,
      'category': '관광지',
      'area': '동부',
      'address': '제주특별자치도 서귀포시 성산읍 일출로 284-12',
      'lat': 33.4581,
      'lng': 126.9426,
      'image_url': null,
      'image_credit': null,
      'image_source_url': null,
      'overview': '바다 위로 솟은 화산',
      'one_liner': '해돋이 명소',
      'theme_tags': tags,
      'indoor': false,
    };

Map<String, dynamic> programJson({int id = 1, String sourceId = 'JW001', String category = 'forest', double? lat = 33.42}) => {
      'id': id,
      'source_id': sourceId,
      'category': category,
      'category_label': '숲',
      'title': '사려니숲길 숲 명상 걷기',
      'program': '안개 숲 걷기 명상',
      'address': '제주특별자치도 제주시 조천읍 교래리',
      'lat': lat,
      'lng': 126.62,
      'image_url': null,
      'image_credit': 'Unsplash License',
      'overview': '삼나무 숲길을 천천히 걸어요',
      'duration': '2시간',
      'level': '쉬움',
      'price': 25000,
      'rating': 4.8,
      'seasons': ['봄', '여름'],
      'party': ['solo', 'group'],
      'intensity': 'light',
      'social': 'both',
      'benefits': ['마음 안정'],
      'tel': '064-000-0001',
    };

Map<String, dynamic> stayJson({int id = 1, List<Map<String, dynamic>> programs = const []}) => {
      'id': id,
      'source_id': 'JS001',
      'category': 'forest',
      'category_label': '숲',
      'stay_type': '숲속 스테이',
      'title': '교래 숲속 쉼 스테이',
      'address': '제주특별자치도 제주시 조천읍',
      'lat': 33.43,
      'lng': 126.66,
      'image_url': null,
      'image_credit': null,
      'overview': '숲속에서 쉬어요',
      'price_per_night': 120000,
      'rating': 4.7,
      'amenities': ['조식', '족욕'],
      'program_ids': ['JW001'],
      'party': ['solo'],
      'tel': '',
      'programs': programs,
    };

Map<String, dynamic> placeJson({int id = 1, String kind = 'cafe'}) => {
      'id': id,
      'source_id': 'JP001',
      'kind': kind,
      'kind_label': '카페',
      'category': 'tea',
      'category_label': '차',
      'title': '숨 찻집',
      'menu': '녹차',
      'address': '제주특별자치도 서귀포시',
      'lat': 33.3,
      'lng': 126.3,
      'image_url': null,
      'image_credit': null,
      'overview': '조용한 찻집',
      'avg_price': 9000,
      'rating': 4.5,
      'party': ['solo'],
      'group_note': '',
      'tags': [],
      'tel': '',
    };

Map<String, dynamic> beautyJson({int id = 1, String kind = 'spa'}) => {
      'id': id,
      'source_id': 'JB00$id',
      'kind': kind,
      'kind_label': '온천·스파',
      'category': 'sea',
      'category_label': '바다',
      'title': '바당 현무암 스톤 테라피',
      'menu': '현무암 핫스톤 전신 마사지',
      'duration': '90분',
      'address': '제주특별자치도 서귀포시 중문동',
      'lat': 33.25,
      'lng': 126.41,
      'image_url': null,
      'image_credit': null,
      'overview': '따뜻한 돌',
      'price': 120000,
      'rating': 4.8,
      'party': ['solo', 'group'],
      'group_note': '',
      'tags': [],
      'tel': '',
    };

Map<String, dynamic> productJson({int id = 1}) => {
      'id': id,
      'source_id': 'JH001',
      'kind': 'tea',
      'title': '제주 녹차 티백',
      'overview': '따뜻한 차 한 잔',
      'how_to': '뜨거운 물에 3분',
      'benefits': ['마음 안정'],
      'intensity': 'static',
      'social': 'solo',
      'price': 12000,
      'rating': 4.6,
      'image_url': null,
      'image_credit': null,
    };

Map<String, dynamic> pageJson(List<Map<String, dynamic>> items) =>
    {'items': items, 'total': items.length, 'page': 1, 'size': 50};

Map<String, dynamic> metaJson() => {
      'topic': {'title': '제주 웰니스', 'question': '', 'target': '', 'scope': '', 'story': '', 'official': 'https://www.data.go.kr'},
      'categories': [],
      'seasons': [],
      'parties': [],
      'place_kinds': [],
      'intensities': [],
      'socials': [],
      'notice': '학습용 결과물입니다.',
    };

Map<String, dynamic> needsJson({bool care = false}) => {
      'type': {'id': 'body', 'emoji': '♨️', 'title': '몸을 풀어 줄 때예요', 'description': ''},
      'understood': ['몸의 에너지가 낮아요'],
      'understood_codes': ['needs.low_energy'],
      'gauges': [
        {'label': '몸의 여유', 'value': 25, 'hint': ''},
        {'label': '마음의 여유', 'value': 50, 'hint': ''},
        {'label': '연결', 'value': 30, 'hint': ''},
      ],
      'solo': [
        {'reason': '몸 이완에 좋아요', 'reason_code': 'pick.benefit', 'reason_params': {'benefit': '몸 이완', 'intensity': 'static'}, 'program': programJson()},
      ],
      'together': [],
      'products': [
        {'reason': '마음 안정', 'reason_code': 'product.benefit', 'reason_params': {'benefit': '마음 안정'}, 'product': productJson()},
      ],
      'care': care ? {'message': '...', 'contacts': ['1577-0199']} : null,
      'course_hint': {'energy': 2, 'stress': 4, 'sleep': 2, 'prefer': ['tea', 'forest', 'mountain']},
      'notice': '의학적 진단이 아닙니다.',
    };

Map<String, dynamic> courseJson() => {
      'understood': ['많이 지쳐 있어요'],
      'understood_codes': ['course.tired'],
      'steps': [
        {'order': 1, 'slot': '낮', 'move_km': 0.0, 'reason': '부담이 적어요', 'reason_code': 'reason.gentle', 'reason_params': {}, 'program': programJson()},
        {'order': 2, 'slot': '저녁', 'move_km': 3.2, 'reason': '쉬어요', 'reason_code': '', 'reason_params': {}, 'program': programJson(id: 2, sourceId: 'JW002')},
      ],
      'meals': [
        {'when': '점심', 'when_code': 'meal.lunch', 'reason': '가까워요', 'reason_code': '', 'move_km': 1.5, 'place': placeJson(kind: 'restaurant')},
      ],
      'total_price': 50000,
      'total_move_km': 3.2,
      'tips': ['운영 시간은 바뀔 수 있어요'],
      'tip_codes': ['tip.official'],
      'notice': '학습용 결과물입니다.',
    };

Map<String, dynamic> careJson() => {
      'hotlines': [
        {'code': 'emergency', 'number': '119', 'label': '생명이 위급할 때', 'hours': '24시간'},
        {'code': 'suicide', 'number': '109', 'label': '자살예방 상담전화', 'hours': '24시간'},
        {'code': 'crisis', 'number': '1577-0199', 'label': '정신건강 위기상담', 'hours': '24시간'},
        {'code': 'youth', 'number': '1388', 'label': '청소년 상담', 'hours': null},
      ],
      'centers': [
        {
          'id': 1, 'source_id': 'C001', 'kind': 'mental', 'title': '제주특별자치도 광역정신건강복지센터',
          'address': '제주시 아란13길 15', 'lat': 33.46694, 'lng': 126.54539, 'tel': '064-717-3000',
          'homepage': 'http://jejumind.or.kr', 'note': '제주 전체를 맡는 센터',
        },
        {
          'id': 2, 'source_id': 'C002', 'kind': 'youth', 'title': '제주특별자치도 청소년상담복지센터',
          'address': null, 'lat': null, 'lng': null, 'tel': '064-759-9951', 'homepage': null, 'note': null,
        },
      ],
      'notice': '진단을 하지 않는 안내 정보입니다.',
      'verified_on': '2026-12-02',
      'sources': ['https://www.mohw.go.kr'],
    };

// ---------- 가짜 서버 ----------

/// 진짜 ApiClient 에 가짜 http 를 꽂은 서버. 받은 요청을 [requests] 에 남깁니다.
/// [down] 을 true 로 하면 서버가 꺼진 것처럼 연결 오류를 냅니다.
Map<String, dynamic> chatJson({int remaining = 2, bool care = false}) => {
      'answer': care ? '지금 많이 힘드시군요.' : '편안히 쉴 곳을 골라 보았어요.',
      'picks': care
          ? []
          : [
              {'kind': 'program', 'id': 1, 'source_id': 'JW001', 'title': '사려니숲길 숲 명상 걷기', 'category': 'forest', 'reason': '조용한 숲', 'image_url': null, 'lat': 33.4, 'lng': 126.6},
              {'kind': 'beauty', 'id': 2, 'source_id': 'JB002', 'title': '숲결 편백 아로마', 'category': 'forest', 'reason': '뭉친 어깨', 'image_url': null, 'lat': 33.3, 'lng': 126.5},
            ],
      'hotlines': care ? careJson()['hotlines'] : [],
      'source': care ? 'care' : 'ai',
      'usage': {'free_limit': 3, 'used': 3 - remaining, 'remaining': remaining, 'own_key': false},
    };

class FakeServer {
  final List<http.Request> requests = [];
  bool down = false;

  /// 경로별 응답을 바꾸고 싶을 때: {'/wellness/9': (404, {...})}
  final Map<String, (int, Object)> overrides = {};

  /// 가짜 제품 개수 (id 1 부터). 제품 목록은 진짜 서버처럼 cursor · limit 로 잘라 next_cursor 를 줍니다.
  int productCount = 1;

  Map<String, dynamic> _productPage() {
    final q = requests.last.url.queryParameters;
    final cursor = int.tryParse(q['cursor'] ?? '') ?? 0;
    final limit = int.tryParse(q['limit'] ?? '') ?? 20;
    final rest = [for (var id = cursor + 1; id <= productCount; id++) productJson(id: id)];
    final items = rest.take(limit).toList();
    return {'items': items, 'next_cursor': rest.length > limit ? items.last['id'] : null, 'limit': limit};
  }

  late final ApiClient api = ApiClient(baseUrl: 'http://fake', client: MockClient(_handle));

  Future<http.Response> _handle(http.Request req) async {
    requests.add(req);
    if (down) throw const SocketException('꺼짐');
    final path = req.url.path;
    final (status, body) = overrides[path] ?? _route(path);
    return http.Response.bytes(utf8.encode(jsonEncode(body)), status,
        headers: {'content-type': 'application/json; charset=utf-8'});
  }

  (int, Object) _route(String path) {
    if (path == '/spots') return (200, pageJson([spotJson(), spotJson(id: 2, title: '만장굴', tags: ['역사'])]));
    if (path.startsWith('/spots/')) return (200, spotJson(id: int.parse(path.split('/').last)));
    if (path == '/wellness/meta') return (200, metaJson());
    if (path == '/wellness') return (200, pageJson([programJson(), programJson(id: 2, sourceId: 'JW002', category: 'sea')]));
    if (path == '/wellness/stays') return (200, pageJson([stayJson()]));
    if (path.startsWith('/wellness/stays/')) return (200, stayJson(programs: [programJson()]));
    if (path == '/wellness/places') return (200, pageJson([placeJson()]));
    if (path == '/wellness/products') return (200, _productPage());
    if (path == '/wellness/beauty/live') {
      // 카카오맵 실시간 검색(가짜): 1쪽에 한 곳 + 더 보기, 2쪽에 한 곳
      final page = int.parse(requests.last.url.queryParameters['page'] ?? '1');
      return (200, {
        'kind': 'esthetic',
        'page': page,
        'has_more': page < 2,
        'available': true,
        'items': [
          {
            'place_id': '$page',
            'name': page == 1 ? '제주 한결 에스테틱' : '서귀포 숲결 피부관리',
            'category': '피부관리',
            'address': '제주특별자치도 제주시 연동 1',
            'phone': '064-000-0000',
            'lat': 33.5,
            'lng': 126.5,
            'url': 'http://place.map.kakao.com/$page',
          }
        ],
      });
    }
    if (path == '/wellness/beauty') return (200, pageJson([beautyJson(), beautyJson(id: 2, kind: 'stay')]));
    if (path == '/wellness/needs') return (200, needsJson());
    if (path == '/wellness/course') return (200, courseJson());
    if (path == '/care') return (200, careJson());
    if (path == '/chat/usage') return (200, {'free_limit': 3, 'used': 0, 'remaining': 3, 'own_key': false});
    if (path == '/chat') return (200, chatJson());
    if (path.startsWith('/wellness/')) return (200, programJson(id: int.parse(path.split('/').last)));
    return (404, {'detail': '없음'});
  }

  /// 어떤 경로로 몇 번 불렸는지
  List<http.Request> calls(String path) => requests.where((r) => r.url.path == path).toList();
}

// ---------- 사전 · 앱 ----------

/// assets/i18n 의 사전을 파일로 읽습니다. (flutter test 는 app 폴더에서 돕니다)
Strings testStrings([Lang lang = Lang.ko]) {
  Map<String, dynamic> read(String name) =>
      jsonDecode(File('assets/i18n/$name.json').readAsStringSync()) as Map<String, dynamic>;
  return stringsFromJson(dicts: {for (final l in Lang.values) l: read(l.name)}, content: read('content'), lang: lang);
}

/// 휴대폰 크기 화면에 앱을 띄웁니다. 숨 쉬는 원이 계속 움직이므로 pumpAndSettle 대신 정해진 시간만 흘립니다.
Future<void> pumpApp(WidgetTester tester, FakeServer server, {Size size = const Size(420, 900)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(JejuApp(api: server.api, strings: testStrings()));
  await settle(tester);
}

/// 응답 · 화면 전환이 끝날 만큼 시간을 흘립니다.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

