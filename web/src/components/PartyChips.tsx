// "누구와 가나요?" 전체 · 혼자 · 단체 칩. 목록 화면 · 홈 · 맞춤 코스가 같은 모양으로 씁니다.
import { User, Users } from "lucide-react";
import { PARTIES, type Party } from "@/lib/wellness";
import { chip } from "./ui";

type Props = { value: Party | null; onChange: (party: Party | null) => void; allLabel?: string };

export function PartyChips({ value, onChange, allLabel = "누구와든" }: Props) {
  return (
    <div className="flex flex-wrap gap-2" role="group" aria-label="누구와 가나요">
      <button type="button" aria-pressed={value === null} onClick={() => onChange(null)} className={chip(value === null)}>
        {allLabel}
      </button>
      {PARTIES.map((p) => {
        const Icon = p.id === "solo" ? User : Users;
        return (
          <button key={p.id} type="button" aria-pressed={value === p.id} onClick={() => onChange(p.id)} className={chip(value === p.id)}>
            <Icon size={15} className="mr-1" aria-hidden="true" />
            {p.label}
            <span className="ml-1 text-xs opacity-75">{p.hint}</span>
          </button>
        );
      })}
    </div>
  );
}
