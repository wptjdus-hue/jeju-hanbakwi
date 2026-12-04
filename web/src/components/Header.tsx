"use client";

// 넓은 화면: 위쪽 메뉴 + 언어 고르기 / 768px 미만: 위쪽은 이름 + 언어 고르기, 아래쪽 탭 5개
import Link from "next/link";
import { usePathname } from "next/navigation";
import { Heart, Home, Leaf, Search, Sparkles } from "lucide-react";
import { NAV_ITEMS } from "@/lib/brand";
import { useI18n } from "./I18nProvider";
import { LanguageSwitcher } from "./LanguageSwitcher";
import { Logo, LogoMark } from "./Logo";

// 하단 탭 그림. 귤멍 탭은 로고 그림(멍하니 쉬는 귤)을 그대로 씁니다.
const ICONS: Record<(typeof NAV_ITEMS)[number]["icon"], (props: { size?: number }) => React.ReactNode> = {
  home: Home,
  citrus: ({ size }) => <LogoMark size={size} />,
  leaf: Leaf,
  sparkles: Sparkles,
  search: Search,
};

// 지금 주소가 메뉴의 href 에 해당하는지("/" 는 정확히 같을 때만)
function isActive(pathname: string, href: string) {
  return href === "/" ? pathname === "/" : pathname === href || pathname.startsWith(href + "/");
}

export function Header() {
  const pathname = usePathname();
  const { t } = useI18n();

  return (
    <>
      <header className="sticky top-0 z-40 border-b border-line bg-surface/90 backdrop-blur">
        <div className="mx-auto flex h-14 max-w-6xl items-center justify-between gap-3 px-4">
          <Link href="/" className="shrink-0" aria-label={t("brand.name")}>
            <Logo />
          </Link>
          <div className="flex items-center gap-2">
            {/* 넓은 화면에서만 보이는 상단 메뉴 */}
            <nav aria-label="Main" className="hidden gap-1 md:flex">
              {NAV_ITEMS.map((item) => {
                const active = isActive(pathname, item.href);
                return (
                  <Link
                    key={item.href}
                    href={item.href}
                    aria-current={active ? "page" : undefined}
                    className={`whitespace-nowrap rounded-pill px-3.5 py-2 text-sm font-semibold transition-colors ${
                      active ? "bg-primary text-white" : "text-ink hover:bg-sand"
                    }`}
                  >
                    {t(`nav.${item.key}`)}
                  </Link>
                );
              })}
            </nav>
            <Link
              href="/favorites"
              aria-label={t("fav.open")}
              aria-current={pathname === "/favorites" ? "page" : undefined}
              className={`inline-flex h-9 w-9 items-center justify-center rounded-full transition-colors ${
                pathname === "/favorites" ? "bg-primary text-white" : "text-ink hover:bg-sand"
              }`}
            >
              <Heart size={18} aria-hidden="true" />
            </Link>
            <LanguageSwitcher />
          </div>
        </div>
      </header>

      {/* 좁은 화면에서만 보이는 하단 탭 */}
      <nav aria-label="Tabs" className="fixed inset-x-0 bottom-0 z-40 grid grid-cols-5 border-t border-line bg-surface md:hidden">
        {NAV_ITEMS.map((item) => {
          const Icon = ICONS[item.icon];
          const active = isActive(pathname, item.href);
          return (
            <Link
              key={item.href}
              href={item.href}
              aria-current={active ? "page" : undefined}
              className={`flex flex-col items-center gap-0.5 py-2 text-center text-[11px] font-semibold leading-tight ${
                active ? "text-primary" : "text-muted"
              }`}
            >
              <span aria-hidden="true">
                <Icon size={22} />
              </span>
              {t(`nav.${item.key}`)}
            </Link>
          );
        })}
      </nav>
    </>
  );
}
