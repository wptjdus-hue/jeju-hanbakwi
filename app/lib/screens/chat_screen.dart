import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../controllers/chat_controller.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/care.dart';
import '../models/chat.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/gyul_logo.dart';
import '../widgets/language_menu.dart';
import '../widgets/net_image.dart';
import 'care_screen.dart';
import 'stay_detail_screen.dart';
import 'wellness_detail_screen.dart';

/// 귤멍 쉼 도우미 (웹 /chat): 컨디션 · 기분을 말하면 귤멍 DB 에 있는 쉼을 최대 3개 골라 줍니다.
/// 무료 질문은 기기 · IP 마다 3번, 그다음은 내 Gemini 키를 넣어 계속 씁니다.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, this.controller});

  /// 테스트에서 가짜 저장소를 쓴 컨트롤러를 넣을 수 있게
  final ChatController? controller;

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChatScreen()));

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late final ChatController _chat = widget.controller ?? ChatController(AppScope.of(context).api);
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _chat.start();
    });
  }

  @override
  void dispose() {
    _chat.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    if (!canSendChat(text)) return;
    _input.clear();
    final lang = I18n.of(context).lang.name;
    final done = _chat.send(text, lang);
    _toBottom();
    await done;
    _toBottom();
  }

  // 새 말풍선이 생기면 맨 아래로
  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('chat.title')), actions: const [LanguageMenu(), SizedBox(width: 8)]),
      body: ListenableBuilder(
        listenable: _chat,
        builder: (context, _) {
          final usage = _chat.usage;
          final status = _chat.ownKey != null
              ? s.t('chat.own_key_on')
              : usage == null
                  ? null
                  : s.t('chat.remaining', {'n': usage.remaining, 'limit': usage.freeLimit});
          return Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  children: [
                    Text(s.t('chat.sub'), style: AppText.page(context).copyWith(fontSize: 20)),
                    if (status != null) ...[
                      const SizedBox(height: 6),
                      Text(status, key: const Key('chat-status'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                    ],
                    const SizedBox(height: 16),
                    _Bubble(isUser: false, text: s.t('chat.hello')),
                    if (_chat.messages.isEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final key in chatSuggestions)
                            ActionChip(label: Text(s.t(key)), onPressed: _chat.busy ? null : () => _send(s.t(key))),
                        ],
                      ),
                    ],
                    for (final m in _chat.messages) ...[const SizedBox(height: 14), _MessageView(message: m)],
                    if (_chat.busy) ...[
                      const SizedBox(height: 14),
                      Row(children: [
                        const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.accent)),
                        const SizedBox(width: 8),
                        Text(s.t('chat.thinking'), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                      ]),
                    ],
                    if (_chat.errorKey != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.orangeSoft, borderRadius: BorderRadius.circular(AppRadius.card)),
                        child: Text(s.t(_chat.errorKey!), style: const TextStyle(color: AppColors.accentDark, fontSize: 13)),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text(s.t('chat.disclaimer'), style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                    if (_chat.messages.isNotEmpty)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: _chat.reset,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: Text(s.t('chat.reset')),
                        ),
                      ),
                    const SizedBox(height: 8),
                    _KeyBox(
                      // 무료를 다 쓰면 저절로 펼쳐집니다 (key 를 바꿔 다시 그림)
                      key: ValueKey(needsOwnKey(_chat.errorKey)),
                      open: needsOwnKey(_chat.errorKey),
                      ownKey: _chat.ownKey,
                      onSave: _chat.saveKey,
                      onClear: _chat.clearKey,
                    ),
                  ],
                ),
              ),
              _InputBar(controller: _input, busy: _chat.busy, onSend: _send),
            ],
          );
        },
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.busy, required this.onSend});
  final TextEditingController controller;
  final bool busy;
  final ValueChanged<String> onSend;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.line))),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('chat-input'),
                controller: controller,
                minLines: 1,
                maxLines: 4,
                maxLength: chatMaxMessage,
                textInputAction: TextInputAction.send,
                onSubmitted: busy ? null : onSend,
                decoration: InputDecoration(hintText: s.t('chat.placeholder'), counterText: '', border: InputBorder.none),
              ),
            ),
            IconButton.filled(
              key: const Key('chat-send'),
              tooltip: s.t('chat.send'),
              onPressed: busy ? null : () => onSend(controller.text),
              icon: const Icon(Icons.send, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.isUser, required this.text});
  final bool isUser;
  final String text;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.8;
    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(6)),
          ),
          child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4)),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GyulLogo(size: 28),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            constraints: BoxConstraints(maxWidth: maxWidth),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.sand,
              border: Border.all(color: AppColors.line),
              borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(6), topRight: Radius.circular(18), bottomLeft: Radius.circular(18), bottomRight: Radius.circular(18)),
            ),
            child: Text(text, style: const TextStyle(fontSize: 14, height: 1.45, color: AppColors.ink)),
          ),
        ),
      ],
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final m = message;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Bubble(isUser: m.isUser, text: m.text),
        if (m.picks.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final p in m.picks) Padding(padding: const EdgeInsets.only(left: 36, bottom: 8), child: _PickCard(pick: p)),
          if (courseCategories(m.picks).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 36),
              child: TextButton.icon(
                key: const Key('chat-to-course'),
                style: TextButton.styleFrom(foregroundColor: AppColors.plum, backgroundColor: AppColors.violetSoft),
                // 맞춤 코스 탭으로: 컨디션은 보통(3), 좋아하는 쉼은 추천들의 분류
                onPressed: () {
                  AppScope.of(context).shell.goCourse(
                        hint: CourseHint(energy: 3, stress: 3, sleep: 3, prefer: courseCategories(m.picks)),
                        fromChat: true,
                      );
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text('${s.t('chat.to_course')} →'),
              ),
            ),
        ],
        if (m.hotlines.isNotEmpty) ...[
          const SizedBox(height: 10),
          for (final h in m.hotlines)
            Padding(
              padding: const EdgeInsets.only(left: 36, bottom: 6),
              child: Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.card), side: const BorderSide(color: AppColors.line)),
                child: ListTile(
                  leading: const Icon(Icons.call, color: AppColors.primary),
                  title: Text(h.number, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
                  subtitle: Text(knownHotlineCodes.contains(h.code) ? s.t('care.hotline.${h.code}') : h.label),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    openLink(telUri(h.number));
                  },
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 28),
            child: TextButton.icon(
              onPressed: () => CareScreen.open(context),
              icon: const Icon(Icons.volunteer_activism_outlined, size: 18),
              label: Text(s.t('chat.crisis_more')),
            ),
          ),
        ],
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({required this.pick});
  final ChatPick pick;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final p = pick;
    final title = s.contentOf(chatPickContent[p.kind] ?? '', p.sourceId)?.title ?? p.title;
    void open() {
      if (p.kind == 'program') {
        WellnessDetailScreen.open(context, p.id);
      } else if (p.kind == 'stay') {
        StayDetailScreen.open(context, p.id);
      } else {
        openLink(p.mapUrl);
      }
    }

    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card), side: const BorderSide(color: AppColors.line)),
      child: InkWell(
        onTap: open,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 96, child: NetImage(url: p.imageUrl, aspectRatio: 1)),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                    if (p.reason.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(p.reason, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      p.opensInApp ? s.t('chat.open') : s.t('chat.map'),
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyBox extends StatefulWidget {
  const _KeyBox({super.key, required this.open, required this.ownKey, required this.onSave, required this.onClear});
  final bool open;
  final String? ownKey;
  final ValueChanged<String> onSave;
  final VoidCallback onClear;

  @override
  State<_KeyBox> createState() => _KeyBoxState();
}

class _KeyBoxState extends State<_KeyBox> {
  final _field = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _save() {
    if (!looksLikeKey(_field.text)) return setState(() => _invalid = true);
    setState(() => _invalid = false);
    widget.onSave(_field.text);
    _field.clear();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: widget.open,
          leading: const Icon(Icons.key_outlined, color: AppColors.accent),
          title: Text(s.t('chat.key.title'), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.t('app.chat.key_desc'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            TextButton.icon(
              onPressed: () => openLink('https://aistudio.google.com/apikey'),
              icon: const Icon(Icons.open_in_new, size: 16),
              label: Text(s.t('chat.key.get')),
            ),
            if (widget.ownKey != null)
              Row(
                children: [
                  Expanded(child: Text(s.t('chat.key.saved', {'key': maskKey(widget.ownKey!)}), style: const TextStyle(fontSize: 12))),
                  OutlinedButton(onPressed: widget.onClear, child: Text(s.t('chat.key.clear'))),
                ],
              )
            else ...[
              TextField(
                key: const Key('chat-key'),
                controller: _field,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  hintText: s.t('chat.key.placeholder'),
                  errorText: _invalid ? s.t('chat.key.invalid') : null,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(key: const Key('chat-key-save'), onPressed: _save, child: Text(s.t('chat.key.save'))),
            ],
          ],
        ),
      ),
    );
  }
}
