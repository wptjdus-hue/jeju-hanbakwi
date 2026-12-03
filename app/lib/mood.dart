// 쉼 전후 기분 기록 — 화면 없이 테스트할 계산. 웹 web/src/lib/mood.ts 와 같은 규칙입니다.
// 기록은 이 기기에만 두고 서버로 보내지 않습니다.
import 'dart:convert';

/// 기분 1~5 의 얼굴. 이름은 사전의 mood.level.1 ~ mood.level.5
const moodFaces = ['😣', '😔', '😐', '🙂', '😊'];
const moodLevels = [1, 2, 3, 4, 5];

/// 기억하는 최대 개수 (오래된 것부터 지움) · 그래프에 보이는 최근 개수
const maxMoodRecords = 30;
const chartMoodRecords = 7;

const moodLogKey = 'gyulmeong.mood.log'; // 웹 localStorage 와 같은 이름

class MoodRecord {
  final String at; // ISO 시각
  final int before;
  final int after;

  const MoodRecord({required this.at, required this.before, required this.after});

  Map<String, Object> toJson() => {'at': at, 'before': before, 'after': after};

  int get lift => after - before;
}

String faceOf(int level) => moodFaces[level.clamp(1, 5) - 1];

bool _isLevel(Object? v) => v is int && v >= 1 && v <= 5;

/// 저장된 글을 기록 목록으로. 모양이 틀린 것은 버리고, 아예 깨졌으면 빈 목록
List<MoodRecord> parseMoodLog(String? raw) {
  if (raw == null || raw.isEmpty) return [];
  try {
    final data = jsonDecode(raw);
    if (data is! List) return [];
    return [
      for (final r in data)
        if (r is Map && r['at'] is String && _isLevel(r['before']) && _isLevel(r['after']))
          MoodRecord(at: r['at'] as String, before: r['before'] as int, after: r['after'] as int),
    ];
  } catch (_) {
    return [];
  }
}

String encodeMoodLog(List<MoodRecord> log) => jsonEncode([for (final r in log) r.toJson()]);

/// 새 기록을 뒤에 붙이고, 30개를 넘으면 오래된 것부터 버립니다
List<MoodRecord> addMoodRecord(List<MoodRecord> log, MoodRecord record) {
  final next = [...log, record];
  return next.length > maxMoodRecords ? next.sublist(next.length - maxMoodRecords) : next;
}

/// 그래프용 최근 7개
List<MoodRecord> recentMoods(List<MoodRecord> log) =>
    log.length > chartMoodRecords ? log.sublist(log.length - chartMoodRecords) : log;

/// 몇 번 쉬었고, 평균 얼마나 가벼워졌는지(소수 한 자리)
({int count, double avgLift}) moodSummary(List<MoodRecord> log) {
  if (log.isEmpty) return (count: 0, avgLift: 0);
  final total = log.fold<int>(0, (sum, r) => sum + r.lift);
  return (count: log.length, avgLift: (total / log.length * 10).round() / 10);
}

/// 이번 쉼의 결과 문장 키: 나아짐 · 그대로 · 무거워짐(마음 돌봄 안내)
String liftKey(int before, int after) {
  if (after > before) return 'mood.result.up';
  if (after == before) return 'mood.result.same';
  return 'mood.result.down';
}

/// 그래프 아래 날짜 "12/3" (그 기기의 시간대)
String shortDate(String iso) {
  final d = DateTime.tryParse(iso)?.toLocal();
  return d == null ? '' : '${d.month}/${d.day}';
}

/// 평균이 정수면 "3", 아니면 "1.3" 처럼 (앞에 + 를 붙여 보여 줌)
String formatLift(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);
