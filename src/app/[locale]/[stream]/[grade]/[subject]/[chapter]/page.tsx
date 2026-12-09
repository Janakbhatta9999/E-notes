import { Suspense } from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ContentLoading } from "@/components/public/ContentLoading";
import { DatabaseSetupNotice } from "@/components/public/DatabaseSetupNotice";
import { PageHeader } from "@/components/public/PageHeader";
import { englishDemo, EnglishExercises } from "@/content/english-demo";
import { ResourceGrid } from "@/components/public/ResourceGrid";
import { getPublicAcademicData } from "@/data/academic-repository";
import { isLocale, messages } from "@/i18n";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; stream: string; grade: string; subject: string; chapter: string }>;
}): Promise<Metadata> {
  const { locale, stream, grade, subject, chapter } = await params;
  if (!isLocale(locale)) return {};
  const academicData = await getPublicAcademicData();
  let hasResources = false;
  if (academicData.status === "ready") {
    const streamRow = academicData.streams.find((s) => s.slug === stream);
    const gradeNumber = /^grade-(\d+)$/.exec(grade)?.[1];
    const gradeRow = academicData.grades.find((g) => g.number === Number(gradeNumber));
    const subjectRow = academicData.subjects.find(
      (s) => s.stream_id === streamRow?.id && s.grade_id === gradeRow?.id && s.slug === subject,
    );
    const chapterRow = subjectRow
      ? academicData.chapters.find((c) => c.subject_id === subjectRow.id && c.slug === chapter)
      : null;
    if (chapterRow) {
      hasResources = academicData.resources.some((r) => r.chapter_id === chapterRow.id);
    }
  }
  return {
    title: chapter.replace(/-/g, " "),
    description: messages[locale].chapterPageIntro,
    robots: hasResources ? undefined : { index: false, follow: true },
    alternates: {
      canonical: `/${locale}/${stream}/${grade}/${subject}/${chapter}`,
      languages: {
        en: `/en/${stream}/${grade}/${subject}/${chapter}`,
        ne: `/ne/${stream}/${grade}/${subject}/${chapter}`,
      },
    },
  };
}

type ChapterPageProps = {
  params: Promise<{ locale: string; stream: string; grade: string; subject: string; chapter: string }>;
};

export default function ChapterPage({ params }: ChapterPageProps) {
  return (
    <Suspense fallback={<ContentLoading locale="en" />}>
      <ChapterPageContent params={params} />
    </Suspense>
  );
}

