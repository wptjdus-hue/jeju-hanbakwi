"use client";

// 모든 화면 맨 아래: 마음이 힘들 때(공공 상담 안내) · 귤멍 모드. 눈에 너무 띄지 않게, 그러나 어디서든 찾을 수 있게.
import Link from "next/link";
import { HeartHandshake } from "lucide-react";
import { LogoMark } from "./Logo";
import { useI18n } from "./I18nProvider";

export function Footer() {
  const { t } = useI18n();
  return (
    <footer className="border-t border-line bg-surface/60">
      {/* pb-24: 좁은 화면에서 하단 탭에 가리지 않게 */}
      <div className="mx-auto flex max-w-6xl flex-wrap items-center gap-x-6 gap-y-2 px-4 pt-5 pb-24 text-sm text-muted md:pb-6">
        <Link href="/care" className="inline-flex items-center gap-1.5 hover:text-secondary hover:underline">
          <HeartHandshake size={16} aria-hidden="true" />
          {t("footer.care")}
        </Link>
        <Link href="/rest" className="inline-flex items-center gap-1.5 hover:text-secondary hover:underline">
          <LogoMark size={18} />
          {t("footer.rest")}
        </Link>
        <Link href="/privacy" className="hover:text-secondary hover:underline">
          {t("footer.privacy")}
        </Link>
      </div>
    </footer>
  );
}
