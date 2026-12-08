import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';

/// 앱(안드로이드)이 로그인 뒤 돌아올 딥링크 주소.
/// AndroidManifest.xml 의 intent-filter, Supabase 의 Redirect URLs 와 글자까지 같아야 합니다.
const String appLoginCallback = 'com.goldmagnet.jejuhanbakwi://login-callback';

/// 로그인 뒤 돌아올 주소. 웹 빌드는 지금 열려 있는 주소(origin + 경로), 앱은 딥링크.
/// 이 주소도 Supabase 의 Redirect URLs 에 있어야 합니다.
String loginRedirectUrl({required bool isWeb, required Uri base}) =>
    isWeb ? '${base.origin}${base.path}' : appLoginCallback;

/// 로그인 상태를 들고 있는 곳. Supabase 는 "로그인"에만 씁니다. (찜 · 장바구니는 전부 API 서버를 거칩니다)
class AuthService extends ChangeNotifier {
  /// [configured] 가 false 면 Supabase 를 건드리지 않습니다 (설정 값이 비어 있을 때 · 테스트).
  AuthService({required this.configured});

  AuthService.disabled() : configured = false;

  final bool configured;
  Session? _session;
  StreamSubscription<AuthState>? _subscription;

  bool get loggedIn => _session != null;

  /// API 요청의 `Authorization: Bearer` 에 넣을 토큰
  String? get accessToken => _session?.accessToken;
  String? get userId => _session?.user.id;
  String? get email => _session?.user.email;

  /// Supabase.initialize 가 끝난 뒤에 불러 주세요.
  void start() {
    if (!configured) return;
    final auth = Supabase.instance.client.auth;
    _session = auth.currentSession;
    // 로그인 · 로그아웃 · 토큰 자동 갱신이 일어날 때마다 세션이 바뀝니다.
    _subscription = auth.onAuthStateChange.listen(
      (data) {
        _session = data.session;
        notifyListeners();
      },
      // 오프라인이면 토큰 갱신 실패가 이 스트림으로 옵니다. 다음 갱신 때 다시 시도되므로 넘깁니다.
      onError: (_) {},
    );
  }

  /// 구글 로그인. 웹 빌드는 지금 주소로, 앱은 딥링크로 돌아옵니다.
  Future<void> signInWithGoogle() async {
    if (!configured) return;
    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: loginRedirectUrl(isWeb: kIsWeb, base: Uri.base),
    );
  }

  Future<void> signOut() async {
    if (!configured) return;
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {
      // Supabase 에 닿지 못하면 이 기기의 로그인 정보만이라도 지웁니다 (로그아웃을 눌렀는데 계속 로그인돼 있지 않게)
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// main.dart 에서 한 번 부르는 준비 함수. 설정이 없으면 로그인 없이 시작합니다.
Future<AuthService> createAuthService() async {
  if (!Config.hasSupabase) return AuthService.disabled();
  try {
    await Supabase.initialize(url: Config.supabaseUrl, publishableKey: Config.supabaseAnonKey);
  } catch (_) {
    return AuthService.disabled(); // 설정 값이 틀려도 앱은 켜지게
  }
  return AuthService(configured: true)..start();
}
