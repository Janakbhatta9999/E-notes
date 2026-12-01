import type { ResourceRow } from "@/lib/supabase/database.types";

const validLanguages = new Set<ResourceRow["language"]>(["en", "ne"]);
const validTypes = new Set<ResourceRow["resource_type"]>([
  "notes",
  "past_paper",
  "model_question",
  "practice",
  "reference",
]);
const validFormats = new Set<ResourceRow["format"]>(["web", "pdf"]);
const validRights = new Set<ResourceRow["rights_status"]>([
  "original",
  "permission_confirmed",
  "public_domain",
  "external_link",
  "needs_review",
]);
const validStatuses = new Set<ResourceRow["status"]>(["draft", "published", "archived"]);

export function slugify(input: string) {
  return input
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 96);
}

function normalizeOptionalString(value: unknown, maxLength: number): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  if (!trimmed) return null;
  return trimmed.slice(0, maxLength);
}

function isValidHttpUrl(value: string) {
  try {
    const parsed = new URL(value);
    return parsed.protocol === "http:" || parsed.protocol === "https:";
  } catch {
    return false;
  }
}

export type ValidatedResourceInput = {
  title: string;
  slug: string;
  description: string | null;
  language: ResourceRow["language"];
  resource_type: ResourceRow["resource_type"];
  format: ResourceRow["format"];
  stream_id: string | null;
  grade_id: string | null;
  subject_id: string | null;
  chapter_id: string | null;
  content: string | null;
  storage_path: string | null;
  external_url: string | null;
  file_size_bytes: number | null;
  exam_year: number | null;
  source_name: string | null;
  source_url: string | null;
  rights_status: ResourceRow["rights_status"];
  status: ResourceRow["status"];
};

export function validateResourcePayload(
  raw: unknown,
): { ok: true; data: ValidatedResourceInput } | { ok: false; error: string } {
  if (typeof raw !== "object" || raw === null) {
    return { ok: false, error: "Invalid request payload." };
  }

  const body = raw as Record<string, unknown>;
  const title = typeof body.title === "string" ? body.title.trim() : "";
  if (title.length < 2 || title.length > 200) {
    return { ok: false, error: "Title must be between 2 and 200 characters." };
  }

  const rawSlug = typeof body.slug === "string" && body.slug.trim() ? body.slug : title;
  const slug = slugify(rawSlug);
  if (!slug) {
    return { ok: false, error: "A valid URL slug (letters, numbers, hyphens) is required." };
  }

  const language = body.language;
  if (typeof language !== "string" || !validLanguages.has(language as ResourceRow["language"])) {
    return { ok: false, error: "Language must be English (en) or Nepali (ne)." };
  }

  const resourceType = body.resource_type;
  if (typeof resourceType !== "string" || !validTypes.has(resourceType as ResourceRow["resource_type"])) {
    return { ok: false, error: "Invalid resource type." };
  }

  const format = body.format;
  if (typeof format !== "string" || !validFormats.has(format as ResourceRow["format"])) {
    return { ok: false, error: "Format must be Web notes or PDF." };
  }

  const rightsStatus = body.rights_status;
  if (typeof rightsStatus !== "string" || !validRights.has(rightsStatus as ResourceRow["rights_status"])) {
    return { ok: false, error: "Invalid rights status." };
  }

  const status = body.status;
  if (typeof status !== "string" || !validStatuses.has(status as ResourceRow["status"])) {
    return { ok: false, error: "Invalid publication status." };
  }

  if (status === "published" && rightsStatus === "needs_review") {
    return { ok: false, error: "Verify rights status before publishing (cannot publish while 'needs_review')." };
  }

  const description = normalizeOptionalString(body.description, 600);
  const streamId = normalizeOptionalString(body.stream_id, 64);
  const gradeId = normalizeOptionalString(body.grade_id, 64);
  const subjectId = normalizeOptionalString(body.subject_id, 64);
  const chapterId = normalizeOptionalString(body.chapter_id, 64);
  const sourceName = normalizeOptionalString(body.source_name, 200);
  const sourceUrl = normalizeOptionalString(body.source_url, 500);
  if (sourceUrl && !isValidHttpUrl(sourceUrl)) {
    return { ok: false, error: "Source URL must start with http:// or https://." };
  }

  let examYear: number | null = null;
  if (body.exam_year !== undefined && body.exam_year !== null && String(body.exam_year).trim() !== "") {
    const parsedYear = Number(body.exam_year);
    if (!Number.isInteger(parsedYear) || parsedYear < 1950 || parsedYear > 2200) {
      return { ok: false, error: "Exam year must be a whole number between 1950 and 2200." };
    }
    examYear = parsedYear;
  }

  let content: string | null = null;
  let storagePath: string | null = null;
  let externalUrl: string | null = null;
  let fileSizeBytes: number | null = null;

  if (format === "web") {
    content = typeof body.content === "string" && body.content.trim().length > 0 ? body.content.trim() : null;
    if (!content) {
      return { ok: false, error: "Web notes must include non-empty note content." };
    }
  } else {
    storagePath = normalizeOptionalString(body.storage_path, 400);
    externalUrl = normalizeOptionalString(body.external_url, 500);
    if (Boolean(storagePath) === Boolean(externalUrl)) {
      return { ok: false, error: "PDF resources require either an uploaded PDF file OR an external PDF URL (not both)." };
    }
    if (externalUrl && !isValidHttpUrl(externalUrl)) {
      return { ok: false, error: "External PDF URL must start with http:// or https://." };
    }
    if (body.file_size_bytes !== undefined && body.file_size_bytes !== null && String(body.file_size_bytes).trim() !== "") {
      const parsedSize = Number(body.file_size_bytes);
      if (Number.isFinite(parsedSize) && parsedSize >= 0) {
        fileSizeBytes = Math.round(parsedSize);
      }
    }
  }

  return {
    ok: true,
    data: {
      title,
      slug,
      description,
      language: language as ResourceRow["language"],
      resource_type: resourceType as ResourceRow["resource_type"],
      format: format as ResourceRow["format"],
      stream_id: streamId,
      grade_id: gradeId,
      subject_id: subjectId,
      chapter_id: chapterId,
      content,
      storage_path: storagePath,
      external_url: externalUrl,
      file_size_bytes: fileSizeBytes,
      exam_year: examYear,
      source_name: sourceName,
      source_url: sourceUrl,
      rights_status: rightsStatus as ResourceRow["rights_status"],
      status: status as ResourceRow["status"],
    },
  };
}
