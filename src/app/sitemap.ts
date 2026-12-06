import type { MetadataRoute } from "next";
import { getPublicAcademicData } from "@/data/academic-repository";
import { locales } from "@/i18n";

export default async function sitemap(): Promise<MetadataRoute.Sitemap> {
  const baseUrl = process.env.NEXT_PUBLIC_SITE_URL ?? "http://localhost:3000";
  const staticPaths = [
    "",
    "/model-questions",
    "/search",
    "/ai-tutor",
    "/about",
    "/contact",
    "/report-issue",
    "/privacy",
    "/terms",
    "/copyright",
  ];

  const entries: MetadataRoute.Sitemap = [];
  for (const locale of locales) {
    for (const path of staticPaths) {
      entries.push({ url: `${baseUrl}/${locale}${path}` });
    }
  }

  try {
    const academicData = await getPublicAcademicData();
    if (academicData.status === "ready") {
      for (const locale of locales) {
        for (const stream of academicData.streams) {
          entries.push({ url: `${baseUrl}/${locale}/${stream.slug}` });
          for (const grade of academicData.grades) {
            entries.push({ url: `${baseUrl}/${locale}/${stream.slug}/grade-${grade.number}` });
            const subjects = academicData.subjects.filter(
              (item) => item.stream_id === stream.id && item.grade_id === grade.id,
            );
            for (const subject of subjects) {
              entries.push({
                url: `${baseUrl}/${locale}/${stream.slug}/grade-${grade.number}/${subject.slug}`,
              });
              const chapters = academicData.chapters.filter((ch) => ch.subject_id === subject.id);
              const publishedChapterIds = new Set(
                academicData.resources
                  .filter((r) => r.chapter_id)
                  .map((r) => r.chapter_id as string),
              );
              for (const chapter of chapters) {
                if (!publishedChapterIds.has(chapter.id)) continue;
                entries.push({
                  url: `${baseUrl}/${locale}/${stream.slug}/grade-${grade.number}/${subject.slug}/${chapter.slug}`,
                });
              }
            }
          }
        }
        for (const resource of academicData.resources) {
          entries.push({
            url: `${baseUrl}/${locale}/resources/${resource.slug}`,
            lastModified: new Date(resource.updated_at),
          });
        }
      }
    }
  } catch {
    // Return static entries if database is unreachable during build/crawl.
  }

  return entries;
}
