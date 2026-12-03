import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/wellness_map_controller.dart';
import '../format.dart';
import '../i18n/i18n.dart';
import '../links.dart';
import '../map_points.dart';
import '../screens/care_screen.dart';
import '../screens/spot_detail_screen.dart';
import '../screens/stay_detail_screen.dart';
import '../screens/wellness_detail_screen.dart';
import '../theme.dart';

/// 핀 색과 그림 (웹 mapPoints.ts 의 PIN_STYLE 과 같음)
({Color color, String emoji}) pinStyle(MapKind kind) => switch (kind) {
      MapKind.program => (color: AppColors.pinProgram, emoji: '🌿'),
      MapKind.stay => (color: AppColors.pinStay, emoji: '🛏️'),
      MapKind.place => (color: AppColors.pinPlace, emoji: '☕'),
      MapKind.beauty => (color: AppColors.pinBeauty, emoji: '💆'),
      MapKind.spot => (color: AppColors.pinSpot, emoji: '📍'),
      MapKind.care => (color: AppColors.pinCare, emoji: '💜'),
    };

/// 지도로 보기: 종류 칩(켜고 끄기) + 지도 + 안내. 홈(작게, '크게 보기')과 지도 화면(크게)이 함께 씁니다.
class MapExplorer extends StatelessWidget {
  const MapExplorer({super.key, required this.controller, this.height = 320, this.onOpenFull, this.showTitle = true});
  final WellnessMapController controller;
  final double height;
  final VoidCallback? onOpenFull;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // 핀 이름은 지금 언어로 (데이터 번역이 없으면 한국어)
        const kindKey = {MapKind.program: 'programs', MapKind.stay: 'stays', MapKind.place: 'places', MapKind.beauty: 'beauty', MapKind.spot: 'spots', MapKind.care: 'care'};
        final all = controller.allPoints((kind, id, title) => s.contentOf(kindKey[kind]!, id)?.title ?? title);
        final counts = countByKind(all);
        final points = filterPoints(all, controller.shown);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showTitle) ...[
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(s.t('map.title'), style: AppText.section),
                    Text(s.t('map.sub'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  ]),
                ),
                if (onOpenFull != null)
                  TextButton.icon(
                    onPressed: onOpenFull,
                    icon: const Icon(Icons.open_in_full, size: 16, color: AppColors.secondary),
                    label: Text(s.t('map.open_full'),
                        style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w700)),
                  ),
              ]),
              const SizedBox(height: 10),
            ],
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final kind in MapKind.values) _KindChip(kind: kind, count: counts[kind]!, controller: controller),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: SizedBox(
                height: height,
                child: controller.loading && all.isEmpty
                    ? ColoredBox(
                        color: AppColors.surface,
                        child: Center(child: Text(s.t('map.loading'), style: const TextStyle(color: AppColors.muted))),
                      )
                    : WellnessMap(points: points),
              ),
            ),
            const SizedBox(height: 6),
            Text('${s.t('map.hint')}${controller.failed ? ' ${s.t('map.partial')}' : ''}',
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        );
      },
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({required this.kind, required this.count, required this.controller});
  final MapKind kind;
  final int count;
  final WellnessMapController controller;

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final on = controller.shown.contains(kind);
    final style = pinStyle(kind);
    return FilterChip(
      selected: on,
      onSelected: (_) => controller.toggle(kind),
      selectedColor: style.color,
      label: Text(
        '${style.emoji} ${s.t('map.layer.${kind.name}')}  ${s.t('map.count', {'n': count})}',
        style: TextStyle(
          fontFamily: 'Pretendard',
          fontSize: 13,
          color: on ? Colors.white : AppColors.muted,
          decoration: on ? null : TextDecoration.lineThrough,
        ),
      ),
    );
  }
}

/// OpenStreetMap 지도(키 필요 없음). 핀을 누르면 이름과 바로가기가 아래에서 올라옵니다.
class WellnessMap extends StatelessWidget {
  const WellnessMap({super.key, required this.points});
  final List<MapPoint> points;

  static const _jejuCenter = LatLng(33.38, 126.55); // 제주도 가운데(한라산 부근)

  @override
  Widget build(BuildContext context) {
    // 핀이 바뀌면 전부 보이도록 범위를 맞춥니다.
    final fit = points.length > 1
        ? CameraFit.coordinates(
            coordinates: [for (final p in points) LatLng(p.lat, p.lng)],
            padding: const EdgeInsets.all(30),
            maxZoom: 12,
          )
        : null;
    return FlutterMap(
      key: ValueKey(points.map((p) => p.key).join(',')),
      options: MapOptions(
        initialCenter: points.length == 1 ? LatLng(points.first.lat, points.first.lng) : _jejuCenter,
        initialZoom: points.length == 1 ? 13 : 9.5,
        initialCameraFit: fit,
        // 마우스 휠은 화면 내리기에 쓰도록 지도 확대에서 뺍니다(웹과 같음). 두 손가락 확대 · 버튼 확대는 그대로.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate & ~InteractiveFlag.scrollWheelZoom,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // OSM 타일 서버는 앱을 알아볼 수 있는 이름을 요구합니다.
          userAgentPackageName: 'com.goldmagnet.jejuhanbakwi',
        ),
        MarkerLayer(markers: [
          for (final p in points)
            Marker(
              point: LatLng(p.lat, p.lng),
              width: 32,
              height: 32,
              child: GestureDetector(onTap: () => _showSheet(context, p), child: _Pin(kind: p.kind)),
            ),
        ]),
        // 지도 출처 표시(OSM 이용 조건). 좁은 화면에서도 넘치지 않게 작은 글씨 한 줄로 직접 그립니다.
        const Align(
          alignment: Alignment.bottomRight,
          child: ColoredBox(
            color: Color(0xCCFFFFFF),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              child: Text('© OpenStreetMap', style: TextStyle(fontSize: 10, color: AppColors.ink)),
            ),
          ),
        ),
      ],
    );
  }

  void _showSheet(BuildContext context, MapPoint p) {
    final s = I18n.of(context);
    final style = pinStyle(p.kind);
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.t('map.layer.${p.kind.name}'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: style.color)),
              const SizedBox(height: 4),
              Text(p.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  _open(context, p);
                },
                child: Text(p.kind == MapKind.place || p.kind == MapKind.beauty ? s.t('common.google_map') : s.t('map.detail')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 프로그램 · 숙소 · 관광지는 상세 화면으로, 카페 · 식당은 구글 지도로(웹과 같음).
  void _open(BuildContext context, MapPoint p) {
    switch (p.kind) {
      case MapKind.program:
        WellnessDetailScreen.open(context, p.id);
      case MapKind.stay:
        StayDetailScreen.open(context, p.id);
      case MapKind.spot:
        SpotDetailScreen.open(context, p.id);
      case MapKind.place || MapKind.beauty:
        final link = mapsLink(p.lat, p.lng);
        if (link != null) openLink(link);
      case MapKind.care:
        // 상담센터는 전화 · 안내가 모인 마음 돌봄 화면으로 (웹과 같음)
        CareScreen.open(context);
    }
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.kind});
  final MapKind kind;

  @override
  Widget build(BuildContext context) {
    final style = pinStyle(kind);
    return Container(
      decoration: BoxDecoration(
        color: style.color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 1))],
      ),
      alignment: Alignment.center,
      child: Text(style.emoji, style: const TextStyle(fontSize: 14, height: 1)),
    );
  }
}
