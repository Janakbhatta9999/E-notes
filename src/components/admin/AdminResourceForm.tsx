"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState, type FormEvent } from "react";
import type {
  ChapterRow,
  GradeRow,
  ResourceRow,
  StreamRow,
  SubjectRow,
} from "@/lib/supabase/database.types";
import { slugify } from "@/lib/validation/resource";

type AdminResourceFormProps = {
  streams: StreamRow[];
  grades: GradeRow[];
  subjects: SubjectRow[];
  chapters: ChapterRow[];
  initialResource?: ResourceRow;
};

export function AdminResourceForm({
  streams,
  grades,
  subjects,
  chapters,
  initialResource,
}: AdminResourceFormProps) {
  const router = useRouter();
  const isEditing = Boolean(initialResource);

  const [title, setTitle] = useState(initialResource?.title ?? "");
  const [slug, setSlug] = useState(initialResource?.slug ?? "");
  const [slugTouched, setSlugTouched] = useState(Boolean(initialResource));
  const [description, setDescription] = useState(initialResource?.description ?? "");
  const [language, setLanguage] = useState<ResourceRow["language"]>(initialResource?.language ?? "en");
  const [resourceType, setResourceType] = useState<ResourceRow["resource_type"]>(
    initialResource?.resource_type ?? "notes",
  );
  const [format, setFormat] = useState<ResourceRow["format"]>(initialResource?.format ?? "web");
  const [streamId, setStreamId] = useState(initialResource?.stream_id ?? "");
  const [gradeId, setGradeId] = useState(initialResource?.grade_id ?? "");
  const [subjectId, setSubjectId] = useState(initialResource?.subject_id ?? "");
  const [chapterId, setChapterId] = useState(initialResource?.chapter_id ?? "");
  const [content, setContent] = useState(initialResource?.content ?? "");
  const [pdfMode, setPdfMode] = useState<"upload" | "external">(
    initialResource?.external_url ? "external" : "upload",
  );
  const [storagePath, setStoragePath] = useState(initialResource?.storage_path ?? "");
  const [fileSizeBytes, setFileSizeBytes] = useState<number | null>(initialResource?.file_size_bytes ?? null);
  const [externalUrl, setExternalUrl] = useState(initialResource?.external_url ?? "");
  const [examYear, setExamYear] = useState(initialResource?.exam_year ? String(initialResource.exam_year) : "");
  const [sourceName, setSourceName] = useState(initialResource?.source_name ?? "");
  const [sourceUrl, setSourceUrl] = useState(initialResource?.source_url ?? "");
  const [rightsStatus, setRightsStatus] = useState<ResourceRow["rights_status"]>(
    initialResource?.rights_status ?? "needs_review",
  );
  const [status, setStatus] = useState<ResourceRow["status"]>(initialResource?.status ?? "draft");
  const [showPreview, setShowPreview] = useState(false);

  const [uploading, setUploading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);

  const filteredSubjects = useMemo(
    () => subjects.filter((s) => (!streamId || s.stream_id === streamId) && (!gradeId || s.grade_id === gradeId)),
    [subjects, streamId, gradeId],
  );

  const filteredChapters = useMemo(
    () => chapters.filter((c) => !subjectId || c.subject_id === subjectId),
    [chapters, subjectId],
  );

  function handleTitleChange(nextTitle: string) {
    setTitle(nextTitle);
    if (!slugTouched) {
      setSlug(slugify(nextTitle));
    }
  }

  async function handlePdfUpload(file: File | undefined) {
    if (!file) return;
    setUploading(true);
    setError(null);
    setNotice(null);

    try {
      const selectedGrade = grades.find((g) => g.id === gradeId);
      const selectedStream = streams.find((s) => s.id === streamId);
      const selectedSubject = subjects.find((s) => s.id === subjectId);
      const folder = [
        selectedGrade ? `grade-${selectedGrade.number}` : null,
        selectedStream?.slug ?? null,
        selectedSubject?.slug ?? null,
      ].filter(Boolean).join("-") || "general";

      const formData = new FormData();
      formData.append("file", file);
      formData.append("folder", folder);

      const response = await fetch("/api/admin/upload", {
        method: "POST",
        body: formData,
      });

      const data = (await response.json().catch(() => null)) as {
        error?: string;
        storagePath?: string;
        fileSizeBytes?: number;
      } | null;

      if (!response.ok || !data?.storagePath) {
        setError(data?.error || "PDF upload failed.");
        return;
      }

      setStoragePath(data.storagePath);
      setFileSizeBytes(data.fileSizeBytes ?? null);
      setExternalUrl("");
      setNotice("PDF uploaded to private draft storage. Use Preview PDF to verify before publishing.");
    } catch {
      setError("Network error during PDF upload.");
    } finally {
      setUploading(false);
    }
  }

  async function handleSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (saving || uploading) return;

    setSaving(true);
    setError(null);
    setNotice(null);

    try {
      const endpoint = isEditing
        ? `/api/admin/resources/${initialResource!.id}`
        : "/api/admin/resources";
      const method = isEditing ? "PATCH" : "POST";

      const response = await fetch(endpoint, {
        method,
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          title,
          slug,
          description,
          language,
          resource_type: resourceType,
          format,
          stream_id: streamId || null,
          grade_id: gradeId || null,
          subject_id: subjectId || null,
          chapter_id: chapterId || null,
          content: format === "web" ? content : null,
          storage_path: format === "pdf" && pdfMode === "upload" ? storagePath : null,
          external_url: format === "pdf" && pdfMode === "external" ? externalUrl : null,
          file_size_bytes: format === "pdf" && pdfMode === "upload" ? fileSizeBytes : null,
          exam_year: examYear ? Number(examYear) : null,
          source_name: sourceName,
          source_url: sourceUrl,
          rights_status: rightsStatus,
          status,
        }),
      });

      const data = (await response.json().catch(() => null)) as { error?: string; id?: string } | null;
      if (!response.ok) {
        setError(data?.error || "Could not save resource.");
        return;
      }

      router.push("/admin/resources");
      router.refresh();
    } catch {
      setError("Network error while saving resource.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <form onSubmit={handleSubmit} className="space-y-6 rounded-2xl border border-border bg-white p-6 sm:p-8">
      <div className="grid gap-5 sm:grid-cols-2">
        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark sm:col-span-2">
          Title *
          <input
            required
            maxLength={200}
            value={title}
            onChange={(event) => handleTitleChange(event.target.value)}
            placeholder="e.g. Kinematics Complete Notes — Grade 11"
            className="h-11 rounded-lg border border-border px-3 text-sm font-normal"
          />
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          URL Slug *
          <input
            required
            maxLength={100}
            value={slug}
            onChange={(event) => {
              setSlugTouched(true);
              setSlug(slugify(event.target.value));
            }}
            className="h-11 rounded-lg border border-border px-3 text-sm font-normal"
          />
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Resource Language *
          <select
            value={language}
            onChange={(event) => setLanguage(event.target.value as ResourceRow["language"])}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="en">English (en)</option>
            <option value="ne">Nepali (ne)</option>
          </select>
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark sm:col-span-2">
          Description
          <textarea
            rows={2}
            maxLength={600}
            value={description}
            onChange={(event) => setDescription(event.target.value)}
            placeholder="Short summary shown on resource cards and search results"
            className="rounded-lg border border-border p-3 text-sm font-normal"
          />
        </label>
      </div>

      <div className="grid gap-5 border-t border-border pt-6 sm:grid-cols-2 lg:grid-cols-4">
        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Stream
          <select
            value={streamId}
            onChange={(event) => {
              setStreamId(event.target.value);
              setSubjectId("");
              setChapterId("");
            }}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="">General / All</option>
            {streams.map((s) => <option key={s.id} value={s.id}>{s.name_en}</option>)}
          </select>
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Grade
          <select
            value={gradeId}
            onChange={(event) => {
              setGradeId(event.target.value);
              setSubjectId("");
              setChapterId("");
            }}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="">General / All</option>
            {grades.map((g) => <option key={g.id} value={g.id}>{g.label_en}</option>)}
          </select>
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Subject
          <select
            value={subjectId}
            onChange={(event) => {
              setSubjectId(event.target.value);
              setChapterId("");
            }}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="">None / General</option>
            {filteredSubjects.map((s) => <option key={s.id} value={s.id}>{s.name_en}</option>)}
          </select>
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Chapter
          <select
            value={chapterId}
            onChange={(event) => setChapterId(event.target.value)}
            disabled={!subjectId}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal disabled:bg-page-bg"
          >
            <option value="">None / Whole Subject</option>
            {filteredChapters.map((c) => <option key={c.id} value={c.id}>{c.title_en}</option>)}
          </select>
        </label>
      </div>

      <div className="grid gap-5 border-t border-border pt-6 sm:grid-cols-3">
        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Resource Type *
          <select
            value={resourceType}
            onChange={(event) => setResourceType(event.target.value as ResourceRow["resource_type"])}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="notes">Notes</option>
            <option value="past_paper">Past paper</option>
            <option value="model_question">Model question</option>
            <option value="practice">Practice set</option>
            <option value="reference">Reference</option>
          </select>
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Format *
          <select
            value={format}
            onChange={(event) => setFormat(event.target.value as ResourceRow["format"])}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="web">Web note</option>
            <option value="pdf">PDF document</option>
          </select>
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Exam Year (if past paper)
          <input
            type="number"
            min={1950}
            max={2200}
            value={examYear}
            onChange={(event) => setExamYear(event.target.value)}
            placeholder="e.g. 2081"
            className="h-11 rounded-lg border border-border px-3 text-sm font-normal"
          />
        </label>
      </div>

      {format === "web" ? (
        <div className="border-t border-border pt-6">
          <div className="mb-2 flex items-center justify-between">
            <label htmlFor="web-note-content" className="text-sm font-semibold text-brand-dark">
              Web Note Content *
            </label>
            <button
              type="button"
              onClick={() => setShowPreview((prev) => !prev)}
              className="text-xs font-bold text-science hover:underline"
            >
              {showPreview ? "Back to editor" : "Preview note"}
            </button>
          </div>
          {showPreview ? (
            <article className="min-h-60 whitespace-pre-wrap break-words rounded-xl border border-border bg-page-bg p-5 text-sm leading-7">
              {content || "Nothing written yet."}
            </article>
          ) : (
            <textarea
              id="web-note-content"
              rows={12}
              value={content}
              onChange={(event) => setContent(event.target.value)}
              placeholder="Write structured study notes here..."
              className="w-full rounded-xl border border-border p-4 font-mono text-sm leading-6"
            />
          )}
        </div>
      ) : (
        <div className="space-y-4 border-t border-border pt-6">
          <div className="flex flex-wrap gap-3">
            <button
              type="button"
              onClick={() => setPdfMode("upload")}
              className={`rounded-lg px-3 py-2 text-xs font-bold ${
                pdfMode === "upload" ? "bg-science text-white" : "border border-border text-muted"
              }`}
            >
              Upload PDF file
            </button>
            <button
              type="button"
              onClick={() => setPdfMode("external")}
              className={`rounded-lg px-3 py-2 text-xs font-bold ${
                pdfMode === "external" ? "bg-science text-white" : "border border-border text-muted"
              }`}
            >
              Use approved external PDF URL
            </button>
          </div>

          {pdfMode === "upload" ? (
            <div className="rounded-xl border border-dashed border-border bg-page-bg p-5">
              <label className="block text-sm font-semibold text-brand-dark">
                Select PDF (max 20 MB)
                <input
                  type="file"
                  accept="application/pdf,.pdf"
                  disabled={uploading}
                  onChange={(event) => handlePdfUpload(event.target.files?.[0])}
                  className="mt-2 block w-full text-sm text-muted file:mr-4 file:rounded-lg file:border-0 file:bg-science file:px-4 file:py-2 file:text-xs file:font-bold file:text-white hover:file:bg-science-dark"
                />
              </label>
              {uploading && <p className="mt-2 text-xs font-semibold text-science">Uploading PDF to draft storage…</p>}
              {storagePath && (
                <div className="mt-3 flex flex-wrap items-center gap-3 text-xs">
                  <span className="font-mono text-brand-dark">{storagePath}</span>
                  <a
                    href={`/api/admin/storage/preview?path=${encodeURIComponent(storagePath)}`}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="rounded bg-white px-2.5 py-1 font-bold text-science underline"
                  >
                    Preview PDF ↗
                  </a>
                </div>
              )}
            </div>
          ) : (
            <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
              External PDF URL *
              <input
                type="url"
                value={externalUrl}
                onChange={(event) => setExternalUrl(event.target.value)}
                placeholder="https://..."
                className="h-11 rounded-lg border border-border px-3 text-sm font-normal"
              />
            </label>
          )}
        </div>
      )}

      <div className="grid gap-5 border-t border-border pt-6 sm:grid-cols-2 lg:grid-cols-4">
        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Source / Attribution
          <input
            maxLength={200}
            value={sourceName}
            onChange={(event) => setSourceName(event.target.value)}
            placeholder="e.g. Original eNotes / NEB"
            className="h-11 rounded-lg border border-border px-3 text-sm font-normal"
          />
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Source URL
          <input
            type="url"
            maxLength={500}
            value={sourceUrl}
            onChange={(event) => setSourceUrl(event.target.value)}
            placeholder="https://..."
            className="h-11 rounded-lg border border-border px-3 text-sm font-normal"
          />
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Rights Status *
          <select
            value={rightsStatus}
            onChange={(event) => setRightsStatus(event.target.value as ResourceRow["rights_status"])}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="needs_review">Needs review (cannot publish)</option>
            <option value="original">Original content</option>
            <option value="permission_confirmed">Permission confirmed</option>
            <option value="public_domain">Public domain</option>
            <option value="external_link">Approved external link</option>
          </select>
        </label>

        <label className="grid gap-1.5 text-sm font-semibold text-brand-dark">
          Publication Status *
          <select
            value={status}
            onChange={(event) => setStatus(event.target.value as ResourceRow["status"])}
            className="h-11 rounded-lg border border-border bg-white px-3 text-sm font-normal"
          >
            <option value="draft">Draft</option>
            <option value="published">Published</option>
            <option value="archived">Archived</option>
          </select>
        </label>
      </div>

      {notice && <p role="status" className="rounded-lg bg-emerald-50 p-3 text-sm text-emerald-800">{notice}</p>}
      {error && <p role="alert" className="rounded-lg bg-red-50 p-3 text-sm text-red-700">{error}</p>}

      <div className="flex flex-wrap items-center justify-between gap-4 border-t border-border pt-6">
        <Link href="/admin/resources" className="text-sm font-semibold text-muted hover:text-brand-dark">
          ← Cancel and return
        </Link>
        <div className="flex flex-wrap gap-3">
          {isEditing && initialResource?.status === "published" && (
            <Link
              href={`/${initialResource.language}/resources/${initialResource.slug}`}
              target="_blank"
              className="rounded-lg border border-border px-4 py-2.5 text-sm font-bold text-brand-dark hover:bg-page-bg"
            >
              View live page ↗
            </Link>
          )}
          <button
            type="submit"
            disabled={saving || uploading}
            className="rounded-lg bg-science px-6 py-2.5 text-sm font-bold text-white transition-colors hover:bg-science-dark disabled:opacity-50"
          >
            {saving ? "Saving…" : isEditing ? "Save changes" : "Create resource"}
          </button>
        </div>
      </div>
    </form>
  );
}
