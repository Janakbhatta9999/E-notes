"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useRef, useState, useSyncExternalStore } from "react";
import { createBrowserSupabaseClient, useBrowserReady } from "@/lib/supabase/browser";
import type { Locale } from "@/i18n";
import { messages } from "@/i18n";

type ThemeMode = "light" | "dark" | "system";
type TextSize = "normal" | "large";

const themeStorageKey = "enotes-theme";
const textSizeStorageKey = "enotes-text-size";
const prefsEventName = "enotes-prefs-change";

function subscribePrefs(callback: () => void) {
  window.addEventListener(prefsEventName, callback);
  window.addEventListener("storage", callback);
  const media = window.matchMedia?.("(prefers-color-scheme: dark)");
  media?.addEventListener?.("change", callback);
  return () => {
    window.removeEventListener(prefsEventName, callback);
    window.removeEventListener("storage", callback);
    media?.removeEventListener?.("change", callback);
  };
}

function getThemeSnapshot(): ThemeMode {
  const value = localStorage.getItem(themeStorageKey);
  if (value === "dark" || value === "system" || value === "light") return value;
  return "light";
}

function getTextSizeSnapshot(): TextSize {
  return localStorage.getItem(textSizeStorageKey) === "large" ? "large" : "normal";
}

function applyThemeToDocument(mode: ThemeMode) {
  const prefersDark = window.matchMedia?.("(prefers-color-scheme: dark)").matches ?? false;
  const shouldUseDark = mode === "dark" || (mode === "system" && prefersDark);
  document.documentElement.classList.toggle("dark", shouldUseDark);
}

