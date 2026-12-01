import { Suspense } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { ContentLoading } from "@/components/public/ContentLoading";
import { PageHeader } from "@/components/public/PageHeader";
import { ReportIssueForm } from "@/components/public/ReportIssueForm";
import { isLocale } from "@/i18n";

type ReportIssueSearchParams = { resourceUrl?: string | string[] };

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) return {};
  return {
    title: locale === "ne" ? "समस्या रिपोर्ट" : "Report an issue",
    description: locale === "ne"
      ? "नचल्ने लिङ्क, गलत लेबल वा सामग्रीमा त्रुटि रिपोर्ट गर्नुहोस्।"
      : "Report broken links, incorrect labels, or unreadable files on eNotes Nepal.",
  };
}

export default function ReportIssuePage({
  params,
  searchParams,
}: {
  params: Promise<{ locale: string }>;
  searchParams: Promise<ReportIssueSearchParams>;
}) {
  return (
    <Suspense fallback={<ContentLoading locale="en" />}>
      <ReportIssuePageContent params={params} searchParams={searchParams} />
    </Suspense>
  );
}

async function ReportIssuePageContent({
  params,
  searchParams,
}: {
  params: Promise<{ locale: string }>;
  searchParams: Promise<ReportIssueSearchParams>;
}) {
  const [{ locale }, filters] = await Promise.all([params, searchParams]);
  if (!isLocale(locale)) notFound();
  const ne = locale === "ne";
  const initialResourceUrl = typeof filters.resourceUrl === "string" ? filters.resourceUrl : "";

  return (
    <>
      <PageHeader locale={locale} eyebrow={ne ? "प्रतिक्रिया" : "Report"} title={ne ? "समस्या रिपोर्ट" : "Report an issue"} description={ne ? "छोटो विवरण दिनुहोस्। यो फारमका लागि खाता आवश्यक छैन।" : "Share a short description; no account is required."} />
      <section className="site-container py-16">
        <ReportIssueForm locale={locale} initialResourceUrl={initialResourceUrl} />
      </section>
    </>
  );
}
