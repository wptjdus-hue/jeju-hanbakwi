// 귤멍 쉼 도우미(챗봇) — 서버 응답 모양(docs/api.md POST /chat)과 화면 없이 테스트할 계산.
// 웹의 web/src/lib/chat.ts 와 같은 규칙입니다.

import 'care.dart';

// 서버 규칙과 같은 값
const chatMaxMessage = 500;
const chatMaxHistory = 6;
const chatMaxTurnText = 600;

/// 질문 예시 칩 (사전 키)
const chatSuggestions = ['chat.suggest.tired', 'chat.suggest.friends', 'chat.suggest.budget', 'chat.suggest.rain'];

/// 추천 종류 → 번역 데이터 종류 (Strings.contentOf)
const chatPickContent = {'program': 'programs', 'stay': 'stays', 'place': 'places', 'beauty': 'beauty'};

class ChatPick {
  final String kind; // program · stay · place · beauty
  final int id;
  final String sourceId;
  final String title;
  final String? category; // 웰니스 분류 (forest · sea ...)
  final String reason;
  final String? imageUrl;
  final double? lat;
  final double? lng;

  const ChatPick({
    required this.kind,
    required this.id,
    required this.sourceId,
    required this.title,
    this.category,
    this.reason = '',
    this.imageUrl,
    this.lat,
    this.lng,
  });

  factory ChatPick.fromJson(Map<String, dynamic> json) => ChatPick(
        kind: json['kind'] as String,
        id: (json['id'] as num).toInt(),
        sourceId: json['source_id'] as String? ?? '',
        title: json['title'] as String,
        category: json['category'] as String?,
        reason: json['reason'] as String? ?? '',
        imageUrl: json['image_url'] as String?,
        lat: (json['lat'] as num?)?.toDouble(),
        lng: (json['lng'] as num?)?.toDouble(),
      );

  /// 프로그램 · 숙소는 앱 안의 상세 화면, 카페 · 뷰티는 지도
  bool get opensInApp => kind == 'program' || kind == 'stay';

  String get mapUrl {
    final query = lat != null && lng != null ? '$lat,$lng' : Uri.encodeComponent(title);
    return 'https://www.google.com/maps/search/?api=1&query=$query';
  }
}

class ChatUsage {
  final int freeLimit;
  final int used;
  final int remaining;
  final bool ownKey;

  const ChatUsage({required this.freeLimit, required this.used, required this.remaining, this.ownKey = false});

  factory ChatUsage.fromJson(Map<String, dynamic> json) => ChatUsage(
        freeLimit: (json['free_limit'] as num).toInt(),
        used: (json['used'] as num).toInt(),
        remaining: (json['remaining'] as num).toInt(),
        ownKey: json['own_key'] as bool? ?? false,
      );

  /// 무료를 다 썼다는 429 를 받았을 때
  ChatUsage exhausted() => ChatUsage(freeLimit: freeLimit, used: freeLimit, remaining: 0, ownKey: ownKey);
}

class ChatReply {
  final String answer;
  final List<ChatPick> picks;
  final List<CareHotline> hotlines;
  final String source; // ai · care
  final ChatUsage? usage;

  const ChatReply({required this.answer, this.picks = const [], this.hotlines = const [], this.source = 'ai', this.usage});

  factory ChatReply.fromJson(Map<String, dynamic> json) => ChatReply(
        answer: json['answer'] as String? ?? '',
        picks: [for (final p in (json['picks'] as List? ?? const [])) ChatPick.fromJson(p as Map<String, dynamic>)],
        hotlines: [for (final h in (json['hotlines'] as List? ?? const [])) CareHotline.fromJson(h as Map<String, dynamic>)],
        source: json['source'] as String? ?? 'ai',
        usage: json['usage'] == null ? null : ChatUsage.fromJson(json['usage'] as Map<String, dynamic>),
      );
}

/// 화면의 한 말풍선. 도우미 답이면 추천 · 상담 전화도 함께 가집니다.
class ChatMessage {
  final String role; // user · assistant
  final String text;
  final List<ChatPick> picks;
  final List<CareHotline> hotlines;

  const ChatMessage(this.role, this.text, {this.picks = const [], this.hotlines = const []});

  bool get isUser => role == 'user';
}

/// 서버로 보낼 이전 대화: 최근 6개, 각 600자까지 (추천은 빼고 role · text 만)
List<Map<String, String>> toHistory(List<ChatMessage> messages) {
  final recent = messages.length > chatMaxHistory ? messages.sublist(messages.length - chatMaxHistory) : messages;
  return [
    for (final m in recent)
      {'role': m.role, 'text': m.text.length > chatMaxTurnText ? m.text.substring(0, chatMaxTurnText) : m.text},
  ];
}

/// '이대로 하루 코스 만들기': 추천들의 분류를 겹치지 않게 모읍니다. 비어 있으면 버튼을 숨김 (웹 courseHref 와 같음)
List<String> courseCategories(List<ChatPick> picks) => [
      ...{for (final p in picks) if (p.category != null && p.category!.isNotEmpty) p.category!},
    ];

/// 보낼 수 있는 질문인지 (빈칸 · 너무 긴 글은 안 됨)
bool canSendChat(String text) {
  final t = text.trim();
  return t.isNotEmpty && t.length <= chatMaxMessage;
}

/// 본인 키 모양만 가볍게 확인 (진짜 맞는지는 Gemini 가 판단 → 400 bad_key)
bool looksLikeKey(String key) => RegExp(r'^[A-Za-z0-9_.-]{20,200}$').hasMatch(key.trim());

/// 화면에 보일 때 키는 앞 4자 · 뒤 4자만
String maskKey(String key) => key.length <= 8 ? '••••' : '${key.substring(0, 4)}••••${key.substring(key.length - 4)}';

/// 서버 오류(상태 번호 · code) → 화면 문구 사전 키. 서버에 닿지 못했으면 statusCode 는 null.
String chatErrorKey(int? statusCode, String? code) {
  if (statusCode == null) return 'chat.error.connect';
  switch (code) {
    case 'free_limit':
      return 'chat.error.free_limit';
    case 'too_fast':
      return 'chat.error.too_fast';
    case 'bad_key':
      return 'chat.error.bad_key';
    case 'no_server_key':
    case 'server_key_error':
      return 'chat.error.no_server_key';
    default:
      return 'chat.error.ai';
  }
}

/// 이 오류가 나면 '내 키' 상자를 펼쳐 보여 줍니다
bool needsOwnKey(String? errorKey) =>
    errorKey == 'chat.error.free_limit' || errorKey == 'chat.error.no_server_key' || errorKey == 'chat.error.bad_key';
