import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../map_points.dart';
import '../models/care.dart';
import '../models/spot.dart';
import '../models/wellness.dart';
import 'safe_notifier.dart';

/// 지도로 보기: 프로그램 · 숙소 · 카페/식당 · 관광지 · 상담센터를 따로 받아, 하나가 실패해도 받아 온 것은 지도에 올립니다.
class WellnessMapController extends ChangeNotifier with SafeNotifier {
  WellnessMapController(this.api);

  final ApiClient api;

  List<WellnessProgram> programs = const [];
  List<WellnessStay> stays = const [];
  List<WellnessPlace> places = const [];
  List<WellnessBeauty> beauty = const [];
  List<Spot> spots = const [];
  List<CareCenter> care = const [];

  bool loading = false;
  bool failed = false; // 하나라도 못 받아 왔으면 true → "일부만 보여요" 안내
  Set<MapKind> shown = {...defaultShown};

  Future<void> load() async {
    loading = true;
    failed = false;
    notifyListeners();
    // 실패하면 빈 목록을 돌려주고 failed 만 표시합니다.
    Future<List<T>> safe<T>(Future<List<T>> Function() fetch) async {
      try {
        return await fetch();
      } catch (_) {
        failed = true;
        return <T>[];
      }
    }

    final results = await Future.wait<List<Object>>([
      safe(() async => (await api.listWellness()).items),
      safe(() async => (await api.listStays()).items),
      safe(() async => (await api.listPlaces()).items),
      safe(() async => (await api.listSpots()).items),
      safe(() async => (await api.getCare()).centers),
      safe(() async => (await api.listBeauty()).items),
    ]);
    if (isDisposed) return;
    programs = results[0].cast();
    stays = results[1].cast();
    places = results[2].cast();
    spots = results[3].cast();
    care = results[4].cast();
    beauty = results[5].cast();
    loading = false;
    notifyListeners();
  }

  void toggle(MapKind kind) {
    shown = shown.contains(kind) ? ({...shown}..remove(kind)) : {...shown, kind};
    notifyListeners();
  }

  /// 모든 핀(이름은 [name] 으로 지금 언어에 맞춤)
  List<MapPoint> allPoints(Namer name) =>
      toMapPoints(programs: programs, stays: stays, places: places, beauty: beauty, spots: spots, care: care, name: name);
}
