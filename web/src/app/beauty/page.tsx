"use client";

// 뷰티 · 스파: 주제 머리 → 온천·스파 / 스파 숙소 칩(?kind=) → 혼자/단체 칩(?party=) → 카드
// 뷰티도 웰니스입니다. 학습용 샘플 데이터(실제 가게 아님)이며 의료 시술이 아닙니다.
import { Suspense, useEffect, useState } from "react";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { AlertCircle } from "lucide-react";
import { BeautyCard } from "@/components/BeautyCard";
import { LiveBeauty } from "@/components/LiveBeauty";
import { useI18n } from "@/components/I18nProvider";
import { PartyChips } from "@/components/PartyChips";
import { Empty, Loading } from "@/components/States";
import { TopicHeader } from "@/components/TopicHeader";
import { chip } from "@/components/ui";
import { errorMessage, getWellnessMeta, listBeauty } from "@/lib/api";
import { BEAUTY_KINDS, parseBeautyKind, type WellnessBeautyList } from "@/lib/beauty";
import { buildQuery } from "@/lib/format";
import { parseParty, type WellnessMeta } from "@/lib/wellness";

export default function BeautyPage() {
  return (
    <Suspense fallback={<Loading />}>
      <BeautyBrowse />
    </Suspense>
  );
}

type Result = { key: string; list?: WellnessBeautyList; error?: unknown };

function BeautyBrowse() {
  const router = useRouter();
  const pathname = usePathname();
  const searchParams = useSearchParams();
  const kind = parseBeautyKind(searchParams.get("kind"));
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
    listBeauty({ kind, party })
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
      <TopicHeader topic={meta?.topic ?? null} notice={t("beauty.notice")} title={t("beauty.title")} />
      <p className="text-sm text-muted">{t("beauty.lead")}</p>

      <div className="space-y-3">
        <div className="flex flex-wrap gap-2" role="group" aria-label="kind">
          <button type="button" aria-pressed={!kind} onClick={() => update({ kind: null })} className={chip(!kind)}>
            {t("common.all")}
          </button>
          {BEAUTY_KINDS.map((k) => (
            <button key={k} type="button" aria-pressed={kind === k} onClick={() => update({ kind: k })} className={chip(kind === k)}>
              {t(`bkind.${k}`)}
            </button>
          ))}
        </div>
        <PartyChips value={party} onChange={(p) => update({ party: p })} />
      </div>

      {result?.key !== key ? (
        <Loading text={t("beauty.loading")} />
      ) : result.error ? (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {errorMessage(result.error, t)}
        </p>
      ) : !result.list?.items.length ? (
        <Empty title={t("beauty.empty")} hint={t("beauty.empty_hint")} />
      ) : (
        <>
          <p className="text-sm text-muted">{t("beauty.total", { n: result.list.total })}</p>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {result.list.items.map((shop) => (
              <BeautyCard key={shop.id} shop={shop} />
            ))}
          </div>
        </>
      )}

      <LiveBeauty />
    </div>
  );
}
