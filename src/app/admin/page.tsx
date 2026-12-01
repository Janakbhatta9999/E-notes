import { Suspense } from "react";
import { redirect } from "next/navigation";
import { getAdminSession } from "@/lib/auth/admin";

export default function AdminIndexPage() {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading…</div>}>
      <AdminIndexRedirect />
    </Suspense>
  );
}

async function AdminIndexRedirect() {
  const session = await getAdminSession();
  redirect(session ? "/admin/dashboard" : "/admin/login");
  return null;
}
