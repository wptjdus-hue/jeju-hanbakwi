import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/i18n/strings.dart';

import 'support.dart';

void main() {
  final ko = testStrings();
  final en = ko.withLang(Lang.en);

  test('네 언어 사전이 한국어와 같은 키를 모두 가진다 (웹 사전을 그대로 옮겼는지)', () {
    final keys = ko.dicts[Lang.ko]!.keys.toSet();
    expect(keys.length, greaterThan(300));
    for (final lang in Lang.values) {
      expect(ko.dicts[lang]!.keys.toSet(), keys, reason: '${lang.name} 사전');
    }
  });

  test('t: {이름} 자리를 채우고, 없는 키는 키를 그대로', () {
    expect(ko.t('common.total_places', {'n': 8}), '총 8곳');
    expect(en.t('nav.home'), 'Home');
    expect(ko.t('없는.키'), '없는.키');
    expect(ko.t('common.total_places'), '총 {n}곳'); // 값을 안 주면 자리 표시 그대로
  });

  test('앱에서만 쓰는 문구도 언어마다', () {
    expect(ko.t('app.retry'), '다시 시도');
    expect(en.t('app.retry'), 'Try again');
  });

  test('price: 쉼표 · 언어별 단위 · 0 은 무료', () {
    expect(ko.price(25000), '25,000원');
    expect(en.price(25000), '₩25,000');
    expect(ko.price(0), '무료');
    expect(groupDigits(1234567), '1,234,567');
  });

  test('price: 요금을 모르면(null) 무료가 아니라 현장 확인', () {
    expect(ko.price(null), '요금 현장 확인');
    expect(en.price(null), isNot(en.price(0)));
  });

  test('duration: 2시간 · 1.5시간 · 1박 · 모르는 글자', () {
    expect(ko.duration('2시간'), '2시간');
    expect(en.duration('1.5시간'), contains('1.5'));
    expect(en.duration('1박'), en.t('duration.overnight'));
    expect(ko.duration('반나절'), '반나절');
  });

  test('label: 사전에 있으면 번역, 없으면 원래 글자', () {
    expect(en.label('season', '겨울'), en.t('season.겨울'));
    expect(en.label('season', '장마'), '장마');
  });

  test('words: 다섯 낱말', () {
    expect(ko.words('course.energy_words'), ['많이 지침', '조금 지침', '보통', '괜찮음', '활기참']);
  });

  test('server: 코드가 사전에 있으면 그 언어, 없으면 서버의 한국어 문장', () {
    expect(en.server('needs.low_energy', '한국어 문장'), isNot('한국어 문장'));
    expect(en.server(null, '한국어 문장'), '한국어 문장');
    expect(en.server('모르는.코드', '한국어 문장'), '한국어 문장');
  });

  test('contentOf: 한국어는 null, 다른 언어는 데이터 번역', () {
    expect(ko.contentOf('programs', 'JW001'), isNull);
    expect(en.contentOf('programs', 'JW001')?.title, 'Saryeoni Forest Trail Meditation Walk');
    expect(en.contentOf('spots', 1), isNotNull); // 관광지는 숫자 id
    expect(en.contentOf('programs', 'JW999'), isNull);
  });

  test('shortAddress: 제주특별자치도를 뗀다', () {
    expect(shortAddress('제주특별자치도 제주시 조천읍'), '제주시 조천읍');
  });
}
