import { Suspense } from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ContentLoading } from "@/components/public/ContentLoading";
import { PageHeader } from "@/components/public/PageHeader";
import { DatabaseSetupNotice } from "@/components/public/DatabaseSetupNotice";
import { getPublicAcademicData } from "@/data/academic-repository";
import { isLocale, messages } from "@/i18n";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; stream: string; grade: string }>;
}): Promise<Metadata> {
  const { locale, stream, grade } = await params;
  if (!isLocale(locale)) return {};
  const gradeNum = /^grade-(\d+)$/.exec(grade)?.[1];
  const streamLabel = stream === "management"
    ? (locale === "ne" ? "व्यवस्थापन" : "Management")
    : (locale === "ne" ? "विज्ञान" : "Science");
  const gradeLabel = gradeNum
    ? (locale === "ne" ? `कक्षा ${gradeNum}` : `Grade ${gradeNum}`)
    : grade;
  return {
    title: `${streamLabel} · ${gradeLabel}`,
    description: locale === "ne"
      ? `${streamLabel} ${gradeLabel} का विषय, एकाइ, अध्याय र अध्ययन सामग्री।`
      : `Subjects, chapters, and study resources for NEB ${streamLabel} ${gradeLabel}.`,
  };
}

export default function GradePage({ params }: { params: Promise<{ locale: string; stream: string; grade: string }> }) {
  return (
    <Suspense fallback={<ContentLoading locale="en" />}>
      <GradePageContent params={params} />
    </Suspense>
  );
}

async function GradePageContent({ params }: { params: Promise<{ locale: string; stream: string; grade: string }> }) {
  const { locale, stream: streamSlug, grade: gradeSlug } = await params;
  if (!isLocale(locale)) notFound();
  const academicData = await getPublicAcademicData();
  if (academicData.status === "unconfigured") {
    return <section className="site-container py-16"><DatabaseSetupNotice locale={locale} /></section>;
  }
  const stream = academicData.streams.find((item) => item.slug === streamSlug);
  const gradeNumber = /^grade-(\d+)$/.exec(gradeSlug)?.[1];
  const grade = academicData.grades.find((item) => item.number === Number(gradeNumber));
  if (!stream || !grade) notFound();
  const ne = locale === "ne";
  const t = messages[locale];
  const isManagement = stream.slug === "management";
  const accentTextClass = isManagement ? "text-management" : "text-science";
  const accentBadgeClass = isManagement ? "bg-management-bg text-management-dark" : "bg-science-bg text-science-dark";
  const matchingSubjects = academicData.subjects.filter((item) => item.stream_id === stream.id && item.grade_id === grade.id);
  const streamName = ne ? stream.name_ne || stream.name_en : stream.name_en;
  const gradeName = ne ? grade.label_ne || grade.label_en : grade.label_en;

  return (
    <>
      <PageHeader
        locale={locale}
        eyebrow={ne ? "धारा" : "Stream"}
        title={gradeName}
        description={ne ? "विषय छानी एकाइ र अध्यायअनुसार स्रोतहरू पढ्नुहोस्।" : "Choose a subject to browse its verified units, chapters, and study resources."}
        breadcrumbs={[{ label: streamName, href: `/${locale}/${stream.slug}` }]}
      />
      <section className="site-container py-16">
        <div className="mb-8 flex flex-wrap items-end justify-between gap-3">
          <div>
            <p className={`text-xs font-bold uppercase tracking-[0.18em] ${accentTextClass}`}>{streamName}</p>
            <h2 className="mt-2 text-3xl font-bold tracking-tight text-brand-dark">{ne ? "विषयहरू" : "Choose a subject"}</h2>
          </div>
          <p className="text-sm text-muted">{matchingSubjects.length} {ne ? "विषय" : "subjects"}</p>
        </div>
        {matchingSubjects.length === 0 ? (
          <div className="rounded-2xl border border-dashed border-border bg-white p-10 text-center text-muted">
            {ne ? "यस कक्षाका विषयहरू अझै थपिएका छैनन्।" : "No subjects have been added for this grade yet."}
          </div>
        ) : <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
          {matchingSubjects.map((subject) => {
            const unitCount = academicData.units.filter((unit) => unit.subject_id === subject.id).length;
            const chapterCount = academicData.chapters.filter((chapter) => chapter.subject_id === subject.id).length;
            const resourceCount = academicData.resources.filter((resource) => resource.subject_id === subject.id).length;
            return (
              <Link key={subject.id} href={`/${locale}/${stream.slug}/grade-${grade.number}/${subject.slug}`} className="card-hover flex flex-col justify-between rounded-2xl border border-border bg-white p-6">
                <div>
                  <h3 className="text-xl font-bold text-brand-dark">{ne ? subject.name_ne || subject.name_en : subject.name_en}</h3>
                  <div className="mt-4 flex flex-wrap gap-2 text-xs font-semibold text-muted">
                    {unitCount > 0 && (
                      <span className={`rounded-full px-3 py-1.5 ${accentBadgeClass}`}>{unitCount} {t.verifiedUnitsLabel}</span>
                    )}
                    {chapterCount > 0 && (
                      <span className="rounded-full bg-page-bg px-3 py-1.5">{chapterCount} {t.availableChapters}</span>
                    )}
                    {unitCount === 0 && chapterCount === 0 && (
                      <span className="rounded-full bg-page-bg px-3 py-1.5">{t.chapterListPreparing}</span>
                    )}
                    <span className="rounded-full bg-page-bg px-3 py-1.5">{resourceCount} {t.resourcesCountLabel}</span>
                  </div>
                </div>
                <span className={`mt-5 inline-flex text-sm font-bold ${accentTextClass}`}>{ne ? "अध्याय र स्रोत हेर्नुहोस्" : "Browse chapters and resources"} <span aria-hidden="true" className="ml-1">→</span></span>
              </Link>
            );
          })}
        </div>}

        <div className="mt-12 flex flex-wrap items-center gap-4 rounded-2xl border border-border bg-white p-6">
          <p className="text-sm font-semibold text-brand-dark">
            {ne ? `${streamName} · ${gradeName} परीक्षा सामग्री:` : `Exam preparation for ${streamName} ${gradeName}:`}
          </p>
          <Link
            href={`/${locale}/past-papers?stream=${stream.slug}&grade=${grade.number}`}
            className={`text-sm font-bold ${accentTextClass} hover:underline`}
          >
            {t.pastPapers} →
          </Link>
          <Link
            href={`/${locale}/model-questions`}
            className={`text-sm font-bold ${accentTextClass} hover:underline`}
          >
            {t.modelQuestions} →
          </Link>
        </div>
      </section>
    </>
  );
}
