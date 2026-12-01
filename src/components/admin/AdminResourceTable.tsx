"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import type { ResourceRow, StreamRow, GradeRow, SubjectRow } from "@/lib/supabase/database.types";

type AdminResourceTableProps = {
  resources: ResourceRow[];
  streams: StreamRow[];
  grades: GradeRow[];
  subjects: SubjectRow[];
};

export function AdminResourceTable({ resources, streams, grades, subjects }: AdminResourceTableProps) {
  const router = useRouter();
  const [statusFilter, setStatusFilter] = useState<string>("all");
  const [search, setSearch] = useState("");
  const [busyId, setBusyId] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();
    return resources.filter((item) => {
      if (statusFilter !== "all" && item.status !== statusFilter) return false;
      if (!q) return true;
      return item.title.toLowerCase().includes(q) || item.slug.toLowerCase().includes(q);
    });
  }, [resources, search, statusFilter]);

  async function updateStatus(id: string, nextStatus: "draft" | "published" | "archived") {
    setBusyId(id);
    setError(null);
    try {
      const response = await fetch(`/api/admin/resources/${id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ quickStatus: nextStatus }),
      });
      const data = (await response.json().catch(() => null)) as { error?: string } | null;
      if (!response.ok) {
        setError(data?.error || "Could not update resource status.");
        return;
      }
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  async function deleteResource(id: string, title: string) {
    if (!window.confirm(`Delete "${title}" permanently?`)) return;
    setBusyId(id);
    setError(null);
    try {
      const response = await fetch(`/api/admin/resources/${id}`, { method: "DELETE" });
      const data = (await response.json().catch(() => null)) as { error?: string } | null;
      if (!response.ok) {
        setError(data?.error || "Could not delete resource.");
        return;
      }
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  return (
    <div>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex flex-wrap gap-2">
          {["all", "published", "draft", "archived"].map((status) => (
            <button
              key={status}
              type="button"
              onClick={() => setStatusFilter(status)}
              className={`rounded-lg px-3 py-2 text-xs font-bold capitalize ${
                statusFilter === status
                  ? "bg-science text-white"
                  : "border border-border bg-white text-muted hover:text-brand-dark"
              }`}
            >
              {status}
            </button>
          ))}
        </div>
        <input
          type="search"
          value={search}
          onChange={(event) => setSearch(event.target.value)}
          placeholder="Filter by title or slug…"
          className="h-10 w-full rounded-lg border border-border bg-white px-3 text-sm sm:w-64"
        />
      </div>

      {error && (
        <p role="alert" className="mt-4 rounded-lg bg-red-50 p-3 text-sm text-red-700">
          {error}
        </p>
      )}

      {filtered.length === 0 ? (
        <div className="mt-6 rounded-2xl border border-dashed border-border bg-white p-10 text-center text-muted">
          No resources match the current filter.
        </div>
      ) : (
        <div className="mt-6 overflow-x-auto rounded-2xl border border-border bg-white">
          <table className="min-w-full divide-y divide-border text-left text-sm">
            <thead className="bg-page-bg text-xs font-bold uppercase tracking-wider text-muted">
              <tr>
                <th className="px-4 py-3">Title</th>
                <th className="px-4 py-3">Academic</th>
                <th className="px-4 py-3">Type / Format</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-border">
              {filtered.map((item) => {
                const stream = streams.find((s) => s.id === item.stream_id);
                const grade = grades.find((g) => g.id === item.grade_id);
                const subject = subjects.find((s) => s.id === item.subject_id);
                const busy = busyId === item.id;

                return (
                  <tr key={item.id} className="hover:bg-page-bg/60">
                    <td className="px-4 py-3">
                      <Link href={`/admin/resources/${item.id}/edit`} className="font-bold text-brand-dark hover:text-science">
                        {item.title}
                      </Link>
                      <p className="text-xs text-muted">/{item.language}/resources/{item.slug}</p>
                    </td>
                    <td className="px-4 py-3 text-xs text-muted">
                      {[stream?.name_en, grade?.label_en, subject?.name_en].filter(Boolean).join(" · ") || "General"}
                    </td>
                    <td className="px-4 py-3 text-xs">
                      <span className="font-semibold text-brand-dark">{item.resource_type}</span>
                      <span className="ml-1.5 uppercase text-muted">({item.format})</span>
                    </td>
                    <td className="px-4 py-3">
                      <span className={`rounded-full px-2.5 py-1 text-xs font-bold ${
                        item.status === "published"
                          ? "bg-management-bg text-management-dark"
                          : item.status === "draft"
                            ? "bg-amber-50 text-amber-800"
                            : "bg-slate-100 text-muted"
                      }`}>
                        {item.status}
                      </span>
                    </td>
                    <td className="px-4 py-3 text-right">
                      <div className="inline-flex flex-wrap justify-end gap-2">
                        <Link
                          href={`/admin/resources/${item.id}/edit`}
                          className="rounded border border-border px-2.5 py-1 text-xs font-semibold text-brand-dark hover:bg-page-bg"
                        >
                          Edit
                        </Link>
                        {item.status !== "published" && (
                          <button
                            type="button"
                            disabled={busy}
                            onClick={() => updateStatus(item.id, "published")}
                            className="rounded bg-management px-2.5 py-1 text-xs font-bold text-white hover:bg-management-dark disabled:opacity-50"
                          >
                            Publish
                          </button>
                        )}
                        {item.status === "published" && (
                          <button
                            type="button"
                            disabled={busy}
                            onClick={() => updateStatus(item.id, "draft")}
                            className="rounded border border-amber-300 bg-amber-50 px-2.5 py-1 text-xs font-bold text-amber-900 hover:bg-amber-100 disabled:opacity-50"
                          >
                            Unpublish
                          </button>
                        )}
                        {item.status !== "archived" && (
                          <button
                            type="button"
                            disabled={busy}
                            onClick={() => updateStatus(item.id, "archived")}
                            className="rounded border border-border px-2.5 py-1 text-xs font-semibold text-muted hover:text-brand-dark disabled:opacity-50"
                          >
                            Archive
                          </button>
                        )}
                        <button
                          type="button"
                          disabled={busy}
                          onClick={() => deleteResource(item.id, item.title)}
                          className="rounded border border-red-200 px-2.5 py-1 text-xs font-semibold text-red-700 hover:bg-red-50 disabled:opacity-50"
                        >
                          Delete
                        </button>
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}
