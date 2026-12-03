import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/spot.dart';
import '../models/wellness.dart';
import 'loader.dart';
import 'safe_notifier.dart';

/// 홈 화면의 줄들. 줄마다 따로 불러오고 따로 실패합니다 → 서버가 꺼져 있어도 표지 · 검색 · 테마는 그대로 보입니다.
/// "누구와 가나요?"(누구와든 · 혼자 · 단체)를 바꾸면 프로그램 · 숙소 · 카페/식당 세 줄이 함께 바뀝니다.
class HomeController extends ChangeNotifier with SafeNotifier {
  HomeController(this.api)
      : spots = Loader(() async => (await api.listSpots(size: _rowSize)).items.take(6).toList()),
        products = Loader(() async => (await api.listProducts()).items.take(_rowSize).toList()) {
    programs = Loader(() async => (await api.listWellness(party: party)).items.take(_rowSize).toList());
    stays = Loader(() async => (await api.listStays(party: party)).items.take(_rowSize).toList());
    places = Loader(() async => (await api.listPlaces(party: party)).items.take(_rowSize).toList());
    beauty = Loader(() async => (await api.listBeauty(party: party)).items.take(_rowSize).toList());
  }

  static const _rowSize = 8;

  final ApiClient api;
  final Loader<List<Spot>> spots;
  final Loader<List<WellnessProduct>> products; // 집에서 쓰는 제품은 누구와 가는지와 상관없이
  late final Loader<List<WellnessProgram>> programs;
  late final Loader<List<WellnessStay>> stays;
  late final Loader<List<WellnessPlace>> places;
  late final Loader<List<WellnessBeauty>> beauty;

  /// null = 누구와든, solo = 혼자, group = 단체
  String? party;

  Future<void> load() => Future.wait([spots.load(), products.load(), _loadPartyRows()]);

  Future<void> setParty(String? value) {
    party = value;
    notifyListeners();
    return _loadPartyRows();
  }

  Future<void> _loadPartyRows() => Future.wait([programs.load(), stays.load(), places.load(), beauty.load()]);

  @override
  void dispose() {
    for (final l in [spots, products, programs, stays, places, beauty]) {
      l.dispose();
    }
    super.dispose();
  }
}
