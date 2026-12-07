# Entertain — Specification 036 — Guest companions, derived headcount and release hygiene

> **Origin:** Feedback triage of 06/12/2026 (report "Entertain - Report preparació
> 1.0.35"). Suggestions extracted since 15/11/2026: of 10 rows, 4 were already
> solved in 1.0.32 (Spec 034), 4 are bot noise ("Great app!"), and 2 are new
> (S#9, S#10), both about guests. Plus two open backlog items (CI, manual
> single-source) and one data-model gap found during the triage (platform of a
> suggestion).
>
> **Target release:** 1.0.35 on Android (versionCode 51) and iOS (App Store).
>
> **Source traceability:** suggestion number from the 06/12/2026 report (S#),
> backlog section (BL §), or triage finding (TRI).

## Goal

A small, coherent release that closes the only real user feedback (guests and
headcount), gives the project a real CI gate, and leaves the documentation with a
single source. After this release, development pauses and effort goes to user
acquisition until there is external feedback (director decision, 06/12/2026).

## Out of scope (explicitly)

- **Premium / billing.** AI usage data (100 calls in 4 months, 73 % from one group)
  does not justify it. Revisit with more months of data.
- **RSVP web** (parked until Supabase Pro + own domain), **collaborative shopping
  list** (Phase 2), **typography change** (single opinion), **drink attributes**
  (parked). Unchanged.
- **New surfaces.** Everything here extends existing screens.

---

## Block A — Guest companions and derived headcount (S#9, S#10)

Today an event has a manual `guest_count` (number of diners), used for serving
suggestions, servings-per-person totals, the over-capacity warning, the AI menu
wizard and the summary PDF. The guest list (Spec 023/029) is independent of it.

Users invite people they contact directly, who may bring others the host has no
contact for (a partner, children). And once the list is managed in the app, typing
the headcount again by hand is redundant.

### A1 — Companions per guest (S#10)
- Each guest gets a **number of companions** (0 by default, integer ≥ 0, no upper
  limit beyond the UI stepper's).
- Editable in the guest sheet with the existing stepper widget, labelled e.g.
  "Acompanyants" / "Acompañantes" / "Companions".
- Shown in the guest list next to the name as **"+N"** only when N > 0.
- Counters in the Guests tab show **people**, not rows, wherever they talk about
  attendance (e.g. "Confirmed · 3 guests · 5 people" — exact wording to the
  design system, i18n ca/es/en). State logic is unchanged: companions follow
  their guest's state.
- Summary PDF: guests section shows "+N" and its totals count companions.
- The invitation text is unchanged (it is addressed to the guest).
- Duplicating an event (Spec 034 D1) copies companions with the guests.
- Demo dataset: no change required (companions default to 0); the clone in
  `seed_demo` must copy the column so future demo data can use it.

### A2 — Headcount from confirmed guests (S#9)
- The event gets a **headcount mode** with two values:
  - **Manual** (default, today's behaviour): the user types the number.
  - **From confirmed guests**: the headcount = Σ over **confirmed** guests of
    (1 + companions). It updates automatically when the guest list changes.
- The choice lives where the headcount is edited today (event form / Event tab):
  a clear toggle or segmented control next to the number. In "from confirmed
  guests" mode the number is shown read-only with a short hint explaining where it
  comes from.
- **The host is not counted automatically.** Decision: the host adds themselves to
  the guest list if they want to be counted. Reason: no model of "host" exists,
  and the explicit list keeps the number honest. A one-line hint in the UI says so.
- **Every consumer of the headcount uses the effective value**, whichever the
  mode: serving suggestions when adding a dish, servings-per-person totals, the AI
  menu wizard prompt, the summary PDF, the event list subtitle ("Dinner · 8
  guests"). The over-capacity warning only makes sense in manual mode; hide it in
  derived mode.
- **Existing dish servings are not rewritten** when the derived headcount changes.
  Keep whatever the app does today when the manual number is edited (CC: confirm
  the current behaviour and preserve it; if today it does rescale, keep that).
- Existing events stay in manual mode. No data migration of values.

### A3 — Data model
- `event_guests`: new column for companions (integer, not null, default 0,
  check ≥ 0).
- `events`: new column for the headcount mode (two values, default manual).
- How the effective headcount is computed and stored (derived on read vs. kept in
  `guest_count` and recomputed on change) is CC's technical decision; requirement:
  a single source of truth, no divergence between screens, PDF and AI prompt, and
  correct behaviour after offline edits / concurrent devices on the same group.
- Additive migration only. Update `seed_demo`, the account-deletion functions if
  they enumerate columns, the data model document (bump version), and any
  guardian tests that list columns.

## Block B — Platform on suggestions (TRI)

Today a suggestion stores text and app version, but not the platform, and it
cannot be inferred. With two platforms live, triage needs it.

- `suggestions`: new nullable column for the platform (`android` / `ios`);
  existing rows stay null.
- The client fills it on insert. No UI change.
- The next suggestions extraction reports it.

## Block C — CI (BL §9, priority)

There is no CI today; the gate is the local suite.

- A GitHub Actions workflow that runs on every pull request to `main` and on
  push to `main`: `flutter pub get`, `flutter analyze` (must be clean),
  `flutter test` (full suite, including the versionCode guardian).
- Flutter pinned to the same version as Codemagic and the local machine (3.44.6).
- Reasonable runtime: cache pub dependencies.
- No secrets needed for analyze/test; if a test needs one, fix the test, do not
  add secrets to CI.
- Branch protection on `main` requiring the check: CC configures it if the
  token allows; otherwise the report gives the director the exact clicks.
- iOS builds stay on Codemagic (manual trigger). Android AAB builds stay local.
- Update CLAUDE.md and `docs/build-and-release.md`: the gate is now CI + device
  validation.

## Block D — Single-source manual (BL §6)

The web manual (`docs/manual/index.md`, GitHub Pages) is the **Support URL of the
App Store listing**, so it cannot be retired. Today it is hand-maintained English
Markdown, separate from the authoritative content in `tools/docgen/`.

- Generate the web manual from the same `tools/docgen/` content, so one command
  regenerates the PDFs and the web pages.
- Publish **en** (at the current URL, which must keep working), plus **ca** and
  **es** pages linked from each other.
- Keep the **contact line** (email) on every page: Apple requires the support page
  to offer a way to contact the developer.
- Update `tools/docgen/README.md`.

## Block E — Housekeeping

- Verify the backlog entry 🔄 "Preomplir la cerca d'stock (local + anglès)": if
  it is already done, mark it ✅ with the version; if not, report what is
  missing (do not implement it in this release unless it is trivial).
- Backlog: mark S#9/S#10 and the platform gap as incorporated into Spec 036.

---

## Release

- Version **1.0.35**, Android versionCode **51**. iOS build number from Codemagic.
- Store release notes (EN/CA/ES), short and user-facing, mainly about companions
  and the automatic headcount.
- Validation by the director: Android in Closed Testing, iOS in TestFlight.
  Checks: add companions, see "+N" and people totals; switch an event to
  "from confirmed guests" and see the number follow the list; add a dish and see
  the suggested servings use the effective headcount; PDF totals; send a
  suggestion (CC verifies the platform column afterwards).
- Then: promote Android to production; submit iOS for review (reuse the App
  Review notes; no new screen recording unless Apple asks).

## Decisions

Recorded during implementation and device validation (December 2026).

- **D1 — Buffet / other servings (director, 07/12/2026: option A).** When a dish
  is added to an event, the proposed servings follow Spec 008 §2.10, unchanged:
  a **seated** event proposes the **effective headcount** (manual or derived from
  confirmed guests); a **buffet or other** event proposes the **dish's own base
  servings**. A2's "serving suggestions when adding a dish" therefore applies to
  seated events. So the buffet number never looks unexplained, the servings
  sheet shows a help line when the event is not seated ("Buffet or other format:
  the dish's own servings are proposed. Adjust them if needed.", ca/es/en).
  Rejected: B (buffet also proposes the headcount — over-sizes shopping when
  there are many dishes) and C (a buffet-specific formula — a new rule that
  would need its own specification).
- **D2 — The proposal reads the event from the server.** Found in iOS validation
  of 1.0.35+51: the add-dish flow used the client's cached copy of the event,
  which could predate the last recount or a buffet → seated change, and fell
  back silently to the dish's base servings. The servings step now reads the
  event from the server at that moment (the cached copy is only an offline
  fallback). Shipped in 1.0.35+52.
- **D3 — Headcount stored, not derived on read (CC, technical, §A3).** The
  effective headcount lives in `events.guest_count`, kept by database triggers
  in `from_guests` mode, so every consumer (screens, PDF, `menu-wizard`) reads
  one value. Duplicating an event keeps its headcount mode; in `from_guests` the
  copy starts from its (all pending) guest list.
- **D4 — Dishes already on the menu are not resized (director, 07/12/2026).**
  When the headcount changes (manual edit, or a recount in `from_guests`
  mode), the servings of dishes already on the menu stay as they are: Spec 036
  only changes the proposal for dishes added afterwards. Context: iOS
  validation of 1.0.35 (build 6) flagged demo dishes at 10 servings in a
  9-person event; they were the demo's seeded dishes, not a fault in the
  add-dish proposal. **Next version (outside this spec): option C** — a notice
  on the Menu tab ("Headcount changed from X to Y — Adjust servings") with a
  button that applies the rule to every dish on the menu (seated: effective
  headcount; buffet / other: left untouched). It will get its own
  specification.

## Acceptance criteria

1. Companions editable per guest; "+N" and people totals correct in the list and
   the PDF; duplicated events keep them.
2. Headcount mode per event; derived value correct and live; all consumers use the
   effective value; manual mode identical to today; host not auto-counted.
3. Suggestions store the platform.
4. CI runs on every PR and blocks a red merge; documentation updated.
5. Web manual generated from `docgen` in en/ca/es; current URL and contact line
   intact.
6. Migrations additive, explained in words before `db push`; data model doc
   updated; `flutter analyze` clean and full suite green; new tests cover the
   derived headcount (including companions and non-confirmed guests) and the
   companions copy on duplicate.
