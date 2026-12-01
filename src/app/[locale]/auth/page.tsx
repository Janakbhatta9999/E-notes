import { Suspense } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { AuthPanel } from "@/components/public/AuthPanel";
import { ContentLoading } from "@/components/public/ContentLoading";
import { isLocale, messages } from "@/i18n";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) return {};
  return {
    title: messages[locale].signIn,
    description: messages[locale].authDescription,
    robots: { index: false, follow: false },
  };
}

export default function AuthPage({ params }: { params: Promise<{ locale: string }> }) {
  return (
    <Suspense fallback={<ContentLoading locale="en" />}>
      <AuthPageContent params={params} />
    </Suspense>
  );
}

async function AuthPageContent({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();

  return (
    <div className="site-container py-12 sm:py-16">
      <AuthPanel locale={locale} />
    </div>
  );
}
