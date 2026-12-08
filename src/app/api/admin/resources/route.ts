import type { SupabaseClient } from "@supabase/supabase-js";
import { requireAdminApi } from "@/lib/auth/admin";
import { validateResourcePayload } from "@/lib/validation/resource";
import type { Database } from "@/lib/supabase/database.types";
import { createLogger } from "@/lib/logger";
import { invalidateCatalogue } from "@/lib/catalogue-cache";

const log = createLogger({ route: 'admin/resources' });

export async function syncStorageBucketForStatus(
  supabase: SupabaseClient<Database>,
  storagePath: string | null,
  nextStatus: "draft" | "published" | "archived",
) {
  if (!storagePath) return null;

  if (nextStatus === "published") {
    const { data: existingPublished } = await supabase.storage
      .from("published-resources")
      .createSignedUrl(storagePath, 60);

    if (existingPublished?.signedUrl) {
      return null;
    }

    const { data: draftFile, error: downloadError } = await supabase.storage
      .from("resource-drafts")
      .download(storagePath);

    if (downloadError || !draftFile) {
      return "Uploaded draft PDF could not be found to publish.";
    }

    const { error: publishUploadError } = await supabase.storage
      .from("published-resources")
      .upload(storagePath, draftFile, {
        contentType: "application/pdf",
        upsert: true,
      });

    if (publishUploadError) {
      return `Could not copy PDF to published bucket: ${publishUploadError.message}`;
    }
  } else {
    const { data: publishedFile } = await supabase.storage
      .from("published-resources")
      .download(storagePath);

    if (publishedFile) {
      await supabase.storage
        .from("resource-drafts")
        .upload(storagePath, publishedFile, {
          contentType: "application/pdf",
          upsert: true,
        });
      await supabase.storage.from("published-resources").remove([storagePath]);
    }
  }

  return null;
}

export async function POST(request: Request) {
  const auth = await requireAdminApi();
  if (!auth.ok) return auth.response;

  let payload: unknown;
  try {
    payload = await request.json();
  } catch {
    return Response.json({ error: "Invalid JSON payload." }, { status: 400 });
  }

  const validated = validateResourcePayload(payload);
  if (!validated.ok) {
    return Response.json({ error: validated.error }, { status: 400 });
  }

  const storageSyncError = await syncStorageBucketForStatus(
    auth.supabase,
    validated.data.storage_path,
    validated.data.status,
  );
  if (storageSyncError) {
    return Response.json({ error: storageSyncError }, { status: 502 });
  }

  const { data, error } = await auth.supabase
    .from("resources")
    .insert({
      ...validated.data,
      published_at: validated.data.status === "published" ? new Date().toISOString() : null,
    })
    .select("id,slug")
    .single();

  if (error) {
    log.error({ error: error.message, status: validated.data.status }, "Failed to create resource");
    return Response.json({ error: error.message }, { status: 400 });
  }

  log.info({ resourceId: data.id, slug: data.slug, status: validated.data.status }, "Resource created");
  invalidateCatalogue();
  return Response.json({ ok: true, id: data.id, slug: data.slug }, { status: 201 });
}
