"use client";

// 웰니스 카페 · 식당: 주제 머리 → 카페/식당 칩(?kind=) → 혼자/단체 칩(?party=) → 카드
import { Suspense, useEffect, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { AlertCircle } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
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

type Result = { key: string; list?: WellnessPlaceList; error?: unknown };

function PlacesBrowse() {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const kind = parseKind(searchParams.get("kind"));
  const party = parseParty(searchParams.get("party"));
  const key = `${kind ?? ""}|${party ?? ""}`;
  const { t } = useI18n();

  const [meta, setMeta] = useState<WellnessMeta | null>(null);
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    getWellnessMeta().then(setMeta).catch(() => setMeta(null));
  }, []);

  useEffect(() => {
    let alive = true;
    listPlaces({ kind, party })
      .then((list) => alive && setResult({ key, list }))
      .catch((e) => alive && setResult({ key, error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, [kind, party, key]);

  function update(changes: { kind?: string | null; party?: string | null }) {
    router.replace(`${pathname}${buildQuery({ kind, party, ...changes })}`, { scroll: false });
  }

  return (
    <div className="space-y-6">
      <TopicHeader topic={meta?.topic ?? null} notice={t("topic.notice_places")} title={t("places.title")} />

      <div className="space-y-3">
        <div className="flex flex-wrap gap-2" role="group" aria-label="kind">
          <button type="button" aria-pressed={!kind} onClick={() => update({ kind: null })} className={chip(!kind)}>
            {t("common.all")}
          </button>
          {PLACE_KINDS.map((k) => (
            <button key={k.id} type="button" aria-pressed={kind === k.id} onClick={() => update({ kind: k.id })} className={chip(kind === k.id)}>
              {t(`kind.${k.id}`)}
            </button>
          ))}
        </div>
        <PartyChips value={party} onChange={(p) => update({ party: p })} />
      </div>

      {result?.key !== key ? (
        <Loading text={t("places.loading")} />
      ) : result.error ? (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {errorMessage(result.error, t)}
        </p>
      ) : !result.list?.items.length ? (
        <Empty title={t("places.empty")} hint={t("places.empty_hint")} />
      ) : (
        <>
          <p className="text-sm text-muted">{t("places.total", { n: result.list.total })}</p>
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
