import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../models/wellness.dart';
import '../theme.dart';
import '../widgets/badges.dart';
import '../widgets/favorite_button.dart';
import '../widgets/card_layouts.dart';
import '../widgets/net_image.dart';
import '../widgets/topic_header.dart';
import '../widgets/wellness_cards.dart';
import 'detail_scaffold.dart';
import 'wellness_detail_screen.dart';

/// 웰니스 숙소 상세 (웹 /stays/[id]):
/// 사진 → 종류 · 분류 · 혼자/단체 · 평점 → 이름 · 1박 가격 → 소개 → 편의시설 → 주소 · 전화 → 버튼 → 함께 운영하는 프로그램
class StayDetailScreen extends StatefulWidget {
  const StayDetailScreen({super.key, required this.id});
  final int id;

  static Future<void> open(BuildContext context, int id) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => StayDetailScreen(id: id)));

  @override
  State<StayDetailScreen> createState() => _StayDetailScreenState();
}

class _StayDetailScreenState extends State<StayDetailScreen> {
  late final Loader<WellnessStay> _stay = Loader(() => AppScope.of(context).api.getStay(widget.id))..load();

  @override
  void dispose() {
    _stay.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return DetailScaffold(
      loader: _stay,
      notFoundTitle: s.t('stays.not_found'),
      notFoundHint: s.t('stays.not_found_hint'),
      failedTitle: s.t('stays.load_failed'),
      builder: (st) {
        final text = stayText(s, st);
        return [
          NetImage(url: st.imageUrl, tone: toneForCategory(st.category), aspectRatio: 16 / 9, radius: AppRadius.card),
          if (st.imageCredit != null) PhotoCredit(st.imageCredit!),
          Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Pill(text.type, icon: Icons.bed_outlined, color: AppColors.amberDeep, background: AppColors.amberSoft),
            Pill('#${s.t('category.${st.category}')}'),
            PartyBadge(st.party),
            RatingText(st.rating),
          ]),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(text.title, style: AppText.page(context))), FavoriteButton(kind: 'stay', id: st.id, title: text.title)]),
          Text.rich(TextSpan(children: [
            TextSpan(text: s.price(st.pricePerNight), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            if (st.pricePerNight != null)
              TextSpan(text: ' ${s.t('common.per_night')}', style: const TextStyle(color: AppColors.muted)),
          ])),
          Text(text.overview, style: const TextStyle(height: 1.6)),
          if (text.amenities.isNotEmpty)
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final a in text.amenities)
                Pill(a, icon: Icons.check, color: AppColors.ink, background: AppColors.surface),
            ]),
          VisitInfo(sourceId: st.sourceId, address: st.address, tel: st.tel, hours: st.hours, homepage: st.homepage),
          DetailActions(map: mapsLink(st.lat, st.lng)),
          Text(s.t('stays.programs_title'), style: AppText.section),
          if (st.programs.isEmpty)
            Text(s.t('stays.no_programs'), style: const TextStyle(color: AppColors.muted))
          else
            CardGrid(children: [for (final p in st.programs) WellnessCard(program: p)]),
          LearningNotice(text: s.t('stays.detail_notice')),
        ];
      },
    );
  }
}
