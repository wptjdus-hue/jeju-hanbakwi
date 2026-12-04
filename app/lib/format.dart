// 화면 어디서나 쓰는 "순수 함수"(같은 입력 → 같은 출력)를 모았습니다. 위젯 없이 test/format_test.dart 에서 시험합니다.
// 웹의 web/src/lib/format.ts · wellness.ts 의 함수와 같은 규칙입니다.

import 'api/api_client.dart';
import 'i18n/strings.dart';
import 'models/spot.dart';
import 'models/wellness.dart';

/// 오류를 지금 언어의 안내 문구로. 서버에 못 닿음 / 서버 오류(번호) / 그 밖.
String errorText(Strings s, Object? error) {
  if (error is ApiException) {
    return error.statusCode == null ? s.t('error.connect') : s.t('error.http', {'status': error.statusCode!});
  }
  return s.t('error.unknown');
}

/// 탐색: 검색어(q)가 이름 · 한 줄 소개에 있고(지금 언어의 번역도 함께 봄), 테마가 태그에 있는 관광지만.
/// 비어 있는 조건은 무시합니다.
List<Spot> filterSpots(List<Spot> spots, {String q = '', String theme = '', Strings? strings}) {
  final word = q.trim().toLowerCase();
  return spots.where((spot) {
    if (theme.isNotEmpty && !spot.themeTags.contains(theme)) return false;
    if (word.isEmpty) return true;
    final c = strings?.contentOf('spots', spot.id);
    final text = '${spot.title} ${spot.oneLiner} ${c?.title ?? ''} ${c?.overview ?? ''}'.toLowerCase();
    return text.contains(word);
  }).toList();
}

/// 홈 표지의 처음 분위기: 3~5월 숲 · 6~8월 바다 · 9~11월 오름 · 12~2월 차 · 온천
String moodForMonth(int month) {
  if (month >= 3 && month <= 5) return 'forest';
  if (month >= 6 && month <= 8) return 'sea';
  if (month >= 9 && month <= 11) return 'oreum';
  return 'tea';
}

/// 좌표가 있으면 구글 지도로 여는 주소, 없으면 null
String? mapsLink(double? lat, double? lng) {
  if (lat == null || lng == null) return null;
  return 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
}

/// 사진이 없을 때 대체 그림의 색 계열: 바다 · 폭포 = sea, 오름 · 숲 = green, 그 밖 = sand
/// 공식 홈페이지 주소. http(s) 로 시작할 때만 링크로 씁니다 (이상한 주소가 섞여 들어와도 누르지 못하게)
String? safeHomepage(String? url) {
  final value = url?.trim() ?? '';
  return RegExp(r'^https?://[^\s"<>]+$', caseSensitive: false).hasMatch(value) ? value : null;
}

/// 빈 값은 빼고 ' · '로 잇습니다. 실제 데이터는 소요 시간이 비어 ' · 가벼운 동적'처럼 보이지 않게
String dotJoin(List<String?> parts) => parts.where((p) => p != null && p.trim().isNotEmpty).join(' · ');

/// 실제 데이터(한국관광공사, source_id 가 KT 로 시작)인지. 샘플 전화번호 표시를 빼는 데 씁니다
bool isRealData(String sourceId) => sourceId.startsWith('KT');

String fallbackTone(List<String> tags) {
  if (tags.any((t) => t == '바다' || t == '폭포')) return 'sea';
  if (tags.any((t) => t == '오름' || t == '숲')) return 'green';
  return 'sand';
}

/// 웰니스 분류 → 대체 그림 색 (sea → 바다, forest · oreum → 초록, tea → 모래)
String toneForCategory(String category) => switch (category) {
      'sea' => 'sea',
      'forest' || 'oreum' => 'green',
      _ => 'sand',
    };

/// 좋아하는 분류를 누르면 켜고/끄고, 같은 분류가 '빼기'에 있으면 그쪽에서는 지웁니다. (avoid 도 같은 규칙)
CourseRequest toggleCategory(CourseRequest request, {required bool prefer, required String id}) {
  final mine = prefer ? request.prefer : request.avoid;
  final other = prefer ? request.avoid : request.prefer;
  final nextMine = mine.contains(id) ? mine.where((c) => c != id).toList() : [...mine, id];
  final nextOther = other.where((c) => c != id).toList();
  return prefer
      ? request.copyWith(prefer: nextMine, avoid: nextOther)
      : request.copyWith(avoid: nextMine, prefer: nextOther);
}

/// 카카오맵 주소만 링크로 씁니다 (다른 주소는 버림). 웹 safeKakaoUrl 과 같은 규칙.
String? safeKakaoUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.scheme == 'https' || uri.scheme == 'http')) return null;
  return uri.host.endsWith('kakao.com') ? uri.toString() : null;
}

/// 더 보기로 받은 쪽을 이어 붙입니다 (같은 장소 번호는 한 번만)
List<LivePlace> mergePlaces(List<LivePlace> current, List<LivePlace> next) {
  final seen = {for (final p in current) p.placeId};
  return [...current, for (final p in next) if (!seen.contains(p.placeId)) p];
}

/// 귤멍이 직접 확인한 판매 페이지의 호스트 (웹 lib/wellness.ts SHOP_HOSTS 와 같은 목록)
const shopHosts = ['mall.ejeju.net', 'www.29cm.co.kr', 'www.foodspring.co.kr', 'www.sonongroad.com', 'kokohaa.kr', 'www.leescent.com', 'mehls.co.kr', 'sehwamill.kr', 'jeju-flower.kr', 'www.betterthansurf.com', 'smartstore.naver.com', 'happybean.naver.com', 'saengdr.com'];

/// 확인한 판매 페이지(https, shopHosts)만 링크로 씁니다 (다른 주소는 버림). 웹 safeMallUrl 과 같은 규칙.
String? safeMallUrl(String? url) {
  if (url == null || url.isEmpty) return null;
  final uri = Uri.tryParse(url);
  return uri != null && uri.scheme == 'https' && shopHosts.contains(uri.host) ? uri.toString() : null;
}