export function AuthNav({ locale }: { locale: Locale }) {
  const t = messages[locale];
  const pathname = usePathname();
  const initialized = useBrowserReady();
  const supabase = initialized ? createBrowserSupabaseClient() : null;
  const menuRef = useRef<HTMLDivElement>(null);

  const [open, setOpen] = useState(false);
  const [accountLabel, setAccountLabel] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  const theme = useSyncExternalStore<ThemeMode>(subscribePrefs, getThemeSnapshot, () => "light");
  const textSize = useSyncExternalStore<TextSize>(subscribePrefs, getTextSizeSnapshot, () => "normal");

  const enPath = pathname.replace(/^\/(en|ne)(?=\/|$)/, "/en") || "/en";
  const nePath = pathname.replace(/^\/(en|ne)(?=\/|$)/, "/ne") || "/ne";

  useEffect(() => {
    if (!supabase) return;

    let active = true;
    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      if (active) {
        const user = session?.user;
        setAccountLabel(user?.email || (user?.phone ? "•••• " + user.phone.slice(-4) : null));
        setError(null);
        setLoading(false);
      }
    });

    void supabase.auth.getSession()
      .then(({ data, error: sessionError }) => {
        if (!active) return;
        if (sessionError) setError(sessionError.message);
        const user = data.session?.user;
        setAccountLabel(user?.email || (user?.phone ? "•••• " + user.phone.slice(-4) : null));
        setLoading(false);
      })
      .catch((cause: unknown) => {
        if (!active) return;
        setError(cause instanceof Error ? cause.message : t.authRequestFailed);
        setLoading(false);
      });

    return () => {
      active = false;
      subscription.unsubscribe();
    };
  }, [supabase, t.authRequestFailed]);

  useEffect(() => {
    if (!initialized) return;
    applyThemeToDocument(theme);
    document.documentElement.setAttribute("data-text-size", textSize);
  }, [initialized, theme, textSize]);

  useEffect(() => {
    if (!open) return;

    function handlePointerDown(event: PointerEvent) {
      if (menuRef.current && !menuRef.current.contains(event.target as Node)) {
        setOpen(false);
      }
    }

    function handleKeyDown(event: KeyboardEvent) {
      if (event.key === "Escape") {
        setOpen(false);
      }
    }

    document.addEventListener("pointerdown", handlePointerDown);
    document.addEventListener("keydown", handleKeyDown);
    return () => {
      document.removeEventListener("pointerdown", handlePointerDown);
      document.removeEventListener("keydown", handleKeyDown);
    };
  }, [open]);

  function selectTheme(nextTheme: ThemeMode) {
    localStorage.setItem(themeStorageKey, nextTheme);
    applyThemeToDocument(nextTheme);
    window.dispatchEvent(new Event(prefsEventName));
  }

  function selectTextSize(nextSize: TextSize) {
    localStorage.setItem(textSizeStorageKey, nextSize);
    document.documentElement.setAttribute("data-text-size", nextSize);
    window.dispatchEvent(new Event(prefsEventName));
  }

  async function handleSignOut() {
    const client = createBrowserSupabaseClient();
    if (!client) return;

    setError(null);
    try {
      const { error: signOutError } = await client.auth.signOut();
      if (signOutError) setError(signOutError.message);
      setOpen(false);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : t.authRequestFailed);
    }
  }

  const userInitial = accountLabel?.trim().charAt(0).toUpperCase() || null;

  return (
    <div ref={menuRef} className="relative">
      <button
        type="button"
        onClick={() => setOpen((prev) => !prev)}
        aria-expanded={open}
        aria-haspopup="menu"
        aria-label={t.profileMenu}
        className="inline-flex h-10 items-center gap-2 rounded-full border border-white/20 bg-white/5 pl-1.5 pr-3 text-xs font-semibold text-white transition-colors hover:border-white/35 hover:bg-white/15 max-[379px]:w-10 max-[379px]:justify-center max-[379px]:p-0"
      >
        <span className={`relative grid h-7 w-7 shrink-0 place-items-center rounded-full text-xs font-bold ${
          userInitial ? "bg-science text-white" : "bg-white/15 text-slate-100"
        }`}>
          {userInitial ? (
            <>
              {userInitial}
              <span aria-hidden="true" className="absolute -bottom-0.5 -right-0.5 h-2.5 w-2.5 rounded-full border-2 border-brand-darkest bg-emerald-400" />
            </>
          ) : (
            <svg aria-hidden="true" viewBox="0 0 24 24" className="h-4 w-4 fill-none stroke-current stroke-2">
              <path strokeLinecap="round" strokeLinejoin="round" d="M15.75 6a3.75 3.75 0 1 1-7.5 0 3.75 3.75 0 0 1 7.5 0ZM4.5 20.118a7.5 7.5 0 0 1 15 0A17.933 17.933 0 0 1 12 21.75c-2.676 0-5.216-.584-7.5-1.632Z" />
            </svg>
          )}
        </span>
        <span className="font-bold tracking-wide text-slate-100 max-[379px]:hidden">
          {locale === "en" ? "EN" : "ने"}
        </span>
        <svg
          aria-hidden="true"
          viewBox="0 0 20 20"
          className={`h-3.5 w-3.5 fill-current text-slate-300 transition-transform max-[379px]:hidden ${open ? "rotate-180" : ""}`}
        >
          <path fillRule="evenodd" d="M5.23 7.21a.75.75 0 0 1 1.06.02L10 11.168l3.71-3.938a.75.75 0 1 1 1.08 1.04l-4.25 4.5a.75.75 0 0 1-1.08 0l-4.25-4.5a.75.75 0 0 1 .02-1.06Z" clipRule="evenodd" />
        </svg>
      </button>

      {open && (
        <div
          role="menu"
          aria-label={t.profileMenu}
          className="animate-slide-down absolute right-0 z-40 mt-3 w-76 max-w-[calc(100vw-2rem)] rounded-2xl border border-border bg-white p-3.5 text-text shadow-2xl"
        >
          <div className="rounded-xl bg-page-bg p-3">
            {initialized && supabase && loading ? (
              <div className="h-10 animate-pulse rounded-lg bg-border/60" />
            ) : accountLabel ? (
              <div className="flex items-center justify-between gap-3">
                <div className="flex min-w-0 items-center gap-2.5">
                  <span className="grid h-9 w-9 shrink-0 place-items-center rounded-full bg-science text-sm font-bold text-white">
                    {userInitial}
                  </span>
                  <div className="min-w-0">
                    <p className="text-[11px] font-bold uppercase tracking-wider text-management">
                      {t.signedInLabel}
                    </p>
                    <p className="truncate text-xs font-semibold text-brand-dark" title={accountLabel}>
                      {accountLabel}
                    </p>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={handleSignOut}
                  className="shrink-0 rounded-lg border border-border bg-white px-2.5 py-1.5 text-xs font-bold text-brand-dark transition-colors hover:border-red-300 hover:text-accent"
                >
                  {t.signOut}
                </button>
              </div>
            ) : (
              <div>
                <p className="text-xs font-medium text-muted">{t.browsingFree}</p>
                <Link
                  href={`/${locale}/auth`}
                  onClick={() => setOpen(false)}
                  className="mt-2.5 flex w-full items-center justify-center gap-2 rounded-lg bg-science px-3 py-2 text-xs font-bold text-white hover:bg-science-dark dark:bg-science-dark dark:text-black dark:hover:bg-science-light transition-colors"
                >
                  {t.signIn} / {t.signUp}
                </Link>
              </div>
            )}
            {error && (
              <p role="alert" className="mt-2 rounded bg-red-50 px-2 py-1 text-[11px] text-red-700">
                {error}
              </p>
            )}
          </div>

          <div className="mt-3 space-y-3 border-t border-border pt-3">
            <div>
              <p className="mb-1.5 text-[11px] font-bold uppercase tracking-wider text-muted">
                {t.languageLabel}
              </p>
              <div className="grid grid-cols-2 gap-1 rounded-xl bg-page-bg p-1">
                <Link
                  href={enPath}
                  onClick={() => setOpen(false)}
                  className={`rounded-lg px-2.5 py-1.5 text-center text-xs font-bold transition-colors ${
                    locale === "en"
                      ? "bg-white text-science shadow-sm"
                      : "text-muted hover:text-brand-dark"
                  }`}
                >
                  English (EN)
                </Link>
                <Link
                  href={nePath}
                  onClick={() => setOpen(false)}
                  className={`rounded-lg px-2.5 py-1.5 text-center text-xs font-bold transition-colors ${
                    locale === "ne"
                      ? "bg-white text-science shadow-sm"
                      : "text-muted hover:text-brand-dark"
                  }`}
                >
                  नेपाली (ने)
                </Link>
              </div>
            </div>

            <div>
              <p className="mb-1.5 text-[11px] font-bold uppercase tracking-wider text-muted">
                {t.themeLabel}
              </p>
              <div className="grid grid-cols-3 gap-1 rounded-xl bg-page-bg p-1">
                {([
                  { value: "light", label: t.themeLight },
                  { value: "dark", label: t.themeDark },
                  { value: "system", label: t.themeAuto },
                ] as const).map((option) => (
                  <button
                    key={option.value}
                    type="button"
                    onClick={() => selectTheme(option.value)}
                    className={`rounded-lg px-2 py-1.5 text-xs font-bold transition-colors ${
                      theme === option.value
                        ? "bg-white text-science shadow-sm"
                        : "text-muted hover:text-brand-dark"
                    }`}
                  >
                    {option.label}
                  </button>
                ))}
              </div>
            </div>

            <div>
              <p className="mb-1.5 text-[11px] font-bold uppercase tracking-wider text-muted">
                {t.readingSizeLabel}
              </p>
              <div className="grid grid-cols-2 gap-1 rounded-xl bg-page-bg p-1">
                {([
                  { value: "normal", label: `A · ${t.readingSizeNormal}` },
                  { value: "large", label: `A+ · ${t.readingSizeLarge}` },
                ] as const).map((option) => (
                  <button
                    key={option.value}
                    type="button"
                    onClick={() => selectTextSize(option.value)}
                    className={`rounded-lg px-2 py-1.5 text-xs font-bold transition-colors ${
                      textSize === option.value
                        ? "bg-white text-science shadow-sm"
                        : "text-muted hover:text-brand-dark"
                    }`}
                  >
                    {option.label}
                  </button>
                ))}
              </div>
            </div>
          </div>

          <div className="mt-3 border-t border-border pt-2.5">
            <p className="mb-1 px-1 text-[11px] font-bold uppercase tracking-wider text-muted">
              {t.quickShortcuts}
            </p>
            <div className="grid gap-0.5 text-xs font-semibold">
              <Link
                href={`/${locale}/search`}
                onClick={() => setOpen(false)}
                className="flex items-center justify-between rounded-lg px-2.5 py-2 text-brand-dark transition-colors hover:bg-page-bg hover:text-science"
              >
                <span>{t.search}</span>
                <span aria-hidden="true">→</span>
              </Link>
              <Link
                href={`/${locale}/ai-tutor`}
                onClick={() => setOpen(false)}
                className="flex items-center justify-between rounded-lg px-2.5 py-2 text-brand-dark transition-colors hover:bg-page-bg hover:text-science"
              >
                <span>{t.aiTutor}</span>
                <span aria-hidden="true">→</span>
              </Link>
              <Link
                href={`/${locale}/report-issue`}
                onClick={() => setOpen(false)}
                className="flex items-center justify-between rounded-lg px-2.5 py-2 text-brand-dark transition-colors hover:bg-page-bg hover:text-science"
              >
                <span>{t.reportIssue}</span>
                <span aria-hidden="true">→</span>
              </Link>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
