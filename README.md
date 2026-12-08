# eNotes Nepal

Mobile-friendly, bilingual study resource website for NEB Grade 11 and 12.

- Product requirements: [`docs/eNotes_Nepal_PRD.md`](./docs/eNotes_Nepal_PRD.md)
- Technical plan: [`docs/eNotes_Nepal_TADP.md`](./docs/eNotes_Nepal_TADP.md)

## Run locally

```powershell
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000).

## Connect Supabase

1. Create a Supabase project.
2. In the Supabase SQL Editor, run the migration files in `supabase/migrations` in filename order.
   They create the academic and curriculum tables, read-only public Row Level Security policies, the published-resources storage bucket, and initial Science, Management, Grade 11, and Grade 12 records.
3. Copy `.env.example` to `.env.local` and set `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` from the Supabase project settings. Legacy anon keys are also accepted, but new projects should use a publishable key.
4. Restart the Next.js development server.

The public app uses only the Supabase publishable key, with RLS enabled. Never use a secret key in public code or commit `.env.local`. Supplied topics remain pending review and are not published as verified units or chapters. A later migration exposes only candidate headings and unit labels to the public pages, clearly marked as unverified; detailed review notes remain private. See the [curriculum seed-data report](./docs/curriculum-seed-report.md) for counts, source limitations, and a query to report the live database state.

Migration `20261201140000_add_grade11_physics_sample_note.sql` publishes one original, English Grade 11 Physics note linked to the verified “Physical Quantities” chapter. It is not CDC-authored text; its SI reference and curriculum alignment are identified in the resource.

Migration `20261201160000_add_grade12_physics_past_paper.sql` adds one attributed external link to a third-party hosted Grade 12 Physics paper labelled 2080 (2023). The source describes it as an NEB general-stream paper, but eNotes Nepal has not independently verified it as an official NEB upload and does not host the PDF.

Migration `20261201180000_verify_management_curriculum.sql` adds CDC-verified units and scope-and-sequence chapter headings for Grade 11-12 Accountancy, Economics, and Business Mathematics. Accountancy and Economics headings are English translations of the official Nepali curriculum; the migration has not been applied to the live Supabase database.

If Supabase is not configured, public pages show a setup notice instead of silently substituting sample data. Database query failures are surfaced through the app error state.

## Authentication

Visit `/en/auth` or `/ne/auth` to create an account or sign in with email and password, Google, or a phone number. The app uses the Supabase publishable key and keeps learning pages public.

In Supabase Authentication > Providers, enable Email and Google and configure Google's client ID and secret. In Google Cloud, add the Supabase callback URL shown in the Google provider settings (typically `https://<project-ref>.supabase.co/auth/v1/callback`) as an authorized redirect URI. In Supabase Authentication > URL Configuration, allow both app callback URLs for each origin you use (for local development, `http://localhost:3000/en/auth`, `http://localhost:3000/ne/auth`, and the same paths on `http://127.0.0.1:3000`; add the corresponding paths for your deployed domain). Email confirmation behavior is controlled by the Supabase project's Email provider settings.

For phone sign-in, enable the Phone provider in Supabase Authentication and configure an SMS provider there. The app uses six-digit SMS codes and accepts international numbers or Nepali mobile numbers with the +977 prefix inferred. Phone sign-in can create a student account. Keep SMS credentials in Supabase and review the project's Auth rate limits before enabling delivery. See the [Supabase phone sign-in guide](https://supabase.com/docs/guides/auth/phone-login) for provider setup and fixed test codes.

## Configure the AI Study Assistant

Set `EXPLABS_API_KEY` in `.env.local` to enable the bilingual AI Study Assistant. The key is used only by the server-side chat route and must never be exposed in client code. Chat messages and relevant excerpts from published web-based notes are sent to Experiential Labs to generate answers, with source links shown in the chat. PDF contents are not searchable yet. If the key is missing, chat requests return a configuration error.

## Admin workflow

1. Apply all migrations in `supabase/migrations` including `20261201100000_issue_reports.sql` and `20261201120000_admin_workflow.sql`.
2. Create or select an email/password user in Supabase **Authentication > Users**, then insert their `user_id` into `public.admin_profiles` via the SQL Editor:
   ```sql
   insert into public.admin_profiles (user_id, role)
   values ('<auth-user-uuid>', 'admin');
   ```
3. Optionally set `SUPABASE_SECRET_KEY` (server-only) in `.env.local`.
4. Sign in at `/admin/login` to manage resources, upload/preview PDFs, manage subjects/chapters, and review issue reports.

## Checks

```powershell
npm run lint
npm run build
```
