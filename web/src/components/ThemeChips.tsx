"use client";

// 테마 칩 가로 스크롤. selected 가 있으면 그 칩이 주황색으로 표시됩니다.
// 값(주소의 ?theme=)은 한국어 그대로 두고, 보이는 이름만 지금 언어로 바꿉니다.
import { useI18n } from "./I18nProvider";
import { chip } from "./ui";

type Props = { themes: string[]; selected?: string; onSelect: (theme: string) => void };

export function ThemeChips({ themes, selected, onSelect }: Props) {
  const { label, t } = useI18n();
  return (
    <div className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4 py-1" role="group" aria-label={t("home.themes")}>
      {themes.map((theme) => (
        <button
          key={theme}
          type="button"
          aria-pressed={selected === theme}
          // 이미 선택된 칩을 다시 누르면 선택이 풀립니다(빈 글자 전달)
          onClick={() => onSelect(selected === theme ? "" : theme)}
          className={chip(selected === theme)}
        >
          {label("theme", theme)}
        </button>
      ))}
    </div>
  );
}
