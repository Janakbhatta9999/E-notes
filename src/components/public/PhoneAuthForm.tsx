"use client";

import { useEffect, useRef, useState, type FormEvent } from "react";
import type { AuthError } from "@supabase/supabase-js";
import type { Locale } from "@/i18n";
import type { createBrowserSupabaseClient } from "@/lib/supabase/browser";

type Client = ReturnType<typeof createBrowserSupabaseClient>;

const copy = {
  en: {
    phone: "Phone number",
    phoneHint: "Enter a Nepali mobile number or include the country code.",
    invalidPhone: "Enter a valid phone number with its country code.",
    send: "Send verification code",
    sending: "Sending…",
    sent: "Check your SMS messages for a code.",
    code: "SMS verification code",
    invalidCode: "Enter the six-digit code from the text message.",
    verify: "Verify and sign in",
    verifying: "Verifying…",
    resend: "Send a new code",
    resendAfter: "Resend in",
    change: "Change phone number",
    rateLimited: "Too many requests. Wait before requesting another code.",
    unavailable: "SMS sign-in is unavailable. You can sign in with email or Google.",
    sendFailed: "Could not send a code. Check the number and try again.",
    verifyFailed: "The code is incorrect or has expired. Check the code or request a new one.",
  },
  ne: {
    phone: "फोन नम्बर",
    phoneHint: "नेपाली मोबाइल नम्बर वा देशको कोडसहितको नम्बर लेख्नुहोस्।",
    invalidPhone: "देशको कोडसहित मान्य फोन नम्बर लेख्नुहोस्।",
    send: "प्रमाणीकरण कोड पठाउनुहोस्",
    sending: "पठाउँदै…",
    sent: "कोडका लागि आफ्नो SMS हेर्नुहोस्।",
    code: "SMS प्रमाणीकरण कोड",
    invalidCode: "SMS मा आएको छ अङ्कको कोड लेख्नुहोस्।",
    verify: "प्रमाणित गरेर साइन इन गर्नुहोस्",
    verifying: "प्रमाणित गर्दै…",
    resend: "नयाँ कोड पठाउनुहोस्",
    resendAfter: "फेरि पठाउन बाँकी",
    change: "फोन नम्बर बदल्नुहोस्",
    rateLimited: "धेरै अनुरोध भए। फेरि कोड माग्न केहीबेर पर्खनुहोस्।",
    unavailable: "SMS लगइन उपलब्ध छैन। इमेल वा Google बाट साइन इन गर्न सक्नुहुन्छ।",
    sendFailed: "कोड पठाउन सकिएन। नम्बर जाँचेर फेरि प्रयास गर्नुहोस्।",
    verifyFailed: "कोड गलत छ वा म्याद सकियो। कोड जाँच्नुहोस् वा नयाँ कोड माग्नुहोस्।",
  },
};

const control = "w-full rounded-lg border border-border px-3 py-2.5 text-base text-brand-dark focus:border-science focus:ring-2 focus:ring-science/20 disabled:bg-page-bg";
const button = "w-full rounded-lg bg-science px-4 py-3 text-sm font-bold text-white hover:bg-science-dark disabled:cursor-not-allowed disabled:opacity-50";
const resendDelay = 60;

function asciiDigits(value: string) {
  return value.replace(/[०-९]/g, (digit) => String(digit.charCodeAt(0) - 0x966));
}

function normalizePhone(value: string) {
  const compact = asciiDigits(value).replace(/[\s().-]/g, "");
  const withoutInternationalPrefix = compact.replace(/^00/, "+");
  const phone = /^9\d{9}$/.test(withoutInternationalPrefix) ? "+977" + withoutInternationalPrefix : withoutInternationalPrefix;
  return /^\+[1-9]\d{6,14}$/.test(phone) ? phone : null;
}

function phoneError(error: AuthError, t: typeof copy.en, verifying: boolean) {
  if (error.code === "phone_provider_disabled" || error.code === "sms_send_failed" || error.code === "captcha_failed") {
    return t.unavailable;
  }
  if (error.status === 429 || error.code === "over_sms_send_rate_limit") return t.rateLimited;
  return verifying ? t.verifyFailed : t.sendFailed;
}

