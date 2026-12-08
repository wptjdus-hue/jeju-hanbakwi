import { describe, expect, it } from "vitest";
import { LANGS, translate } from "./i18n";
import { en } from "./i18n/en";
import { ja } from "./i18n/ja";
import { ko } from "./i18n/ko";
import { zh } from "./i18n/zh";

const DICTS = { ko, en, zh, ja };
import { PRIVACY_SECTIONS } from "./privacy";

// 개인정보처리방침은 구글 '앱 게시' 심사에 쓰입니다. 모든 언어에서 빈 칸 없이 보여야 합니다.
describe("개인정보처리방침", () => {
  it("받는 정보 · 쓰는 곳 · 보관 · 맡기는 곳 · 지우는 방법 순서", () => {
    expect(PRIVACY_SECTIONS).toEqual(["collect", "use", "keep", "share", "delete"]);
  });
  it("모든 언어에 제목 · 본문이 있고, 받는 정보에 이메일 · 찜 · 장바구니가 적혀 있다", () => {
    for (const { id: lang } of LANGS) {
      // 사전에 없으면 translate 가 키를 그대로 돌려주므로, 키와 달라야 진짜 문구가 있는 것
      for (const key of PRIVACY_SECTIONS) {
        for (const part of ["title", "body"]) {
          const k = `privacy.${key}.${part}`;
          expect((DICTS[lang] as Record<string, string>)[k], `${lang} ${k}`).toBeTruthy();
        }
      }
    }
    const ko = translate("ko", "privacy.collect.body");
    for (const word of ["이메일", "찜", "장바구니"]) expect(ko).toContain(word);
  });
});
