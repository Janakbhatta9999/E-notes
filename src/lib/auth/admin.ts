import "server-only";

import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import {
  createAdminScopedSupabaseClient,
  createServiceRoleSupabaseClient,
  getSupabasePublicConfig,
} from "@/lib/supabase/admin";
import { createPublicSupabaseClient } from "@/lib/supabase/server";

export const adminTokenCookieName = "enotes_admin_token";

export type AdminSession = {
  userId: string;
  email: string;
  accessToken: string;
};

export async function verifyAdminAccessToken(accessToken: string): Promise<AdminSession | null> {
  const config = getSupabasePublicConfig();
  const publicClient = createPublicSupabaseClient();
  if (!config || !publicClient || !accessToken) return null;

  const { data: userData, error: userError } = await publicClient.auth.getUser(accessToken);
  if (userError || !userData.user) {
    return null;
  }

  const adminClient = createServiceRoleSupabaseClient() ?? createAdminScopedSupabaseClient(accessToken);
  if (!adminClient) return null;

  const { data: profile, error: profileError } = await adminClient
    .from("admin_profiles")
    .select("user_id,role")
    .eq("user_id", userData.user.id)
    .eq("role", "admin")
    .maybeSingle();

  if (profileError || !profile) {
    return null;
  }

  return {
    userId: userData.user.id,
    email: userData.user.email ?? "admin",
    accessToken,
  };
}

export async function getAdminSession(): Promise<AdminSession | null> {
  const cookieStore = await cookies();
  const token = cookieStore.get(adminTokenCookieName)?.value;
  if (!token) return null;
  return verifyAdminAccessToken(token);
}

export async function requireAdminPage() {
  const session = await getAdminSession();
  if (!session) {
    redirect("/admin/login");
  }
  const supabase = createAdminScopedSupabaseClient(session.accessToken);
  if (!supabase) {
    redirect("/admin/login");
  }
  return { session, supabase };
}

export async function requireAdminApi() {
  const session = await getAdminSession();
  if (!session) {
    return { ok: false as const, response: Response.json({ error: "Admin authentication required." }, { status: 401 }) };
  }
  const supabase = createAdminScopedSupabaseClient(session.accessToken);
  if (!supabase) {
    return { ok: false as const, response: Response.json({ error: "Supabase is not configured." }, { status: 503 }) };
  }
  return { ok: true as const, session, supabase };
}
