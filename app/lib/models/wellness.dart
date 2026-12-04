// 내 주제(제주 웰니스 체험 프로그램, 치유 관광)의 자료 모양. 서버 api/schemas.py 의 Wellness* 와 같습니다.
// 웹의 web/src/lib/wellness.ts 타입을 Dart 로 옮겼습니다.

String _str(Map<String, dynamic> j, String key) => (j[key] ?? '') as String;
double? _num(Map<String, dynamic> j, String key) => (j[key] as num?)?.toDouble();
int _int(Map<String, dynamic> j, String key) => ((j[key] ?? 0) as num).toInt();
// 요금처럼 '모름'(null)과 0(무료)을 구분해야 하는 칸
int? _intOrNull(Map<String, dynamic> j, String key) => (j[key] as num?)?.toInt();
List<String> _strs(Map<String, dynamic> j, String key) => ((j[key] ?? const []) as List).cast<String>();
Map<String, String> _params(Map<String, dynamic> j) =>
    ((j['reason_params'] ?? const {}) as Map).map((k, v) => MapEntry('$k', '$v'));
String? _code(Map<String, dynamic> j, String key) {
  final value = j[key] as String?;
  return (value == null || value.isEmpty) ? null : value; // 빈 코드는 "번역 없음"
}

/// 사진 · 위치 · 분류가 있는 것(프로그램 · 숙소 · 카페/식당)이 함께 가진 칸. 카드와 지도가 이 모양만 봅니다.
abstract class WellnessItem {
  int get id;
  String get sourceId;
  String get category; // forest · sea · oreum · tea
  String get title;
  String get address;
  double? get lat;
  double? get lng;
  String? get imageUrl;
  String? get imageCredit;
  String get overview;
  double? get rating;
  List<String> get party; // solo · group
  String get tel;
}

/// 웰니스 체험 프로그램
class WellnessProgram implements WellnessItem {
  @override
  final int id;
  @override
  final String sourceId, category, title, address, overview, tel;
  final String program, duration, level, intensity, social;
  @override
  final double? lat, lng, rating;
  @override
  final String? imageUrl, imageCredit;
  final int? price; // null = 요금 모름(실제 데이터). 0 은 무료
  final String hours; // 운영 시간 · 쉬는 날 (실제 데이터)
  final String? homepage;
  final List<String> seasons, benefits;
  @override
  final List<String> party;

  WellnessProgram.fromJson(Map<String, dynamic> j)
      : id = _int(j, 'id'),
        sourceId = _str(j, 'source_id'),
        category = _str(j, 'category'),
        title = _str(j, 'title'),
        program = _str(j, 'program'),
        address = _str(j, 'address'),
        lat = _num(j, 'lat'),
        lng = _num(j, 'lng'),
        imageUrl = j['image_url'] as String?,
        imageCredit = j['image_credit'] as String?,
        overview = _str(j, 'overview'),
        duration = _str(j, 'duration'),
        level = _str(j, 'level'),
        price = _intOrNull(j, 'price'),
        hours = _str(j, 'hours'),
        homepage = j['homepage'] as String?,
        rating = _num(j, 'rating'),
        seasons = _strs(j, 'seasons'),
        party = _strs(j, 'party'),
        intensity = (j['intensity'] ?? 'light') as String,
        social = (j['social'] ?? 'both') as String,
        benefits = _strs(j, 'benefits'),
        tel = _str(j, 'tel');
}

/// 웰니스 프로그램을 운영하는 숙소. 상세(GET /wellness/stays/{id})에서는 [programs] 가 채워져 옵니다.
class WellnessStay implements WellnessItem {
  @override
  final int id;
  @override
  final String sourceId, category, title, address, overview, tel;
  final String stayType;
  @override
  final double? lat, lng, rating;
  @override
  final String? imageUrl, imageCredit;
  final int? pricePerNight;
  final String hours;
  final String? homepage;
  final List<String> amenities, programIds;
  @override
  final List<String> party;
  final List<WellnessProgram> programs;

