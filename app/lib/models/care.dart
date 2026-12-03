// 마음 돌봄(GET /care)의 자료 모양. docs/api.md 의 "마음 돌봄", 웹 lib/care.ts 와 같습니다.

/// 상담센터 종류 (거르기 칩 순서)
const careKinds = ['mental', 'addiction', 'youth'];

class CareHotline {
  final String code; // emergency · suicide · crisis · youth
  final String number;
  final String label; // 모르는 code 일 때 그대로 보여 줄 한국어
  final String? hours;

  const CareHotline({required this.code, required this.number, required this.label, this.hours});

  factory CareHotline.fromJson(Map<String, dynamic> json) => CareHotline(
        code: json['code'] as String,
        number: json['number'] as String,
        label: json['label'] as String? ?? '',
        hours: json['hours'] as String?,
      );
}

class CareCenter {
  final int id;
  final String sourceId;
  final String kind;
  final String title;
  final String? address; // 확인하지 못했으면 null
  final double? lat;
  final double? lng;
  final String tel;
  final String? homepage;
  final String? note;

  const CareCenter({
    required this.id,
    required this.sourceId,
    required this.kind,
    required this.title,
    required this.tel,
    this.address,
    this.lat,
    this.lng,
    this.homepage,
    this.note,
  });

  factory CareCenter.fromJson(Map<String, dynamic> json) => CareCenter(
        id: json['id'] as int,
        sourceId: json['source_id'] as String? ?? '',
        kind: json['kind'] as String,
        title: json['title'] as String,
        address: json['address'] as String?,
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
        tel: json['tel'] as String,
        homepage: json['homepage'] as String?,
        note: json['note'] as String?,
      );
}

class CareInfo {
  final List<CareHotline> hotlines;
  final List<CareCenter> centers;
  final String verifiedOn;
  final List<String> sources;

  const CareInfo({required this.hotlines, required this.centers, this.verifiedOn = '', this.sources = const []});

  factory CareInfo.fromJson(Map<String, dynamic> json) => CareInfo(
        hotlines: [for (final h in json['hotlines'] as List? ?? []) CareHotline.fromJson(h as Map<String, dynamic>)],
        centers: [for (final c in json['centers'] as List? ?? []) CareCenter.fromJson(c as Map<String, dynamic>)],
        verifiedOn: json['verified_on'] as String? ?? '',
        sources: [for (final s in json['sources'] as List? ?? []) s as String],
      );
}

/// 서버에 닿지 못해도 긴급 전화만은 꼭 보이도록 앱에도 같은 목록을 둡니다.
/// (안전이 가장 먼저라 '데이터는 서버에서' 규칙의 예외. 웹 FALLBACK_HOTLINES · 서버 CARE_HOTLINES 와 같은 값)
const fallbackHotlines = [
  CareHotline(code: 'emergency', number: '119', label: '생명이 위급할 때', hours: '24시간'),
  CareHotline(code: 'suicide', number: '109', label: '자살예방 상담전화', hours: '24시간'),
  CareHotline(code: 'crisis', number: '1577-0199', label: '정신건강 위기상담', hours: '24시간'),
  CareHotline(code: 'youth', number: '1388', label: '청소년 상담'),
];

/// 번역 문구가 있는 전화 종류
const knownHotlineCodes = {'emergency', 'suicide', 'crisis', 'youth'};

/// 전화 걸기 주소. "064-717-3000" → "tel:0647173000" (숫자와 + 만 남김)
String telUri(String number) => 'tel:${number.replaceAll(RegExp(r'[^0-9+]'), '')}';

/// 종류로 거르기 (null 이면 전부)
List<CareCenter> filterCenters(List<CareCenter> centers, String? kind) =>
    kind == null ? centers : centers.where((c) => c.kind == kind).toList();
