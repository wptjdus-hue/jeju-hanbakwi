// 고른 언어 기억하기: 저장 → 다시 읽기, 그리고 언어를 바꿀 때만 저장을 부르는지.

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/i18n/i18n.dart';
import 'package:jeju_hanbakwi/i18n/lang_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  test('저장된 글자를 언어로 바꾼다 (모르는 값 · 없음은 null)', () {
    expect(langFromName('ja'), Lang.ja);
    expect(langFromName('fr'), isNull);
    expect(langFromName(null), isNull);
  });

  test('처음 켜면 저장된 언어가 없다', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await loadSavedLang(), isNull);
  });

  test('저장한 언어를 다음에 켤 때 다시 읽는다 (웹과 같은 이름 jeju-lang)', () async {
    SharedPreferences.setMockInitialValues({});
    await saveLang(Lang.zh);
    expect(await loadSavedLang(), Lang.zh);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('jeju-lang'), 'zh');
  });

  test('언어를 바꿀 때만 onChanged 를 부른다', () {
    final saved = <Lang>[];
    final c = LangController(testStrings(), onChanged: saved.add);
    c.setLang(Lang.ko); // 이미 한국어 → 부르지 않음
    c.setLang(Lang.ja);
    c.setLang(Lang.ja);
    expect(saved, [Lang.ja]);
    expect(c.strings.t('nav.course'), 'おすすめコース');
  });

  test('껐다 켠 것처럼: 바꾼 언어가 저장되고, 다시 만든 컨트롤러가 그 언어로 시작한다', () async {
    SharedPreferences.setMockInitialValues({});
    final first = LangController(testStrings(), onChanged: saveLang);
    first.setLang(Lang.en);
    await Future<void>.delayed(Duration.zero); // 저장이 끝나기를 기다림

    final saved = await loadSavedLang();
    final strings = saved == null ? testStrings() : testStrings().withLang(saved);
    final second = LangController(strings);
    expect(second.lang, Lang.en);
    expect(second.strings.t('nav.home'), 'Home');
  });
}
