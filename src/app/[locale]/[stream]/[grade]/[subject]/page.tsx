import { Suspense } from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ContentLoading } from "@/components/public/ContentLoading";
import { PageHeader } from "@/components/public/PageHeader";
import { DatabaseSetupNotice } from "@/components/public/DatabaseSetupNotice";
import { ChapterExplorer, ProvisionalCurriculum, type ChapterExplorerItem } from "@/components/public/ChapterExplorer";
import { englishDemo } from "@/content/english-demo";
import { ResourceGrid } from "@/components/public/ResourceGrid";
import { getPublicAcademicData } from "@/data/academic-repository";
import { isLocale, messages } from "@/i18n";
import type { ResourceRow } from "@/lib/supabase/database.types";

const resourceSections: Array<{
  type: ResourceRow["resource_type"];
  labelKey: "notes" | "pastPaper" | "modelQuestion" | "practice" | "reference";
}> = [
  { type: "notes", labelKey: "notes" },
  { type: "past_paper", labelKey: "pastPaper" },
  { type: "model_question", labelKey: "modelQuestion" },
  { type: "practice", labelKey: "practice" },
  { type: "reference", labelKey: "reference" },
];

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string; stream: string; grade: string; subject: string }>;
}): Promise<Metadata> {
  const { locale, stream, grade, subject } = await params;
  if (!isLocale(locale)) return {};
  const academicData = await getPublicAcademicData();
  if (academicData.status !== "ready") return { title: subject };
  const streamRow = academicData.streams.find((item) => item.slug === stream);
  const gradeNumber = /^grade-(\d+)$/.exec(grade)?.[1];
  const gradeRow = academicData.grades.find((item) => item.number === Number(gradeNumber));
  const subjectRow = academicData.subjects.find(
    (item) => item.stream_id === streamRow?.id && item.grade_id === gradeRow?.id && item.slug === subject,
  );
  if (!subjectRow || !gradeRow) return { title: subject };
  const ne = locale === "ne";
  const subjectName = ne ? subjectRow.name_ne || subjectRow.name_en : subjectRow.name_en;
  const gradeName = ne ? gradeRow.label_ne || gradeRow.label_en : gradeRow.label_en;
  return {
    title: `${subjectName} (${gradeName})`,
    description: ne
      ? `${gradeName} ${subjectName} का प्रमाणित एकाइ, अध्याय र अध्ययन स्रोतहरू।`
      : `Verified units, chapters, notes, and exam resources for NEB ${gradeName} ${subjectName}.`,
    alternates: {
      canonical: `/${locale}/${stream}/${grade}/${subject}`,
      languages: {
        en: `/en/${stream}/${grade}/${subject}`,
        ne: `/ne/${stream}/${grade}/${subject}`,
      },
    },
  };
}

export default function SubjectPage({ params }: { params: Promise<{ locale: string; stream: string; grade: string; subject: string }> }) {
  return (
    <Suspense fallback={<ContentLoading locale="en" />}>
      <SubjectPageContent params={params} />
    </Suspense>
  );
}

