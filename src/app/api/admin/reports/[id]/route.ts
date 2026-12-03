import { requireAdminApi } from "@/lib/auth/admin";
import type { IssueReportRow } from "@/lib/supabase/database.types";
import { createLogger } from "@/lib/logger";

const log = createLogger({ route: 'admin/reports/[id]' });

const allowedStatuses = new Set<IssueReportRow["status"]>([
  "new",
  "reviewing",
  "resolved",
  "dismissed",
]);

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

  const body = typeof payload === "object" && payload !== null ? (payload as Record<string, unknown>) : {};
  const status = body.status;
  if (typeof status !== "string" || !allowedStatuses.has(status as IssueReportRow["status"])) {
    return Response.json({ error: "Invalid report status." }, { status: 400 });
  }

  const { error } = await auth.supabase
    .from("issue_reports")
    .update({ status: status as IssueReportRow["status"] })
    .eq("id", id);

  if (error) {
    log.error({ error: error.message, reportId: id, status }, "Failed to update issue report");
    return Response.json({ error: error.message }, { status: 400 });
  }

  log.info({ reportId: id, status }, "Issue report updated");
  return Response.json({ ok: true });
}
