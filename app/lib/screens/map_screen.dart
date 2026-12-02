import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../controllers/wellness_map_controller.dart';
import '../i18n/i18n.dart';
import '../widgets/state_views.dart';
import '../widgets/wellness_map.dart';
import 'filtered_list_body.dart';

/// 제주 웰니스 지도 (크게 보기, 웹 /map)
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MapScreen()));

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final WellnessMapController _map = WellnessMapController(AppScope.of(context).api)..load();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = I18n.of(context);
    final height = MediaQuery.sizeOf(context).height * 0.62;
    return PushedScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          CenteredBody(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s.t('map.page_title'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              MapExplorer(controller: _map, height: height < 380 ? 380 : height, showTitle: false),
            ]),
          ),
        ],
      ),
    );
  }
}
