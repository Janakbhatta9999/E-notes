-- Add full-text search support for resources
-- Run after initial schema migrations

-- Add tsvector column for full-text search
ALTER TABLE public.resources
ADD COLUMN IF NOT EXISTS search_vector tsvector
GENERATED ALWAYS AS (
  to_tsvector('english', coalesce(title, '') || ' ' || coalesce(description, '') || ' ' || coalesce(content, ''))
) STORED;

-- Add GIN index for fast full-text search
CREATE INDEX IF NOT EXISTS resources_search_vector_idx
ON public.resources USING GIN (search_vector);

-- Add function to search resources with ranking
CREATE OR REPLACE FUNCTION public.search_resources(
  search_query text,
  max_results integer DEFAULT 10,
  min_rank real DEFAULT 0.01
)
RETURNS TABLE (
  id uuid,
  title text,
  slug text,
  description text,
  content text,
  language text,
  resource_type text,
  format text,
  stream_id uuid,
  grade_id uuid,
  subject_id uuid,
  chapter_id uuid,
  rank real
)
LANGUAGE sql
STABLE
AS $$
  SELECT
    r.id,
    r.title,
    r.slug,
    r.description,
    r.content,
    r.language,
    r.resource_type,
    r.format,
    r.stream_id,
    r.grade_id,
    r.subject_id,
    r.chapter_id,
    ts_rank_cd(r.search_vector, plainto_tsquery('english', search_query), 32) AS rank
  FROM public.resources r
  WHERE r.status = 'published'
    AND r.format = 'web'
    AND r.content IS NOT NULL
    AND r.search_vector @@ plainto_tsquery('english', search_query)
    AND ts_rank_cd(r.search_vector, plainto_tsquery('english', search_query), 32) >= min_rank
  ORDER BY rank DESC
  LIMIT max_results;
$$;

-- Grant execute permission to anon and authenticated roles
GRANT EXECUTE ON FUNCTION public.search_resources(text, integer, real) TO anon, authenticated;