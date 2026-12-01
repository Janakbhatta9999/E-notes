import { Suspense } from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { AdminResourceTable } from "@/components/admin/AdminResourceTable";
import { AdminSidebar } from "@/components/admin/AdminSidebar";
import { requireAdminPage } from "@/lib/auth/admin";

export const metadata: Metadata = {
  title: "Resources",
};

export default function AdminResourcesPage() {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading resources…</div>}>
      <AdminResourcesContent />
    </Suspense>
  );
}

async function AdminResourcesContent() {
  const { session, supabase } = await requireAdminPage();

  const [resourcesRes, streamsRes, gradesRes, subjectsRes] = await Promise.all([
    supabase.from("resources").select("*").order("updated_at", { ascending: false }),
    supabase.from("streams").select("*").order("sort_order"),
    supabase.from("grades").select("*").order("sort_order"),
    supabase.from("subjects").select("*").order("sort_order"),
  ]);

  return (
    <div className="lg:flex">
      <AdminSidebar email={session.email} />
      <main className="flex-1 p-5 sm:p-8 lg:p-10">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <p className="text-xs font-bold uppercase tracking-[0.18em] text-science">Content Library</p>
            <h1 className="mt-1 text-3xl font-bold tracking-tight text-brand-dark">Manage Resources</h1>
          </div>
          <Link
            href="/admin/resources/new"
            className="rounded-lg bg-science px-4 py-2.5 text-sm font-bold text-white transition-colors hover:bg-science-dark"
          >
            + Add Resource
          </Link>
        </div>

        <div className="mt-8">
          <AdminResourceTable
            resources={resourcesRes.data ?? []}
            streams={streamsRes.data ?? []}
            grades={gradesRes.data ?? []}
            subjects={subjectsRes.data ?? []}
          />
        </div>
      </main>
    </div>
  );
}
