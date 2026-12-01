import { Suspense } from "react";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { AdminResourceForm } from "@/components/admin/AdminResourceForm";
import { AdminSidebar } from "@/components/admin/AdminSidebar";
import { requireAdminPage } from "@/lib/auth/admin";

export const metadata: Metadata = {
  title: "Edit Resource",
};

export default function EditAdminResourcePage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading resource…</div>}>
      <EditAdminResourceContent params={params} />
    </Suspense>
  );
}

async function EditAdminResourceContent({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const [{ id }, { session, supabase }] = await Promise.all([params, requireAdminPage()]);

  const [resourceRes, streamsRes, gradesRes, subjectsRes, chaptersRes] = await Promise.all([
    supabase.from("resources").select("*").eq("id", id).maybeSingle(),
    supabase.from("streams").select("*").order("sort_order"),
    supabase.from("grades").select("*").order("sort_order"),
    supabase.from("subjects").select("*").order("sort_order"),
    supabase.from("chapters").select("*").order("sort_order"),
  ]);

  if (!resourceRes.data) {
    notFound();
  }

  return (
    <div className="lg:flex">
      <AdminSidebar email={session.email} />
      <main className="flex-1 p-5 sm:p-8 lg:p-10">
        <p className="text-xs font-bold uppercase tracking-[0.18em] text-science">Content Library</p>
        <h1 className="mt-1 text-3xl font-bold tracking-tight text-brand-dark">Edit Resource</h1>

        <div className="mt-8 max-w-5xl">
          <AdminResourceForm
            streams={streamsRes.data ?? []}
            grades={gradesRes.data ?? []}
            subjects={subjectsRes.data ?? []}
            chapters={chaptersRes.data ?? []}
            initialResource={resourceRes.data}
          />
        </div>
      </main>
    </div>
  );
}
