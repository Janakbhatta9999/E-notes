import { requireAdminApi } from "@/lib/auth/admin";
import type { ChapterRow } from "@/lib/supabase/database.types";
import { createLogger } from "@/lib/logger";
import { slugify } from "@/lib/validation/resource";
import { invalidateCatalogue } from "@/lib/catalogue-cache";

const log = createLogger({ route: 'admin/chapters' });

export async function POST(request: Request) {
  const auth = await requireAdminApi();
  if (!auth.ok) return auth.response;

  let payload: unknown;
  try {
    payload = await request.json();
  } catch {
    return Response.json({ error: "Invalid JSON payload." }, { status: 400 });
  }

  const body = typeof payload === "object" && payload !== null ? (payload as Record<string, unknown>) : {};
  const subjectId = typeof body.subject_id === "string" ? body.subject_id.trim() : "";
  const unitId = typeof body.unit_id === "string" && body.unit_id.trim() ? body.unit_id.trim() : null;
  const titleEn = typeof body.title_en === "string" ? body.title_en.trim() : "";
  const titleNe = typeof body.title_ne === "string" && body.title_ne.trim() ? body.title_ne.trim() : null;
  const slug = slugify(typeof body.slug === "string" && body.slug.trim() ? body.slug : titleEn);
  const rawNumber = body.chapter_number;
  const chapterNumber = rawNumber !== undefined && rawNumber !== null && String(rawNumber).trim() !== ""
    ? Number(rawNumber)
    : null;

  if (!subjectId || !titleEn || !slug) {
    return Response.json({ error: "Subject, English title, and valid slug are required." }, { status: 400 });
  }

  if (chapterNumber !== null && (!Number.isInteger(chapterNumber) || chapterNumber <= 0)) {
    return Response.json({ error: "Chapter number must be a positive integer." }, { status: 400 });
  }

  const { data, error } = await auth.supabase
    .from("chapters")
    .insert({
      subject_id: subjectId,
      unit_id: unitId,
      title_en: titleEn,
      title_ne: titleNe,
      slug,
      chapter_number: chapterNumber,
      sort_order: chapterNumber ?? 99,
      is_active: true,
      verification_status: "legacy_unverified",
    })
    .select("id")
    .single();

  if (error) {
    log.error({ error: error.message, subjectId }, "Failed to create chapter");
    return Response.json({ error: error.message }, { status: 400 });
  }

  log.info({ chapterId: data.id, subjectId }, "Chapter created");
  invalidateCatalogue();
  return Response.json({ ok: true, id: data.id }, { status: 201 });
}

export async function PATCH(request: Request) {
  const auth = await requireAdminApi();
  if (!auth.ok) return auth.response;

  let payload: unknown;
  try {
    payload = await request.json();
  } catch {
    return Response.json({ error: "Invalid JSON payload." }, { status: 400 });
  }

  const body = typeof payload === "object" && payload !== null ? (payload as Record<string, unknown>) : {};
  const ids = Array.isArray(body.ids)
    ? body.ids.filter((v): v is string => typeof v === "string").map((v) => v.trim()).filter(Boolean)
    : (typeof body.id === "string" ? [body.id.trim()] : []);
  const isActive = typeof body.is_active === "boolean" ? body.is_active : null;
  const verificationStatus =
    typeof body.verification_status === "string"
      ? (body.verification_status as ChapterRow["verification_status"])
      : null;

  if (ids.length === 0 || isActive === null) {
    return Response.json({ error: "Chapter id(s) and is_active boolean are required." }, { status: 400 });
  }

  const update: Partial<ChapterRow> = { is_active: isActive };
  if (verificationStatus) {
    update.verification_status = verificationStatus;
  }

  const { error } = await auth.supabase
    .from("chapters")
    .update(update)
    .in("id", ids);

  if (error) {
    log.error({ error: error.message, ids, verificationStatus }, "Failed to update chapters");
    return Response.json({ error: error.message }, { status: 400 });
  }

  log.info({ ids, verificationStatus, isActive }, "Chapters updated");
  invalidateCatalogue();
  return Response.json({ ok: true });
}
