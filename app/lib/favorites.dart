// 찜(하트) — 화면 없이 테스트할 계산. 웹 web/src/lib/favorites.ts 와 같은 규칙입니다.
// 찜은 이 기기에만 두고 서버로 보내지 않습니다.
import 'dart:convert';

/// 찜할 수 있는 것의 종류: 웰니스 프로그램 · 숙소 · 카페/식당 · 뷰티/스파 · 관광지
const favoriteKinds = ['program', 'stay', 'place', 'beauty', 'spot'];

const favoritesKey = 'gyulmeong.favorites'; // 웹 localStorage 와 같은 이름

/// 한 개를 가리키는 글자. 예: "stay:3", "place:KT2862094"
String favKey(String kind, Object id) => '$kind:$id';

bool _valid(Object? k) => k is String && favoriteKinds.any((kind) => k.startsWith('$kind:') && k.length > kind.length + 1);

/// 저장된 글을 찜 목록으로. 모양이 틀린 것은 버리고, 아예 깨졌으면 빈 목록 (먼저 찜한 것이 앞)
List<String> parseFavorites(String? raw) {
  if (raw == null || raw.isEmpty) return [];
  try {
    final data = jsonDecode(raw);
    if (data is! List) return [];
    return [
      ...{for (final k in data) if (_valid(k)) k as String},
    ];
  } catch (_) {
    return [];
  }
}

String encodeFavorites(List<String> list) => jsonEncode(list);

/// 없으면 더하고, 있으면 뺍니다. 새 찜은 맨 뒤에 붙습니다
List<String> toggleFavorite(List<String> list, String key) =>
    list.contains(key) ? [for (final k in list) if (k != key) k] : [...list, key];

/// 한 종류의 id 들만 (찜한 순서 그대로)
List<String> idsOf(List<String> list, String kind) => [
      for (final k in list)
        if (k.startsWith('$kind:')) k.substring(kind.length + 1),
    ];