  WellnessStay.fromJson(Map<String, dynamic> j)
      : id = _int(j, 'id'),
        sourceId = _str(j, 'source_id'),
        category = _str(j, 'category'),
        stayType = _str(j, 'stay_type'),
        title = _str(j, 'title'),
        address = _str(j, 'address'),
        lat = _num(j, 'lat'),
        lng = _num(j, 'lng'),
        imageUrl = j['image_url'] as String?,
        imageCredit = j['image_credit'] as String?,
        overview = _str(j, 'overview'),
        pricePerNight = _intOrNull(j, 'price_per_night'),
        hours = _str(j, 'hours'),
        homepage = j['homepage'] as String?,
        rating = _num(j, 'rating'),
        amenities = _strs(j, 'amenities'),
        programIds = _strs(j, 'program_ids'),
        party = _strs(j, 'party'),
        tel = _str(j, 'tel'),
        programs = ((j['programs'] ?? const []) as List)
            .map((e) => WellnessProgram.fromJson(e as Map<String, dynamic>))
            .toList();
}

/// 웰니스 카페 · 식당
class WellnessPlace implements WellnessItem {
  @override
  final int id;
  @override
  final String sourceId, category, title, address, overview, tel;
  final String kind, menu, groupNote; // kind: cafe · restaurant
  @override
  final double? lat, lng, rating;
  @override
  final String? imageUrl, imageCredit;
  final int? avgPrice;
  final List<String> tags;
  @override
  final List<String> party;

  WellnessPlace.fromJson(Map<String, dynamic> j)
      : id = _int(j, 'id'),
        sourceId = _str(j, 'source_id'),
        kind = _str(j, 'kind'),
        category = _str(j, 'category'),
        title = _str(j, 'title'),
        menu = _str(j, 'menu'),
        address = _str(j, 'address'),
        lat = _num(j, 'lat'),
        lng = _num(j, 'lng'),
        imageUrl = j['image_url'] as String?,
        imageCredit = j['image_credit'] as String?,
        overview = _str(j, 'overview'),
        avgPrice = _intOrNull(j, 'avg_price'),
        rating = _num(j, 'rating'),
        party = _strs(j, 'party'),
        groupNote = _str(j, 'group_note'),
        tags = _strs(j, 'tags'),
        tel = _str(j, 'tel');
}

/// 지도(카카오맵)에서 실시간으로 찾은 업체 한 곳 (서버 schemas.LivePlace). 저장하지 않는 값입니다.
class LivePlace {
  final String placeId, name, category, address;
  final String? phone, url;
  final double lat, lng;

  LivePlace.fromJson(Map<String, dynamic> j)
      : placeId = _str(j, 'place_id'),
        name = _str(j, 'name'),
        category = (j['category'] ?? '') as String,
        address = _str(j, 'address'),
        phone = j['phone'] as String?,
        url = j['url'] as String?,
        lat = (j['lat'] as num).toDouble(),
        lng = (j['lng'] as num).toDouble();
}

/// GET /wellness/beauty/live 응답. 카카오에 못 닿으면 available 이 false 이고 items 는 빈 목록.
class LivePlaceList {
  final List<LivePlace> items;
  final bool hasMore, available;

  LivePlaceList.fromJson(Map<String, dynamic> j)
      : items = (j['items'] as List).map((e) => LivePlace.fromJson(e as Map<String, dynamic>)).toList(),
        hasMore = (j['has_more'] ?? false) as bool,
        available = (j['available'] ?? true) as bool;
}

/// 뷰티 · 스파 가게 (마사지 · 에스테틱 · 피부 관리). 서버 schemas.WellnessBeauty 와 같은 모양.
class WellnessBeauty implements WellnessItem {
  @override
  final int id;
  @override
  final String sourceId, category, title, address, overview, tel;
  final String kind, menu, duration, groupNote; // kind: spa 온천·스파 · stay 스파 숙소
  @override
  final double? lat, lng, rating;
  @override
  final String? imageUrl, imageCredit;
  final int? price; // 대표 관리 1인(원). null = 요금 모름
  final List<String> tags;
  @override
  final List<String> party;

  WellnessBeauty.fromJson(Map<String, dynamic> j)
      : id = _int(j, 'id'),
        sourceId = _str(j, 'source_id'),
        kind = _str(j, 'kind'),
        category = _str(j, 'category'),
        title = _str(j, 'title'),
        menu = _str(j, 'menu'),
        duration = _str(j, 'duration'),
        address = _str(j, 'address'),
        lat = _num(j, 'lat'),
        lng = _num(j, 'lng'),
        imageUrl = j['image_url'] as String?,
        imageCredit = j['image_credit'] as String?,
        overview = _str(j, 'overview'),
        price = _intOrNull(j, 'price'),
        rating = _num(j, 'rating'),
        party = _strs(j, 'party'),
        groupNote = _str(j, 'group_note'),
        tags = _strs(j, 'tags'),
        tel = _str(j, 'tel');
}

