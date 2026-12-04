import 'package:flutter/material.dart';

import '../format.dart';
import '../i18n/i18n.dart';
import '../models/spot.dart';
import '../screens/spot_detail_screen.dart';
import '../theme.dart';
import 'badges.dart';
import 'favorite_button.dart';
import 'motion.dart';
import 'net_image.dart';

/// 관광지 이름 · 한 줄 소개 · 소개를 지금 언어로 (번역이 없으면 한국어)
({String title, String oneLiner, String overview}) spotText(Strings s, Spot spot) {
  final c = s.contentOf('spots', spot.id);
  return (title: c?.title ?? spot.title, oneLiner: c?.overview ?? spot.oneLiner, overview: c?.overview ?? spot.overview);
}

/// 실내 / 실외 표시
class IndoorBadge extends StatelessWidget {
  const IndoorBadge(this.indoor, {super.key});
  final bool indoor;

  @override
  Widget build(BuildContext context) => Pill(I18n.of(context).t(indoor ? 'spot.indoor' : 'spot.outdoor'));
}

/// 관광지 카드 한 장. 홈 · 탐색에서 같이 씁니다. 누르면 상세로 갑니다.
class SpotCard extends StatelessWidget {
  const SpotCard({super.key, required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final text = spotText(s, spot);
    return LiftOnHover(
      builder: (context, hovered) => Card(
        child: Stack(children: [
          InkWell(
          onTap: () => SpotDetailScreen.open(context, spot.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ZoomOnHover(hovered: hovered, child: NetImage(url: spot.imageUrl, tone: fallbackTone(spot.themeTags))),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${s.label('spot.category', spot.category)} · ${s.label('spot.area', spot.area)}',
                            style: const TextStyle(fontSize: 12, color: AppColors.muted),
                          ),
                        ),
                        IndoorBadge(spot.indoor),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(text.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(text.oneLiner,
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
          Positioned(top: 6, right: 6, child: FavoriteButton(kind: 'spot', id: spot.id, title: text.title)),
        ]),
      ),
    );
  }
}
