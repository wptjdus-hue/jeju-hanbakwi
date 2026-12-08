// 귤멍 모드의 계산 (화면 없이 테스트합니다).

/** 귤 껍질 조각 수 */
export const PEEL_PIECES = 8;

/** 다 깐 뒤 보여 줄 한 줄 (사전의 rest.msg.1 ~ rest.msg.6) */
export const REST_MESSAGES = ["rest.msg.1", "rest.msg.2", "rest.msg.3", "rest.msg.4", "rest.msg.5", "rest.msg.6"] as const;

/** n 번째로 다 깠을 때의 문장 키 (계속 돌아가며) */
export function pickMessage(round: number) {
  const i = ((round % REST_MESSAGES.length) + REST_MESSAGES.length) % REST_MESSAGES.length;
  return REST_MESSAGES[i];
}

/** 아직 안 깐 조각 중 가장 앞 번호. 다 깠으면 -1 (키보드 '한 조각 까기' 버튼용) */
export function nextPiece(peeled: boolean[]): number {
  return peeled.findIndex((p) => !p);
}

/** 귤 까기 단계: 껍질 까기 → 알맹이 떼기(껍질과 같은 8조각) → 다 뗌(한 줄 문장). 앱 rest.dart 의 peelStage 와 같음 */
export type PeelStage = "peel" | "segments" | "done";

export function peelStage(peeled: boolean[], taken: boolean[]): PeelStage {
  if (peeled.includes(false)) return "peel";
  if (taken.includes(false)) return "segments";
  return "done";
}

/** 초 → "m:ss" */
export function formatTime(seconds: number): string {
  const s = Math.max(0, Math.ceil(seconds));
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
}

/** 숨 고르기 박자: 10초 한 번에 4초 들이쉬고 6초 내쉬기 (globals.css 의 .breathe 와 같은 박자) */
export const BREATH_CYCLE = 10;
export const BREATH_IN = 4;

export function breathPhase(elapsedSeconds: number): "in" | "out" {
  const t = ((elapsedSeconds % BREATH_CYCLE) + BREATH_CYCLE) % BREATH_CYCLE;
  return t < BREATH_IN ? "in" : "out";
}

/** 타이머에서 고를 수 있는 길이(분) */
export const BREATH_MINUTES = [1, 3, 5] as const;