export function PhoneAuthForm({
  client, locale, pending, setPending, onSignedIn,
}: {
  client: Client;
  locale: Locale;
  pending: boolean;
  setPending: (pending: boolean) => void;
  onSignedIn: () => void;
}) {
  const t = copy[locale];
  const codeRef = useRef<HTMLInputElement>(null);
  const [phone, setPhone] = useState("");
  const [sentTo, setSentTo] = useState<string | null>(null);
  const [code, setCode] = useState("");
  const [resendAt, setResendAt] = useState(0);
  const [remaining, setRemaining] = useState(0);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    if (!resendAt) return;
    const timer = window.setInterval(() => {
      const seconds = Math.max(0, Math.ceil((resendAt - Date.now()) / 1000));
      setRemaining(seconds);
      if (!seconds) window.clearInterval(timer);
    }, 500);
    return () => window.clearInterval(timer);
  }, [resendAt]);

  useEffect(() => {
    if (sentTo && !pending) codeRef.current?.focus();
  }, [sentTo, pending]);

  async function sendCode(number: string) {
    if (!client || pending || Date.now() < resendAt) return;
    setError(null);
    setPending(true);
    try {
      const { error: sendError } = await client.auth.signInWithOtp({ phone: number, options: { channel: "sms" } });
      if (sendError) {
        setError(phoneError(sendError, t, false));
        return;
      }
      setSentTo(number);
      setCode("");
      setResendAt(Date.now() + resendDelay * 1000);
      setRemaining(resendDelay);
    } catch {
      setError(t.sendFailed);
    } finally {
      setPending(false);
    }
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client || pending) return;
    if (!sentTo) {
      const number = normalizePhone(phone);
      if (number) await sendCode(number);
      else setError(t.invalidPhone);
      return;
    }

    if (!/^\d{6}$/.test(code)) {
      setError(t.invalidCode);
      return;
    }

    setError(null);
    setPending(true);
    try {
      const { data, error: verificationError } = await client.auth.verifyOtp({ phone: sentTo, token: code, type: "sms" });
      if (verificationError) setError(phoneError(verificationError, t, true));
      else if (data.session) onSignedIn();
      else setError(t.verifyFailed);
    } catch {
      setError(t.verifyFailed);
    } finally {
      setPending(false);
    }
  }

  const unavailable = !client || pending;
  return (
    <form onSubmit={handleSubmit} className="space-y-4">
      {sentTo ? (
        <div>
          <p id="phone-code-hint" role="status" className="mb-3 text-sm text-muted">{t.sent} <bdi>{sentTo}</bdi></p>
          <label htmlFor="auth-sms-code" className="mb-1.5 block text-sm font-semibold text-brand-dark">{t.code}</label>
          <input
            ref={codeRef} id="auth-sms-code" name="sms-code" type="text" inputMode="numeric"
            autoComplete="one-time-code" maxLength={6} required disabled={unavailable} value={code}
            onChange={(event) => setCode(asciiDigits(event.target.value))} aria-describedby="phone-code-hint" className={control}
          />
        </div>
      ) : (
        <div>
          <label htmlFor="auth-phone" className="mb-1.5 block text-sm font-semibold text-brand-dark">{t.phone}</label>
          <input
            id="auth-phone" name="phone" type="tel" autoComplete="tel" maxLength={32} required
            disabled={unavailable} value={phone} onChange={(event) => setPhone(event.target.value)}
            aria-describedby="phone-entry-hint" placeholder="+977" className={control}
          />
          <p id="phone-entry-hint" className="mt-1.5 text-xs text-muted">{t.phoneHint}</p>
        </div>
      )}
      {error && <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700">{error}</p>}
      <button type="submit" disabled={unavailable || (!sentTo && remaining > 0)} className={button}>
        {sentTo ? pending ? t.verifying : t.verify : pending ? t.sending : t.send}
      </button>
      {(sentTo || remaining > 0) && (
        <div className="flex flex-wrap items-center justify-between gap-2 text-sm">
          {sentTo && (
            <button type="button" disabled={unavailable} onClick={() => { setSentTo(null); setCode(""); setError(null); }} className="min-h-11 font-semibold text-science">
              {t.change}
            </button>
          )}
          {remaining > 0 ? (
            <p className="text-muted">{t.resendAfter} {remaining}s</p>
          ) : sentTo && (
            <button type="button" disabled={unavailable} onClick={() => void sendCode(sentTo)} className="min-h-11 font-semibold text-science">
              {t.resend}
            </button>
          )}
        </div>
      )}
    </form>
  );
}
