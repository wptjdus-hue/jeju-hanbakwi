// 홈 표지 배경이 저절로 천천히 바뀌는 순서 (화면 없이 테스트합니다).
// 제주와 힐링이 바로 떠오르는 세 장면: 바다(협재 · 비양도) → 숲(한라산 어리목) → 새벽(성산일출봉).
import type { WellnessCategoryId } from "./wellness";

/** 저절로 돌아가는 장면 (표지의 분위기 id. tea = 새벽빛 성산일출봉) */
export const HERO_SCENES: WellnessCategoryId[] = ["sea", "forest", "tea"];

/** 한 장면을 보여 주는 시간 · 다음 장면으로 겹쳐 바뀌는 시간 (밀리초) */
export const SCENE_MS = 8000;
export const FADE_MS = 2500;

/** 다음 장면. 지금 장면이 목록에 없으면(예: 오름을 골랐을 때) 첫 장면부터 */
export function nextScene(current: WellnessCategoryId, scenes: WellnessCategoryId[] = HERO_SCENES): WellnessCategoryId {
  const i = scenes.indexOf(current);
  return scenes[(i + 1) % scenes.length] ?? scenes[0];
}
