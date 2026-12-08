"use client";

import { useEffect, useState, type FormEvent } from "react";
import { useRouter } from "next/navigation";
import { createBrowserSupabaseClient, useBrowserReady } from "@/lib/supabase/browser";
import type { Locale } from "@/i18n";
import { messages } from "@/i18n";
import { PhoneAuthForm } from "./PhoneAuthForm";

type AuthMode = "sign-in" | "sign-up";
type SupabaseClient = ReturnType<typeof createBrowserSupabaseClient>;

function getCallbackError() {
  if (typeof window === "undefined") return null;
  const params = new URLSearchParams(window.location.search);
  return params.get("error_description") ?? params.get("error");
}

export function AuthPanel({ locale }: { locale: Locale }) {
  const t = messages[locale];
  const router = useRouter();
  const initialized = useBrowserReady();
  const client: SupabaseClient = initialized ? createBrowserSupabaseClient() : null;
  const callbackError = initialized ? getCallbackError() : null;
  const [mode, setMode] = useState<AuthMode>("sign-in");
  const [method, setMethod] = useState<"email" | "phone">("email");
  const [pending, setPending] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  useEffect(() => {
    if (!client) return;

    let active = true;
    const {
      data: { subscription },
    } = client.auth.onAuthStateChange((_event, session) => {
      if (active && session) {
        router.replace(`/${locale}`);
      }
    });

    void client.auth.getSession()
      .then(({ data, error: sessionError }) => {
        if (!active) return;
        if (sessionError) setError(sessionError.message);
        if (data.session) router.replace(`/${locale}`);
      })
      .catch((cause: unknown) => {
        if (active) setError(cause instanceof Error ? cause.message : t.authRequestFailed);
      });

    return () => {
      active = false;
      subscription.unsubscribe();
    };
  }, [client, locale, router, t.authRequestFailed]);

  function changeMode(nextMode: AuthMode) {
    setMode(nextMode);
    setError(null);
    setNotice(null);
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client || pending) return;

    const formData = new FormData(event.currentTarget);
    const email = String(formData.get("email") ?? "").trim();
    const password = String(formData.get("password") ?? "");

    setPending(true);
    setError(null);
    setNotice(null);

    try {
      if (mode === "sign-in") {
        const { error: signInError } = await client.auth.signInWithPassword({ email, password });
        if (signInError) throw signInError;
        router.replace(`/${locale}`);
      } else {
        const { data, error: signUpError } = await client.auth.signUp({
          email,
          password,
          options: {
            emailRedirectTo: `${window.location.origin}/${locale}/auth`,
          },
        });
        if (signUpError) throw signUpError;

        if (data.session) {
          router.replace(`/${locale}`);
        } else {
          setNotice(t.authCheckEmail);
        }
      }
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : t.authRequestFailed);
    } finally {
      setPending(false);
    }
  }

  async function handleGoogleSignIn() {
    if (!client || pending) return;

    setPending(true);
    setError(null);
    setNotice(null);

    try {
      const { error: signInError } = await client.auth.signInWithOAuth({
        provider: "google",
        options: {
          redirectTo: `${window.location.origin}/${locale}/auth`,
        },
      });
      if (signInError) throw signInError;
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : t.authRequestFailed);
      setPending(false);
    }
  }

  const unavailable = !initialized || !client;

  return (
    <section className="mx-auto w-full max-w-md rounded-2xl border border-border bg-white p-6 shadow-sm sm:p-8">
      <h1 className="text-2xl font-bold tracking-tight text-brand-dark">{t.authTitle}</h1>
      <p className="mt-2 text-sm leading-6 text-muted">{t.authDescription}</p>

      <button
        type="button"
        onClick={handleGoogleSignIn}
        disabled={unavailable || pending}
        className="mt-6 flex w-full items-center justify-center gap-3 rounded-lg border border-border px-4 py-3 text-sm font-bold text-brand-dark transition-colors hover:bg-page-bg disabled:cursor-not-allowed disabled:opacity-50"
      >
        <svg aria-hidden="true" viewBox="0 0 24 24" className="h-5 w-5">
          <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92a5.06 5.06 0 0 1-2.2 3.32v2.77h3.57c2.08-1.92 3.27-4.75 3.27-8.1Z" />
          <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.65l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.15v2.84A11 11 0 0 0 12 23Z" />
          <path fill="#FBBC05" d="M5.84 14.11A6.6 6.6 0 0 1 5.5 12c0-.73.12-1.44.34-2.11V7.05H2.15A11 11 0 0 0 1 12c0 1.78.43 3.46 1.15 4.95l3.69-2.84Z" />
          <path fill="#EA4335" d="M12 5.36c1.62 0 3.06.56 4.21 1.64l3.16-3.16C17.45 2.03 14.97 1 12 1a11 11 0 0 0-9.85 6.05l3.69 2.84c.87-2.6 3.3-4.53 6.16-4.53Z" />
        </svg>
        {t.continueWithGoogle}
      </button>
      <div className="my-5 grid grid-cols-2 gap-1 rounded-xl bg-page-bg p-1" role="group" aria-label={locale === "ne" ? "साइन इन विधि" : "Sign-in method"}>
        {(["email", "phone"] as const).map((option) => (
          <button
            key={option}
            type="button"
            aria-pressed={method === option}
            disabled={pending}
            onClick={() => { setMethod(option); setError(null); setNotice(null); }}
            className="min-h-11 rounded-lg px-3 text-sm font-bold text-muted hover:text-brand-dark aria-pressed:bg-white aria-pressed:text-science aria-pressed:shadow-sm"
          >
            {option === "email" ? t.email : locale === "ne" ? "फोन" : "Phone"}
          </button>
        ))}
      </div>

      {(error ?? callbackError) && (
        <p role="alert" className="mb-4 rounded-lg bg-red-50 p-3 text-sm text-red-700">{error ?? callbackError}</p>
      )}
      {!initialized && <p role="status" className="mb-4 text-sm text-muted">{t.authLoading}</p>}
      {initialized && !client && <p role="alert" className="mb-4 rounded-lg bg-amber-50 p-3 text-sm text-amber-900">{t.authNotConfigured}</p>}

      {method === "phone" ? (
        <PhoneAuthForm client={client} locale={locale} pending={pending} setPending={setPending}
          onSignedIn={() => router.replace("/" + locale)} />
      ) : (
        <>
          <form onSubmit={handleSubmit} className="space-y-4">
            <div>
              <label htmlFor="auth-email" className="mb-1.5 block text-sm font-semibold text-brand-dark">{t.email}</label>
              <input
                id="auth-email"
                name="email"
                type="email"
                autoComplete="email"
                required
                disabled={unavailable || pending}
                className="w-full rounded-lg border border-border px-3 py-2.5 text-sm text-brand-dark outline-none focus:border-science focus:ring-2 focus:ring-science/20 disabled:bg-page-bg"
              />
            </div>
            <div>
              <label htmlFor="auth-password" className="mb-1.5 block text-sm font-semibold text-brand-dark">{t.password}</label>
              <input
                id="auth-password"
                name="password"
                type="password"
                autoComplete={mode === "sign-up" ? "new-password" : "current-password"}
                minLength={6}
                required
                disabled={unavailable || pending}
                className="w-full rounded-lg border border-border px-3 py-2.5 text-sm text-brand-dark outline-none focus:border-science focus:ring-2 focus:ring-science/20 disabled:bg-page-bg"
              />
            </div>

            {notice && <p role="status" className="rounded-lg bg-emerald-50 p-3 text-sm text-emerald-800">{notice}</p>}

            <button
              type="submit"
              disabled={unavailable || pending}
              className="w-full rounded-lg bg-science px-4 py-3 text-sm font-bold text-white hover:bg-science-dark dark:bg-science-dark dark:text-black dark:hover:bg-science-light transition-colors disabled:cursor-not-allowed disabled:opacity-50"
            >
              {pending ? t.authWorking : mode === "sign-in" ? t.signIn : t.signUp}
            </button>
          </form>

          <p className="mt-5 text-center text-sm text-muted">
            {mode === "sign-in" ? t.authNeedAccount : t.authHaveAccount}{" "}
            <button
              type="button"
              onClick={() => changeMode(mode === "sign-in" ? "sign-up" : "sign-in")}
              className="font-bold text-science hover:text-science-dark dark:text-science-dark dark:hover:text-science-light"
            >
              {mode === "sign-in" ? t.signUp : t.signIn}
            </button>
          </p>
        </>
      )}
    </section>
  );
}
