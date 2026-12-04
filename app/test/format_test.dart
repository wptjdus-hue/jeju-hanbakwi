import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/config.dart';
import 'package:jeju_hanbakwi/format.dart';
import 'package:jeju_hanbakwi/i18n/strings.dart';
import 'package:jeju_hanbakwi/models/spot.dart';
import 'package:jeju_hanbakwi/models/wellness.dart';

import 'support.dart';

void main() {
  final ko = testStrings();

  test('errorText: 못 닿음 · 서버 오류 번호 · 그 밖', () {
    expect(errorText(ko, const ApiException('x')), ko.t('error.connect'));
    expect(errorText(ko, const ApiException('x', statusCode: 500)), '요청을 처리하지 못했어요. (오류 500)');
    expect(errorText(ko, StateError('?')), ko.t('error.unknown'));
  });

  group('filterSpots', () {
    final spots = [Spot.fromJson(spotJson()), Spot.fromJson(spotJson(id: 2, title: '만장굴', tags: ['역사']))];

    test('조건이 없으면 모두', () => expect(filterSpots(spots).length, 2));
    test('테마', () => expect(filterSpots(spots, theme: '역사').single.title, '만장굴'));
    test('검색어 (대소문자 무시, 앞뒤 빈칸 무시)', () => expect(filterSpots(spots, q: ' 만장 ').single.id, 2));
    test('다른 언어로 보고 있으면 그 언어 이름으로도 찾는다', () {
      final en = ko.withLang(Lang.en);
      final name = en.contentOf('spots', 1)!.title.toLowerCase();
      expect(filterSpots(spots, q: name, strings: en).single.id, 1);
      expect(filterSpots(spots, q: name, strings: ko), isEmpty);
    });
  });

  test('moodForMonth: 계절별 처음 분위기', () {
    expect([1, 3, 6, 9, 12].map(moodForMonth), ['tea', 'forest', 'sea', 'oreum', 'tea']);
  });

  test('mapsLink: 좌표가 없으면 null', () {
    expect(mapsLink(33.1, 126.2), 'https://www.google.com/maps/search/?api=1&query=33.1,126.2');
    expect(mapsLink(null, 126.2), isNull);
  });

  test('대체 그림 색', () {
    expect(fallbackTone(['폭포']), 'sea');
    expect(fallbackTone(['숲']), 'green');
    expect(fallbackTone([]), 'sand');
    expect(['sea', 'forest', 'oreum', 'tea'].map(toneForCategory), ['sea', 'green', 'green', 'sand']);
  });

  group('toggleCategory', () {
    test('좋아요를 켜고 끈다', () {
      var r = toggleCategory(const CourseRequest(), prefer: true, id: 'sea');
      expect(r.prefer, ['sea']);
      r = toggleCategory(r, prefer: true, id: 'sea');
      expect(r.prefer, isEmpty);
    });
    test('빼기에 넣으면 좋아요에서는 빠진다', () {
      final r = toggleCategory(const CourseRequest(prefer: ['sea', 'tea']), prefer: false, id: 'sea');
      expect(r.prefer, ['tea']);
      expect(r.avoid, ['sea']);
    });
  });

  test('CourseRequest.fromHint: 범위 밖 값은 3, 모르는 분류는 버린다', () {
    final r = CourseRequest.fromHint(const CourseHint(energy: 9, stress: 4, sleep: 0, prefer: ['tea', 'mountain']));
    expect([r.energy, r.stress, r.sleep], [3, 4, 3]);
    expect(r.prefer, ['tea']);
  });

  test('CourseRequest: null 로 바꾸기와 서버로 보낼 모양', () {
    final r = const CourseRequest(easyWalk: true).withSeason('겨울').withBudget(50000).withParty('solo').withSeason(null);
    expect(r.toJson(), containsPair('mobility', 'easy'));
    expect(r.toJson()['season'], isNull);
    expect(r.toJson()['budget'], 50000);
    expect(r.toJson()['party'], 'solo');
  });

  test('resolveApiUrl: 비면 기본 주소, 크롬에서 10.0.2.2 는 localhost 로', () {
    expect(resolveApiUrl('', isWeb: true), 'http://localhost:8000');
    expect(resolveApiUrl('', isWeb: false), 'http://10.0.2.2:8000');
    expect(resolveApiUrl('http://10.0.2.2:8000/', isWeb: true), 'http://localhost:8000');
    expect(resolveApiUrl('https://my-api.example.com', isWeb: false), 'https://my-api.example.com');
  });

  group('실제 데이터', () {
    test('홈페이지는 http(s) 주소만 링크로', () {
      expect(safeHomepage(' https://www.visitjeju.net '), 'https://www.visitjeju.net');
      expect(safeHomepage('javascript:alert(1)'), isNull);
      expect(safeHomepage('<a href="https://x.kr">x</a>'), isNull);
      expect(safeHomepage(null), isNull);
    });
    test('source_id 가 KT 로 시작하면 실제 데이터', () {
      expect(isRealData('KT2660763'), isTrue);
      expect(isRealData('JW001'), isFalse);
    });
    test('요금 null 은 null 로, 0 은 0 으로 (무료와 구분)', () {
      final unknown = WellnessProgram.fromJson({...programJson(sourceId: 'KT1'), 'price': null, 'hours': '09:00~18:00', 'homepage': 'https://a.kr'});
      expect(unknown.price, isNull);
      expect(unknown.hours, '09:00~18:00');
      expect(unknown.homepage, 'https://a.kr');
      expect(WellnessProgram.fromJson({...programJson(), 'price': 0}).price, 0);
    });
  });
  test('dotJoin: 빈 값은 빼고 잇기', () {
    expect(dotJoin(['2시간', '정적']), '2시간 · 정적');
    expect(dotJoin(['', '가벼운 동적']), '가벼운 동적');
    expect(dotJoin([' ', null]), '');
  });
}
