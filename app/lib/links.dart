import 'package:url_launcher/url_launcher.dart';

/// 구글 지도 · 공식 출처 같은 바깥 주소를 기기의 브라우저(또는 지도 앱)로 엽니다.
/// 열지 못해도 앱이 멈추지 않도록 오류는 삼키고 false 를 돌려줍니다.
Future<bool> openLink(String url) async {
  try {
    return await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}
