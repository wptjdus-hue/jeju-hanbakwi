import 'package:flutter/foundation.dart';

import 'safe_notifier.dart';

/// 서버에서 한 가지를 불러오는 상태: 불러오는 중 · 결과 · 오류.
/// 웹의 `useEffect + alive` 처럼, 조건을 빨리 바꿨을 때 늦게 온 옛 응답은 버립니다.
class Loader<T> extends ChangeNotifier with SafeNotifier {
  Loader(this._fetch);

  Future<T> Function() _fetch;

  T? data;
  Object? error;
  bool loading = false;
  int _request = 0; // 몇 번째 요청인지. 마지막 요청의 응답만 받아들입니다.

  /// 불러오기. [fetch] 를 주면 앞으로는 그 방법으로 불러옵니다(필터를 바꿀 때).
  Future<void> load([Future<T> Function()? fetch]) async {
    if (fetch != null) _fetch = fetch;
    final mine = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _fetch();
      if (mine != _request || isDisposed) return;
      data = result;
    } catch (e) {
      if (mine != _request || isDisposed) return;
      error = e;
      data = null;
    }
    loading = false;
    notifyListeners();
  }
}
