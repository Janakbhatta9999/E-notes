import { requireAdminApi } from "@/lib/auth/admin";
import { slugify } from "@/lib/validation/resource";
import { createLogger } from "@/lib/logger";

const log = createLogger({ route: 'admin/upload' });

const maxPdfSizeBytes = 20 * 1024 * 1024; // 20 MB

export async function POST(request: Request) {
  const auth = await requireAdminApi();
  if (!auth.ok) return auth.response;

  let formData: FormData;
  try {
    formData = await request.formData();
  } catch {
    return Response.json({ error: "Expected multipart form data." }, { status: 400 });
  }

  const file = formData.get("file");
  if (!(file instanceof File)) {
    return Response.json({ error: "Select a PDF file to upload." }, { status: 400 });
  }

  const lowerName = file.name.toLowerCase();
  if (!lowerName.endsWith(".pdf") || (file.type && file.type !== "application/pdf")) {
    return Response.json({ error: "Only PDF files (application/pdf) are permitted." }, { status: 400 });
  }

  if (file.size <= 0 || file.size > maxPdfSizeBytes) {
    return Response.json({ error: "PDF file must be between 1 byte and 20 MB." }, { status: 400 });
  }

  const buffer = Buffer.from(await file.arrayBuffer());
  if (!buffer.subarray(0, 5).equals(Buffer.from("%PDF-"))) {
    return Response.json({ error: "Uploaded file is not a valid PDF document." }, { status: 400 });
  }

  const pathPrefix = slugify(String(formData.get("folder") ?? "general")) || "general";
  const baseName = slugify(file.name.replace(/\.pdf$/i, "")) || "resource";
  const storagePath = `${pathPrefix}/${Date.now()}-${baseName}.pdf`;

  const { error: uploadError } = await auth.supabase.storage
    .from("resource-drafts")
    .upload(storagePath, buffer, {
      contentType: "application/pdf",
      upsert: false,
    });

  if (uploadError) {
    log.error({ error: uploadError.message, storagePath }, "Failed to upload PDF to resource-drafts");
    return Response.json(
      { error: `Upload failed: ${uploadError.message}` },
      { status: 502 },
    );
  }

  log.info({ storagePath, fileSizeBytes: file.size }, "PDF uploaded successfully");
  return Response.json({
    ok: true,
    storagePath,
    fileSizeBytes: file.size,
  });
}
