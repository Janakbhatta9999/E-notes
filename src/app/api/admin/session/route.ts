import { cookies } from "next/headers";
import { adminTokenCookieName, verifyAdminAccessToken } from "@/lib/auth/admin";
import { createPublicSupabaseClient } from "@/lib/supabase/server";
import { createLogger } from "@/lib/logger";

const log = createLogger({ route: 'admin/session' });

export async function POST(request: Request) {
  const supabase = createPublicSupabaseClient();
  if (!supabase) {
    return Response.json({ error: "Supabase is not configured." }, { status: 503 });
  }

  let payload: unknown;
  try {
    payload = await request.json();
  } catch {
    return Response.json({ error: "Invalid request payload." }, { status: 400 });
  }

  if (typeof payload !== "object" || payload === null) {
    return Response.json({ error: "Invalid request payload." }, { status: 400 });
  }

  const body = payload as Record<string, unknown>;
  const email = typeof body.email === "string" ? body.email.trim() : "";
  const password = typeof body.password === "string" ? body.password : "";

  if (!email || !password) {
    return Response.json({ error: "Email and password are required." }, { status: 400 });
  }

  const { data, error } = await supabase.auth.signInWithPassword({ email, password });
  if (error || !data.session?.access_token) {
    log.warn({ email }, "Admin sign-in failed");
    return Response.json({ error: error?.message || "Invalid email or password." }, { status: 401 });
  }

  const adminSession = await verifyAdminAccessToken(data.session.access_token);
  if (!adminSession) {
    log.warn({ email }, "Admin sign-in: not an administrator");
    return Response.json(
      { error: "This account does not have administrator access (missing row in admin_profiles)." },
      { status: 403 },
    );
  }

  const cookieStore = await cookies();
  cookieStore.set(adminTokenCookieName, data.session.access_token, {
    httpOnly: true,
    sameSite: "lax",
    secure: process.env.NODE_ENV === "production",
    path: "/",
    maxAge: data.session.expires_in ?? 3600,
  });

  log.info({ email }, "Admin signed in");
  return Response.json({ ok: true, email: adminSession.email });
}

export async function DELETE() {
  const cookieStore = await cookies();
  cookieStore.delete(adminTokenCookieName);
  log.info({ action: "admin_sign_out" }, "Admin signed out");
  return Response.json({ ok: true });
}
