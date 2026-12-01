"use client";

// 웰니스 카페 · 식당: 주제 머리 → 카페/식당 칩(?kind=) → 혼자/단체 칩(?party=) → 카드
import { Suspense, useEffect, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { AlertCircle } from "lucide-react";
import { PartyChips } from "@/components/PartyChips";
import { PlaceCard } from "@/components/PlaceCard";
import { Empty, Loading } from "@/components/States";
import { TopicHeader } from "@/components/TopicHeader";
import { chip } from "@/components/ui";
import { errorMessage, getWellnessMeta, listPlaces } from "@/lib/api";
import { buildQuery } from "@/lib/format";
import { parseKind, parseParty, PLACE_KINDS, type WellnessMeta, type WellnessPlaceList } from "@/lib/wellness";

export default function PlacesPage() {
  return (
    <Suspense fallback={<Loading />}>
      <PlacesBrowse />
    </Suspense>
  );
}

type Result = { key: string; list?: WellnessPlaceList; error?: string };

function PlacesBrowse() {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const kind = parseKind(searchParams.get("kind"));
  const party = parseParty(searchParams.get("party"));
  const key = `${kind ?? ""}|${party ?? ""}`;

  const [meta, setMeta] = useState<WellnessMeta | null>(null);
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    getWellnessMeta().then(setMeta).catch(() => setMeta(null));
  }, []);

  useEffect(() => {
    let alive = true;
    listPlaces({ kind, party })
      .then((list) => alive && setResult({ key, list }))
      .catch((e) => alive && setResult({ key, error: errorMessage(e) }));
    return () => {
      alive = false;
    };
  }, [kind, party, key]);

  function update(changes: { kind?: string | null; party?: string | null }) {
    router.replace(`${pathname}${buildQuery({ kind, party, ...changes })}`, { scroll: false });
  }

  return (
    <div className="space-y-6">
      <TopicHeader topic={meta?.topic ?? null} notice="학습용 결과물입니다(공식 안내 아님). 카페 · 식당 이름 · 가격 · 평점은 지어낸 샘플입니다." title="웰니스 카페 · 식당" />

      <div className="space-y-3">
        <div className="flex flex-wrap gap-2" role="group" aria-label="카페 · 식당">
          <button type="button" aria-pressed={!kind} onClick={() => update({ kind: null })} className={chip(!kind)}>
            전체
          </button>
          {PLACE_KINDS.map((k) => (
            <button key={k.id} type="button" aria-pressed={kind === k.id} onClick={() => update({ kind: k.id })} className={chip(kind === k.id)}>
              {k.label}
            </button>
          ))}
        </div>
        <PartyChips value={party} onChange={(p) => update({ party: p })} />
      </div>

      {result?.key !== key ? (
        <Loading text="웰니스 카페 · 식당을 불러오는 중이에요..." />
      ) : result.error ? (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {result.error}
        </p>
      ) : !result.list?.items.length ? (
        <Empty title="조건에 맞는 곳이 없어요" hint="카페 · 식당이나 혼자 · 단체를 바꿔 보세요." />
      ) : (
        <>
          <p className="text-sm text-muted">총 {result.list.total}곳 · 카드를 누르면 구글 지도로 열려요</p>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {result.list.items.map((place) => (
              <PlaceCard key={place.id} place={place} />
            ))}
          </div>
        </>
      )}
    </div>
  );
}
