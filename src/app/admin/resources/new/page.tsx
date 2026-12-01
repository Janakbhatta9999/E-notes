import { Suspense } from "react";
import type { Metadata } from "next";
import { AdminResourceForm } from "@/components/admin/AdminResourceForm";
import { AdminSidebar } from "@/components/admin/AdminSidebar";
import { requireAdminPage } from "@/lib/auth/admin";

export const metadata: Metadata = {
  title: "Add Resource",
};

export default function NewAdminResourcePage() {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading form…</div>}>
      <NewAdminResourceContent />
    </Suspense>
  );
}

async function NewAdminResourceContent() {
  const { session, supabase } = await requireAdminPage();

  const [streamsRes, gradesRes, subjectsRes, chaptersRes] = await Promise.all([
    supabase.from("streams").select("*").order("sort_order"),
    supabase.from("grades").select("*").order("sort_order"),
    supabase.from("subjects").select("*").order("sort_order"),
    supabase.from("chapters").select("*").order("sort_order"),
  ]);

  return (
    <div className="lg:flex">
      <AdminSidebar email={session.email} />
      <main className="flex-1 p-5 sm:p-8 lg:p-10">
        <p className="text-xs font-bold uppercase tracking-[0.18em] text-science">Content Library</p>
        <h1 className="mt-1 text-3xl font-bold tracking-tight text-brand-dark">Add New Resource</h1>
        <p className="mt-2 text-sm text-muted">
          Create web notes or upload a PDF. Resources remain private while in Draft status.
        </p>

        <div className="mt-8 max-w-5xl">
          <AdminResourceForm
            streams={streamsRes.data ?? []}
            grades={gradesRes.data ?? []}
            subjects={subjectsRes.data ?? []}
            chapters={chaptersRes.data ?? []}
          />
        </div>
      </main>
    </div>
  );
}
