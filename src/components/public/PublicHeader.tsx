"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef } from "react";
import type { Locale } from "@/i18n";
import { messages } from "@/i18n";
import { siteConfig } from "@/config/site";
import { AuthNav } from "@/components/public/AuthNav";

const aiTutorEnabled = process.env.NEXT_PUBLIC_ENABLE_AI_TUTOR === "true";

export function PublicHeader({ locale }: { locale: Locale }) {
  const pathname = usePathname();
  const mobileMenuRef = useRef<HTMLDetailsElement>(null);
  const t = messages[locale];
  const links = [
    { href: `/${locale}/science`, label: t.science },
    { href: `/${locale}/management`, label: t.management },
    { href: `/${locale}/past-papers`, label: t.pastPapers },
    { href: `/${locale}/model-questions`, label: t.modelQuestions },
    { href: `/${locale}/search`, label: t.search },
    ...(aiTutorEnabled ? [{ href: `/${locale}/ai-tutor`, label: t.aiTutorShort }] : []),
    { href: `/${locale}/about`, label: t.about },
    { href: `/${locale}/contact`, label: t.contact },
  ];

  useEffect(() => {
    document.documentElement.lang = locale;
  }, [locale]);

  useEffect(() => {
    if (mobileMenuRef.current) {
      mobileMenuRef.current.open = false;
    }
  }, [pathname]);

  function isActive(href: string) {
    return pathname === href || pathname.startsWith(`${href}/`);
  }

  return (
    <header className="border-b border-slate-800 bg-brand-darkest text-white">
      <nav className="site-container flex h-20 items-center justify-between gap-4" aria-label="Main navigation">
        <Link href={`/${locale}`} className="flex shrink-0 items-center gap-3" aria-label={`${siteConfig.name} home`}>
          <span className="grid h-10 w-10 place-items-center rounded-xl bg-white text-brand-dark">
            <svg aria-hidden="true" viewBox="0 0 24 24" className="h-6 w-6 fill-none stroke-current stroke-2">
              <path d="M4 5.5A2.5 2.5 0 0 1 6.5 3H11v16H6.5A2.5 2.5 0 0 0 4 21.5zM20 5.5A2.5 2.5 0 0 0 17.5 3H13v16h4.5a2.5 2.5 0 0 1 2.5 2.5z" />
            </svg>
          </span>
          <span className="whitespace-nowrap font-bold">{siteConfig.name}</span>
        </Link>
        <div className="hidden items-center gap-4 text-sm font-medium text-slate-200 lg:flex xl:gap-5">
          {links.map((link) => {
            const active = isActive(link.href);
            return (
              <Link
                key={link.href}
                href={link.href}
                aria-current={active ? "page" : undefined}
                className={`whitespace-nowrap rounded-md px-2 py-1 transition-colors ${
                  active ? "bg-white/10 font-semibold text-white" : "hover:text-white"
                }`}
              >
                {link.label}
              </Link>
            );
          })}
        </div>
        <div className="flex shrink-0 items-center gap-2">
          <Link
            href={pathname.replace(/^\/(en|ne)/, locale === "en" ? "/ne" : "/en")}
            className="rounded-lg border border-white/20 px-3 py-2 text-xs font-bold"
            aria-label="Switch language"
          >
            {locale === "en" ? "ने" : "EN"}
          </Link>
          <AuthNav locale={locale} />
          <details ref={mobileMenuRef} className="relative lg:hidden">
            <summary className="grid h-10 w-10 cursor-pointer list-none place-items-center rounded-lg border border-white/20" aria-label={t.openMenu}>
              <svg aria-hidden="true" viewBox="0 0 24 24" className="h-5 w-5 fill-none stroke-current stroke-2">
                <path d="M4 7h16M4 12h16M4 17h16" />
              </svg>
            </summary>
            <div className="animate-slide-down absolute right-0 z-30 mt-3 w-60 rounded-xl border border-white/10 bg-brand-darkest p-2 shadow-2xl">
              {links.map((link) => {
                const active = isActive(link.href);
                return (
                  <Link
                    key={link.href}
                    href={link.href}
                    aria-current={active ? "page" : undefined}
                    onClick={() => {
                      if (mobileMenuRef.current) mobileMenuRef.current.open = false;
                    }}
                    className={`block rounded-lg px-3 py-2.5 text-sm font-semibold ${
                      active ? "bg-white/15 text-white" : "text-slate-200 hover:bg-white/10 hover:text-white"
                    }`}
                  >
                    {link.label}
                  </Link>
                );
              })}
            </div>
          </details>
        </div>
      </nav>
    </header>
  );
}
