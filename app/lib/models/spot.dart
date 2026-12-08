/// 관광지 한 곳 (docs/api.md 의 Spot).
class Spot {
  final int id;
  final String title;
  final String category;
  final String area;
  final String address;
  final double? lat;
  final double? lng;
  final String? imageUrl;
  final String? imageCredit;
  final String? imageSourceUrl; // 사진 원본 쪽 주소 (공개 라이선스 사진의 출처 링크)
  final String overview;
  final String oneLiner;
  final List<String> themeTags;
  final bool indoor;

  const Spot({
    required this.id,
    required this.title,
    required this.category,
    required this.area,
    this.address = '',
    this.lat,
    this.lng,
    this.imageUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.overview = '',
    this.oneLiner = '',
    this.themeTags = const [],
    this.indoor = false,
  });

  factory Spot.fromJson(Map<String, dynamic> json) => Spot(
        id: json['id'] as int,
        title: json['title'] as String,
        category: (json['category'] ?? '') as String,
        area: (json['area'] ?? '') as String,
        address: (json['address'] ?? '') as String,
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
        imageUrl: json['image_url'] as String?,
        imageCredit: json['image_credit'] as String?,
        imageSourceUrl: json['image_source_url'] as String?,
        overview: (json['overview'] ?? '') as String,
        oneLiner: (json['one_liner'] ?? '') as String,
        themeTags: ((json['theme_tags'] ?? const []) as List).cast<String>(),
        indoor: (json['indoor'] ?? false) as bool,
      );
}

/// 쪽 나눔 목록 `{ items, total, page, size }`. 관광지 · 웰니스 목록이 이 모양입니다.
/// 제품 목록은 커서 페이지네이션 `{ items, next_cursor, limit }` — total 이 없으면 받은 개수, [nextCursor] 가 null 이면 마지막 쪽.
class PageList<T> {
  final List<T> items;
  final int total;
  final int? nextCursor;

  const PageList({required this.items, required this.total, this.nextCursor});

  factory PageList.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>) parse) {
    final items = (json['items'] as List).map((e) => parse(e as Map<String, dynamic>)).toList();
    return PageList(items: items, total: (json['total'] ?? items.length) as int, nextCursor: json['next_cursor'] as int?);
  }

  /// '더 보기'로 받은 다음 쪽을 뒤에 잇습니다. 커서는 새 쪽의 것을 씁니다.
  PageList<T> appended(PageList<T> more) {
    final items = [...this.items, ...more.items];
    return PageList(items: items, total: items.length, nextCursor: more.nextCursor);
  }
}
