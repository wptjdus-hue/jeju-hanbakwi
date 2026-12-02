import '../api/api_client.dart';
import '../format.dart';
import '../i18n/strings.dart';
import '../models/spot.dart';
import 'loader.dart';

/// 탐색: 서버(GET /spots)에서 관광지를 한 번 받아 두고, 검색어 · 테마로 화면 안에서 거릅니다.
/// (서버의 /spots 는 쪽 나눔만 하고 검색 조건은 받지 않습니다. 관광지가 12곳이라 받아서 거르는 편이 단순합니다)
class ExploreController extends Loader<List<Spot>> {
  ExploreController(ApiClient api) : super(() async => (await api.listSpots(size: 50)).items);

  String q = '';
  String theme = '';

  void setQuery(String value) {
    q = value.trim();
    notifyListeners();
  }

  /// 같은 테마를 다시 누르면 풀립니다(빈 글자).
  void setTheme(String value) {
    theme = value;
    notifyListeners();
  }

  /// 지금 조건에 맞는 관광지. 지금 언어의 이름 · 소개로도 찾습니다.
  List<Spot> visible(Strings strings) => filterSpots(data ?? const [], q: q, theme: theme, strings: strings);
}
