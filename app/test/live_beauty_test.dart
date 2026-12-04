// 지도에서 찾은 근처 에스테틱 · 피부관리 시험: 읽기 · 안전한 링크 · 이어 붙이기 (웹 beauty.test.ts 와 같은 규칙)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/format.dart';
import 'package:jeju_hanbakwi/models/wellness.dart';

Map<String, dynamic> placeJson(String id, {String? phone, String? url}) => {
      'place_id': id,
      'name': '가게 $id',
      'category': '피부관리',
      'address': '제주특별자치도 제주시 연동 1',
      'phone': phone,
      'lat': 33.5,
      'lng': 126.5,
      'url': url,
    };

void main() {
  test('서버 응답을 읽는다 (전화 · 주소 없음은 null, 못 닿으면 available false)', () {
    final list = LivePlaceList.fromJson({
      'kind': 'esthetic',
      'page': 1,
      'has_more': true,
      'available': true,
      'items': [placeJson('1', phone: '064-000-0000', url: 'http://place.map.kakao.com/1'), placeJson('2')],
    });
    expect(list.items, hasLength(2));
    expect(list.items.first.phone, '064-000-0000');
    expect(list.items.last.phone, isNull);
    expect(list.hasMore, isTrue);

    final down = LivePlaceList.fromJson({'kind': 'esthetic', 'page': 1, 'items': [], 'has_more': false, 'available': false});
    expect(down.available, isFalse);
    expect(down.items, isEmpty);
  });

  test('카카오 주소만 링크로 쓴다', () {
    expect(safeKakaoUrl('http://place.map.kakao.com/1'), 'http://place.map.kakao.com/1');
    expect(safeKakaoUrl('https://evil.example.com/kakao.com'), isNull);
    expect(safeKakaoUrl('javascript:alert(1)'), isNull);
    expect(safeKakaoUrl(null), isNull);
  });

  test('더 보기 쪽은 같은 번호를 한 번만 이어 붙인다', () {
    LivePlace p(String id) => LivePlace.fromJson(placeJson(id));
    expect(mergePlaces([p('1'), p('2')], [p('2'), p('3')]).map((x) => x.placeId), ['1', '2', '3']);
  });
}
