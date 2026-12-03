// 쉼 전후 기분 기록 — 화면 없이 테스트할 수 있는 계산만 모았습니다.
// 기록은 이 기기(localStorage)에만 두고 서버로 보내지 않습니다. (앱: app/lib/mood.dart 와 같은 규칙)

/** 기분 1~5 의 얼굴. 이름은 사전의 mood.level.1 ~ mood.level.5 */
export const MOOD_FACES = ["😣", "😔", "😐", "🙂", "😊"] as const;
export const MOOD_LEVELS = [1, 2, 3, 4, 5] as const;
export type MoodLevel = (typeof MOOD_LEVELS)[number];

/** 한 번 쉰 기록: 언제(ISO 시각) · 쉬기 전 · 쉬고 난 뒤 */
export type MoodRecord = { at: string; before: MoodLevel; after: MoodLevel };

/** 기억하는 최대 개수 (오래된 것부터 지움) */
export const MAX_RECORDS = 30;
/** 그래프에 보이는 최근 개수 */
export const CHART_RECORDS = 7;

export const MOOD_LOG_KEY = "gyulmeong.mood.log";

export function faceOf(level: number): string {
  return MOOD_FACES[Math.min(5, Math.max(1, Math.round(level))) - 1];
}

function isLevel(v: unknown): v is MoodLevel {
  return typeof v === "number" && Number.isInteger(v) && v >= 1 && v <= 5;
}

/** 저장된 글을 기록 목록으로. 모양이 틀린 것은 버리고, 아예 깨졌으면 빈 목록 */
export function parseLog(raw: string | null): MoodRecord[] {
  if (!raw) return [];
  try {
    const data = JSON.parse(raw);
    if (!Array.isArray(data)) return [];
    return data.filter(
      (r): r is MoodRecord => r && typeof r.at === "string" && isLevel(r.before) && isLevel(r.after),
    );
  } catch {
    return [];
  }
}

/** 새 기록을 뒤에 붙이고, 30개를 넘으면 오래된 것부터 버립니다 */
export function addRecord(log: MoodRecord[], record: MoodRecord): MoodRecord[] {
  return [...log, record].slice(-MAX_RECORDS);
}

/** 그래프용 최근 7개 */
export function recent(log: MoodRecord[]): MoodRecord[] {
  return log.slice(-CHART_RECORDS);
}

/** 몇 번 쉬었고, 평균 얼마나 가벼워졌는지(쉬고 난 뒤 - 쉬기 전, 소수 한 자리) */
export function summary(log: MoodRecord[]): { count: number; avgLift: number } {
  if (log.length === 0) return { count: 0, avgLift: 0 };
  const total = log.reduce((sum, r) => sum + (r.after - r.before), 0);
  return { count: log.length, avgLift: Math.round((total / log.length) * 10) / 10 };
}

/** 이번 쉼의 결과 문장 키: 나아졌으면 up, 그대로면 same, 무거워졌으면 down(마음 돌봄 안내) */
export function liftKey(before: MoodLevel, after: MoodLevel) {
  if (after > before) return "mood.result.up" as const;
  if (after === before) return "mood.result.same" as const;
  return "mood.result.down" as const;
}

/** 그래프 아래 날짜: "12/3" (그 기기의 시간대) */
export function shortDate(iso: string): string {
  const d = new Date(iso);
  return Number.isNaN(d.getTime()) ? "" : `${d.getMonth() + 1}/${d.getDate()}`;
}
