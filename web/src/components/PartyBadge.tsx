"use client";

// "혼자 · 단체" 가운데 누구에게 맞는지 보여 주는 작은 표시. 프로그램 · 숙소 · 카페/식당 카드가 함께 씁니다.
import { User, Users } from "lucide-react";
import { PARTIES, type Party } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";

export function PartyBadge({ party }: { party: Party[] }) {
  const { t } = useI18n();
  const Icon = party.includes("group") ? Users : User;
  return (
    <span className="inline-flex items-center gap-1 whitespace-nowrap text-xs font-semibold text-indigo-700">
      <Icon size={13} aria-hidden="true" />
      {PARTIES.filter((p) => party.includes(p.id))
        .map((p) => t(`party.${p.id}`))
        .join(" · ")}
    </span>
  );
}
