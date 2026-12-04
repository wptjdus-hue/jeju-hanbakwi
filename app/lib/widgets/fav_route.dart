import 'package:flutter/material.dart';

import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../route.dart';
import '../theme.dart';

/// 내 찜으로 하루 일정 만들기 (웹 components/FavRoute.tsx): 처음 찜한 곳부터 가까운 순서로 이어 보여 줍니다. AI 없음.
class FavRoute extends StatefulWidget {
  const FavRoute({super.key, required this.items});
  final List<RouteInput> items;

  @override
  State<FavRoute> createState() => _FavRouteState();
}

class _FavRouteState extends State<FavRoute> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final located = widget.items.where((x) => x.located).length;
    final plan = _open ? planRoute(widget.items) : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Icon(Icons.route, size: 20),
                const SizedBox(width: 6),
                Expanded(child: Text(s.t('route.title'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17))),
              ]),
              const SizedBox(height: 4),
              Text(s.t('route.lead'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: located < 2 ? null : () => setState(() => _open = !_open),
                child: Text(_open ? s.t('route.hide') : s.t('route.make')),
              ),
              if (located < 2) ...[
                const SizedBox(height: 8),
                Text(s.t('route.need'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
              ],
              if (plan != null) ..._plan(s, plan),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _plan(Strings s, RoutePlan plan) {
    return [
      const SizedBox(height: 12),
      for (final stop in plan.stops) _StopTile(stop: stop),
      const SizedBox(height: 4),
      Text(s.t('route.total', {'km': '${plan.totalKm}'}), style: const TextStyle(fontWeight: FontWeight.w700)),
      if (plan.totalPrice == 0 && plan.priceUnknown > 0)
        Text(s.t('route.cost_none'), style: const TextStyle(color: AppColors.muted))
      else
        Text.rich(TextSpan(children: [
          TextSpan(text: s.t('route.cost', {'price': s.price(plan.totalPrice)})),
          if (plan.priceUnknown > 0)
            TextSpan(text: ' · ${s.t('route.cost_unknown', {'n': plan.priceUnknown})}', style: const TextStyle(color: AppColors.muted)),
        ])),
      if (plan.noCoords.isNotEmpty) ...[
        const SizedBox(height: 6),
        Text(s.t('route.no_coords', {'names': plan.noCoords.map((x) => x.title).join(', ')}),
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
      const SizedBox(height: 6),
      Text(s.t('route.note'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ];
  }
}

class _StopTile extends StatelessWidget {
  const _StopTile({required this.stop});
  final RouteStop stop;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final x = stop.input;
    final link = mapsLink(x.lat, x.lng);
    final price = x.price;
    final detail = [
      stop.order == 1 ? s.t('route.start') : s.t('route.move', {'km': '${stop.moveKm}'}),
      if (price != null) x.kind == 'stay' ? s.t('route.stay', {'price': s.price(price)}) : s.price(price),
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(radius: 12, backgroundColor: AppColors.primary, child: Text('${stop.order}', style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.w700))),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(x.title, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(detail, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ]),
        ),
        if (link != null)
          InkWell(
            onTap: () => openLink(link),
            child: Text(s.t('route.map'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
          ),
      ]),
    );
  }
}
