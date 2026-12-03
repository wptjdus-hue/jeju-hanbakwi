import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mood.dart';
import 'safe_notifier.dart';

/// 쉼 전후 기분 (웹 hooks/useMoodLog.ts 와 같은 일).
/// 쉬기 전 기분은 앱을 켜 둔 동안만, 지난 기록은 이 기기(shared_preferences)에 남깁니다.
/// 저장소를 못 쓰는 환경이어도 앱이 죽지 않게, 실패하면 켜 둔 동안만 기억합니다.
class MoodController extends ChangeNotifier with SafeNotifier {
  List<MoodRecord> log = [];
  int? before;

  /// 방금 남긴 기록 (결과 한 줄을 보여 주는 동안)
  MoodRecord? done;

  Future<void> load() async {
    try {
      log = parseMoodLog((await SharedPreferences.getInstance()).getString(moodLogKey));
    } catch (_) {}
    notifyListeners();
  }

  void setBefore(int? level) {
    before = level;
    notifyListeners();
  }

  /// 쉬고 난 뒤 기분을 고르면 기록을 남깁니다 (쉬기 전 기분이 없으면 아무것도 안 함)
  Future<void> finish(int after, {DateTime? now}) async {
    final b = before;
    if (b == null) return;
    final record = MoodRecord(at: (now ?? DateTime.now()).toIso8601String(), before: b, after: after);
    log = addMoodRecord(log, record);
    before = null;
    done = record;
    notifyListeners();
    await _save();
  }

  /// '한 번 더 기록하기'
  void again() {
    done = null;
    notifyListeners();
  }

  Future<void> clear() async {
    log = [];
    notifyListeners();
    await _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      log.isEmpty ? await prefs.remove(moodLogKey) : await prefs.setString(moodLogKey, encodeMoodLog(log));
    } catch (_) {}
  }
}
