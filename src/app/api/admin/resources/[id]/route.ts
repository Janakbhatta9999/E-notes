import { requireAdminApi } from "@/lib/auth/admin";
import { syncStorageBucketForStatus } from "@/app/api/admin/resources/route";
import { validateResourcePayload } from "@/lib/validation/resource";
import { createLogger } from "@/lib/logger";
import { revalidateTag } from "next/cache";

const log = createLogger({ route: 'admin/resources/[id]' });

export async function PATCH(
  request: Request,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = await requireAdminApi();
  if (!auth.ok) return auth.response;

  const { id } = await params;

  let payload: unknown;
  try {
    payload = await request.json();
  } catch {
    return Response.json({ error: "Invalid JSON payload." }, { status: 400 });
  }

  const { data: existing, error: existingError } = await auth.supabase
    .from("resources")
    .select("*")
    .eq("id", id)
    .maybeSingle();

  if (existingError || !existing) {
    return Response.json({ error: "Resource not found." }, { status: 404 });
  }

  const body = typeof payload === "object" && payload !== null ? (payload as Record<string, unknown>) : {};
  if (body.quickStatus && Object.keys(body).length === 1) {
    const nextStatus = body.quickStatus;
    if (nextStatus !== "draft" && nextStatus !== "published" && nextStatus !== "archived") {
      return Response.json({ error: "Invalid status value." }, { status: 400 });
    }
    if (nextStatus === "published" && existing.rights_status === "needs_review") {
      return Response.json(
        { error: "Open the resource editor to verify rights status before publishing." },
        { status: 400 },
      );
    }

    const storageError = await syncStorageBucketForStatus(auth.supabase, existing.storage_path, nextStatus);
    if (storageError) {
      return Response.json({ error: storageError }, { status: 502 });
    }

    const { error } = await auth.supabase
      .from("resources")
      .update({
        status: nextStatus,
        published_at: nextStatus === "published" ? existing.published_at ?? new Date().toISOString() : existing.published_at,
      })
      .eq("id", id);

    if (error) {
      log.error({ error: error.message, resourceId: id }, "Failed to update resource status");
      return Response.json({ error: error.message }, { status: 400 });
    }
    log.info({ resourceId: id, status: nextStatus }, "Resource status updated");
    try { revalidateTag("academic-data", "max"); } catch {}
    return Response.json({ ok: true });
  }

  const validated = validateResourcePayload(payload);
  if (!validated.ok) {
    return Response.json({ error: validated.error }, { status: 400 });
  }

  const storageError = await syncStorageBucketForStatus(
    auth.supabase,
    validated.data.storage_path,
    validated.data.status,
  );
  if (storageError) {
    return Response.json({ error: storageError }, { status: 502 });
  }

  const { error } = await auth.supabase
    .from("resources")
    .update({
      ...validated.data,
      published_at: validated.data.status === "published"
        ? existing.published_at ?? new Date().toISOString()
        : existing.published_at,
    })
    .eq("id", id);

  if (error) {
    log.error({ error: error.message, resourceId: id }, "Failed to update resource");
    return Response.json({ error: error.message }, { status: 400 });
  }

  log.info({ resourceId: id }, "Resource updated");
  try { revalidateTag("academic-data", "max"); } catch {}
  return Response.json({ ok: true, id });
}

export async function DELETE(
  _request: Request,
  { params }: { params: Promise<{ id: string }> },
) {
  const auth = await requireAdminApi();
  if (!auth.ok) return auth.response;

  const { id } = await params;
  const { data: existing } = await auth.supabase
    .from("resources")
    .select("storage_path")
    .eq("id", id)
    .maybeSingle();

  const { error } = await auth.supabase.from("resources").delete().eq("id", id);
  if (error) {
    log.error({ error: error.message, resourceId: id }, "Failed to delete resource");
    return Response.json({ error: error.message }, { status: 400 });
  }

  if (existing?.storage_path) {
    await auth.supabase.storage.from("resource-drafts").remove([existing.storage_path]);
    await auth.supabase.storage.from("published-resources").remove([existing.storage_path]);
  }

  log.info({ resourceId: id }, "Resource deleted");
  return Response.json({ ok: true });
}