async function SubjectPageContent({ params }: { params: Promise<{ locale: string; stream: string; grade: string; subject: string }> }) {
  const { locale, stream: streamSlug, grade: gradeSlug, subject: subjectSlug } = await params;
  if (!isLocale(locale)) notFound();
  const academicData = await getPublicAcademicData();
  if (academicData.status === "unconfigured") {
    return <section className="site-container py-16"><DatabaseSetupNotice locale={locale} /></section>;
  }
  const stream = academicData.streams.find((item) => item.slug === streamSlug);
  const gradeNumber = /^grade-(\d+)$/.exec(gradeSlug)?.[1];
  const grade = academicData.grades.find((item) => item.number === Number(gradeNumber));
  if (!stream || !grade) notFound();
  const subject = academicData.subjects.find((item) => item.stream_id === stream.id && item.grade_id === grade.id && item.slug === subjectSlug);
  if (!subject) notFound();
  const ne = locale === "ne";
  const t = messages[locale];
  const isManagement = stream.slug === "management";
  const demo = englishDemo(grade.number, subject.slug);
  const accentTextClass = isManagement ? "text-management" : "text-science";
  const accentBgClass = isManagement ? "bg-management hover:bg-management-dark" : "bg-science hover:bg-science-dark";
  const streamName = ne ? stream.name_ne || stream.name_en : stream.name_en;
  const gradeName = ne ? grade.label_ne || grade.label_en : grade.label_en;
  const subjectName = ne ? subject.name_ne || subject.name_en : subject.name_en;
  const chapters = academicData.chapters
    .filter((chapter) => chapter.subject_id === subject.id)
    .sort((a, b) => a.sort_order - b.sort_order);
  const provisionalCandidates = academicData.provisionalCandidates
    .filter((candidate) => candidate.subject_id === subject.id);
  const units = academicData.units
    .filter((unit) => unit.subject_id === subject.id)
    .sort((a, b) => a.sort_order - b.sort_order);
  const resources = academicData.resources.filter((resource) => resource.subject_id === subject.id);
  const resourceCounts = new Map<string, number>();
  resources.forEach((resource) => {
    if (resource.chapter_id) {
      resourceCounts.set(resource.chapter_id, (resourceCounts.get(resource.chapter_id) ?? 0) + 1);
    }
  });
  const chapterExplorerItems: ChapterExplorerItem[] = chapters.map((chapter) => {
    const unit = units.find((item) => item.id === chapter.unit_id);
    return {
      id: chapter.id,
      slug: chapter.slug,
      chapterNumber: chapter.chapter_number,
      titleEn: chapter.title_en,
      titleNe: chapter.title_ne,
      descriptionEn: chapter.description_en,
      descriptionNe: chapter.description_ne,
      unitId: unit?.id ?? null,
      unitNumber: unit?.unit_number ?? null,
      unitTitleEn: unit?.title_en ?? null,
      unitTitleNe: unit?.title_ne ?? null,
      resourceCount: resourceCounts.get(chapter.id) ?? 0,
    };
  });

  const groupedResources = resourceSections
    .map((section) => ({
      ...section,
      items: resources.filter((resource) => resource.resource_type === section.type),
    }))
    .filter((section) => section.items.length > 0);

  return (
    <>
      <PageHeader
        locale={locale}
        eyebrow={ne ? "विषय" : "Subject"}
        title={subjectName}
        description={ne ? "एकाइ र अध्यायअनुसार स्रोतहरू खोज्नुहोस् र पढ्नुहोस्।" : "Browse verified units and chapters, then open notes and exam resources."}
        breadcrumbs={[
          { label: streamName, href: `/${locale}/${stream.slug}` },
          { label: gradeName, href: `/${locale}/${stream.slug}/grade-${grade.number}` },
        ]}
      />
      <section className="site-container py-16">
        {demo && <p className="mb-6"><Link className="font-bold underline" href={`/${locale}/${streamSlug}/${gradeSlug}/${subjectSlug}/${demo.slug}`}>{demo.title} · Literature exercise answers</Link></p>}
        <p className="mb-6 text-xs text-muted">
          {ne ? "पाठ्यक्रम संस्करण: " : "Curriculum edition: "}
          <span className="font-semibold">{subject.curriculum_edition_id ?? "2076"}</span>
          {!subject.curriculum_edition_id && (
            <span className="ml-1 rounded-full border border-amber-300 bg-amber-50 px-2 py-0.5 text-[10px] font-semibold text-amber-800">
              {ne ? "प्रमाणित नभएको" : "unverified"}
            </span>
          )}
        </p>
        {!academicData.curriculumSchemaAvailable && (
          <p role="status" className="mb-8 rounded-xl border border-amber-200 bg-amber-50 p-4 text-sm text-amber-950">
            {t.curriculumMigrationsPending}
          </p>
        )}
        <div className="mb-10 grid gap-3 sm:grid-cols-3">
          {[
            { label: t.verifiedUnitsLabel, count: units.length },
            { label: t.availableChapters, count: chapters.length },
            { label: t.resourcesCountLabel, count: resources.length },
            ...([
              {
                label: t.proposedUnitsLabel,
                count: provisionalCandidates.filter((candidate) => candidate.candidate_type === "unit_candidate").length,
              },
              {
                label: t.proposedChaptersLabel,
                count: provisionalCandidates.filter((candidate) => candidate.candidate_type === "chapter_candidate").length,
              },
              {
                label: t.proposedTopicsLabel,
                count: provisionalCandidates.filter((candidate) => candidate.candidate_type === "topic_group_candidate").length,
              },
            ].filter((item) => item.count > 0)),
          ].map((item) => (
            <div key={item.label} className="rounded-2xl border border-border bg-white p-5">
              <p className="text-2xl font-bold text-brand-dark">{item.count}</p>
              <p className="mt-1 text-sm text-muted">{item.label}</p>
            </div>
          ))}
        </div>

        {chapters.length > 0 && (
          <div>
            <h2 className="mb-5 text-2xl font-bold text-brand-dark">{ne ? "अध्यायअनुसार ब्राउज गर्नुहोस्" : "Browse by chapter"}</h2>
            <ChapterExplorer
              chapters={chapterExplorerItems}
              locale={locale}
              hrefPrefix={`/${locale}/${stream.slug}/grade-${grade.number}/${subject.slug}`}
            />
          </div>
        )}

        {chapters.length === 0 && units.length > 0 && (
          <div>
            <h2 className="text-2xl font-bold text-brand-dark">{t.verifiedUnitsHeading}</h2>
            <p className="mt-2 max-w-3xl text-sm leading-6 text-muted">{t.verifiedUnitsDescription}</p>
            <ol className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
              {units.map((unit) => (
                <li key={unit.id} className="rounded-2xl border border-border bg-white p-5">
                  <span className={`block text-xs font-bold uppercase tracking-wide ${accentTextClass}`}>
                    {unit.unit_number ? `${t.unitShortLabel} ${unit.unit_number}` : t.unitShortLabel}
                  </span>
                  <p className="mt-1.5 font-semibold text-brand-dark">
                    {ne ? unit.title_ne || unit.title_en : unit.title_en}
                  </p>
                </li>
              ))}
            </ol>
          </div>
        )}

        {chapters.length === 0 && units.length === 0 && provisionalCandidates.length === 0 && (
          <div className="rounded-2xl border border-dashed border-border bg-white p-8 text-center">
            <p className="text-lg font-bold text-brand-dark">{t.chapterListPreparing}</p>
            <p className="mt-2 text-muted">{t.chapterListPreparingDescription}</p>
          </div>
        )}

        <ProvisionalCurriculum candidates={provisionalCandidates} locale={locale} />

        <div className="mt-12">
          <h2 className="mb-5 text-2xl font-bold text-brand-dark">{ne ? "यस विषयका स्रोतहरू" : "Resources for this subject"}</h2>
          {groupedResources.length === 0 ? (
            <ResourceGrid resources={[]} locale={locale} academic={academicData} />
          ) : (
            <div className="space-y-10">
              {groupedResources.map((group) => (
                <div key={group.type}>
                  <h3 className="mb-4 text-lg font-bold text-brand-dark">{t[group.labelKey]}</h3>
                  <ResourceGrid resources={group.items} locale={locale} academic={academicData} />
                </div>
              ))}
            </div>
          )}
        </div>

        <Link
          href={`/${locale}/past-papers?stream=${stream.slug}&grade=${grade.number}&subject=${subject.id}`}
          className={`mt-8 inline-flex rounded-lg px-5 py-3 text-sm font-bold text-white transition-colors ${accentBgClass}`}
        >
          {ne ? "पुराना प्रश्नपत्र हेर्नुहोस्" : "Browse past papers"}
        </Link>
      </section>
    </>
  );
}
