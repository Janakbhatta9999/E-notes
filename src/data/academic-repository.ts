import { connection } from "next/server";
import { cacheLife, cacheTag } from "next/cache";
import { cache } from "react";
import { catalogueCacheTag } from "@/lib/catalogue-cache";
import { createPublicSupabaseClient } from "@/lib/supabase/server";
import type {
  ChapterRow,
  GradeRow,
  PublicCurriculumCandidateRow,
  ResourceRow,
  StreamRow,
  SubjectRow,
  UnitRow,
} from "@/lib/supabase/database.types";

export type PublicResource = Omit<ResourceRow, "content"> & Partial<Pick<ResourceRow, "content">>;

const catalogResourceColumns = "id,title,slug,description,language,resource_type,format,stream_id,grade_id,subject_id,chapter_id,storage_path,external_url,file_size_bytes,exam_year,source_name,source_url,rights_status,status,published_at,created_at,updated_at";
const retiredPaperSlug = "grade-12-physics-past-paper-2080";

export type AcademicDataResult =
  | { status: "unconfigured" }
  | {
      status: "ready";
      streams: StreamRow[];
      grades: GradeRow[];
      subjects: SubjectRow[];
      chapters: ChapterRow[];
      units: UnitRow[];
      provisionalCandidates: PublicCurriculumCandidateRow[];
      resources: PublicResource[];
      curriculumSchemaAvailable: boolean;
    };

async function loadPublicAcademicData(includeResourceContent: boolean): Promise<AcademicDataResult> {
  const supabase = createPublicSupabaseClient();
  if (!supabase) {
    return { status: "unconfigured" };
  }

  const [
    streamsResult,
    gradesResult,
    subjectsResult,
    chaptersResult,
    unitsResult,
    candidatesResult,
    resourcesResult,
  ] = await Promise.all([
    supabase.from("streams").select("*").eq("is_active", true).order("sort_order"),
    supabase.from("grades").select("*").eq("is_active", true).order("sort_order"),
    supabase.from("subjects").select("*").eq("is_active", true).order("sort_order"),
    supabase.from("chapters").select("*").eq("is_active", true).order("sort_order"),
    supabase.from("units").select("*").eq("is_active", true).eq("verification_status", "verified").order("sort_order"),
    supabase
      .from("curriculum_review_items")
      .select("subject_id,candidate_type,candidate_number,candidate_unit_title,title_en")
      .eq("verification_status", "pending_verification")
      .order("candidate_number"),
    (includeResourceContent
      ? supabase.from("resources").select("*")
      : supabase.from("resources").select(catalogResourceColumns))
      .eq("status", "published")
      .neq("slug", retiredPaperSlug)
      .order("published_at", { ascending: false }),
  ]);

  if (streamsResult.error) {
    throw new Error(`Could not load streams from Supabase: ${streamsResult.error.message}`);
  }
  if (gradesResult.error) {
    throw new Error(`Could not load grades from Supabase: ${gradesResult.error.message}`);
  }
  if (subjectsResult.error) {
    throw new Error(`Could not load subjects from Supabase: ${subjectsResult.error.message}`);
  }
  if (chaptersResult.error) {
    throw new Error(`Could not load chapters from Supabase: ${chaptersResult.error.message}`);
  }
  if (unitsResult.error && unitsResult.error.code !== "PGRST205") {
    throw new Error(`Could not load verified units from Supabase: ${unitsResult.error.message}`);
  }
  if (candidatesResult.error && candidatesResult.error.code !== "PGRST205") {
    throw new Error(`Could not load provisional curriculum candidates from Supabase: ${candidatesResult.error.message}`);
  }
  if (resourcesResult.error) {
    throw new Error(`Could not load published resources from Supabase: ${resourcesResult.error.message}`);
  }

  const curriculumSchemaAvailable = unitsResult.error === null;
  const units = unitsResult.data ?? [];
  const chapters = curriculumSchemaAvailable
    ? chaptersResult.data
    : chaptersResult.data.map((chapter) => ({
        ...chapter,
        unit_id: null,
        source_id: null,
        verification_status: "legacy_unverified" as const,
      }));

  return {
    status: "ready",
    streams: streamsResult.data,
    grades: gradesResult.data,
    subjects: subjectsResult.data,
    chapters,
    units,
    provisionalCandidates: candidatesResult.error ? [] : candidatesResult.data,
    resources: resourcesResult.data,
    curriculumSchemaAvailable,
  };
}

async function getCachedCatalogue() {
  "use cache";
  cacheLife({ stale: 30, revalidate: 30, expire: 60 });
  cacheTag(catalogueCacheTag);
  return loadPublicAcademicData(false);
}

export const getPublicAcademicData = cache(async (includeResourceContent = false) => {
  await connection();
  return includeResourceContent ? loadPublicAcademicData(true) : getCachedCatalogue();
});

export const getPublishedResource = cache(async (slug: string): Promise<ResourceRow | null> => {
  if (slug === retiredPaperSlug) return null;
  const supabase = createPublicSupabaseClient();
  if (!supabase) return null;

  const { data, error } = await supabase.from("resources").select("*")
    .eq("slug", slug).eq("status", "published").maybeSingle();
  if (error) throw new Error("Could not load the published resource.");
  return data;
});
