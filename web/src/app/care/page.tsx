"use client";

// 마음 돌봄: 긴급 상담 전화(맨 위, 누르면 바로 전화) → 안내 → 제주의 공공 상담센터(종류 칩으로 거르기)
// 서버가 꺼져 있어도 긴급 전화만은 보이도록 FALLBACK_HOTLINES 를 먼저 그려 둡니다.
import { useEffect, useMemo, useState } from "react";
import { ExternalLink, Globe, HeartHandshake, MapPin, Phone } from "lucide-react";
import { useI18n } from "@/components/I18nProvider";
import { Loading } from "@/components/States";
import { chip } from "@/components/ui";
import { errorMessage, getCare } from "@/lib/api";
import { CARE_KINDS, FALLBACK_HOTLINES, filterCenters, telHref, type CareCenter, type CareInfo, type CareKind } from "@/lib/care";

// 서버의 hotline code → 번역 문구
const HOTLINE_KEY = {
  emergency: "care.hotline.emergency",
  suicide: "care.hotline.suicide",
  crisis: "care.hotline.crisis",
  youth: "care.hotline.youth",
} as const;

export default function CarePage() {
  const { t } = useI18n();
  const [info, setInfo] = useState<CareInfo | null>(null);
  const [error, setError] = useState<unknown>(null);
  const [kind, setKind] = useState<CareKind | null>(null);

  useEffect(() => {
    let alive = true;
    getCare()
      .then((data) => alive && setInfo(data))
      .catch((e) => alive && setError(e ?? new Error()));
    return () => {
      alive = false;
    };
  }, []);

  const hotlines = info?.hotlines ?? FALLBACK_HOTLINES;
  const centers = useMemo(() => filterCenters(info?.centers ?? [], kind), [info, kind]);

  return (
    <div className="mx-auto max-w-3xl space-y-8">
      <header className="space-y-2">
        <p className="flex items-center gap-2 text-sm font-semibold text-secondary">
          <HeartHandshake size={18} aria-hidden="true" />
          {t("care.title")}
        </p>
        <h1 className="title-page">{t("care.sub")}</h1>
      </header>

      {/* 긴급 전화: 가장 먼저, 크게, 누르면 바로 전화 */}
      <section aria-labelledby="hotlines-title" className="space-y-3">
        <h2 id="hotlines-title" className="title-section">
          {t("care.hotlines_title")}
        </h2>
        <ul className="grid gap-3 sm:grid-cols-2">
          {hotlines.map((h) => (
            <li key={h.code}>
              <a
                href={telHref(h.number)}
                aria-label={t("care.call", { number: h.number })}
                className={`card-lift flex items-center gap-4 rounded-card border p-4 ${
                  h.code === "emergency" ? "border-red-200 bg-red-50" : "border-line bg-surface"
                }`}
              >
                <span
                  className={`flex size-11 shrink-0 items-center justify-center rounded-full text-white ${
                    h.code === "emergency" ? "bg-red-600" : "bg-primary"
                  }`}
                >
                  <Phone size={20} aria-hidden="true" />
                </span>
                <span className="min-w-0">
                  <span className="block text-2xl font-extrabold tracking-tight">{h.number}</span>
                  <span className="block text-sm text-muted">
                    {/* 모르는 code 면 서버가 보낸 한국어 label 을 그대로 */}
                    {h.code in HOTLINE_KEY ? t(HOTLINE_KEY[h.code as keyof typeof HOTLINE_KEY]) : h.label}
                    {h.hours && ` · ${t("care.hours24")}`}
                  </span>
                </span>
              </a>
            </li>
          ))}
        </ul>
      </section>

      <p role="note" className="rounded-card bg-sand p-4 text-sm text-ink ring-1 ring-line">
        {t("care.notice")}
      </p>

      {/* 제주의 공공 상담센터 */}
      <section aria-labelledby="centers-title" className="space-y-3">
        <h2 id="centers-title" className="title-section">
          {t("care.centers_title")}
        </h2>
        <div className="flex flex-wrap gap-2" role="group" aria-label={t("care.centers_title")}>
          <button type="button" aria-pressed={kind === null} onClick={() => setKind(null)} className={chip(kind === null)}>
            {t("care.kind.all")}
          </button>
          {CARE_KINDS.map((k) => (
            <button key={k} type="button" aria-pressed={kind === k} onClick={() => setKind(k)} className={chip(kind === k)}>
              {t(`care.kind.${k}`)}
            </button>
          ))}
        </div>

        {error ? (
          <p className="rounded-card border border-line bg-surface p-4 text-sm text-muted">{errorMessage(error, t)}</p>
        ) : !info ? (
          <Loading />
        ) : centers.length === 0 ? (
          <p className="rounded-card border border-line bg-surface p-4 text-sm text-muted">{t("care.empty")}</p>
        ) : (
          <ul className="space-y-3">
            {centers.map((c) => (
              <CenterCard key={c.id} center={c} />
            ))}
          </ul>
        )}

        {info && (
          <details className="text-xs text-muted">
            <summary className="cursor-pointer">
              {t("care.verified", { date: info.verified_on })} · {t("care.sources")}
            </summary>
            <ul className="mt-2 space-y-1">
              {info.sources.map((s) => (
                <li key={s}>
                  <a href={s} target="_blank" rel="noopener noreferrer" className="break-all hover:underline">
                    {s}
                  </a>
                </li>
              ))}
            </ul>
          </details>
        )}
      </section>
    </div>
  );
}

function CenterCard({ center: c }: { center: CareCenter }) {
  const { t, content } = useI18n();
  const tr = content("care", c.source_id);
  const title = tr?.title ?? c.title;
  const note = tr?.note ?? c.note;
  const map = c.lat !== null && c.lng !== null ? `https://www.google.com/maps/search/?api=1&query=${c.lat},${c.lng}` : null;

  return (
    <li className="space-y-2 rounded-card border border-line bg-surface p-4">
      <div className="flex flex-wrap items-center gap-2">
        <span className="rounded-pill bg-secondary/10 px-2.5 py-0.5 text-xs font-semibold text-secondary">{t(`care.kind.${c.kind}`)}</span>
        <h3 className="font-bold">{title}</h3>
      </div>
      {note && <p className="text-sm text-muted">{note}</p>}
      <p className="flex items-start gap-1.5 text-sm text-muted">
        <MapPin size={14} className="mt-0.5 shrink-0" aria-hidden="true" />
        {c.address ?? t("care.address_unknown")}
      </p>
      <div className="flex flex-wrap gap-2 pt-1">
        <a
          href={telHref(c.tel)}
          aria-label={t("care.call", { number: c.tel })}
          className="inline-flex items-center gap-1.5 rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark"
        >
          <Phone size={15} aria-hidden="true" />
          {c.tel}
        </a>
        {map && (
          <a href={map} target="_blank" rel="noopener noreferrer" className="inline-flex items-center gap-1.5 rounded-pill border border-line px-4 py-2 text-sm font-semibold text-secondary hover:bg-sand">
            <MapPin size={15} aria-hidden="true" />
            {t("common.map")}
          </a>
        )}
        {c.homepage && (
          <a href={c.homepage} target="_blank" rel="noopener noreferrer" className="inline-flex items-center gap-1.5 rounded-pill border border-line px-4 py-2 text-sm font-semibold text-secondary hover:bg-sand">
            <Globe size={15} aria-hidden="true" />
            {t("care.homepage")}
            <ExternalLink size={12} aria-hidden="true" />
          </a>
        )}
      </div>
    </li>
  );
}
