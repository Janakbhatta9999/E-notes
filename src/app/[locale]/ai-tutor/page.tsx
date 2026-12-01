import { Suspense } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { AssistantChat } from "@/components/public/AssistantChat";
import { ContentLoading } from "@/components/public/ContentLoading";
import { PageHeader } from "@/components/public/PageHeader";
import { isLocale, messages } from "@/i18n";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) return {};
  return {
    title: messages[locale].aiTutor,
    description: messages[locale].aiTutorDescription,
  };
}

export default function AiTutorPage({ params }: { params: Promise<{ locale: string }> }) {
  return (
    <Suspense fallback={<ContentLoading locale="en" />}>
      <AiTutorPageContent params={params} />
    </Suspense>
  );
}

async function AiTutorPageContent({ params }: { params: Promise<{ locale: string }> }) {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();

  const t = messages[locale];

  return (
    <>
      <PageHeader
        locale={locale}
        eyebrow={t.aiTutorEyebrow}
        title={t.aiTutor}
        description={t.aiTutorDescription}
      />
      <section className="site-container py-10 sm:py-14">
        <AssistantChat locale={locale} />
      </section>
    </>
  );
}