/// 뷰티 · 스파 종류 (웹 lib/beauty.ts 의 BEAUTY_KINDS 와 같음)
const beautyKinds = ['spa', 'stay']; // 한국관광공사 실제 시설 (마사지 · 에스테틱 가게는 공공 데이터에 없음)

/// 집에서 이어 가는 웰니스 제품 (주소 · 좌표 · 분류 없음)
class WellnessProduct {
  final int id;
  final String sourceId, kind, title, overview, howTo, intensity, social;
  final List<String> benefits;
  final int? price; // null = 가격 모름
  final double? rating;
  final String? imageUrl, imageCredit;
  final String? brand, buyUrl, checkedAt; // 실제 제품: 판매 업체 · 공식몰 주소 · 확인한 날

  WellnessProduct.fromJson(Map<String, dynamic> j)
      : id = _int(j, 'id'),
        sourceId = _str(j, 'source_id'),
        kind = _str(j, 'kind'),
        title = _str(j, 'title'),
        overview = _str(j, 'overview'),
        howTo = _str(j, 'how_to'),
        benefits = _strs(j, 'benefits'),
        intensity = (j['intensity'] ?? 'static') as String,
        social = (j['social'] ?? 'solo') as String,
        price = _intOrNull(j, 'price'),
        rating = _num(j, 'rating'),
        imageUrl = j['image_url'] as String?,
        imageCredit = j['image_credit'] as String?,
        brand = j['brand'] as String?,
        buyUrl = j['buy_url'] as String?,
        checkedAt = j['checked_at'] as String?;
}

/// GET /wellness/meta 에서 화면이 쓰는 것: 공식 출처 주소와 학습용 안내.
/// (주제 글은 언어를 바꿀 수 있도록 화면 사전 topic.* 으로 보여 줍니다 — 웹과 같음)
class WellnessMeta {
  final String official;
  final String notice;

  WellnessMeta.fromJson(Map<String, dynamic> j)
      : official = _str((j['topic'] ?? const {}) as Map<String, dynamic>, 'official'),
        notice = _str(j, 'notice');
}

// ---------- 나에게 필요한 쉼 찾기 (POST /wellness/needs) ----------

/// 몸 · 마음 · 관계 질문 8개의 답(1~5)과 계절. 서버에 저장되지 않습니다.
class NeedsRequest {
  final Map<String, int> answers; // energy · tension · sleep · stress · mood · interest · social_energy · loneliness
  final String? season;

  const NeedsRequest({required this.answers, this.season});

  /// 웹의 DEFAULT_NEEDS 와 같은 처음 값
  static const defaults = NeedsRequest(answers: {
    'energy': 3,
    'tension': 3,
    'sleep': 3,
    'stress': 3,
    'mood': 2,
    'interest': 2,
    'social_energy': 3,
    'loneliness': 2,
  });

  NeedsRequest copyWith({Map<String, int>? answers, String? season, bool clearSeason = false}) =>
      NeedsRequest(answers: answers ?? this.answers, season: clearSeason ? null : (season ?? this.season));

  Map<String, dynamic> toJson() => {...answers, 'season': season};
}

/// 추천 하나 + 고른 이유 (프로그램 또는 제품)
class Pick<T> {
  final String reason;
  final String? reasonCode;
  final Map<String, String> reasonParams;
  final T item;

  Pick.fromJson(Map<String, dynamic> j, String key, T Function(Map<String, dynamic>) parse)
      : reason = _str(j, 'reason'),
        reasonCode = _code(j, 'reason_code'),
        reasonParams = _params(j),
        item = parse(j[key] as Map<String, dynamic>);
}

class NeedsGauge {
  final String label, hint;
  final int value; // 0~100
  NeedsGauge.fromJson(Map<String, dynamic> j)
      : label = _str(j, 'label'),
        hint = _str(j, 'hint'),
        value = _int(j, 'value');
}

