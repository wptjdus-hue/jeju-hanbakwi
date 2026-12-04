"use client";

// 내 찜으로 하루 일정 만들기: 찜한 곳을 처음 찜한 곳부터 가까운 순서로 이어 보여 줍니다. (계산은 lib/route.ts, AI 없음)
import { MapPin, Route } from "lucide-react";
import { useMemo, useState } from "react";
import { planRoute, type RouteInput } from "@/lib/route";
import { mapsLink } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";

export function FavRoute({ items }: { items: RouteInput[] }) {
  const { t, price } = useI18n();
  const [open, setOpen] = useState(false);
  const plan = useMemo(() => (open ? planRoute(items) : null), [open, items]);
  const located = items.filter((x) => x.lat !== null && x.lng !== null).length;

  return (
    <section className="space-y-3 rounded-card border border-line bg-surface p-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="space-y-0.5">
          <h2 className="flex items-center gap-1.5 text-lg font-bold">
            <Route size={18} aria-hidden="true" /> {t("route.title")}
          </h2>
          <p className="text-sm text-muted">{t("route.lead")}</p>
        </div>
        <button
          type="button"
          disabled={located < 2}
          onClick={() => setOpen((v) => !v)}
          className="rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white disabled:opacity-40"
        >
          {open ? t("route.hide") : t("route.make")}
        </button>
      </div>
      {located < 2 && <p className="text-sm text-muted">{t("route.need")}</p>}

      {plan && (
        <div className="space-y-3">
          <ol className="space-y-2">
            {plan.stops.map((s) => {
              const link = mapsLink({ lat: s.lat, lng: s.lng });
              return (
                <li key={s.key} className="flex items-start gap-3 rounded-card bg-sand p-3">
                  <span className="mt-0.5 flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-primary text-xs font-bold text-white">{s.order}</span>
                  <div className="min-w-0 flex-1">
                    <p className="font-semibold">{s.title}</p>
                    <p className="text-xs text-muted">
                      {s.order === 1 ? t("route.start") : t("route.move", { km: String(s.moveKm) })}
                      {s.price !== null && ` · ${s.kind === "stay" ? t("route.stay", { price: price(s.price) }) : price(s.price)}`}
                    </p>
                  </div>
                  {link && (
                    <a href={link} target="_blank" rel="noopener noreferrer" className="inline-flex shrink-0 items-center gap-1 text-xs font-semibold text-secondary hover:underline">
                      <MapPin size={12} aria-hidden="true" /> {t("route.map")}
                    </a>
                  )}
                </li>
              );
            })}
          </ol>
          <div className="space-y-0.5 text-sm">
            <p className="font-semibold">{t("route.total", { km: String(plan.totalKm) })}</p>
            {plan.totalPrice === 0 && plan.priceUnknown > 0 ? (
              <p className="text-muted">{t("route.cost_none")}</p>
            ) : (
              <p>
                {t("route.cost", { price: price(plan.totalPrice) })}
                {plan.priceUnknown > 0 && <span className="text-muted"> · {t("route.cost_unknown", { n: String(plan.priceUnknown) })}</span>}
              </p>
            )}
          </div>
          {plan.noCoords.length > 0 && (
            <p className="text-xs text-muted">{t("route.no_coords", { names: plan.noCoords.map((x) => x.title).join(", ") })}</p>
          )}
          <p className="text-xs text-muted">{t("route.note")}</p>
        </div>
      )}
    </section>
  );
}