async function ChapterPageContent({ params }: ChapterPageProps) {
  const { locale, stream: streamSlug, grade: gradeSlug, subject: subjectSlug, chapter: chapterSlug } = await params;
  if (!isLocale(locale)) notFound();

  const academicData = await getPublicAcademicData();
  if (academicData.status === "unconfigured") {
    return <section className="site-container py-16"><DatabaseSetupNotice locale={locale} /></section>;
  }

  const stream = academicData.streams.find((item) => item.slug === streamSlug);
  const gradeNumber = /^grade-(\d+)$/.exec(gradeSlug)?.[1];
  const grade = academicData.grades.find((item) => item.number === Number(gradeNumber));
  if (!stream || !grade) notFound();

  const subject = academicData.subjects.find((item) =>
    item.stream_id === stream.id &&
    item.grade_id === grade.id &&
    item.slug === subjectSlug
  );
  if (!subject) notFound();

  const chapter = academicData.chapters.find((item) =>
    item.subject_id === subject.id &&
    item.slug === chapterSlug
  );
  const candidate = englishDemo(grade.number, subject.slug);
  const demo = candidate?.slug === chapterSlug ? candidate : undefined;
  if (!chapter) {
    if (!demo) notFound();
    return <><PageHeader locale={locale} title={demo.title} eyebrow="English literature" description={demo.author}
      breadcrumbs={[{ label: "English", href: `/${locale}/${streamSlug}/${gradeSlug}/${subjectSlug}` }]} /><EnglishExercises demo={demo} /></>;
  }

  const ne = locale === "ne";
  const streamName = ne ? stream.name_ne || stream.name_en : stream.name_en;
  const gradeName = ne ? grade.label_ne || grade.label_en : grade.label_en;
  const subjectName = ne ? subject.name_ne || subject.name_en : subject.name_en;
  const chapterName = ne ? chapter.title_ne || chapter.title_en : chapter.title_en;
  const unit = academicData.units.find((item) => item.id === chapter.unit_id);
  const unitName = unit ? (ne ? unit.title_ne || unit.title_en : unit.title_en) : null;
  const subjectChapters = academicData.chapters
    .filter((item) => item.subject_id === subject.id)
    .sort((a, b) => a.sort_order - b.sort_order);
  const chapterIndex = subjectChapters.findIndex((item) => item.id === chapter.id);
  const previousChapter = chapterIndex > 0 ? subjectChapters[chapterIndex - 1] : null;
  const nextChapter = chapterIndex >= 0 && chapterIndex < subjectChapters.length - 1
    ? subjectChapters[chapterIndex + 1]
    : null;
  const resources = academicData.resources.filter((resource) => resource.chapter_id === chapter.id);
  const subjectHref = `/${locale}/${stream.slug}/grade-${grade.number}/${subject.slug}`;
  const getChapterName = (titleEn: string, titleNe: string | null) => ne ? titleNe || titleEn : titleEn;

  return (
    <>
      <script
        type="application/ld+json"
        dangerouslySetInnerHTML={{
          __html: JSON.stringify({
            "@context": "https://schema.org",
            "@type": "Article",
            headline: chapterName,
            description: chapter.description_en || messages[locale].chapterPageIntro,
            inLanguage: locale,
          }),
        }}
      />
      <PageHeader
        locale={locale}
        eyebrow={unitName || (ne ? "अध्याय" : "Chapter")}
        title={chapterName}
        description={chapter.description_ne && ne
          ? chapter.description_ne
          : chapter.description_en || messages[locale].chapterPageIntro}
        breadcrumbs={[
          { label: streamName, href: `/${locale}/${stream.slug}` },
          { label: gradeName, href: `/${locale}/${stream.slug}/grade-${grade.number}` },
          { label: subjectName, href: subjectHref },
        ]}
      />
      {demo && <EnglishExercises demo={demo} />}
      <section className="site-container py-12 sm:py-16">
        <div className="mb-8 flex flex-wrap items-end justify-between gap-4">
          <div>
            <p className="text-sm font-semibold text-science">
              {chapter.chapter_number
                ? `${ne ? "अध्याय" : "Chapter"} ${chapter.chapter_number}`
                : unitName || (ne ? "अध्याय" : "Chapter")}
              {unitName ? ` · ${unitName}` : ""}
            </p>
            <h2 className="mt-2 text-2xl font-bold text-brand-dark">{messages[locale].chapterResources}</h2>
          </div>
          <Link href={subjectHref} className="text-sm font-bold text-science hover:text-science-dark">
            {messages[locale].browseSubject} →
          </Link>
        </div>

        <ResourceGrid
          resources={resources}
          locale={locale}
          academic={academicData}
          emptyMessage={messages[locale].noChapterResources}
        />

        {(previousChapter || nextChapter) && (
          <nav aria-label={messages[locale].breadcrumbs} className="mt-12 grid gap-3 sm:grid-cols-2">
            {previousChapter ? (
              <Link href={`${subjectHref}/${previousChapter.slug}`} className="rounded-xl border border-border bg-white p-4 hover:border-science/40">
                <span className="block text-xs font-semibold text-muted">{messages[locale].previousChapter}</span>
                <span className="mt-1 block font-bold text-brand-dark">{getChapterName(previousChapter.title_en, previousChapter.title_ne)}</span>
              </Link>
            ) : <span aria-hidden="true" />}
            {nextChapter ? (
              <Link href={`${subjectHref}/${nextChapter.slug}`} className="rounded-xl border border-border bg-white p-4 text-right hover:border-science/40">
                <span className="block text-xs font-semibold text-muted">{messages[locale].nextChapter}</span>
                <span className="mt-1 block font-bold text-brand-dark">{getChapterName(nextChapter.title_en, nextChapter.title_ne)}</span>
              </Link>
            ) : null}
          </nav>
        )}
      </section>
    </>
  );
}
