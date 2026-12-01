import { Suspense } from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { AdminLoginForm } from "@/components/admin/AdminLoginForm";
import { getAdminSession } from "@/lib/auth/admin";

export const metadata: Metadata = {
  title: "Admin Sign In",
};

export default function AdminLoginPage() {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading…</div>}>
      <AdminLoginContent />
    </Suspense>
  );
}

async function AdminLoginContent() {
  const session = await getAdminSession();
  if (session) {
    redirect("/admin/dashboard");
  }

  return (
    <main className="grid min-h-screen place-items-center px-4 py-12">
      <div className="w-full max-w-md rounded-2xl border border-border bg-white p-6 shadow-sm sm:p-8">
        <p className="text-xs font-bold uppercase tracking-[0.18em] text-science">eNotes Nepal</p>
        <h1 className="mt-2 text-2xl font-bold tracking-tight text-brand-dark">Administrator Sign In</h1>
        <p className="mt-2 text-sm leading-6 text-muted">
          Restricted to authorized content editors listed in <code className="rounded bg-page-bg px-1.5 py-0.5 text-xs">admin_profiles</code>. Students do not need an account to browse notes.
        </p>

        <AdminLoginForm />

        <div className="mt-6 border-t border-border pt-4 text-center text-sm">
          <Link href="/en" className="font-semibold text-science hover:text-science-dark">
            ← Back to public website
          </Link>
        </div>
      </div>
    </main>
  );
}
