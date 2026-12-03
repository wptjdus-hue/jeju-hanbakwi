"use client";

// 홈의 내 주제 영역: "누구와 가나요?"(누구와든 · 혼자 · 단체)를 고르면
// 웰니스 프로그램 · 웰니스 숙소 · 웰니스 카페/식당 세 줄이 함께 바뀝니다.
// 서버가 꺼져 있어도 홈의 나머지(관광지 · 테마)는 그대로 보이도록, 이 영역만 따로 불러오고 따로 실패합니다.
import { useEffect, useState } from "react";
import Link from "next/link";
import { ChevronRight } from "lucide-react";
import { errorMessage, listBeauty, listPlaces, listProducts, listStays, listWellness } from "@/lib/api";
import type { WellnessBeauty } from "@/lib/beauty";
import { buildQuery } from "@/lib/format";
import type { Party, WellnessPlace, WellnessProduct, WellnessProgram, WellnessStay } from "@/lib/wellness";
import { useI18n } from "./I18nProvider";
import { BeautyCard } from "./BeautyCard";
import { PartyChips } from "./PartyChips";
import { PlaceCard } from "./PlaceCard";
import { ProductCard } from "./ProductCard";
import { Reveal } from "./Reveal";
import { StayCard } from "./StayCard";
import { WellnessCard } from "./WellnessCard";

// 어떤 party 로 받은 결과인지 함께 기억합니다. 지금 고른 값과 다르면 "불러오는 중"입니다.
type Loaded<T> = { key: string; items?: T[]; error?: unknown };

function useRow<T>(party: Party | null, load: (party: Party | null) => Promise<{ items: T[] }>, limit = 8) {
  const key = party ?? "";
  const [state, setState] = useState<Loaded<T> | null>(null);
  useEffect(() => {
    let alive = true;
    load(party)
      .then((list) => alive && setState({ key, items: list.items.slice(0, limit) }))
      .catch((e) => alive && setState({ key, error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, [party, key, load, limit]);
  return state?.key === key ? state : null;
}

// 함수 모양을 바깥에 두어야 매번 새로 만들어지지 않아 useEffect 가 불필요하게 다시 돌지 않습니다.
const loadPrograms = (party: Party | null) => listWellness({ party });
const loadStays = (party: Party | null) => listStays({ party });
const loadPlaces = (party: Party | null) => listPlaces({ party });
const loadBeauty = (party: Party | null) => listBeauty({ party });
const loadProducts = () => listProducts(); // 집에서 쓰는 제품은 누구와 가는지와 상관없이

export function HomeWellnessRows() {
  const [party, setParty] = useState<Party | null>(null);
  const programs = useRow<WellnessProgram>(party, loadPrograms);
  const stays = useRow<WellnessStay>(party, loadStays);
  const places = useRow<WellnessPlace>(party, loadPlaces);
  const beauty = useRow<WellnessBeauty>(party, loadBeauty);
  const products = useRow<WellnessProduct>(null, loadProducts);
  const q = buildQuery({ party });
  const { t } = useI18n();

  return (
    <div className="space-y-8 rounded-card bg-surface p-5 ring-1 ring-line md:p-7">
      <div className="space-y-2">
        <h2 className="title-section">{t("home.who_title")}</h2>
        <p className="text-sm text-muted">{t("home.who_desc")}</p>
        <PartyChips value={party} onChange={setParty} />
      </div>

      <Row title={t("home.row_programs")} subtitle={t("home.row_programs_sub")} href={`/wellness${q}`} state={programs}>
        {(p: WellnessProgram) => <WellnessCard key={p.id} program={p} className="w-64 shrink-0 snap-start" />}
      </Row>
      <Row title={t("home.row_stays")} subtitle={t("home.row_stays_sub")} href={`/stays${q}`} state={stays}>
        {(s: WellnessStay) => <StayCard key={s.id} stay={s} className="w-64 shrink-0 snap-start" />}
      </Row>
      <Row title={t("home.row_places")} subtitle={t("home.row_places_sub")} href={`/places${q}`} state={places}>
        {(p: WellnessPlace) => <PlaceCard key={p.id} place={p} className="w-64 shrink-0 snap-start" />}
      </Row>
      <Row title={t("home.row_beauty")} subtitle={t("home.row_beauty_sub")} href={`/beauty${q}`} state={beauty}>
        {(b: WellnessBeauty) => <BeautyCard key={b.id} shop={b} className="w-64 shrink-0 snap-start" />}
      </Row>
      <Row title={t("home.row_products")} subtitle={t("home.row_products_sub")} href="/products" state={products}>
        {(p: WellnessProduct) => <ProductCard key={p.id} product={p} className="w-64 shrink-0 snap-start" />}
      </Row>
    </div>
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
  state: Loaded<T> | null;
  children: (item: T) => React.ReactNode;
}) {
  const { t } = useI18n();
  return (
    <Reveal>
    <section aria-label={title} className="space-y-3">
      <div className="flex items-end justify-between gap-3">
        <div>
          <h3 className="title-section">{title}</h3>
          <p className="text-sm text-muted">{subtitle}</p>
        </div>
        <Link href={href} className="inline-flex shrink-0 items-center text-sm font-semibold text-secondary hover:underline">
          {t("common.see_all")}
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
        <p className="rounded-card border border-line bg-surface p-4 text-sm text-muted">{errorMessage(state.error, t)}</p>
      ) : state.items?.length ? (
        <div className="no-scrollbar -mx-4 flex snap-x gap-4 overflow-x-auto px-4 pb-2">{state.items.map(children)}</div>
      ) : (
        <p className="rounded-card border border-line bg-surface p-4 text-sm text-muted">{t("home.row_empty")}</p>
      )}
    </section>
    </Reveal>
  );
}
