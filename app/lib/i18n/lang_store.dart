// 고른 언어를 기기에 기억합니다. 앱을 껐다 켜도 같은 언어로 시작하게 하려고요.
// (웹은 브라우저 localStorage 에 같은 이름 'jeju-lang' 으로 기억합니다)
// 저장소를 못 쓰는 환경이어도 앱이 죽지 않게, 실패하면 조용히 한국어(기본)로 둡니다.

import 'package:shared_preferences/shared_preferences.dart';

import 'strings.dart';

const langStorageKey = 'jeju-lang';

/// 저장된 글자('en' 등)를 [Lang] 으로. 모르는 값이나 없으면 null.
Lang? langFromName(String? name) => Lang.values.asNameMap()[name];

/// 지난번에 고른 언어. 고른 적이 없거나 읽지 못하면 null.
Future<Lang?> loadSavedLang() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return langFromName(prefs.getString(langStorageKey));
  } catch (_) {
    return null;
  }
}

/// 고른 언어를 기억합니다. 저장에 실패해도 화면의 언어는 이미 바뀌었으니 그대로 둡니다.
Future<void> saveLang(Lang lang) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(langStorageKey, lang.name);
  } catch (_) {}
}
