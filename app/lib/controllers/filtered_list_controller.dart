import '../models/spot.dart';
import 'loader.dart';

/// 칩으로 거르는 목록 화면(웰니스 프로그램 · 숙소 · 카페/식당 · 제품)이 함께 쓰는 컨트롤러.
/// 고른 값([filters])이 바뀌면 그 조건으로 서버에 다시 묻습니다. 웹의 ?category=&party= 쿼리와 같은 역할입니다.
class FilteredListController<T> extends Loader<PageList<T>> {
  FilteredListController(this._fetchWith, {Map<String, String?> initial = const {}})
      : filters = Map.of(initial),
        super(() => throw StateError('load 전에 불렸어요'));

  final Future<PageList<T>> Function(Map<String, String?> filters) _fetchWith;
  final Map<String, String?> filters;

  String? operator [](String key) => filters[key];

  /// 처음 불러오기 (또는 다시 시도)
  Future<void> reload() => load(() => _fetchWith(Map.of(filters)));

  /// 칩 하나를 바꾸고 다시 불러옵니다. null 은 "전체".
  Future<void> setFilter(String key, String? value) {
    filters[key] = value;
    return reload();
  }
}
