// 관리자 화면(/admin)의 계산: 입력 칸 ↔ 서버에 보낼 제품(ProductInput), 오류 문구. 화면 없이 테스트합니다.
import { ApiError } from "./api";
import { BENEFITS, type Benefit, type ProductKind, type WellnessProduct } from "./wellness";

/** 제품 종류 (서버 schemas.ProductKind 와 같음) */
export const PRODUCT_KINDS: { id: ProductKind; label: string }[] = [
  { id: "tea", label: "차" },
  { id: "aroma", label: "향" },
  { id: "bath", label: "입욕" },
  { id: "sleep", label: "수면" },
  { id: "move", label: "움직임" },
  { id: "care", label: "몸 돌봄" },
  { id: "mind", label: "마음" },
  { id: "together", label: "함께" },
];

/** 서버에 보내는 제품 (POST · PUT /admin/products). id · source_id 는 서버가 정합니다. */
export type ProductInput = {
  kind: ProductKind;
  title: string;
  overview: string;
  how_to: string;
  benefits: Benefit[];
  intensity: "static" | "light" | "active";
  social: "solo" | "together" | "both";
  price: number | null;
  brand: string | null;
  buy_url: string | null;
  image_url: string | null;
};

/** 입력 칸은 모두 글자로 다룹니다 (가격을 비우면 '가격 모름') */
export type ProductForm = {
  kind: ProductKind;
  title: string;
  overview: string;
  how_to: string;
  benefits: Benefit[];
  intensity: ProductInput["intensity"];
  social: ProductInput["social"];
  price: string;
  brand: string;
  buy_url: string;
  image_url: string;
};

export const EMPTY_FORM: ProductForm = {
  kind: "tea", title: "", overview: "", how_to: "", benefits: [], intensity: "static", social: "solo",
  price: "", brand: "", buy_url: "", image_url: "",
};

const isBenefit = (b: string): b is Benefit => (BENEFITS as readonly string[]).includes(b);

/** 고칠 제품을 입력 칸으로 */
export function productToForm(p: WellnessProduct): ProductForm {
  return {
    kind: p.kind,
    title: p.title,
    overview: p.overview ?? "",
    how_to: p.how_to ?? "",
    benefits: p.benefits.filter(isBenefit),
    intensity: (["static", "light", "active"] as const).find((v) => v === p.intensity) ?? "static",
    social: (["solo", "together", "both"] as const).find((v) => v === p.social) ?? "solo",
    price: p.price === null ? "" : String(p.price),
    brand: p.brand ?? "",
    buy_url: p.buy_url ?? "",
    image_url: p.image_url ?? "",
  };
}

const URL_RE = /^https?:\/\//;

/** 입력 칸 → 서버에 보낼 값. 틀린 곳이 있으면 { error } (서버도 같은 규칙으로 422 를 돌려줍니다) */
export function formToInput(f: ProductForm): { input: ProductInput } | { error: string } {
  const title = f.title.trim();
  if (!title) return { error: "제품 이름을 넣어 주세요." };
  if (title.length > 80) return { error: "제품 이름은 80자까지예요." };
  const priceText = f.price.replace(/[,\s원]/g, "");
  let price: number | null = null;
  if (priceText) {
    price = Number(priceText);
    if (!Number.isInteger(price) || price < 0) return { error: "가격은 0 이상의 숫자로 넣어 주세요. (모르면 비워 두기)" };
  }
  const text = (v: string) => v.trim() || null;
  for (const url of [f.buy_url, f.image_url].map((v) => v.trim()).filter(Boolean)) {
    if (!URL_RE.test(url)) return { error: "주소는 http:// 또는 https:// 로 시작해야 해요." };
  }
  return {
    input: {
      kind: f.kind, title, overview: f.overview.trim(), how_to: f.how_to.trim(), benefits: f.benefits,
      intensity: f.intensity, social: f.social, price,
      brand: text(f.brand), buy_url: text(f.buy_url), image_url: text(f.image_url),
    },
  };
}

/** 효과 칩을 누를 때: 있으면 빼고 없으면 넣기 */
export function toggleBenefit(list: Benefit[], b: Benefit): Benefit[] {
  return list.includes(b) ? list.filter((x) => x !== b) : [...list, b];
}

/** 관리자 화면에 보여 줄 오류 문구 (상태 번호마다 할 일을 알려 줌) */
export function adminErrorMessage(error: unknown): string {
  if (error instanceof ApiError) {
    if (error.status === 0) return "서버에 연결하지 못했어요. 서버가 켜져 있는지 확인해 주세요.";
    if (error.status === 401) return "관리자 키가 맞지 않아요.";
    if (error.status === 503) return "서버에 관리자 키(ADMIN_TOKEN)가 없어 관리자 기능이 꺼져 있어요.";
    if (error.status === 404) return "이미 지워졌거나 없는 제품이에요. 목록을 새로 불러와 주세요.";
    if (error.status === 422) return "입력한 값이 서버 규칙에 맞지 않아요.";
    return `요청을 처리하지 못했어요. (오류 ${error.status})`;
  }
  return "알 수 없는 오류가 났어요.";
}
