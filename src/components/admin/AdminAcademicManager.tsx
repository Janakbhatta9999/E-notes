"use client";

import { useRouter } from "next/navigation";
import { useState, type FormEvent } from "react";
import type { ChapterRow, GradeRow, StreamRow, SubjectRow, UnitRow } from "@/lib/supabase/database.types";
import { slugify } from "@/lib/validation/resource";

type AdminAcademicManagerProps = {
  streams: StreamRow[];
  grades: GradeRow[];
  subjects: SubjectRow[];
  units: UnitRow[];
  chapters: ChapterRow[];
};

export function AdminAcademicManager({
  streams,
  grades,
  subjects,
  units,
  chapters,
}: AdminAcademicManagerProps) {
  const router = useRouter();
  const [selectedSubjectId, setSelectedSubjectId] = useState(subjects[0]?.id ?? "");

  // New subject state
  const [streamId, setStreamId] = useState(streams[0]?.id ?? "");
  const [gradeId, setGradeId] = useState(grades[0]?.id ?? "");
  const [subjectNameEn, setSubjectNameEn] = useState("");
  const [subjectNameNe, setSubjectNameNe] = useState("");
  const [subjectSlug, setSubjectSlug] = useState("");

  // New chapter state
  const [chapterTitleEn, setChapterTitleEn] = useState("");
  const [chapterTitleNe, setChapterTitleNe] = useState("");
  const [chapterSlug, setChapterSlug] = useState("");
  const [chapterNumber, setChapterNumber] = useState("");
  const [chapterUnitId, setChapterUnitId] = useState("");

  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const visibleUnits = units.filter((u) => u.subject_id === selectedSubjectId);
  const visibleChapters = chapters.filter((c) => c.subject_id === selectedSubjectId);

  async function handleCreateSubject(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy) return;
    setBusy(true);
    setError(null);
    try {
      const response = await fetch("/api/admin/subjects", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          stream_id: streamId,
          grade_id: gradeId,
          name_en: subjectNameEn,
          name_ne: subjectNameNe,
          slug: subjectSlug || slugify(subjectNameEn),
        }),
      });
      const data = (await response.json().catch(() => null)) as { error?: string } | null;
      if (!response.ok) {
        setError(data?.error || "Could not create subject.");
        return;
      }
      setSubjectNameEn("");
      setSubjectNameNe("");
      setSubjectSlug("");
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  async function toggleSubject(subject: SubjectRow) {
    setBusy(true);
    setError(null);
    try {
      const response = await fetch("/api/admin/subjects", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ id: subject.id, is_active: !subject.is_active }),
      });
      if (!response.ok) {
        const data = (await response.json().catch(() => null)) as { error?: string } | null;
        setError(data?.error || "Could not update subject.");
        return;
      }
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  async function handleCreateChapter(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (busy || !selectedSubjectId) return;
    setBusy(true);
    setError(null);
    try {
      const response = await fetch("/api/admin/chapters", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          subject_id: selectedSubjectId,
          unit_id: chapterUnitId || null,
          title_en: chapterTitleEn,
          title_ne: chapterTitleNe,
          slug: chapterSlug || slugify(chapterTitleEn),
          chapter_number: chapterNumber ? Number(chapterNumber) : null,
        }),
      });
      const data = (await response.json().catch(() => null)) as { error?: string } | null;
      if (!response.ok) {
        setError(data?.error || "Could not create chapter.");
        return;
      }
      setChapterTitleEn("");
      setChapterTitleNe("");
      setChapterSlug("");
      setChapterNumber("");
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  async function toggleChapter(chapter: ChapterRow) {
    setBusy(true);
    setError(null);
    try {
      const response = await fetch("/api/admin/chapters", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ ids: [chapter.id], is_active: !chapter.is_active }),
      });
      if (!response.ok) {
        const data = (await response.json().catch(() => null)) as { error?: string } | null;
        setError(data?.error || "Could not update chapter.");
        return;
      }
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  async function verifyChapter(chapter: ChapterRow, status: ChapterRow["verification_status"]) {
    setBusy(true);
    setError(null);
    try {
      const response = await fetch("/api/admin/chapters", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ ids: [chapter.id], is_active: chapter.is_active, verification_status: status }),
      });
      if (!response.ok) {
        const data = (await response.json().catch(() => null)) as { error?: string } | null;
        setError(data?.error || "Could not verify chapter.");
        return;
      }
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  async function verifyAllChapters(status: ChapterRow["verification_status"]) {
    setBusy(true);
    setError(null);
    try {
      const response = await fetch("/api/admin/chapters", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          ids: visibleChapters.map((c) => c.id),
          is_active: true,
          verification_status: status,
        }),
      });
      if (!response.ok) {
        const data = (await response.json().catch(() => null)) as { error?: string } | null;
        setError(data?.error || "Could not verify chapters.");
        return;
      }
      router.refresh();
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className="space-y-10">
      {error && <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700">{error}</p>}

      <section className="rounded-2xl border border-border bg-white p-6">
        <h2 className="text-lg font-bold text-brand-dark">Add Subject</h2>
        <form onSubmit={handleCreateSubject} className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
          <select value={streamId} onChange={(e) => setStreamId(e.target.value)} className="h-11 rounded-lg border border-border bg-white px-3 text-sm">
            {streams.map((s) => <option key={s.id} value={s.id}>{s.name_en}</option>)}
          </select>
          <select value={gradeId} onChange={(e) => setGradeId(e.target.value)} className="h-11 rounded-lg border border-border bg-white px-3 text-sm">
            {grades.map((g) => <option key={g.id} value={g.id}>{g.label_en}</option>)}
          </select>
          <input
            required
            placeholder="English name (e.g. Physics)"
            value={subjectNameEn}
            onChange={(e) => {
              setSubjectNameEn(e.target.value);
              setSubjectSlug(slugify(e.target.value));
            }}
            className="h-11 rounded-lg border border-border px-3 text-sm"
          />
          <input
            placeholder="Nepali name (optional)"
            value={subjectNameNe}
            onChange={(e) => setSubjectNameNe(e.target.value)}
            className="h-11 rounded-lg border border-border px-3 text-sm"
          />
          <button
            type="submit"
            disabled={busy}
            className="h-11 rounded-lg bg-science px-4 text-sm font-bold text-white hover:bg-science-dark disabled:opacity-50"
          >
            Add Subject
          </button>
        </form>

        <div className="mt-6 overflow-x-auto">
          <table className="min-w-full divide-y divide-border text-left text-sm">
            <thead className="bg-page-bg text-xs font-bold uppercase text-muted">
              <tr>
                <th className="px-3 py-2.5">Subject</th>
                <th className="px-3 py-2.5">Stream / Grade</th>
                <th className="px-3 py-2.5">Status</th>
                <th className="px-3 py-2.5 text-right">Action</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-border">
              {subjects.map((subject) => {
                const stream = streams.find((s) => s.id === subject.stream_id);
                const grade = grades.find((g) => g.id === subject.grade_id);
                return (
                  <tr key={subject.id}>
                    <td className="px-3 py-2.5 font-semibold text-brand-dark">
                      {subject.name_en}
                      {subject.name_ne && <span className="ml-2 text-xs text-muted">({subject.name_ne})</span>}
                    </td>
                    <td className="px-3 py-2.5 text-xs text-muted">
                      {stream?.name_en} · {grade?.label_en}
                    </td>
                    <td className="px-3 py-2.5 text-xs">
                      <span className={`rounded-full px-2 py-0.5 font-bold ${subject.is_active ? "bg-management-bg text-management-dark" : "bg-slate-100 text-muted"}`}>
                        {subject.is_active ? "Active" : "Inactive"}
                      </span>
                    </td>
                    <td className="px-3 py-2.5 text-right">
                      <button
                        type="button"
                        disabled={busy}
                        onClick={() => toggleSubject(subject)}
                        className="rounded border border-border px-2.5 py-1 text-xs font-semibold hover:bg-page-bg"
                      >
                        {subject.is_active ? "Deactivate" : "Activate"}
                      </button>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      </section>

      <section className="rounded-2xl border border-border bg-white p-6">
        <div className="flex flex-wrap items-center justify-between gap-3">
          <h2 className="text-lg font-bold text-brand-dark">Manage Chapters by Subject</h2>
          <select
            value={selectedSubjectId}
            onChange={(e) => {
              setSelectedSubjectId(e.target.value);
              setChapterUnitId("");
            }}
            className="h-10 rounded-lg border border-border bg-white px-3 text-sm font-semibold"
          >
            {subjects.map((subject) => {
              const stream = streams.find((s) => s.id === subject.stream_id);
              const grade = grades.find((g) => g.id === subject.grade_id);
              return (
                <option key={subject.id} value={subject.id}>
                  {stream?.name_en} · {grade?.label_en} · {subject.name_en}
                </option>
              );
            })}
          </select>
        </div>

        <form onSubmit={handleCreateChapter} className="mt-4 grid gap-3 sm:grid-cols-2 lg:grid-cols-5">
          <input
            type="number"
            min={1}
            placeholder="No. (e.g. 1)"
            value={chapterNumber}
            onChange={(e) => setChapterNumber(e.target.value)}
            className="h-11 rounded-lg border border-border px-3 text-sm"
          />
          <input
            required
            placeholder="English chapter title"
            value={chapterTitleEn}
            onChange={(e) => {
              setChapterTitleEn(e.target.value);
              setChapterSlug(slugify(e.target.value));
            }}
            className="h-11 rounded-lg border border-border px-3 text-sm"
          />
          <input
            placeholder="Nepali title (optional)"
            value={chapterTitleNe}
            onChange={(e) => setChapterTitleNe(e.target.value)}
            className="h-11 rounded-lg border border-border px-3 text-sm"
          />
          <select
            value={chapterUnitId}
            onChange={(e) => setChapterUnitId(e.target.value)}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm"
          >
            <option value="">No unit assigned</option>
            {visibleUnits.map((u) => (
              <option key={u.id} value={u.id}>
                {u.unit_number ? `Unit ${u.unit_number}: ` : ""}{u.title_en}
              </option>
            ))}
          </select>
          <button
            type="submit"
            disabled={busy || !selectedSubjectId}
            className="h-11 rounded-lg bg-science px-4 text-sm font-bold text-white hover:bg-science-dark disabled:opacity-50"
          >
            Add Chapter
          </button>
        </form>

        {visibleChapters.length === 0 ? (
          <p className="mt-5 text-sm text-muted">No chapters recorded for this subject yet.</p>
        ) : (
          <>
            <div className="mt-4 flex flex-wrap gap-2">
              <button
                type="button"
                onClick={() => verifyAllChapters("verified")}
                disabled={busy}
                className="rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-bold text-white hover:bg-emerald-700 disabled:opacity-50"
              >
                Verify All Chapters
              </button>
              <button
                type="button"
                onClick={() => verifyAllChapters("pending_verification")}
                disabled={busy}
                className="rounded-lg bg-amber-600 px-3 py-1.5 text-xs font-bold text-white hover:bg-amber-700 disabled:opacity-50"
              >
                Mark All Pending
              </button>
            </div>
            <ul className="mt-5 divide-y divide-border">
            {visibleChapters.map((chapter) => (
              <li key={chapter.id} className="flex items-center justify-between gap-3 py-3 text-sm">
                <div>
                  <span className="font-semibold text-brand-dark">
                    {chapter.chapter_number ? `Ch. ${chapter.chapter_number}: ` : ""}{chapter.title_en}
                  </span>
                  <span className="ml-2 text-xs text-muted">({chapter.verification_status})</span>
                </div>
                <div className="flex items-center gap-2">
                  <select
                    value={chapter.verification_status}
                    onChange={(event) =>
                      verifyChapter(chapter, event.target.value as ChapterRow["verification_status"])
                    }
                    disabled={busy}
                    className="h-9 rounded-lg border border-border bg-white px-2.5 text-xs font-semibold text-brand-dark disabled:opacity-50"
                  >
                    <option value="legacy_unverified">Unverified</option>
                    <option value="pending_verification">Pending</option>
                    <option value="verified">Verified</option>
                  </select>
                  <button
                    type="button"
                    disabled={busy}
                    onClick={() => toggleChapter(chapter)}
                    className="rounded border border-border px-2.5 py-1 text-xs font-semibold hover:bg-page-bg"
                  >
                    {chapter.is_active ? "Deactivate" : "Activate"}
                  </button>
                </div>
              </li>
            ))}
          </ul>
          </>
        )}
      </section>
    </div>
  );
}
