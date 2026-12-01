import { Suspense } from "react";
import type { Metadata } from "next";
import { AdminReportsTable } from "@/components/admin/AdminReportsTable";
import { AdminSidebar } from "@/components/admin/AdminSidebar";
import { requireAdminPage } from "@/lib/auth/admin";

export const metadata: Metadata = {
  title: "Issue Reports",
};

export default function AdminReportsPage() {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading issue reports…</div>}>
      <AdminReportsContent />
    </Suspense>
  );
}

async function AdminReportsContent() {
  const { session, supabase } = await requireAdminPage();
  const { data: reports, error } = await supabase
    .from("issue_reports")
    .select("*")
    .order("created_at", { ascending: false });

  return (
    <div className="lg:flex">
      <AdminSidebar email={session.email} />
      <main className="flex-1 p-5 sm:p-8 lg:p-10">
        <p className="text-xs font-bold uppercase tracking-[0.18em] text-science">Quality Control</p>
        <h1 className="mt-1 text-3xl font-bold tracking-tight text-brand-dark">Issue Reports</h1>
        <p className="mt-2 text-sm text-muted">
          Review broken links, incorrect labels, and content issues reported by visitors.
        </p>

        <div className="mt-8">
          {error ? (
            <div role="status" className="rounded-2xl border border-amber-200 bg-amber-50 p-6 text-sm text-amber-950">
              Apply migration <code>supabase/migrations/20261201100000_issue_reports.sql</code> in Supabase to enable issue reports.
            </div>
          ) : (
            <AdminReportsTable reports={reports ?? []} />
          )}
        </div>
      </main>
    </div>
  );
}
