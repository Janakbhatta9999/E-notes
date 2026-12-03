import { Suspense } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { ContentLoading } from "@/components/public/ContentLoading";
import { DatabaseSetupNotice } from "@/components/public/DatabaseSetupNotice";
import { PageHeader } from "@/components/public/PageHeader";
import { ResourceGrid } from "@/components/public/ResourceGrid";
import { getPublicAcademicData } from "@/data/academic-repository";
import { isLocale, messages } from "@/i18n";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) return {};
  return {
    title: messages[locale].pastPapers,
    description: locale === "ne"
      ? "कक्षा ११ र १२ विज्ञान तथा व्यवस्थापनका पुराना प्रश्नपत्रहरू।"
      : "NEB Grade 11 and 12 Science and Management past examination papers.",
  };
}

type PastPaperParams = {
  grade?: string | string[];
  stream?: string | string[];
  subject?: string | string[];
  year?: string | string[];
};

function singleFilter(value: string | string[] | undefined) {
  return typeof value === "string" ? value : undefined;
}

export default function PastPapersPage({
  params,
  searchParams,
}: {
  params: Promise<{ locale: string }>;
  searchParams: Promise<PastPaperParams>;
}) {
  return (
    <Suspense fallback={<ContentLoading locale="en" />}>
      <PastPapersContent params={params} searchParams={searchParams} />
    </Suspense>
  );
}

async function PastPapersContent({
  params,
  searchParams,
}: {
  params: Promise<{ locale: string }>;
  searchParams: Promise<PastPaperParams>;
}) {
  const [{ locale }, filters] = await Promise.all([params, searchParams]);
  if (!isLocale(locale)) notFound();
  const ne = locale === "ne";
  const t = messages[locale];
  const academicData = await getPublicAcademicData();
  const gradeFilter = singleFilter(filters.grade);
  const streamFilter = singleFilter(filters.stream);
  const subjectFilter = singleFilter(filters.subject);
  const yearFilter = singleFilter(filters.year);
  const gradeNumber = gradeFilter && /^\d+$/.test(gradeFilter) ? Number(gradeFilter) : null;
  const grade = gradeNumber !== null && academicData.status === "ready"
    ? academicData.grades.find((item) => item.number === gradeNumber)
    : undefined;
  const stream = streamFilter && academicData.status === "ready"
    ? academicData.streams.find((item) => item.slug === streamFilter)
    : undefined;
  const filteredSubjects = academicData.status === "ready"
    ? academicData.subjects.filter((item) =>
        (!grade || item.grade_id === grade.id) &&
        (!stream || item.stream_id === stream.id),
      )
    : [];
  const subject = subjectFilter
    ? filteredSubjects.find((item) => item.id === subjectFilter)
    : undefined;

  const papersForSelection = academicData.status === "ready"
    ? academicData.resources.filter((resource) =>
        resource.resource_type === "past_paper" &&
        (!grade || resource.grade_id === grade.id) &&
        (!stream || resource.stream_id === stream.id) &&
        (!subject || resource.subject_id === subject.id),
      )
    : [];
  const availableYears = [...new Set(papersForSelection
    .map((resource) => resource.exam_year)
    .filter((examYear): examYear is number => examYear !== null))]
    .sort((a, b) => b - a);
  const year = yearFilter && /^\d{4}$/.test(yearFilter) ? Number(yearFilter) : null;
  const selectedYear = year !== null && availableYears.includes(year) ? year : null;
  const papers = papersForSelection.filter((resource) =>
    selectedYear === null || resource.exam_year === selectedYear,
  );

  return (
    <>
      <PageHeader
        locale={locale}
        eyebrow={ne ? "परीक्षा संग्रह" : "Exam archive"}
        title={ne ? "पुरानो प्रश्नपत्र" : "Past Papers"}
        description={ne ? "कक्षा, धारा, विषय र वर्षअनुसार स्रोत खोज्नुहोस्।" : "Find papers by grade, stream, subject and exam year."}
      />
      <section className="site-container py-16">
        {academicData.status === "unconfigured" ? <DatabaseSetupNotice locale={locale} /> : (
          <>
            <form method="get" action={`/${locale}/past-papers`} className="grid gap-3 rounded-2xl border border-border bg-white p-5 sm:grid-cols-2 lg:grid-cols-5">
              <label className="grid gap-1 text-xs font-bold text-muted">
                {t.grades}
                <select name="grade" defaultValue={grade?.number ?? ""} className="h-12 rounded-lg border border-border px-3 text-sm text-text">
                  <option value="">{ne ? "सबै कक्षा" : "All grades"}</option>
                  {academicData.grades.map((item) => <option key={item.id} value={item.number}>{ne ? item.label_ne || item.label_en : item.label_en}</option>)}
                </select>
              </label>
              <label className="grid gap-1 text-xs font-bold text-muted">
                {ne ? "धारा" : "Stream"}
                <select name="stream" defaultValue={stream?.slug ?? ""} className="h-12 rounded-lg border border-border px-3 text-sm text-text">
                  <option value="">{ne ? "सबै धारा" : "All streams"}</option>
                  {academicData.streams.map((item) => <option key={item.id} value={item.slug}>{ne ? item.name_ne || item.name_en : item.name_en}</option>)}
                </select>
              </label>
              <label className="grid gap-1 text-xs font-bold text-muted">
                {t.subjects}
                <select name="subject" defaultValue={subject?.id ?? ""} className="h-12 rounded-lg border border-border px-3 text-sm text-text">
                  <option value="">{ne ? "सबै विषय" : "All subjects"}</option>
                  {filteredSubjects.map((item) => <option key={item.id} value={item.id}>{ne ? item.name_ne || item.name_en : item.name_en}</option>)}
                </select>
              </label>
              <label className="grid gap-1 text-xs font-bold text-muted">
                {t.examYear}
                <select name="year" defaultValue={selectedYear ?? ""} className="h-12 rounded-lg border border-border bg-white px-3 text-sm text-text">
                  <option value="">{ne ? "सबै वर्ष" : "All years"}</option>
                  {availableYears.map((availableYear) => (
                    <option key={availableYear} value={availableYear}>{availableYear}</option>
                  ))}
                </select>
              </label>
              <button className="self-end h-12 rounded-lg bg-science px-5 text-sm font-bold text-white">{ne ? "खोज्नुहोस्" : "Apply filters"}</button>
            </form>
            <div className="mt-8">
              <ResourceGrid resources={papers} locale={locale} academic={academicData} />
            </div>
          </>
        )}
      </section>
    </>
  );
}
