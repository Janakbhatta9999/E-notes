"use client";

import { useState, type FormEvent } from "react";
import { messages, type Locale } from "@/i18n";

export function ReportIssueForm({
  locale,
  initialResourceUrl = "",
}: {
  locale: Locale;
  initialResourceUrl?: string;
}) {
  const ne = locale === "ne";
  const t = messages[locale];
  const [issueType, setIssueType] = useState("broken_file");
  const [resourceUrl, setResourceUrl] = useState(initialResourceUrl);
  const [details, setDetails] = useState("");
  const [pending, setPending] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (pending) return;

    setPending(true);
    setError(null);

    try {
      const response = await fetch("/api/report-issue", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          issueType,
          resourceUrl: resourceUrl.trim(),
          details: details.trim(),
        }),
      });

      const data = (await response.json().catch(() => null)) as { error?: string } | null;
      if (!response.ok) {
        setError(data?.error || t.reportIssueError);
        return;
      }

      setSubmitted(true);
      setDetails("");
    } catch {
      setError(t.reportIssueError);
    } finally {
      setPending(false);
    }
  }

  if (submitted) {
    return (
      <div role="status" className="max-w-2xl rounded-2xl border border-emerald-200 bg-emerald-50 p-6 text-emerald-950 sm:p-8">
        <h2 className="text-xl font-bold">{t.reportIssueSuccessTitle}</h2>
        <p className="mt-2 text-sm leading-6">{t.reportIssueSuccessBody}</p>
        <button
          type="button"
          onClick={() => {
            setSubmitted(false);
            setError(null);
          }}
          className="mt-5 inline-flex rounded-lg bg-management px-5 py-3 text-sm font-bold text-white transition-colors hover:bg-management-dark"
        >
          {t.reportIssueSubmitAnother}
        </button>
      </div>
    );
  }

  return (
    <form onSubmit={handleSubmit} className="grid max-w-2xl gap-5 rounded-2xl border border-border bg-white p-6 sm:p-8">
      <label className="grid gap-2 text-sm font-bold text-brand-dark">
        {ne ? "समस्याको प्रकार" : "Issue type"}
        <select
          name="issueType"
          value={issueType}
          onChange={(event) => setIssueType(event.target.value)}
          disabled={pending}
          className="h-12 rounded-lg border border-border bg-white px-3 text-sm font-normal text-text"
        >
          <option value="broken_file">{t.reportIssueTypeBrokenFile}</option>
          <option value="incorrect_label">{t.reportIssueTypeIncorrectLabel}</option>
          <option value="unreadable_file">{t.reportIssueTypeUnreadable}</option>
          <option value="content_concern">{t.reportIssueTypeContent}</option>
          <option value="other">{t.reportIssueTypeOther}</option>
        </select>
      </label>

      <label className="grid gap-2 text-sm font-bold text-brand-dark">
        {ne ? "स्रोतको लिंक" : "Resource link"}
        <input
          name="resourceUrl"
          type="text"
          maxLength={500}
          value={resourceUrl}
          onChange={(event) => setResourceUrl(event.target.value)}
          placeholder={t.reportIssueUrlPlaceholder}
          disabled={pending}
          className="h-12 rounded-lg border border-border px-3 text-sm font-normal text-text placeholder:text-muted"
        />
      </label>

      <label className="grid gap-2 text-sm font-bold text-brand-dark">
        {ne ? "थप विवरण" : "Details"}
        <textarea
          name="details"
          rows={5}
          maxLength={1000}
          value={details}
          onChange={(event) => setDetails(event.target.value)}
          placeholder={t.reportIssueDetailsPlaceholder}
          disabled={pending}
          className="rounded-lg border border-border p-3 text-sm font-normal text-text placeholder:text-muted"
        />
      </label>

      {error && (
        <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700">
          {error}
        </p>
      )}

      <button
        type="submit"
        disabled={pending}
        className="h-12 rounded-lg bg-science text-sm font-bold text-white transition-colors hover:bg-science-dark disabled:cursor-not-allowed disabled:opacity-50"
      >
        {pending ? t.reportIssueSubmitting : ne ? "रिपोर्ट पेश गर्नुहोस्" : "Submit report"}
      </button>
    </form>
  );
}
