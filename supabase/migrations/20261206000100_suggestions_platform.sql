-- ============================================================================
-- Spec 036 Block B — platform of a suggestion
--
-- Adds suggestions.platform ('android' | 'ios'), nullable. The client fills it
-- on insert; existing rows stay null (their platform cannot be recovered).
-- Structure only: no existing row is changed. The existing insert/select
-- policies and grants already cover the new column; no Edge Function touches
-- this table (no service_role grant needed).
--
-- Rollback: supabase/rollbacks/20261206000100_suggestions_platform_rollback.sql
-- ============================================================================

alter table public.suggestions
  add column platform text
  constraint suggestions_platform_check check (platform in ('android', 'ios'));
