"use client";

// "누구와 가나요?" 전체 · 혼자 · 단체 칩. 목록 화면 · 홈 · 맞춤 코스가 같은 모양으로 씁니다.
import { User, Users } from "lucide-react";
import { PARTIES, type Party } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";
import { chip } from "./ui";

type Props = { value: Party | null; onChange: (party: Party | null) => void; allLabel?: "common.anyone" | "common.any" };

export function PartyChips({ value, onChange, allLabel = "common.anyone" }: Props) {
  const { t } = useI18n();
  return (
    <div className="flex flex-wrap gap-2" role="group" aria-label={t("home.who_title")}>
      <button type="button" aria-pressed={value === null} onClick={() => onChange(null)} className={chip(value === null)}>
        {t(allLabel)}
      </button>
      {PARTIES.map((p) => {
        const Icon = p.id === "solo" ? User : Users;
        return (
          <button key={p.id} type="button" aria-pressed={value === p.id} onClick={() => onChange(p.id)} className={chip(value === p.id)}>
            <Icon size={15} className="mr-1" aria-hidden="true" />
            {t(`party.${p.id}`)}
            <span className="ml-1 text-xs opacity-75">{t(`party.${p.id}_hint`)}</span>
          </button>
        );
      })}
    </div>
  );
}
