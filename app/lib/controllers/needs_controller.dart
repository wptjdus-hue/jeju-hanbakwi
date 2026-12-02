import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/wellness.dart';
import 'safe_notifier.dart';

/// 나에게 필요한 쉼 찾기: 질문 8개의 답 → 서버(POST /wellness/needs) → 쉼 유형 · 혼자/함께 추천 · 제품.
/// 답변은 서버에 저장되지 않고, 이 컨트롤러도 앱을 끄면 잊습니다.
class NeedsController extends ChangeNotifier with SafeNotifier {
  NeedsController(this.api);

  final ApiClient api;

  NeedsRequest form = NeedsRequest.defaults;
  NeedsResult? result;
  Object? error;
  bool loading = false;

  int answer(String key) => form.answers[key] ?? 3;

  void setAnswer(String key, int value) {
    form = form.copyWith(answers: {...form.answers, key: value.clamp(1, 5)});
    notifyListeners();
  }

  void setSeason(String? season) {
    form = form.copyWith(season: season, clearSeason: season == null);
    notifyListeners();
  }

  Future<void> submit() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      result = await api.findNeeds(form);
    } catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  void reset() {
    form = NeedsRequest.defaults;
    result = null;
    error = null;
    notifyListeners();
  }
}