/// "이 결과로 하루 코스 만들기"에 넘기는 값
class CourseHint {
  final int energy, stress, sleep;
  final List<String> prefer;
  const CourseHint({required this.energy, required this.stress, required this.sleep, this.prefer = const []});
  CourseHint.fromJson(Map<String, dynamic> j)
      : energy = _int(j, 'energy'),
        stress = _int(j, 'stress'),
        sleep = _int(j, 'sleep'),
        prefer = _strs(j, 'prefer');
}

class NeedsResult {
  final String typeId, typeEmoji;
  final List<String> understood;
  final List<String> understoodCodes;
  final List<NeedsGauge> gauges;
  final List<Pick<WellnessProgram>> solo, together;
  final List<Pick<WellnessProduct>> products;
  final bool care; // 마음이 많이 무거울 때만 true → 상담 전화 안내를 맨 위에
  final CourseHint courseHint;
  final String notice;

  NeedsResult.fromJson(Map<String, dynamic> j)
      : typeId = _str(j['type'] as Map<String, dynamic>, 'id'),
        typeEmoji = _str(j['type'] as Map<String, dynamic>, 'emoji'),
        understood = _strs(j, 'understood'),
        understoodCodes = _strs(j, 'understood_codes'),
        gauges = [for (final g in (j['gauges'] ?? const []) as List) NeedsGauge.fromJson(g as Map<String, dynamic>)],
        solo = _programPicks(j['solo']),
        together = _programPicks(j['together']),
        products = [
          for (final p in (j['products'] ?? const []) as List)
            Pick.fromJson(p as Map<String, dynamic>, 'product', WellnessProduct.fromJson),
        ],
        care = j['care'] != null,
        courseHint = CourseHint.fromJson(j['course_hint'] as Map<String, dynamic>),
        notice = _str(j, 'notice');

  static List<Pick<WellnessProgram>> _programPicks(Object? list) => [
        for (final p in (list ?? const []) as List)
          Pick.fromJson(p as Map<String, dynamic>, 'program', WellnessProgram.fromJson),
      ];
}

// ---------- 나만의 웰니스 코스 (POST /wellness/course) ----------

class CourseRequest {
  final int energy, stress, sleep; // 1~5
  final bool easyWalk; // true → mobility "easy"
  final List<String> prefer, avoid;
  final String? season;
  final String? party; // null = 상관없음
  final String length; // half · day · long
  final int? budget; // 원. null = 제한 없음

  const CourseRequest({
    this.energy = 3,
    this.stress = 3,
    this.sleep = 3,
    this.easyWalk = false,
    this.prefer = const [],
    this.avoid = const [],
    this.season,
    this.party,
    this.length = 'day',
    this.budget,
  });

  /// "쉼 찾기" 결과에서 넘어올 때의 처음 값 (웹의 requestFromQuery 와 같은 역할)
  factory CourseRequest.fromHint(CourseHint hint) {
    int level(int v) => (v >= 1 && v <= 5) ? v : 3;
    return CourseRequest(
      energy: level(hint.energy),
      stress: level(hint.stress),
      sleep: level(hint.sleep),
      prefer: hint.prefer.where(wellnessCategories.contains).toList(),
    );
  }

  CourseRequest copyWith({
    int? energy,
    int? stress,
    int? sleep,
    bool? easyWalk,
    List<String>? prefer,
    List<String>? avoid,
    String? length,
  }) =>
      CourseRequest(
        energy: energy ?? this.energy,
        stress: stress ?? this.stress,
        sleep: sleep ?? this.sleep,
        easyWalk: easyWalk ?? this.easyWalk,
        prefer: prefer ?? this.prefer,
        avoid: avoid ?? this.avoid,
        season: season,
        party: party,
        length: length ?? this.length,
        budget: budget,
      );

  /// 값이 null 일 수 있는 칸(계절 · 누구와 · 예산)은 따로 바꿉니다. (copyWith 로는 "null 로 바꾸기"를 표현하기 어려워서)
  CourseRequest withSeason(String? value) => _with(season: value, party: party, budget: budget);
  CourseRequest withParty(String? value) => _with(season: season, party: value, budget: budget);
  CourseRequest withBudget(int? value) => _with(season: season, party: party, budget: value);

