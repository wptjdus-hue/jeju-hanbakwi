"use client";

// 홈의 내 주제 두 줄: "제주 웰니스 프로그램"과 "웰니스 프로그램을 운영하는 숙소".
// 서버가 꺼져 있어도 홈의 나머지(관광지 · 테마)는 그대로 보이도록, 이 두 줄만 따로 불러오고 따로 실패합니다.
import { useEffect, useState } from "react";
import Link from "next/link";
import { ChevronRight } from "lucide-react";
import { errorMessage, listStays, listWellness } from "@/lib/api";
import type { WellnessProgram, WellnessStay } from "@/lib/wellness";
import { StayCard } from "./StayCard";
import { WellnessCard } from "./WellnessCard";

type Loaded<T> = { items?: T[]; error?: string } | null;

export function HomeWellnessRows() {
  const [programs, setPrograms] = useState<Loaded<WellnessProgram>>(null);
  const [stays, setStays] = useState<Loaded<WellnessStay>>(null);

  useEffect(() => {
    listWellness()
      .then((list) => setPrograms({ items: list.items.slice(0, 8) }))
      .catch((e) => setPrograms({ error: errorMessage(e) }));
    listStays()
      .then((list) => setStays({ items: list.items }))
      .catch((e) => setStays({ error: errorMessage(e) }));
  }, []);

  return (
    <>
      <Row title="제주 웰니스 프로그램" subtitle="숲 · 바다 · 오름 · 차밭에서 하는 치유 체험" href="/wellness" state={programs}>
        {(p: WellnessProgram) => <WellnessCard key={p.id} program={p} className="w-64 shrink-0 snap-start" />}
      </Row>
      <Row title="웰니스 숙소" subtitle="머물면서 웰니스 프로그램을 함께 즐기는 곳" href="/stays" state={stays}>
        {(s: WellnessStay) => <StayCard key={s.id} stay={s} className="w-64 shrink-0 snap-start" />}
      </Row>
    </>
  );
}

function Row<T>({
  title,
  subtitle,
  href,
  state,
  children,
}: {
  title: string;
  subtitle: string;
  href: string;
  state: Loaded<T>;
  children: (item: T) => React.ReactNode;
}) {
  return (
    <section aria-label={title} className="space-y-3">
      <div className="flex items-end justify-between gap-3">
        <div>
          <h2 className="text-lg font-bold">{title}</h2>
          <p className="text-sm text-muted">{subtitle}</p>
        </div>
        <Link href={href} className="inline-flex shrink-0 items-center text-sm font-semibold text-secondary hover:underline">
          전체 보기
          <ChevronRight size={16} aria-hidden="true" />
        </Link>
      </div>
      {state === null ? (
        <div className="no-scrollbar -mx-4 flex gap-4 overflow-hidden px-4 pb-2" aria-hidden="true">
          {[0, 1, 2, 3].map((i) => (
            <div key={i} className="h-72 w-64 shrink-0 animate-pulse rounded-card bg-line/60" />
          ))}
        </div>
      ) : state.error ? (
        <p className="rounded-card border border-line bg-surface p-4 text-sm text-muted">{state.error}</p>
      ) : (
        <div className="no-scrollbar -mx-4 flex snap-x gap-4 overflow-x-auto px-4 pb-2">{state.items?.map(children)}</div>
      )}
    </section>
  );
}
