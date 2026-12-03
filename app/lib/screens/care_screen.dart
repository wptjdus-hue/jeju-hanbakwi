import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_scope.dart';
import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/care.dart';
import '../theme.dart';
import '../widgets/badges.dart';
import '../widgets/choice_row.dart';
import '../widgets/language_menu.dart';
import '../widgets/state_views.dart';

/// 마음 돌봄 (웹 /care): 긴급 전화 → 안내 → 제주의 공공 상담센터 → 확인한 날 · 출처.
/// 앱에서는 번호를 누르면 바로 전화 앱이 열립니다(번호만 띄우고, 거는 것은 사람이 직접).
/// 서버가 꺼져 있어도 긴급 전화만은 [fallbackHotlines] 로 먼저 보여 줍니다.
class CareScreen extends StatefulWidget {
  const CareScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CareScreen()));

  @override
  State<CareScreen> createState() => _CareScreenState();
}

class _CareScreenState extends State<CareScreen> {
  late final _care = Loader<CareInfo>(() => AppScope.of(context).api.getCare());
  String? _kind; // null = 전체

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _care.load();
    });
  }

  @override
  void dispose() {
    _care.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.t('care.title')), actions: const [LanguageMenu(), SizedBox(width: 8)]),
      body: ListenableBuilder(
        listenable: _care,
        builder: (context, _) {
          final info = _care.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              CenteredBody(
                maxWidth: 720,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.t('care.sub'), style: AppText.page(context).copyWith(fontSize: 20)),
                    const SizedBox(height: 20),
                    Text(s.t('care.hotlines_title'), style: AppText.section),
                    const SizedBox(height: 10),
                    _HotlineGrid(hotlines: info?.hotlines ?? fallbackHotlines),
                    const SizedBox(height: 16),
                    NoteBox(s.t('care.notice')),
                    const SizedBox(height: 28),
                    Text(s.t('care.centers_title'), style: AppText.section),
                    const SizedBox(height: 10),
                    ChoiceRow<String?>(
                      options: [
                        ChoiceOption(null, s.t('care.kind.all')),
                        for (final k in careKinds) ChoiceOption(k, s.t('care.kind.$k')),
                      ],
                      selected: _kind,
                      onSelected: (k) => setState(() => _kind = k),
                    ),
                    const SizedBox(height: 12),
                    if (_care.error != null)
                      ErrorView(message: errorText(s, _care.error), onRetry: _care.load)
                    else if (info == null)
                      const LoadingView()
                    else ...[
                      for (final c in filterCenters(info.centers, _kind)) _CenterCard(center: c),
                      if (filterCenters(info.centers, _kind).isEmpty)
                        EmptyView(title: s.t('care.empty'), icon: Icons.support_agent),
                      _Sources(info: info),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 긴급 전화 4개: 휴대폰은 2칸, 넓은 화면은 4칸. 119 는 빨갛게.
class _HotlineGrid extends StatelessWidget {
  const _HotlineGrid({required this.hotlines});
  final List<CareHotline> hotlines;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return GridView.count(
      crossAxisCount: wide ? 4 : 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: wide ? 1.5 : 1.35,
      children: [for (final h in hotlines) _HotlineTile(hotline: h)],
    );
  }
}

class _HotlineTile extends StatelessWidget {
  const _HotlineTile({required this.hotline});
  final CareHotline hotline;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final h = hotline;
    final urgent = h.code == 'emergency';
    // 모르는 code 면 서버가 보낸 한국어 label 을 그대로
    final label = knownHotlineCodes.contains(h.code) ? s.t('care.hotline.${h.code}') : h.label;
    return Semantics(
      button: true,
      label: s.t('care.call', {'number': h.number}),
      excludeSemantics: true,
      child: Material(
        color: urgent ? AppColors.dangerSoft : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: urgent ? AppColors.danger.withValues(alpha: 0.3) : AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: () {
            HapticFeedback.selectionClick();
            openLink(telUri(h.number));
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: urgent ? AppColors.danger : AppColors.primary,
                  child: const Icon(Icons.call, size: 18, color: Colors.white),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      child: Text(h.number, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: -0.5)),
                    ),
                    Text(
                      h.hours == null ? label : '$label · ${s.t('care.hours24')}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: AppColors.muted, height: 1.3),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CenterCard extends StatelessWidget {
  const _CenterCard({required this.center});
  final CareCenter center;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final c = center;
    final tr = s.contentOf('care', c.sourceId);
    final note = tr?.note ?? c.note;
    final map = mapsLink(c.lat, c.lng);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Pill(s.t('care.kind.${c.kind}')),
            const SizedBox(height: 8),
            Text(tr?.title ?? c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            if (note != null) ...[
              const SizedBox(height: 4),
              Text(note, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
            ],
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.place_outlined, size: 15, color: AppColors.muted),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(c.address ?? s.t('care.address_unknown'),
                      style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => openLink(telUri(c.tel)),
                  icon: const Icon(Icons.call, size: 16),
                  label: Text(c.tel, semanticsLabel: s.t('care.call', {'number': c.tel})),
                ),
                if (map != null)
                  OutlinedButton.icon(
                    onPressed: () => openLink(map),
                    icon: const Icon(Icons.map_outlined, size: 16),
                    label: Text(s.t('common.map')),
                  ),
                if (c.homepage != null)
                  OutlinedButton.icon(
                    onPressed: () => openLink(c.homepage!),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(s.t('care.homepage')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 확인한 날 · 출처: 접어 두고, 펼치면 공식 자료 주소
class _Sources extends StatelessWidget {
  const _Sources({required this.info});
  final CareInfo info;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(
          '${s.t('care.verified', {'date': info.verifiedOn})} · ${s.t('care.sources')}',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        children: [
          for (final url in info.sources)
            Align(
              alignment: Alignment.centerLeft,
              child: InkWell(
                onTap: () => openLink(url),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(url,
                      style: const TextStyle(fontSize: 12, color: AppColors.secondary, decoration: TextDecoration.underline)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
