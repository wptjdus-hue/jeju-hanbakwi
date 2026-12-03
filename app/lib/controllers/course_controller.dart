import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../format.dart';
import '../models/wellness.dart';
import 'safe_notifier.dart';

/// 나만의 웰니스 코스: ① 컨디션 ② 좋아하는 쉼 → 서버(POST /wellness/course)가 짠 코스.
class CourseController extends ChangeNotifier with SafeNotifier {
  CourseController(this.api);

  final ApiClient api;

  CourseRequest form = const CourseRequest();
  Course? course;
  Object? error;
  bool loading = false;

  /// '쉼 찾기' 결과로 채워 시작했는지 (화면 위에 안내를 보여 줍니다)
  bool fromNeeds = false;

  /// 쉼 도우미(챗봇) 추천에서 왔는지 (안내 문구만 다름)
  bool fromChat = false;

  /// 공식 출처 주소. 서버가 꺼져 있으면 null 이고, 폼은 그대로 쓸 수 있습니다.
  String? official;

  Future<void> loadMeta() async {
    try {
      official = (await api.getWellnessMeta()).official;
      notifyListeners();
    } catch (_) {
      // 공식 링크 한 줄이 빠질 뿐이라 조용히 넘어갑니다.
    }
  }

  /// '쉼 찾기' 결과에서 넘어올 때: 컨디션과 좋아하는 분류를 미리 채웁니다.
  void startFrom(CourseHint hint, {bool fromChat = false}) {
    form = CourseRequest.fromHint(hint);
    fromNeeds = true;
    this.fromChat = fromChat;
    course = null;
    error = null;
    notifyListeners();
  }

  void update(CourseRequest next) {
    form = next;
    notifyListeners();
  }

  void toggle(String category, {required bool prefer}) => update(toggleCategory(form, prefer: prefer, id: category));

  Future<void> submit() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      course = await api.makeCourse(form);
    } catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  void reset() {
    form = const CourseRequest();
    course = null;
    error = null;
    fromNeeds = false;
    notifyListeners();
  }
}
