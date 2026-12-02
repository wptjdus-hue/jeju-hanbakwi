import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/loader.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../models/spot.dart';
import '../theme.dart';
import '../widgets/badges.dart';
import '../widgets/net_image.dart';
import '../widgets/spot_card.dart';
import 'detail_scaffold.dart';

/// 관광지 상세: 큰 사진 → 분류 · 지역 · 실내/실외 → 제목 → 한 줄 소개 → 태그 → 소개 글 → 주소 (웹 /spots/[id])
class SpotDetailScreen extends StatefulWidget {
  const SpotDetailScreen({super.key, required this.id});
  final int id;

  /// 어디서든 이 함수로 상세 화면을 엽니다.
  static Future<void> open(BuildContext context, int id) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => SpotDetailScreen(id: id)));

  @override
  State<SpotDetailScreen> createState() => _SpotDetailScreenState();
}

class _SpotDetailScreenState extends State<SpotDetailScreen> {
  late final Loader<Spot> _spot = Loader(() => AppScope.of(context).api.getSpot(widget.id))..load();

  @override
  void dispose() {
    _spot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return DetailScaffold(
      loader: _spot,
      notFoundTitle: s.t('spot.not_found'),
      notFoundHint: s.t('spot.not_found_hint'),
      failedTitle: s.t('spot.not_found'),
      builder: (spot) {
        final text = spotText(s, spot);
        final shell = AppScope.of(context).shell;
        return [
          NetImage(url: spot.imageUrl, tone: fallbackTone(spot.themeTags), aspectRatio: 16 / 9, radius: AppRadius.card),
          // 공개 라이선스(CC BY 등) 사진은 저작자 · 라이선스를 보여 줘야 쓸 수 있습니다. 원본 쪽으로 가는 링크도 함께 (웹과 같음)
          if (spot.imageCredit != null)
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: spot.imageSourceUrl == null ? null : () => openLink(spot.imageSourceUrl!),
                child: Text(s.t('common.photo', {'credit': spot.imageCredit!}),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                      decoration: spot.imageSourceUrl == null ? null : TextDecoration.underline,
                    )),
              ),
            ),
          Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('${s.label('spot.category', spot.category)} · ${s.label('spot.area', spot.area)}',
                style: const TextStyle(color: AppColors.muted)),
            IndoorBadge(spot.indoor),
          ]),
          Text(text.title, style: AppText.page(context)),
          Text(text.oneLiner, style: const TextStyle(fontSize: 17, color: AppColors.muted)),
          if (spot.themeTags.isNotEmpty)
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final tag in spot.themeTags)
                // 태그를 누르면 그 테마로 탐색합니다.
                InkWell(
                  onTap: () {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    shell.goExplore(theme: tag);
                  },
                  child: Pill('#${s.label('theme', tag)}'),
                ),
            ]),
          Text(text.overview, style: const TextStyle(height: 1.6)),
          if (spot.address.isNotEmpty) IconLine(icon: Icons.place_outlined, text: spot.address),
        ];
      },
    );
  }
}
