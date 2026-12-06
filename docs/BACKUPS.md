# Supabase Backup Strategy

## Available options
- Supabase provides automated daily backups on paid plans (Pro/Team/Enterprise). Free tier has no automated backups.
- Point-in-time recovery (PITR) available on Pro+ plans.

## Recommended approach
1. Enable automated daily backups in Supabase dashboard (requires paid plan).
2. For free tier: use `pg_dump` via a scheduled GitHub Action or manual export.
3. Store backups in a separate storage bucket or external location.
4. Test restore procedure quarterly.

## Verification
- Backups are NOT assumed working. Verify by performing a test restore to a separate project.
- Document last verified restore date here: (pending)