"use client";

// 개인정보처리방침: 구글 로그인을 누구나 쓰게 '앱 게시'하려면 구글이 이 페이지 주소를 요구합니다.
// 문구는 번역 사전(privacy.*)에, 연락처는 brand.ts 한 곳에 둡니다. 서버를 부르지 않아 서버가 꺼져 있어도 보입니다.
import { useI18n } from "@/components/I18nProvider";
import { BRAND } from "@/lib/brand";
import { PRIVACY_SECTIONS } from "@/lib/privacy";

export default function PrivacyPage() {
  const { t } = useI18n();
  return (
    <article className="mx-auto max-w-2xl space-y-6">
      <header className="space-y-2">
        <h1 className="title-page">{t("privacy.title")}</h1>
        <p className="text-xs text-muted">{t("privacy.updated")}</p>
        <p className="text-sm leading-relaxed">{t("privacy.intro")}</p>
      </header>
      {PRIVACY_SECTIONS.map((key) => (
        <section key={key} className="space-y-1.5">
          <h2 className="font-semibold">{t(`privacy.${key}.title`)}</h2>
          <p className="text-sm leading-relaxed text-muted">{t(`privacy.${key}.body`)}</p>
        </section>
      ))}
      {/* 연락처를 정하지 않았으면 이 칸은 그리지 않습니다 */}
      {BRAND.contactEmail && (
        <section className="space-y-1.5">
          <h2 className="font-semibold">{t("privacy.contact.title")}</h2>
          <a href={`mailto:${BRAND.contactEmail}`} className="text-sm font-semibold text-secondary hover:underline">
            {BRAND.contactEmail}
          </a>
        </section>
      )}
    </article>
  );
}
