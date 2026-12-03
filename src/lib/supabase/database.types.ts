type Table<Row> = {
  Row: Row;
  Insert: Partial<Row>;
  Update: Partial<Row>;
  Relationships: [];
};

type Timestamped = {
  id: string;
  created_at: string;
  updated_at: string;
};

export type StreamRow = Timestamped & {
  name_en: string;
  name_ne: string | null;
  slug: string;
  description_en: string | null;
  description_ne: string | null;
  is_active: boolean;
  sort_order: number;
};

export type GradeRow = Timestamped & {
  number: number;
  label_en: string;
  label_ne: string | null;
  is_active: boolean;
  sort_order: number;
};

export type SubjectRow = Timestamped & {
  stream_id: string;
  grade_id: string;
  curriculum_edition_id: string | null;
  name_en: string;
  name_ne: string | null;
  slug: string;
  description_en: string | null;
  description_ne: string | null;
  is_active: boolean;
  sort_order: number;
};

export type ChapterRow = Timestamped & {
  subject_id: string;
  unit_id: string | null;
  source_id: string | null;
  verification_status: "legacy_unverified" | "pending_verification" | "verified";
  title_en: string;
  title_ne: string | null;
  slug: string;
  chapter_number: number | null;
  description_en: string | null;
  description_ne: string | null;
  is_active: boolean;
  sort_order: number;
};

export type UnitRow = Timestamped & {
  subject_id: string;
  title_en: string;
  title_ne: string | null;
  slug: string;
  unit_number: number | null;
  source_id: string | null;
  verification_status: "pending_verification" | "verified";
  is_active: boolean;
  sort_order: number;
};

export type CurriculumEditionRow = Timestamped & {
  code: string;
  name_en: string;
  name_ne: string | null;
  status: "draft" | "current" | "superseded";
  effective_from: string | null;
  effective_to: string | null;
};

export type CurriculumSourceRow = Timestamped & {
  curriculum_edition_id: string | null;
  subject_id: string | null;
  source_name: string;
  source_url: string;
  verification_status: "pending_verification" | "verified" | "unavailable";
  checked_at: string | null;
  notes: string | null;
};

export type CurriculumReviewItemRow = {
  id: string;
  subject_id: string;
  curriculum_edition_id: string | null;
  source_id: string | null;
  candidate_type: "unit_candidate" | "chapter_candidate" | "topic_group_candidate";
  candidate_number: number;
  candidate_unit_title: string | null;
  title_en: string;
  verification_status: "pending_verification" | "verified" | "rejected";
  verification_note: string;
  created_at: string;
};

export type PublicCurriculumCandidateRow = Pick<
  CurriculumReviewItemRow,
  "subject_id" | "candidate_type" | "candidate_number" | "candidate_unit_title" | "title_en"
>;

export type ResourceRow = Timestamped & {
  title: string;
  slug: string;
  description: string | null;
  language: "en" | "ne";
  resource_type: "notes" | "past_paper" | "model_question" | "practice" | "reference";
  format: "web" | "pdf";
  stream_id: string | null;
  grade_id: string | null;
  subject_id: string | null;
  chapter_id: string | null;
  content: string | null;
  storage_path: string | null;
  external_url: string | null;
  file_size_bytes: number | null;
  exam_year: number | null;
  source_name: string | null;
  source_url: string | null;
  rights_status: "original" | "permission_confirmed" | "public_domain" | "external_link" | "needs_review";
  status: "draft" | "published" | "archived";
  published_at: string | null;
};

export type IssueReportRow = {
  id: string;
  resource_id: string | null;
  resource_url: string | null;
  issue_type: "broken_file" | "incorrect_label" | "unreadable_file" | "content_concern" | "other";
  details: string | null;
  status: "new" | "reviewing" | "resolved" | "dismissed";
  created_at: string;
};

export type AdminProfileRow = {
  user_id: string;
  role: "admin";
  created_at: string;
};

export type SearchResourcesResult = {
  id: string;
  title: string;
  slug: string;
  description: string | null;
  content: string | null;
  language: "en" | "ne";
  resource_type: string;
  format: string;
  stream_id: string | null;
  grade_id: string | null;
  subject_id: string | null;
  chapter_id: string | null;
  rank: number;
};

export type Database = {
  public: {
    Tables: {
      streams: Table<StreamRow>;
      grades: Table<GradeRow>;
      subjects: Table<SubjectRow>;
      chapters: Table<ChapterRow>;
      curriculum_editions: Table<CurriculumEditionRow>;
      curriculum_sources: Table<CurriculumSourceRow>;
      units: Table<UnitRow>;
      curriculum_review_items: Table<CurriculumReviewItemRow>;
      resources: Table<ResourceRow>;
      issue_reports: Table<IssueReportRow>;
      admin_profiles: Table<AdminProfileRow>;
    };
    Views: Record<string, never>;
    Functions: {
      search_resources: {
        Args: { search_query: string; max_results?: number; min_rank?: number };
        Returns: SearchResourcesResult[];
      };
    };
    Enums: Record<string, never>;
    CompositeTypes: Record<string, never>;
  };
};
