"use client";

// 웰니스 숙소 둘러보기: 주제 머리 → 분류 칩(?category=) → 혼자/단체 칩(?party=) → 숙소 카드
import { Suspense, useEffect, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { AlertCircle } from "lucide-react";
import { PartyChips } from "@/components/PartyChips";
import { StayCard } from "@/components/StayCard";
import { Empty, Loading } from "@/components/States";
import { TopicHeader } from "@/components/TopicHeader";
import { chip } from "@/components/ui";
import { errorMessage, getWellnessMeta, listStays } from "@/lib/api";
import { buildQuery } from "@/lib/format";
import { CATEGORIES, parseCategory, parseParty, type WellnessMeta, type WellnessStayList } from "@/lib/wellness";

export default function StaysPage() {
  return (
    <Suspense fallback={<Loading />}>
      <StaysBrowse />
    </Suspense>
  );
}

type Result = { key: string; list?: WellnessStayList; error?: string };

function StaysBrowse() {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const category = parseCategory(searchParams.get("category"));
  const party = parseParty(searchParams.get("party"));
  const key = `${category ?? ""}|${party ?? ""}`;

  const [meta, setMeta] = useState<WellnessMeta | null>(null);
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    getWellnessMeta().then(setMeta).catch(() => setMeta(null));
  }, []);

  useEffect(() => {
    let alive = true;
    listStays({ category, party })
      .then((list) => alive && setResult({ key, list }))
      .catch((e) => alive && setResult({ key, error: errorMessage(e) }));
    return () => {
      alive = false;
    };
  }, [category, party, key]);

  function update(changes: { category?: string | null; party?: string | null }) {
    router.replace(`${pathname}${buildQuery({ category, party, ...changes })}`, { scroll: false });
  }

  return (
    <div className="space-y-6">
      <TopicHeader topic={meta?.topic ?? null} notice="학습용 결과물입니다(공식 안내 아님). 숙소 이름 · 가격 · 평점은 지어낸 샘플입니다." title="웰니스 숙소" />

      <div className="space-y-3">
        <div className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4" role="group" aria-label="분류">
          <button type="button" aria-pressed={!category} onClick={() => update({ category: null })} className={chip(!category)}>
            전체
          </button>
          {CATEGORIES.map((c) => (
            <button key={c.id} type="button" aria-pressed={category === c.id} onClick={() => update({ category: c.id })} className={chip(category === c.id)}>
              {c.label}
            </button>
          ))}
        </div>
        <PartyChips value={party} onChange={(p) => update({ party: p })} />
      </div>

      {result?.key !== key ? (
        <Loading text="웰니스 숙소를 불러오는 중이에요..." />
      ) : result.error ? (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {result.error}
        </p>
      ) : !result.list?.items.length ? (
        <Empty title="이 분류의 숙소가 없어요" hint="다른 분류를 골라 보세요." />
      ) : (
        <>
          <p className="text-sm text-muted">총 {result.list.total}곳</p>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {result.list.items.map((stay) => (
              <StayCard key={stay.id} stay={stay} />
            ))}
          </div>
        </>
      )}
    </div>
  );
}
