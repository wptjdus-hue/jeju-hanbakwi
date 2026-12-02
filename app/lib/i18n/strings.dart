// 번역의 중심. 웹(web/src/lib/i18n/index.ts)과 같은 규칙으로 문장을 고릅니다.
// 사전은 웹에서 뽑아 온 assets/i18n/*.json 입니다(만드는 법: tool/export_i18n.mjs).
// 위젯이 없는 순수 클래스라서 화면 없이 테스트할 수 있습니다. 화면에서는 I18n.of(context) 로 꺼내 씁니다.

/// 고를 수 있는 언어. label 은 언어 고르기 메뉴에 그 언어 글자로 보입니다.
enum Lang {
  ko('한국어'),
  en('English'),
  zh('简体中文'),
  ja('日本語');

  const Lang(this.label);
  final String label;
}

/// 데이터 한 건의 번역(프로그램 · 숙소 · 카페/식당 · 관광지 · 제품). 없는 칸은 null → 원래(한국어) 값을 씁니다.
class ContentEntry {
  final String title;
  final String? sub;
  final String? overview;
  final List<String>? extra;
  final String? note;

  const ContentEntry({required this.title, this.sub, this.overview, this.extra, this.note});

  factory ContentEntry.fromJson(Map<String, dynamic> json) => ContentEntry(
        title: json['title'] as String,
        sub: json['sub'] as String?,
        overview: json['overview'] as String?,
        extra: (json['extra'] as List?)?.cast<String>(),
        note: json['note'] as String?,
      );
}

/// 웹 사전에 없는, 앱에서만 쓰는 문구. (웹은 새로고침이 있지만 앱은 "다시 시도" 버튼이 필요합니다)
const Map<String, Map<Lang, String>> _appOnly = {
  'app.retry': {Lang.ko: '다시 시도', Lang.en: 'Try again', Lang.zh: '重试', Lang.ja: '再試行'},
};

/// 한 언어의 문장 사전 + 데이터 번역. 언어를 바꾸면 [withLang] 으로 새로 만듭니다.
class Strings {
  Strings({required this.lang, required this.dicts, required this.content});

  final Lang lang;

  /// 언어별 화면 문구 사전. 한국어(ko)가 기준이고 모든 언어가 같은 키를 가집니다.
  final Map<Lang, Map<String, String>> dicts;

  /// content[kind][id][언어 코드] — kind 는 programs · stays · places · spots · products
  final Map<String, Map<String, Map<String, ContentEntry>>> content;

  Strings withLang(Lang next) => Strings(lang: next, dicts: dicts, content: content);

  Map<String, String> get _ko => dicts[Lang.ko] ?? const {};

  /// 사전에서 문장을 찾아 {이름} 자리를 채웁니다. 그 언어에 없으면 한국어, 그것도 없으면 키를 그대로.
  String t(String key, [Map<String, Object> params = const {}]) {
    final text = dicts[lang]?[key] ?? _ko[key] ?? _appOnly[key]?[lang] ?? _appOnly[key]?[Lang.ko] ?? key;
    return text.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) {
      final name = m.group(1)!;
      return params.containsKey(name) ? '${params[name]}' : '{$name}';
    });
  }

  /// "a|b|c|d|e" 로 적어 둔 다섯 낱말을 목록으로 (슬라이더 1~5 설명)
  List<String> words(String key) => t(key).split('|');

  /// 사전에 있는 이름이면 번역, 없으면 원래 글자 (예: 계절 · 테마 · 난이도 · 효과)
  String label(String prefix, String value) {
    final key = '$prefix.$value';
    return _ko.containsKey(key) ? t(key) : value;
  }

  /// 원 단위 가격. ko 25,000원 · en ₩25,000 · 0 은 무료
  String price(num value) => value == 0 ? t('common.free') : t('common.won', {'n': groupDigits(value.round())});

  /// 데이터의 "2시간" · "1.5시간" · "1박"을 그 언어로
  String duration(String value) {
    if (value == '1박') return t('duration.overnight');
    final hours = RegExp(r'^(\d+(?:\.\d+)?)시간$').firstMatch(value);
    return hours == null ? value : t('duration.hours', {'n': hours.group(1)!});
  }

  /// 서버가 보낸 문장 코드를 이 언어로. 코드가 없거나 모르면 서버가 보낸 한국어 문장을 그대로.
  String server(String? code, String fallback, [Map<String, Object> params = const {}]) {
    if (code == null || !_ko.containsKey('msg.$code')) return fallback;
    return t('msg.$code', params);
  }

  /// 데이터 한 건의 번역. 한국어이거나 번역이 없으면 null.
  ContentEntry? contentOf(String kind, Object id) {
    if (lang == Lang.ko) return null;
    return content[kind]?['$id']?[lang.name];
  }
}

/// 세 자리마다 쉼표: 25000 → "25,000"
String groupDigits(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

/// 주소에서 "제주특별자치도 "를 뗍니다. 주소는 택시 · 지도 검색에 쓸 수 있도록 어느 언어에서나 한글로 둡니다.
String shortAddress(String address) => address.replaceFirst('제주특별자치도 ', '');

/// JSON 에서 읽은 사전 모양을 [Strings] 에 맞게 바꿉니다. (main.dart 와 테스트가 함께 씁니다)
Strings stringsFromJson({
  required Map<Lang, Map<String, dynamic>> dicts,
  required Map<String, dynamic> content,
  Lang lang = Lang.ko,
}) {
  return Strings(
    lang: lang,
    dicts: {for (final e in dicts.entries) e.key: e.value.map((k, v) => MapEntry(k, v as String))},
    content: {
      for (final kind in content.entries)
        kind.key: {
          for (final item in (kind.value as Map<String, dynamic>).entries)
            item.key: {
              for (final byLang in (item.value as Map<String, dynamic>).entries)
                byLang.key: ContentEntry.fromJson(byLang.value as Map<String, dynamic>),
            },
        },
    },
  );
}