  CourseRequest _with({String? season, String? party, int? budget}) => CourseRequest(
        energy: energy,
        stress: stress,
        sleep: sleep,
        easyWalk: easyWalk,
        prefer: prefer,
        avoid: avoid,
        season: season,
        party: party,
        length: length,
        budget: budget,
      );

  Map<String, dynamic> toJson() => {
        'energy': energy,
        'stress': stress,
        'sleep': sleep,
        'mobility': easyWalk ? 'easy' : 'normal',
        'prefer': prefer,
        'avoid': avoid,
        'season': season,
        'party': party,
        'length': length,
        'budget': budget,
      };
}

class CourseStep {
  final int order;
  final String slot; // 아침 · 낮 · 저녁
  final double moveKm;
  final String reason;
  final String? reasonCode;
  final Map<String, String> reasonParams;
  final WellnessProgram program;

  CourseStep.fromJson(Map<String, dynamic> j)
      : order = _int(j, 'order'),
        slot = _str(j, 'slot'),
        moveKm = _num(j, 'move_km') ?? 0,
        reason = _str(j, 'reason'),
        reasonCode = _code(j, 'reason_code'),
        reasonParams = _params(j),
        program = WellnessProgram.fromJson(j['program'] as Map<String, dynamic>);
}

class MealPick {
  final String when;
  final String? whenCode; // meal.lunch · meal.break
  final String reason;
  final String? reasonCode;
  final double moveKm;
  final WellnessPlace place;

  MealPick.fromJson(Map<String, dynamic> j)
      : when = _str(j, 'when'),
        whenCode = _code(j, 'when_code'),
        reason = _str(j, 'reason'),
        reasonCode = _code(j, 'reason_code'),
        moveKm = _num(j, 'move_km') ?? 0,
        place = WellnessPlace.fromJson(j['place'] as Map<String, dynamic>);
}

class Course {
  final List<String> understood, understoodCodes, tips, tipCodes;
  final List<CourseStep> steps;
  final List<MealPick> meals;
  final int totalPrice;
  final int priceUnknown; // 요금을 몰라 합계에서 빠진 곳 수
  final double totalMoveKm;
  final String notice;

  Course.fromJson(Map<String, dynamic> j)
      : understood = _strs(j, 'understood'),
        understoodCodes = _strs(j, 'understood_codes'),
        steps = [for (final s in (j['steps'] ?? const []) as List) CourseStep.fromJson(s as Map<String, dynamic>)],
        meals = [for (final m in (j['meals'] ?? const []) as List) MealPick.fromJson(m as Map<String, dynamic>)],
        totalPrice = _int(j, 'total_price'),
        priceUnknown = _int(j, 'price_unknown'),
        totalMoveKm = _num(j, 'total_move_km') ?? 0,
        tips = _strs(j, 'tips'),
        tipCodes = _strs(j, 'tip_codes'),
        notice = _str(j, 'notice');
}

// ---------- 정해진 값 (서버 constants.py 와 같음. 서버가 꺼져 있어도 칩을 그릴 수 있게) ----------
const wellnessCategories = ['forest', 'sea', 'oreum', 'tea'];
const seasons = ['봄', '여름', '가을', '겨울'];
const parties = ['solo', 'group'];
const intensities = ['static', 'light', 'active'];
const placeKinds = ['cafe', 'restaurant'];
const benefits = ['마음 안정', '수면', '몸 이완', '활력', '기분 전환', '관계·소속감'];
const courseLengths = ['half', 'day', 'long'];
const budgets = <int?>[null, 50000, 100000, 150000];

/// 관광지 테마 칩 (서버 constants.THEMES 와 같음)
const spotThemes = ['바다', '오름', '숲', '폭포', '박물관', '체험', '카페', '시장', '역사', '아이와', '사진', '드라이브'];

/// 쉼 찾기 질문 세 묶음. 질문 글과 1~5 낱말은 사전(needs.q.* · needs.w.*)에 있습니다.
const needsGroups = [
  (key: 'needs.group_body', emoji: '🫁', questions: ['energy', 'tension', 'sleep']),
  (key: 'needs.group_mind', emoji: '🫧', questions: ['stress', 'mood', 'interest']),
  (key: 'needs.group_relation', emoji: '🤝', questions: ['social_energy', 'loneliness']),
];
