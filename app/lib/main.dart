import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/api_client.dart';
import 'app.dart';
import 'auth/auth_service.dart';
import 'i18n/i18n.dart';
import 'i18n/lang_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 0) 한글 글꼴을 먼저 다 불러온 뒤 화면을 그립니다.
  //    글꼴이 늦게 오면 첫 화면의 칩·버튼 너비가 잘못 계산되어 글자가 잘립니다(웹 실행에서 발생).
  await _loadFonts();

  // 1) 번역 사전(한국어 · English · 简体中文 · 日本語)을 읽습니다. 웹과 같은 사전입니다.
  //    지난번에 고른 언어가 있으면 그 언어로 시작합니다(없으면 한국어).
  final strings = await loadStrings();
  final saved = await loadSavedLang();

  // 2) 구글 로그인 준비 (env.json 에 SUPABASE_URL · SUPABASE_ANON_KEY 가 없으면 로그인 없이 시작)
  final auth = await createAuthService();

  // 3) API 클라이언트. 서버 주소는 env.json 의 API_URL (lib/config.dart).
  runApp(JejuApp(
    api: ApiClient(),
    auth: auth,
    strings: saved == null ? strings : strings.withLang(saved),
    onLangChanged: saveLang,
  ));
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Pretendard')
    ..addFont(rootBundle.load('assets/fonts/Pretendard-Regular.otf'))
    ..addFont(rootBundle.load('assets/fonts/Pretendard-Bold.otf'));
  await loader.load();
}
