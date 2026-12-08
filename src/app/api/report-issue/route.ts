import { createPublicSupabaseClient } from "@/lib/supabase/server";
import { createLogger } from "@/lib/logger";
import type { IssueReportRow } from "@/lib/supabase/database.types";
import { readJsonBody } from "@/lib/http/read-json-body";

const log = createLogger({ route: 'report-issue' });

const allowedIssueTypes = new Set<IssueReportRow["issue_type"]>([
  "broken_file",
  "incorrect_label",
  "unreadable_file",
  "content_concern",
  "other",
]);

const rateLimitWindowMs = 10 * 60 * 1000;
const rateLimitMax = 5;
const rateLimitBuckets = new Map<string, number[]>();
const maxTrackedClients = 1000;

function isRateLimited(clientKey: string) {
  const now = Date.now();
  if (!rateLimitBuckets.has(clientKey) && rateLimitBuckets.size >= maxTrackedClients) {
    for (const [key, entries] of rateLimitBuckets) {
      if (entries.every((ts) => now - ts >= rateLimitWindowMs)) rateLimitBuckets.delete(key);
    }
    if (rateLimitBuckets.size >= maxTrackedClients) return true;
  }
  const timestamps = (rateLimitBuckets.get(clientKey) ?? []).filter((ts) => now - ts < rateLimitWindowMs);
  if (timestamps.length >= rateLimitMax) {
    rateLimitBuckets.set(clientKey, timestamps);
    return true;
  }
  timestamps.push(now);
  rateLimitBuckets.set(clientKey, timestamps);
  return false;
}

function getClientKey(request: Request) {
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) return forwarded.split(",")[0].trim();
  return request.headers.get("x-real-ip") ?? "anonymous";
}

function normalizeResourceUrl(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  if (!trimmed) return null;
  if (trimmed.length > 500) return null;
  if (trimmed.startsWith("/")) return /^\/(?!\/)[^\\\r\n\t]*$/.test(trimmed) ? trimmed : null;
  try {
    const parsed = new URL(trimmed);
    if ((parsed.protocol === "http:" || parsed.protocol === "https:") && !parsed.username && !parsed.password) {
      return parsed.toString();
    }
  } catch {
    return null;
  }
  return null;
}

function extractResourceSlug(resourceUrl: string | null): string | null {
  if (!resourceUrl) return null;
  const match = /\/(?:en|ne)\/resources\/([^/?#]+)/.exec(resourceUrl);
  if (!match) return null;
  try {
    return decodeURIComponent(match[1]);
  } catch {
    return null;
  }
}

export async function POST(request: Request) {
  if (isRateLimited(getClientKey(request))) {
    return Response.json({ error: "Too many reports submitted recently. Please try again later." }, { status: 429 });
  }

  const supabase = createPublicSupabaseClient();
  if (!supabase) {
    return Response.json({ error: "Database connection is not configured." }, { status: 503 });
  }

  const parsed = await readJsonBody(request, 12 * 1024);
  if (!parsed.ok) return Response.json({
    error: parsed.status === 413 ? "The issue report is too large." : "Invalid request payload.",
  }, { status: parsed.status });
  const payload = parsed.data;

  if (typeof payload !== "object" || payload === null) {
    return Response.json({ error: "Invalid request payload." }, { status: 400 });
  }

  const body = payload as Record<string, unknown>;
  const issueType = body.issueType;
  if (typeof issueType !== "string" || !allowedIssueTypes.has(issueType as IssueReportRow["issue_type"])) {
    return Response.json({ error: "Please choose a valid issue type." }, { status: 400 });
  }

  const rawResourceUrl = typeof body.resourceUrl === "string" ? body.resourceUrl.trim() : "";
  const normalizedUrl = normalizeResourceUrl(rawResourceUrl);
  if (rawResourceUrl && !normalizedUrl) {
    return Response.json({ error: "Please enter a valid http(s) URL or site path (max 500 characters)." }, { status: 400 });
  }

  const rawDetails = typeof body.details === "string" ? body.details.trim() : "";
  if (rawDetails.length > 1000) {
    return Response.json({ error: "Details must be 1000 characters or fewer." }, { status: 400 });
  }

  let resourceId: string | null = null;
  const slug = extractResourceSlug(normalizedUrl);
  if (slug) {
    const { data: matchedResource } = await supabase
      .from("resources")
      .select("id")
      .eq("slug", slug)
      .eq("status", "published")
      .maybeSingle();
    if (matchedResource) {
      resourceId = matchedResource.id;
    }
  }

  const { error } = await supabase.from("issue_reports").insert({
    resource_id: resourceId,
    resource_url: normalizedUrl,
    issue_type: issueType as IssueReportRow["issue_type"],
    details: rawDetails || null,
  });

  if (error) {
    log.error({ error: error.message }, "Failed to store issue report");
    return Response.json({ error: "Could not save your report right now. Please try again later." }, { status: 502 });
  }

  return Response.json({ ok: true }, { status: 201 });
}
