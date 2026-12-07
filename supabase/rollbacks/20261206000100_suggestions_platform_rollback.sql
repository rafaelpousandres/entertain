-- ============================================================================
-- ROLLBACK (safety net) for 20261206000100_suggestions_platform.sql
--
-- NOT A MIGRATION: it lives outside supabase/migrations on purpose so that
-- `supabase db push` can never pick it up. Run it by hand, and only on the
-- director's explicit decision.
--
-- Drops suggestions.platform. DATA LOSS: the platform recorded on suggestions
-- sent since the forward migration. Apply the client rollback first (an app
-- version without Spec 036), or its inserts will name a missing column.
-- ============================================================================

alter table public.suggestions drop column if exists platform;
