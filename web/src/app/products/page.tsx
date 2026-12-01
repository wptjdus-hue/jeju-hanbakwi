"use client";

// 집에서 이어 가는 웰니스 제품: 주제 머리 → 효과 칩(?benefit=) → 제품 카드 → 내 컨디션으로 추천받기
import { Suspense, useEffect, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter, useSearchParams } from "next/navigation";
import { AlertCircle, Search } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { ProductCard } from "@/components/ProductCard";
import { Empty, Loading } from "@/components/States";
import { TopicHeader } from "@/components/TopicHeader";
import { btnPrimary, chip } from "@/components/ui";
import { errorMessage, getWellnessMeta, listProducts } from "@/lib/api";
import { buildQuery } from "@/lib/format";
import { BENEFITS, parseBenefit, type WellnessMeta, type WellnessProductList } from "@/lib/wellness";

export default function ProductsPage() {
  return (
    <Suspense fallback={<Loading />}>
      <ProductsBrowse />
    </Suspense>
  );
}

type Result = { key: string; list?: WellnessProductList; error?: unknown };

function ProductsBrowse() {
  const router = useRouter();
  const pathname = usePathname();
  const benefit = parseBenefit(useSearchParams().get("benefit"));
  const key = benefit ?? "";
  const { t, label } = useI18n();

  const [meta, setMeta] = useState<WellnessMeta | null>(null);
  const [result, setResult] = useState<Result | null>(null);

  useEffect(() => {
    getWellnessMeta().then(setMeta).catch(() => setMeta(null));
  }, []);

  useEffect(() => {
    let alive = true;
    listProducts({ benefit })
      .then((list) => alive && setResult({ key, list }))
      .catch((e) => alive && setResult({ key, error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, [benefit, key]);

  return (
    <div className="space-y-6">
      <TopicHeader topic={meta?.topic ?? null} notice={t("products.notice")} title={t("products.title")}>
        <Link href="/needs" className={btnPrimary}>
          <Search size={16} aria-hidden="true" />
          {t("products.to_needs")}
        </Link>
      </TopicHeader>
      <p className="text-sm text-muted">{t("products.lead")}</p>

      <div className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4" role="group" aria-label="benefit">
        <button type="button" aria-pressed={!benefit} onClick={() => router.replace(pathname, { scroll: false })} className={chip(!benefit)}>
          {t("products.benefit_all")}
        </button>
        {BENEFITS.map((b) => (
          <button
            key={b}
            type="button"
            aria-pressed={benefit === b}
            onClick={() => router.replace(`${pathname}${buildQuery({ benefit: b })}`, { scroll: false })}
            className={chip(benefit === b)}
          >
            {label("benefit", b)}
          </button>
        ))}
      </div>

      {result?.key !== key ? (
        <Loading text={t("products.loading")} />
      ) : result.error ? (
        <p role="alert" className="flex items-start gap-2 rounded-card border border-red-200 bg-red-50 p-4 text-sm text-red-700">
          <AlertCircle size={18} className="mt-0.5 shrink-0" aria-hidden="true" />
          {errorMessage(result.error, t)}
        </p>
      ) : !result.list?.items.length ? (
        <Empty title={t("products.empty")} hint={t("products.empty_hint")} />
      ) : (
        <>
          <p className="text-sm text-muted">{t("products.total", { n: result.list.total })}</p>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {result.list.items.map((product) => (
              <ProductCard key={product.id} product={product} />
            ))}
          </div>
        </>
      )}
    </div>
  );
}
