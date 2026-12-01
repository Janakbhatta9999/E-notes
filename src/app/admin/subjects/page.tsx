import { Suspense } from "react";
import type { Metadata } from "next";
import { AdminAcademicManager } from "@/components/admin/AdminAcademicManager";
import { AdminSidebar } from "@/components/admin/AdminSidebar";
import { requireAdminPage } from "@/lib/auth/admin";

export const metadata: Metadata = {
  title: "Subjects & Chapters",
};

export default function AdminSubjectsPage() {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading curriculum…</div>}>
      <AdminSubjectsContent />
    </Suspense>
  );
}

async function AdminSubjectsContent() {
  const { session, supabase } = await requireAdminPage();

  const [streamsRes, gradesRes, subjectsRes, unitsRes, chaptersRes] = await Promise.all([
    supabase.from("streams").select("*").order("sort_order"),
    supabase.from("grades").select("*").order("sort_order"),
    supabase.from("subjects").select("*").order("sort_order"),
    supabase.from("units").select("*").order("sort_order"),
    supabase.from("chapters").select("*").order("sort_order"),
  ]);

  return (
    <div className="lg:flex">
      <AdminSidebar email={session.email} />
      <main className="flex-1 p-5 sm:p-8 lg:p-10">
        <p className="text-xs font-bold uppercase tracking-[0.18em] text-science">Academic Structure</p>
        <h1 className="mt-1 text-3xl font-bold tracking-tight text-brand-dark">Subjects & Chapters</h1>
        <p className="mt-2 text-sm text-muted">
          Add or deactivate subjects and chapters without breaking existing published resources.
        </p>

        <div className="mt-8">
          <AdminAcademicManager
            streams={streamsRes.data ?? []}
            grades={gradesRes.data ?? []}
            subjects={subjectsRes.data ?? []}
            units={unitsRes.data ?? []}
            chapters={chaptersRes.data ?? []}
          />
        </div>
      </main>
    </div>
  );
}
