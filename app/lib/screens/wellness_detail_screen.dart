import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/badges.dart';
import '../widgets/favorite_button.dart';
import '../widgets/net_image.dart';
import '../widgets/topic_header.dart';
import '../widgets/wellness_cards.dart';
import 'detail_scaffold.dart';

/// 웰니스 프로그램 상세 (웹 /wellness/[id]):
/// 큰 사진 → 분류 · 성격 · 평점 → 제목 · 프로그램 → 한눈 정보 → 소개 → 주소 · 전화 → 코스 만들기 · 지도
class WellnessDetailScreen extends StatefulWidget {
  const WellnessDetailScreen({super.key, required this.id});
  final int id;

  static Future<void> open(BuildContext context, int id) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => WellnessDetailScreen(id: id)));

  @override
  State<WellnessDetailScreen> createState() => _WellnessDetailScreenState();
}

class _WellnessDetailScreenState extends State<WellnessDetailScreen> {
  late final Loader<WellnessProgram> _program = Loader(() => AppScope.of(context).api.getWellness(widget.id))..load();

  @override
  void dispose() {
    _program.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return DetailScaffold(
      loader: _program,
      notFoundTitle: s.t('wellness.not_found'),
      notFoundHint: s.t('wellness.not_found_hint'),
      failedTitle: s.t('wellness.load_failed'),
      builder: (p) {
        final text = programText(s, p);
        final map = mapsLink(p.lat, p.lng);
        final facts = [
          (Icons.schedule, s.t('wellness.fact_duration'), s.duration(p.duration)),
          (Icons.directions_walk, s.t('wellness.fact_level'), s.label('level', p.level)),
          (Icons.account_balance_wallet_outlined, s.t('wellness.fact_price'), s.price(p.price)),
          (Icons.calendar_month_outlined, s.t('wellness.fact_seasons'), p.seasons.map((x) => s.label('season', x)).join(' · ')),
        ].where((f) => f.$3.isNotEmpty).toList(); // 실제 데이터는 소요 시간이 비어 있어 그 칸은 뺍니다
        return [
          NetImage(url: p.imageUrl, tone: toneForCategory(p.category), aspectRatio: 16 / 9, radius: AppRadius.card),
          if (p.imageCredit != null) PhotoCredit(p.imageCredit!),
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Pill('#${s.t('category.${p.category}')}'),
            ProgramTypeBadge(intensity: p.intensity, social: p.social),
            RatingText(p.rating),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(text.title, style: AppText.page(context))), FavoriteButton(kind: 'program', id: p.id, title: text.title)]),
            Text(text.sub, style: const TextStyle(fontSize: 17, color: AppColors.muted)),
          ]),
          // 한눈 정보 네 칸
          LayoutBuilder(builder: (context, box) {
            final cols = box.maxWidth >= 560 ? 4 : 2;
            final w = (box.maxWidth - 10 * (cols - 1)) / cols;
            return Wrap(spacing: 10, runSpacing: 10, children: [
              for (final (icon, name, value) in facts)
                SizedBox(
                  width: w,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Icon(icon, size: 14, color: AppColors.muted),
                          const SizedBox(width: 4),
                          Text(name, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        ]),
                        const SizedBox(height: 4),
                        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ),
            ]);
          }),
          Text(text.overview, style: const TextStyle(height: 1.6)),
          VisitInfo(sourceId: p.sourceId, address: p.address, tel: p.tel, hours: p.hours, homepage: p.homepage),
          DetailActions(map: map),
          LearningNotice(text: s.t('wellness.detail_notice')),
        ];
      },
    );
  }
}

/// 사진 출처 (오른쪽 정렬 작은 글씨)
class PhotoCredit extends StatelessWidget {
  const PhotoCredit(this.credit, {super.key});
  final String credit;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerRight,
        child: Text(I18n.of(context).t('common.photo', {'credit': credit}),
            style: const TextStyle(fontSize: 11, color: AppColors.muted)),
      );
}

/// 상세 아래 버튼: 내 컨디션으로 코스 만들기 · 구글 지도에서 보기
class DetailActions extends StatelessWidget {
  const DetailActions({super.key, this.map});
  final String? map;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final shell = AppScope.of(context).shell;
    return Wrap(spacing: 10, runSpacing: 10, children: [
      FilledButton.icon(
        onPressed: () {
          Navigator.of(context).popUntil((r) => r.isFirst);
          shell.goCourse();
        },
        icon: const Icon(Icons.auto_awesome, size: 18),
        label: Text(s.t('wellness.make_course')),
      ),
      if (map != null)
        OutlinedButton.icon(
          onPressed: () => openLink(map!),
          icon: const Icon(Icons.place_outlined, size: 18),
          label: Text(s.t('common.google_map')),
        ),
    ]);
  }
}
