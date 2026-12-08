"use client";

// 내 찜: 하트를 누른 곳을 종류별로 모아 보여 줍니다. 찜한 번호는 이 기기에 있고, 내용은 서버에서 목록을 받아 맞춰 봅니다.
import { useEffect, useState } from "react";
import { BeautyCard } from "@/components/BeautyCard";
import { FavRoute } from "@/components/FavRoute";
import { useI18n } from "@/components/I18nProvider";
import { PlaceCard } from "@/components/PlaceCard";
import { SpotCard } from "@/components/SpotCard";
import { StayCard } from "@/components/StayCard";
import { Empty, Loading } from "@/components/States";
import { WellnessCard } from "@/components/WellnessCard";
import { useFavorites } from "@/hooks/useFavorites";
import { errorMessage, listBeauty, listPlaces, listStays, listWellness } from "@/lib/api";
import { favKey, idsOf } from "@/lib/favorites";
import type { RouteInput } from "@/lib/route";
import { SPOTS } from "@/lib/spots";
import type { WellnessBeauty } from "@/lib/beauty";
import type { Spot } from "@/lib/types";
import type { WellnessPlace, WellnessProgram, WellnessStay } from "@/lib/wellness";

type All = { programs: WellnessProgram[]; stays: WellnessStay[]; places: WellnessPlace[]; beauty: WellnessBeauty[] };
type State = { all?: All; error?: unknown };

const GRID = "grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4";

export default function FavoritesPage() {
  const { t } = useI18n();
  const { list, loading, account } = useFavorites();
  const [state, setState] = useState<State | null>(null);
  const hasAny = list.length > 0;
  // 로그인했으면 계정에 저장된다는 안내로
  const note = t(account ? "fav.note_account" : "fav.note");

  // 찜이 하나라도 있을 때만 서버에서 목록을 받습니다 (한 번만)
  useEffect(() => {
    if (!hasAny || state) return;
    let alive = true;
    Promise.all([listWellness(), listStays(), listPlaces(), listBeauty()])
      .then(([p, s, pl, b]) => alive && setState({ all: { programs: p.items, stays: s.items, places: pl.items, beauty: b.items } }))
      .catch((e) => alive && setState({ error: e ?? new Error() }));
    return () => {
      alive = false;
    };
  }, [hasAny, state]);

  if (loading) return <Wrap lead={t("fav.lead")} note={note} title={t("fav.title")}><Loading text={t("auth.syncing")} /></Wrap>;
  if (!hasAny) return <Wrap lead={t("fav.lead")} note={note} title={t("fav.title")}><Empty title={t("fav.empty")} hint={t("fav.empty_hint")} /></Wrap>;
  if (!state) return <Wrap lead={t("fav.lead")} note={note} title={t("fav.title")}><Loading /></Wrap>;
  if (!state.all) {
    return <Wrap lead={t("fav.lead")} note={note} title={t("fav.title")}><Empty title={t("fav.load_failed")} hint={errorMessage(state.error, t)} /></Wrap>;
  }

  const { all } = state;
  // 찜한 순서(list 순서)를 지키며 목록에서 찾습니다
  const pick = <T,>(kind: Parameters<typeof idsOf>[1], items: T[], idOf: (x: T) => string) =>
    idsOf(list, kind).flatMap((id) => items.filter((x) => idOf(x) === id));
  const programs = pick("program", all.programs, (x) => String(x.id));
  const stays = pick("stay", all.stays, (x) => String(x.id));
  const places = pick("place", all.places, (x) => x.source_id);
  const beauty = pick("beauty", all.beauty, (x) => x.source_id);
  const spots: Spot[] = pick("spot", SPOTS, (x) => String(x.id));
  const shown = programs.length + stays.length + places.length + beauty.length + spots.length;
  const gone = list.length - shown;

  // 일정에 넣을 곳 (찜한 순서는 list 에서 왔으므로 종류별로 모은 뒤 다시 찜한 순서로 맞춥니다)
  const routeItems: RouteInput[] = [
    ...programs.map((x): RouteInput => ({ key: favKey("program", x.id), kind: "program", title: x.title, lat: x.lat, lng: x.lng, price: x.price })),
    ...stays.map((x): RouteInput => ({ key: favKey("stay", x.id), kind: "stay", title: x.title, lat: x.lat, lng: x.lng, price: x.price_per_night })),
    ...places.map((x): RouteInput => ({ key: favKey("place", x.source_id), kind: "place", title: x.title, lat: x.lat, lng: x.lng, price: x.avg_price })),
    ...beauty.map((x): RouteInput => ({ key: favKey("beauty", x.source_id), kind: "beauty", title: x.title, lat: x.lat, lng: x.lng, price: x.price })),
    ...spots.map((x): RouteInput => ({ key: favKey("spot", x.id), kind: "spot", title: x.title, lat: x.lat, lng: x.lng, price: null })),
  ].sort((a, b) => list.indexOf(a.key) - list.indexOf(b.key));

  return (
    <Wrap lead={t("fav.lead")} note={note} title={t("fav.title")}>
      {shown === 0 && <Empty title={t("fav.empty")} hint={t("fav.empty_hint")} />}
      {shown > 0 && <FavRoute items={routeItems} />}
      <Section label={t("fav.program")} count={programs.length}>{programs.map((p) => <WellnessCard key={p.id} program={p} />)}</Section>
      <Section label={t("fav.stay")} count={stays.length}>{stays.map((s) => <StayCard key={s.id} stay={s} />)}</Section>
      <Section label={t("fav.place")} count={places.length}>{places.map((p) => <PlaceCard key={p.source_id} place={p} />)}</Section>
      <Section label={t("fav.beauty")} count={beauty.length}>{beauty.map((b) => <BeautyCard key={b.source_id} shop={b} />)}</Section>
      <Section label={t("fav.spot")} count={spots.length}>{spots.map((s) => <SpotCard key={s.id} spot={s} />)}</Section>
      {gone > 0 && <p className="text-sm text-muted">{t("fav.gone", { n: gone })}</p>}
    </Wrap>
  );
}

function Wrap({ title, lead, note, children }: { title: string; lead: string; note: string; children?: React.ReactNode }) {
  return (
    <div className="space-y-6">
      <div className="space-y-1">
        <h1 className="title-page">{title}</h1>
        <p className="text-muted">{lead}</p>
        <p className="text-xs text-muted">{note}</p>
      </div>
      {children}
    </div>
  );
}

function Section({ label, count, children }: { label: string; count: number; children: React.ReactNode }) {
  if (count === 0) return null;
  return (
    <section className="space-y-3">
      <h2 className="text-lg font-bold">
        {label} <span className="text-sm font-semibold text-muted">{count}</span>
      </h2>
      <div className={GRID}>{children}</div>
    </section>
  );
}
