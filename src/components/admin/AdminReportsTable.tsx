"use client";

import { useRouter } from "next/navigation";
import { useState } from "react";
import type { IssueReportRow } from "@/lib/supabase/database.types";

const statuses: IssueReportRow["status"][] = ["new", "reviewing", "resolved", "dismissed"];

export function AdminReportsTable({ reports }: { reports: IssueReportRow[] }) {
  const router = useRouter();
  const [filter, setFilter] = useState<string>("all");
  const [busyId, setBusyId] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);

  const visible = reports.filter((report) => filter === "all" || report.status === filter);

  async function updateStatus(id: string, status: IssueReportRow["status"]) {
    setBusyId(id);
    setError(null);
    try {
      const response = await fetch(`/api/admin/reports/${id}`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status }),
      });
      const data = (await response.json().catch(() => null)) as { error?: string } | null;
      if (!response.ok) {
        setError(data?.error || "Could not update report status.");
        return;
      }
      router.refresh();
    } finally {
      setBusyId(null);
    }
  }

  return (
    <div>
      <div className="flex flex-wrap gap-2">
        {["all", ...statuses].map((status) => (
          <button
            key={status}
            type="button"
            onClick={() => setFilter(status)}
            className={`rounded-lg px-3 py-2 text-xs font-bold capitalize ${
              filter === status
                ? "bg-science text-white"
                : "border border-border bg-white text-muted hover:text-brand-dark"
            }`}
          >
            {status}
          </button>
        ))}
      </div>

      {error && <p role="alert" className="mt-4 rounded-lg bg-red-50 p-3 text-sm text-red-700">{error}</p>}

      {visible.length === 0 ? (
        <div className="mt-6 rounded-2xl border border-dashed border-border bg-white p-10 text-center text-muted">
          No issue reports in this queue.
        </div>
      ) : (
        <div className="mt-6 space-y-4">
          {visible.map((report) => (
            <article key={report.id} className="rounded-2xl border border-border bg-white p-5">
              <div className="flex flex-wrap items-start justify-between gap-4">
                <div>
                  <span className="rounded-full bg-page-bg px-3 py-1 text-xs font-bold uppercase text-brand-dark">
                    {report.issue_type.replace(/_/g, " ")}
                  </span>
                  <span className="ml-2 text-xs text-muted">{report.created_at.slice(0, 10)}</span>
                  {report.resource_url && (
                    <p className="mt-2 break-all text-sm font-semibold text-science">{report.resource_url}</p>
                  )}
                  {report.details && (
                    <p className="mt-2 whitespace-pre-wrap text-sm leading-6 text-text">{report.details}</p>
                  )}
                </div>

                <label className="flex items-center gap-2 text-xs font-bold text-muted">
                  Status
                  <select
                    disabled={busyId === report.id}
                    value={report.status}
                    onChange={(event) => updateStatus(report.id, event.target.value as IssueReportRow["status"])}
                    className="h-9 rounded-lg border border-border bg-white px-2.5 text-xs font-semibold text-brand-dark"
                  >
                    {statuses.map((status) => (
                      <option key={status} value={status}>{status}</option>
                    ))}
                  </select>
                </label>
              </div>
            </article>
          ))}
        </div>
      )}
    </div>
  );
}
