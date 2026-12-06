-- ============================================================================
-- ROLLBACK (safety net) for 20261206000000_guest_companions_headcount_mode.sql
--
-- NOT A MIGRATION: it lives outside supabase/migrations on purpose so that
-- `supabase db push` can never pick it up. Run it by hand, and only on the
-- director's explicit decision.
--
-- Drops the two triggers and their functions, restores the previous demo clone
-- (body of 20261118000200) and drops the two columns. DATA LOSS: the
-- companions typed by users and the per-event headcount mode are lost; every
-- event keeps its current guest_count (the last effective value) as a manual
-- number. Apply the client rollback (an app version without Spec 036) first,
-- or the app will select columns that no longer exist.
-- ============================================================================

begin;

drop trigger if exists event_guests_sync_headcount on public.event_guests;
drop trigger if exists events_apply_headcount_mode on public.events;
drop function if exists public.event_guests_sync_headcount();
drop function if exists public.events_apply_headcount_mode();
drop function if exists public.event_derived_headcount(uuid);

-- Previous demo clone (20261118000200), which does not know the new columns.
create or replace function public._seed_demo_into(v_group uuid, v_template uuid, v_locale public.profile_locale)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  -- ── Suppliers (custom categories + their order-channel settings) ──────────
  insert into public.supplier_categories (id, group_id, code, is_system, name, is_demo)
  select public._demo_clone_id(v_group, sc.id), v_group, sc.code, false, sc.name, true
  from public.supplier_categories sc
  where sc.group_id = v_template;

  insert into public.group_supplier_settings
    (group_id, supplier_category_id, channel, channel_address, phone_address,
     email_address, supplier_name, is_default, is_demo)
  select v_group,
         public._demo_remap_sc(v_group, v_template, gss.supplier_category_id),
         gss.channel, gss.channel_address, gss.phone_address, gss.email_address,
         gss.supplier_name, gss.is_default, true
  from public.group_supplier_settings gss
  where gss.group_id = v_template;

  -- ── Catalog: ingredients, dishes (+ recipes), drinks ─────────────────────
  insert into public.ingredients
    (id, group_id, name, default_unit_id, default_supplier_category_id, prep_description,
     package_equiv_value, package_equiv_unit_id, is_system, original_locale, diet, gluten_free, is_demo)
  select public._demo_clone_id(v_group, i.id), v_group, i.name, i.default_unit_id,
         public._demo_remap_sc(v_group, v_template, i.default_supplier_category_id),
         i.prep_description, i.package_equiv_value, i.package_equiv_unit_id,
         false, i.original_locale, i.diet, i.gluten_free, true
  from public.ingredients i
  where i.group_id = v_template and i.deleted_at is null;

  insert into public.dishes
    (id, group_id, name, category, base_servings, description, preparation, acquisition_mode,
     supplier_category_id, original_locale, diet, gluten_free, is_demo)
  select public._demo_clone_id(v_group, d.id), v_group, d.name, d.category, d.base_servings,
         d.description, d.preparation, d.acquisition_mode,
         public._demo_remap_sc(v_group, v_template, d.supplier_category_id),
         d.original_locale, d.diet, d.gluten_free, true
  from public.dishes d
  where d.group_id = v_template and d.deleted_at is null;

  insert into public.dish_ingredients
    (dish_id, ingredient_id, quantity, unit_id, prep_note, sort_order, is_demo)
  select public._demo_clone_id(v_group, di.dish_id),
         public._demo_clone_id(v_group, di.ingredient_id),
         di.quantity, di.unit_id, di.prep_note, di.sort_order, true
  from public.dish_ingredients di
  join public.dishes d on d.id = di.dish_id
  where d.group_id = v_template and d.deleted_at is null;

  insert into public.drinks
    (id, group_id, name, supplier_category_id, denomination, original_locale, is_demo)
  select public._demo_clone_id(v_group, dr.id), v_group, dr.name,
         public._demo_remap_sc(v_group, v_template, dr.supplier_category_id),
         dr.denomination, dr.original_locale, true
  from public.drinks dr
  where dr.group_id = v_template;

  -- ── Events (localised title/location; future event date refreshed) ───────
  -- The dish / ingredient / drink NAME COPIES on the event lines are written in
  -- the account's language (_demo_line_name), so a new account is born translated.
  insert into public.events
    (id, group_id, title, type, format, event_date, event_time, location_name, address,
     latitude, longitude, guest_count, notes, invitation_text, demo_key, is_demo)
  select public._demo_clone_id(v_group, e.id), v_group,
         coalesce(i18.title, e.title), e.type, e.format,
         case when e.demo_key = 'summer' then current_date + 7 else e.event_date end,
         e.event_time, coalesce(i18.location_name, e.location_name),
         e.address, e.latitude, e.longitude, e.guest_count, e.notes, e.invitation_text,
         e.demo_key, true
  from public.events e
  left join public.demo_event_i18n i18
    on i18.demo_key = e.demo_key and i18.locale = v_locale
  where e.group_id = v_template and e.deleted_at is null;

  insert into public.event_dishes
    (id, event_id, source_dish_id, dish_name, category, servings, sort_order, is_extras,
     acquisition_mode, supplier_category_id, servings_per_unit, state, is_demo)
  select public._demo_clone_id(v_group, ed.id),
         public._demo_clone_id(v_group, ed.event_id),
         case when ed.source_dish_id is null then null
              else public._demo_clone_id(v_group, ed.source_dish_id) end,
         public._demo_line_name('dish', ed.source_dish_id, v_locale, ed.dish_name),
         ed.category, ed.servings, ed.sort_order, ed.is_extras,
         ed.acquisition_mode,
         public._demo_remap_sc(v_group, v_template, ed.supplier_category_id),
         ed.servings_per_unit, ed.state, true
  from public.event_dishes ed
  join public.events e on e.id = ed.event_id
  where e.group_id = v_template and e.deleted_at is null;

  insert into public.event_dish_ingredients
    (event_dish_id, ingredient_id, ingredient_name, quantity, unit_id, prep_note,
     supplier_category_id, sort_order, state, reference_servings, is_demo)
  select public._demo_clone_id(v_group, edi.event_dish_id),
         case when edi.ingredient_id is null then null
              else public._demo_clone_id(v_group, edi.ingredient_id) end,
         public._demo_line_name('ingredient', edi.ingredient_id, v_locale, edi.ingredient_name),
         edi.quantity, edi.unit_id, edi.prep_note,
         public._demo_remap_sc(v_group, v_template, edi.supplier_category_id),
         edi.sort_order, edi.state, edi.reference_servings, true
  from public.event_dish_ingredients edi
  join public.event_dishes ed on ed.id = edi.event_dish_id
  join public.events e on e.id = ed.event_id
  where e.group_id = v_template and e.deleted_at is null;

  insert into public.event_drinks
    (event_id, source_drink_id, drink_name, supplier_category_id, state, sort_order,
     quantity, denomination, is_demo)
  select public._demo_clone_id(v_group, edk.event_id),
         case when edk.source_drink_id is null then null
              else public._demo_clone_id(v_group, edk.source_drink_id) end,
         public._demo_line_name('drink', edk.source_drink_id, v_locale, edk.drink_name),
         public._demo_remap_sc(v_group, v_template, edk.supplier_category_id),
         edk.state, edk.sort_order, edk.quantity, edk.denomination, true
  from public.event_drinks edk
  join public.events e on e.id = edk.event_id
  where e.group_id = v_template and e.deleted_at is null;

  insert into public.event_guests
    (event_id, group_id, name, phone, email, state, invited_at,
     diet_vegetarian, diet_vegan, diet_gluten_free, is_demo)
  select public._demo_clone_id(v_group, g.event_id), v_group, g.name, g.phone, g.email,
         g.state, g.invited_at, g.diet_vegetarian, g.diet_vegan, g.diet_gluten_free, true
  from public.event_guests g
  join public.events e on e.id = g.event_id
  where e.group_id = v_template and e.deleted_at is null;

  -- ── Catalog name translations (so the clone shows in the phone language) ──
  insert into public.translations (entity_type, entity_id, locale, field, text)
  select t.entity_type, public._demo_clone_id(v_group, t.entity_id), t.locale, t.field, t.text
  from public.translations t
  where (t.entity_type = 'ingredient' and t.entity_id in (select id from public.ingredients where group_id = v_template and deleted_at is null))
     or (t.entity_type = 'dish'       and t.entity_id in (select id from public.dishes      where group_id = v_template and deleted_at is null))
     or (t.entity_type = 'drink'      and t.entity_id in (select id from public.drinks      where group_id = v_template));

  -- ── Media: reference the shared read-only demo blobs (demo/{mediaRowId}.jpg) ──
  -- Keyed by the template MEDIA ROW id (not entity id): some entities have a
  -- multi-photo carousel, so the blob must be unique per photo.
  insert into public.media
    (entity_type, entity_id, path, position, source_provider, source_author, source_url, source_ref, is_demo)
  select me.entity_type, public._demo_clone_id(v_group, me.entity_id),
         'demo/' || me.id::text || '.jpg', me.position,
         me.source_provider, me.source_author, me.source_url, me.source_ref, true
  from public.media me
  where (me.entity_type = 'ingredient' and me.entity_id in (select id from public.ingredients where group_id = v_template and deleted_at is null))
     or (me.entity_type = 'dish'       and me.entity_id in (select id from public.dishes      where group_id = v_template and deleted_at is null))
     or (me.entity_type = 'drink'      and me.entity_id in (select id from public.drinks      where group_id = v_template))
     or (me.entity_type = 'event'      and me.entity_id in (select id from public.events      where group_id = v_template and deleted_at is null));

end;
$$;

revoke all on function public._seed_demo_into(uuid, uuid, public.profile_locale) from public;

alter table public.event_guests drop column if exists companions;
alter table public.events drop column if exists headcount_mode;

commit;
