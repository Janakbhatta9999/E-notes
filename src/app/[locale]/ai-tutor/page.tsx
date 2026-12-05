import { Suspense } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { AssistantChat } from "@/components/public/AssistantChat";
import { ContentLoading } from "@/components/public/ContentLoading";
import { PageHeader } from "@/components/public/PageHeader";
import { isLocale, messages } from "@/i18n";

const aiTutorEnabled = process.env.NEXT_PUBLIC_ENABLE_AI_TUTOR === "true";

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

  if (!aiTutorEnabled) {
    return (
      <>
        <PageHeader
          locale={locale}
          eyebrow={t.aiTutorEyebrow}
          title={t.aiTutor}
          description={t.aiTutorDescription}
        />
        <section className="site-container py-16">
          <div className="rounded-2xl border border-dashed border-border bg-white p-8 text-center">
            <p className="text-lg font-bold text-brand-dark">
              {locale === "ne" ? "AI सहायक छिट्टै आउँदैछ" : "AI Study Assistant coming soon"}
            </p>
            <p className="mt-2 text-muted">
              {locale === "ne"
                ? "हामी अध्ययन नोटहरू तयार गरिरहेका छौं। चाँडै उपलब्ध हुनेछ।"
                : "We are preparing study notes. The AI tutor will be available soon."}
            </p>
          </div>
        </section>
      </>
    );
  }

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
