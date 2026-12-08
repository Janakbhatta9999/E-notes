import Link from "next/link";
import type { ChapterRow, GradeRow, StreamRow, SubjectRow, UnitRow } from "@/lib/supabase/database.types";
import type { PublicResource } from "@/data/academic-repository";
import { messages, type Locale } from "@/i18n";

type ResourceCardProps = {
  resource: PublicResource;
  locale: Locale;
  academic: {
    streams: StreamRow[];
    grades: GradeRow[];
    subjects: SubjectRow[];
    chapters: ChapterRow[];
    units: UnitRow[];
  };
};

const resourceTypeLabels = {
  en: {
    notes: "Notes",
    past_paper: "Past paper",
    model_question: "Model question",
    practice: "Practice",
    reference: "Reference",
  },
  ne: {
    notes: "नोट",
    past_paper: "पुरानो प्रश्नपत्र",
    model_question: "मोडेल प्रश्न",
    practice: "अभ्यास",
    reference: "सन्दर्भ",
  },
} as const;

export function ResourceCard({ resource, locale, academic }: ResourceCardProps) {
  const t = messages[locale];
  const stream = academic.streams.find((item) => item.id === resource.stream_id);
  const grade = academic.grades.find((item) => item.id === resource.grade_id);
  const subject = academic.subjects.find((item) => item.id === resource.subject_id);
  const chapter = academic.chapters.find((item) => item.id === resource.chapter_id);
  const unit = academic.units.find((item) => item.id === chapter?.unit_id);
  const isManagement = stream?.slug === "management";
  const badgeClass = isManagement
    ? "bg-management-bg text-management-dark"
    : "bg-science-bg text-science-dark";
  const linkClass = isManagement
    ? "text-management hover:text-management-dark"
    : "text-science hover:text-science-dark";
  const chapterHref = stream && grade && subject && chapter
    ? `/${locale}/${stream.slug}/grade-${grade.number}/${subject.slug}/${chapter.slug}`
    : null;
  const updatedDate = resource.updated_at.slice(0, 10);

  return (
    <article className="card-hover flex flex-col justify-between rounded-2xl border border-border bg-white p-5">
      <div>
        <div className="flex items-start justify-between gap-3">
          <span className={`rounded-full px-3 py-1 text-xs font-bold ${badgeClass}`}>
            {resourceTypeLabels[locale][resource.resource_type]}
          </span>
          <span className="shrink-0 text-xs font-semibold text-light">{resource.format.toUpperCase()}</span>
        </div>
        <p className="mt-4 text-xs font-semibold text-muted">
          {locale === "ne" ? (stream?.name_ne || stream?.name_en) : stream?.name_en}
          {grade ? ` · ${locale === "ne" ? grade.label_ne || grade.label_en : grade.label_en}` : ""}
          {subject ? ` · ${locale === "ne" ? subject.name_ne || subject.name_en : subject.name_en}` : ""}
        </p>
        <h2 className="mt-3 text-lg font-bold leading-snug text-brand-dark">
          <Link href={`/${locale}/resources/${resource.slug}`} className="hover:underline">
            {resource.title}
          </Link>
        </h2>
        {unit && (
          <p className="mt-2 text-xs text-muted">
            {locale === "ne" ? unit.title_ne || unit.title_en : unit.title_en}
          </p>
        )}
        {chapter && (
          <p className="mt-1 text-sm">
            {chapterHref ? (
              <Link href={chapterHref} className={`font-semibold ${linkClass}`}>
                {locale === "ne" ? chapter.title_ne || chapter.title_en : chapter.title_en}
              </Link>
            ) : (
              <span className="text-muted">{locale === "ne" ? chapter.title_ne || chapter.title_en : chapter.title_en}</span>
            )}
          </p>
        )}
        {resource.description && <p className="mt-2 line-clamp-3 text-sm leading-6 text-muted">{resource.description}</p>}
      </div>

      <div className="mt-5">
        {resource.source_name && (
          <p className="mb-3 truncate text-xs text-muted">
            {t.source}: {resource.source_name}
          </p>
        )}
        <div className="flex items-center justify-between gap-2 border-t border-border pt-4 text-xs font-semibold">
          <span className="text-muted">
            {locale === "ne" ? (resource.language === "ne" ? "नेपाली" : "अंग्रेजी") : (resource.language === "ne" ? "Nepali" : "English")}
            {resource.exam_year ? ` · ${resource.exam_year}` : ""}
            {` · ${t.updated} ${updatedDate}`}
          </span>
          <Link href={`/${locale}/resources/${resource.slug}`} className={`shrink-0 ${linkClass}`}>
            {t.readResource} →
          </Link>
        </div>
      </div>
    </article>
  );
}
