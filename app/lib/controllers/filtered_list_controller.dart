import '../models/spot.dart';
import 'loader.dart';

/// 칩으로 거르는 목록 화면(웰니스 프로그램 · 숙소 · 카페/식당 · 제품)이 함께 쓰는 컨트롤러.
/// 고른 값([filters])이 바뀌면 그 조건으로 서버에 다시 묻습니다. 웹의 ?category=&party= 쿼리와 같은 역할입니다.
///
/// [fetchMore] 를 주면 커서 페이지네이션 '더 보기'를 씁니다 (지금은 제품 목록): 마지막 응답의 nextCursor 다음부터 이어 받기.
class FilteredListController<T> extends Loader<PageList<T>> {
  FilteredListController(this._fetchWith, {Map<String, String?> initial = const {}, this.fetchMore})
      : filters = Map.of(initial),
        super(() => throw StateError('load 전에 불렸어요'));

  final Future<PageList<T>> Function(Map<String, String?> filters) _fetchWith;
  final Future<PageList<T>> Function(Map<String, String?> filters, int cursor)? fetchMore;
  final Map<String, String?> filters;

  bool loadingMore = false;
  Object? moreError;
  int _generation = 0; // 처음부터 다시 불러올 때마다 1씩. 그 전에 시작한 '더 보기' 응답은 버립니다.

  String? operator [](String key) => filters[key];

  bool get canLoadMore => fetchMore != null && data?.nextCursor != null;

  /// 처음 불러오기 (또는 다시 시도)
  Future<void> reload() {
    _generation++;
    loadingMore = false;
    moreError = null;
    return load(() => _fetchWith(Map.of(filters)));
  }

  /// '더 보기': 받은 목록 뒤에 다음 쪽을 잇습니다. 이미 받는 중이거나 마지막 쪽이면 아무것도 안 합니다.
  Future<void> loadMore() async {
    final current = data;
    if (!canLoadMore || loadingMore || current == null) return;
    final mine = _generation;
    loadingMore = true;
    moreError = null;
    notifyListeners();
    try {
      final more = await fetchMore!(Map.of(filters), current.nextCursor!);
      if (mine != _generation || isDisposed) return;
      data = current.appended(more);
    } catch (e) {
      if (mine != _generation || isDisposed) return;
      moreError = e;
    }
    loadingMore = false;
    notifyListeners();
  }

  /// 칩 하나를 바꾸고 다시 불러옵니다. null 은 "전체".
  Future<void> setFilter(String key, String? value) {
    filters[key] = value;
    return reload();
  }
}
