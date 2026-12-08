import { requireAdminApi } from "@/lib/auth/admin";
import { slugify } from "@/lib/validation/resource";
import { createLogger } from "@/lib/logger";
import { invalidateCatalogue } from "@/lib/catalogue-cache";

const log = createLogger({ route: 'admin/subjects' });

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
  const streamId = typeof body.stream_id === "string" ? body.stream_id.trim() : "";
  const gradeId = typeof body.grade_id === "string" ? body.grade_id.trim() : "";
  const nameEn = typeof body.name_en === "string" ? body.name_en.trim() : "";
  const nameNe = typeof body.name_ne === "string" && body.name_ne.trim() ? body.name_ne.trim() : null;
  const slug = slugify(typeof body.slug === "string" && body.slug.trim() ? body.slug : nameEn);
  const sortOrder = Number.isInteger(Number(body.sort_order)) ? Number(body.sort_order) : 10;

  if (!streamId || !gradeId || !nameEn || !slug) {
    return Response.json({ error: "Stream, grade, English name, and valid slug are required." }, { status: 400 });
  }

  const { data, error } = await auth.supabase
    .from("subjects")
    .insert({
      stream_id: streamId,
      grade_id: gradeId,
      name_en: nameEn,
      name_ne: nameNe,
      slug,
      sort_order: sortOrder,
      is_active: true,
    })
    .select("id")
    .single();

  if (error) {
    log.error({ error: error.message }, "Failed to create subject");
    return Response.json({ error: error.message }, { status: 400 });
  }

  log.info({ subjectId: data.id }, "Subject created");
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
  const id = typeof body.id === "string" ? body.id.trim() : "";
  const isActive = typeof body.is_active === "boolean" ? body.is_active : null;

  if (!id || isActive === null) {
    return Response.json({ error: "Subject id and is_active boolean are required." }, { status: 400 });
  }

  const { error } = await auth.supabase
    .from("subjects")
    .update({ is_active: isActive })
    .eq("id", id);

  if (error) {
    log.error({ error: error.message, subjectId: id }, "Failed to update subject");
    return Response.json({ error: error.message }, { status: 400 });
  }

  log.info({ subjectId: id, isActive }, "Subject updated");
  invalidateCatalogue();
  return Response.json({ ok: true });
}
