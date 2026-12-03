import { requireAdminApi } from "@/lib/auth/admin";
import { createLogger } from "@/lib/logger";

const log = createLogger({ route: 'admin/storage/preview' });

export async function GET(request: Request) {
  const auth = await requireAdminApi();
  if (!auth.ok) return auth.response;

  const { searchParams } = new URL(request.url);
  const path = searchParams.get("path")?.trim();
  if (!path || path.includes("..")) {
    return Response.json({ error: "Invalid storage path." }, { status: 400 });
  }

  const draftSigned = await auth.supabase.storage
    .from("resource-drafts")
    .createSignedUrl(path, 300);

  if (!draftSigned.error && draftSigned.data?.signedUrl) {
    log.info({ storagePath: path, bucket: "resource-drafts" }, "Storage preview redirected");
    return Response.redirect(draftSigned.data.signedUrl, 302);
  }

  const publishedSigned = await auth.supabase.storage
    .from("published-resources")
    .createSignedUrl(path, 300);

  if (!publishedSigned.error && publishedSigned.data?.signedUrl) {
    log.info({ storagePath: path, bucket: "published-resources" }, "Storage preview redirected");
    return Response.redirect(publishedSigned.data.signedUrl, 302);
  }

  log.warn({ storagePath: path }, "Storage preview: file not found");
  return Response.json({ error: "PDF file could not be found in storage." }, { status: 404 });
}
