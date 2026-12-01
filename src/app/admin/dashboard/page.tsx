import { Suspense } from "react";
import type { Metadata } from "next";
import Link from "next/link";
import { AdminSidebar } from "@/components/admin/AdminSidebar";
import { requireAdminPage } from "@/lib/auth/admin";

export const metadata: Metadata = {
  title: "Dashboard",
};

export default function AdminDashboardPage() {
  return (
    <Suspense fallback={<div className="grid min-h-screen place-items-center text-sm text-muted">Loading dashboard…</div>}>
      <AdminDashboardContent />
    </Suspense>
  );
}

async function AdminDashboardContent() {
  const { session, supabase } = await requireAdminPage();

  const [resourcesRes, subjectsRes, chaptersRes, streamsRes, gradesRes, reportsRes] = await Promise.all([
    supabase.from("resources").select("id,title,slug,status,resource_type,updated_at,subject_id").order("updated_at", { ascending: false }),
    supabase.from("subjects").select("id,stream_id,grade_id,name_en,is_active", { count: "exact" }).order("sort_order"),
    supabase.from("chapters").select("id", { count: "exact", head: true }),
    supabase.from("streams").select("id,name_en"),
    supabase.from("grades").select("id,label_en"),
    supabase.from("issue_reports").select("id,issue_type,resource_url,status,created_at").order("created_at", { ascending: false }).limit(5),
  ]);

  if (resourcesRes.error) {
    throw new Error(`Could not load resources for the admin dashboard: ${resourcesRes.error.message}`);
  }
  if (subjectsRes.error) {
    throw new Error(`Could not load subjects for the admin dashboard: ${subjectsRes.error.message}`);
  }
  if (chaptersRes.error) {
    throw new Error(`Could not load chapters for the admin dashboard: ${chaptersRes.error.message}`);
  }
  if (streamsRes.error) {
    throw new Error(`Could not load streams for the admin dashboard: ${streamsRes.error.message}`);
  }
  if (gradesRes.error) {
    throw new Error(`Could not load grades for the admin dashboard: ${gradesRes.error.message}`);
  }

  const resources = resourcesRes.data;
  const activeSubjects = subjectsRes.data.filter((subject) => subject.is_active);
  const activeSubjectIds = new Set(activeSubjects.map((subject) => subject.id));
  const streamNames = new Map(streamsRes.data.map((stream) => [stream.id, stream.name_en]));
  const gradeLabels = new Map(gradesRes.data.map((grade) => [grade.id, grade.label_en]));
  const resourceCountsBySubject = new Map<string, { published: number; drafts: number }>();
  for (const resource of resources) {
    if (!resource.subject_id) continue;
    const counts = resourceCountsBySubject.get(resource.subject_id) ?? { published: 0, drafts: 0 };
    if (resource.status === "published") counts.published += 1;
    if (resource.status === "draft") counts.drafts += 1;
    resourceCountsBySubject.set(resource.subject_id, counts);
  }

  const coveredSubjectCount = activeSubjects.filter(
    (subject) => (resourceCountsBySubject.get(subject.id)?.published ?? 0) > 0,
  ).length;
  const publishedOutsideActiveSubjectsCount = resources.filter(
    (resource) => resource.status === "published"
      && (!resource.subject_id || !activeSubjectIds.has(resource.subject_id)),
  ).length;
  const publishedCount = resources.filter((r) => r.status === "published").length;
  const draftCount = resources.filter((r) => r.status === "draft").length;
  const reports = reportsRes.data ?? [];
  const openReportsCount = reports.filter((r) => r.status === "new" || r.status === "reviewing").length;

  return (
    <div className="lg:flex">
      <AdminSidebar email={session.email} />
      <main className="flex-1 p-5 sm:p-8 lg:p-10">
        <div className="flex flex-wrap items-center justify-between gap-4">
          <div>
            <p className="text-xs font-bold uppercase tracking-[0.18em] text-science">Admin Overview</p>
            <h1 className="mt-1 text-3xl font-bold tracking-tight text-brand-dark">Dashboard</h1>
          </div>
          <Link
            href="/admin/resources/new"
            className="rounded-lg bg-science px-4 py-2.5 text-sm font-bold text-white transition-colors hover:bg-science-dark"
          >
            + Add Resource
          </Link>
        </div>

        <div className="mt-8 grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
          <div className="rounded-2xl border border-border bg-white p-5">
            <p className="text-sm font-semibold text-muted">Published resources</p>
            <p className="mt-2 text-3xl font-bold text-brand-dark">{publishedCount}</p>
          </div>
          <div className="rounded-2xl border border-border bg-white p-5">
            <p className="text-sm font-semibold text-muted">Draft resources</p>
            <p className="mt-2 text-3xl font-bold text-brand-dark">{draftCount}</p>
          </div>
          <div className="rounded-2xl border border-border bg-white p-5">
            <p className="text-sm font-semibold text-muted">Subjects / Chapters</p>
            <p className="mt-2 text-3xl font-bold text-brand-dark">
              {subjectsRes.count ?? 0} / {chaptersRes.count ?? 0}
            </p>
          </div>
          <div className="rounded-2xl border border-border bg-white p-5">
            <p className="text-sm font-semibold text-muted">Open issue reports</p>
            <p className="mt-2 text-3xl font-bold text-brand-dark">{openReportsCount}</p>
          </div>
        </div>

        <div className="mt-10 grid gap-6 lg:grid-cols-2">
          <section className="rounded-2xl border border-border bg-white p-6 lg:col-span-2">
            <div className="flex flex-wrap items-start justify-between gap-4">
              <div>
                <h2 className="text-lg font-bold text-brand-dark">Content coverage</h2>
                <p className="mt-1 text-sm text-muted">
                  {activeSubjects.length === 0
                    ? "No active subjects are available to track."
                    : `${coveredSubjectCount} of ${activeSubjects.length} active subjects have at least one published resource.`}
                </p>
                {publishedOutsideActiveSubjectsCount > 0 && (
                  <p className="mt-2 text-sm text-amber-800">
                    {publishedOutsideActiveSubjectsCount} published {publishedOutsideActiveSubjectsCount === 1 ? "resource is" : "resources are"} not linked to an active subject.
                  </p>
                )}
              </div>
              <Link
                href="/admin/resources/new"
                className="shrink-0 rounded-lg border border-border px-3 py-2 text-sm font-bold text-science hover:bg-page-bg"
              >
                + Add Resource
              </Link>
            </div>

            {activeSubjects.length === 0 ? (
              <p className="mt-5 rounded-xl bg-page-bg p-4 text-sm text-muted">
                Activate or add subjects to start tracking resource coverage.
              </p>
            ) : (
              <div className="mt-5 overflow-x-auto">
                <table className="min-w-full divide-y divide-border text-left text-sm">
                  <thead className="bg-page-bg text-xs font-bold uppercase text-muted">
                    <tr>
                      <th scope="col" className="px-3 py-2.5">Subject</th>
                      <th scope="col" className="px-3 py-2.5">Stream / Grade</th>
                      <th scope="col" className="px-3 py-2.5">Published</th>
                      <th scope="col" className="px-3 py-2.5">Drafts</th>
                      <th scope="col" className="px-3 py-2.5">Coverage</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-border">
                    {activeSubjects.map((subject) => {
                      const counts = resourceCountsBySubject.get(subject.id) ?? { published: 0, drafts: 0 };
                      return (
                        <tr key={subject.id}>
                          <th scope="row" className="px-3 py-3 font-semibold text-brand-dark">
                            {subject.name_en}
                          </th>
                          <td className="px-3 py-3 text-muted">
                            {streamNames.get(subject.stream_id) ?? "Unknown stream"} · {gradeLabels.get(subject.grade_id) ?? "Unknown grade"}
                          </td>
                          <td className="px-3 py-3 font-semibold text-brand-dark">{counts.published}</td>
                          <td className="px-3 py-3 text-muted">{counts.drafts}</td>
                          <td className="px-3 py-3">
                            <span className={`rounded-full px-2.5 py-1 text-xs font-bold ${
                              counts.published > 0
                                ? "bg-management-bg text-management-dark"
                                : "bg-amber-50 text-amber-800"
                            }`}>
                              {counts.published > 0
                                ? "Has resources"
                                : counts.drafts > 0
                                  ? "Drafts only"
                                  : "Needs content"}
                            </span>
                          </td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
            )}
          </section>

          <section className="rounded-2xl border border-border bg-white p-6">
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-bold text-brand-dark">Recent resources</h2>
              <Link href="/admin/resources" className="text-sm font-bold text-science hover:underline">
                View all →
              </Link>
            </div>
            {resources.length === 0 ? (
              <p className="mt-4 text-sm text-muted">No resources added yet. Create your first note or PDF resource.</p>
            ) : (
              <ul className="mt-4 divide-y divide-border">
                {resources.slice(0, 5).map((item) => (
                  <li key={item.id} className="flex items-center justify-between gap-3 py-3 text-sm">
                    <div className="min-w-0">
                      <Link href={`/admin/resources/${item.id}/edit`} className="block truncate font-semibold text-brand-dark hover:text-science">
                        {item.title}
                      </Link>
                      <span className="text-xs text-muted">{item.resource_type} · {item.updated_at.slice(0, 10)}</span>
                    </div>
                    <span className={`shrink-0 rounded-full px-2.5 py-1 text-xs font-bold ${
                      item.status === "published"
                        ? "bg-management-bg text-management-dark"
                        : item.status === "draft"
                          ? "bg-amber-50 text-amber-800"
                          : "bg-slate-100 text-muted"
                    }`}>
                      {item.status}
                    </span>
                  </li>
                ))}
              </ul>
            )}
          </section>

          <section className="rounded-2xl border border-border bg-white p-6">
            <div className="flex items-center justify-between">
              <h2 className="text-lg font-bold text-brand-dark">Recent issue reports</h2>
              <Link href="/admin/reports" className="text-sm font-bold text-science hover:underline">
                Review queue →
              </Link>
            </div>
            {reportsRes.error ? (
              <p className="mt-4 text-sm text-amber-800">
                Apply migration <code className="text-xs">20261201100000_issue_reports.sql</code> to view student issue reports.
              </p>
            ) : reports.length === 0 ? (
              <p className="mt-4 text-sm text-muted">No issue reports submitted yet.</p>
            ) : (
              <ul className="mt-4 divide-y divide-border">
                {reports.map((report) => (
                  <li key={report.id} className="flex items-center justify-between gap-3 py-3 text-sm">
                    <div className="min-w-0">
                      <p className="truncate font-semibold text-brand-dark">{report.issue_type.replace(/_/g, " ")}</p>
                      <p className="truncate text-xs text-muted">{report.resource_url || "No URL"} · {report.created_at.slice(0, 10)}</p>
                    </div>
                    <span className="shrink-0 rounded-full bg-page-bg px-2.5 py-1 text-xs font-bold text-muted">
                      {report.status}
                    </span>
                  </li>
                ))}
              </ul>
            )}
          </section>
        </div>
      </main>
    </div>
  );
}
