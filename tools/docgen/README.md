# tools/docgen — Entertain user documentation (PDF)

Single generator for **all** of Entertain's user documentation. One run
produces **4 documents × 3 languages = 12 PDFs** plus the **web manual** in the
same 3 languages (Spec 036 Block D):

| Document | EN | CA | ES |
|---|---|---|---|
| Teaser (IG/FB flyer) | ✓ | ✓ | ✓ |
| Getting started guide | ✓ | ✓ | ✓ |
| User manual | ✓ | ✓ | ✓ |
| Tester guide | ✓ | ✓ | ✓ |

This replaces the older single-document, English-only generators
(`tools/build_guide.py` + `tools/build_manual.py`), which were removed — there is
**one** generator, not two parallel ones.

## Regenerate everything (12 PDFs + web manual)

```bash
pip install reportlab pillow          # one-time
cd tools/docgen
python3 render.py
```

`render.py` writes the PDFs and then calls `web.py`, which rewrites the web
manual pages. To regenerate only the web pages (pure Python, no reportlab):

```bash
python3 tools/docgen/web.py           # write docs/manual/{,ca/,es/}index.md
python3 tools/docgen/web.py --check   # exit 1 if a committed page is stale
```

The PDFs are written to `tools/docgen/out/` (git-ignored — regenerable
artifacts, not versioned). Each file is named
`Entertain - <localised title> (EN|CA|ES).pdf`.

## Layout

```
tools/docgen/
├── render.py                 # the renderer (reportlab + pillow); run this
├── web.py                    # web manual → docs/manual/ (called by render.py)
├── content.py                # TAGLINE, VERSION, STARTER, web SUPPORT_EMAIL + WEB strings
├── content_manual_en.py      # MANUAL (English master)
├── content_manual_caes.py    # MANUAL_CA, MANUAL_ES (Catalan + Spanish manual)
├── content_teaser_tester.py  # TEASER + TESTER copy (all 3 langs)
├── assets/
│   ├── logo.png              # Entertain logo
│   └── shots/                # in-app screenshots embedded in the docs
└── out/                      # generated PDFs (git-ignored)
```

All copy lives in the `content*.py` modules — edit those to change wording, then
re-run. To bump the version stamp on every document, change `VERSION` in
`content.py`.

## Screenshots

`assets/shots/` holds the **11 screenshots the documents actually use**
(`render.py` references them by filename). Three further screenshots were
captured but are not referenced by any current document, so they are not
versioned here: `catalog_drinks`, `splash`, `settings_help`. If a future doc
section needs one of them, add the PNG to `assets/shots/` and reference it from
`render.py`.

To refresh a screenshot, replace the PNG in `assets/shots/` (keep the same
filename) and re-run.

## The web manual (single source)

The web manual served by GitHub Pages is **generated** from the same content
modules as the PDFs, by `web.py`:

| Language | File | URL |
|---|---|---|
| English | `docs/manual/index.md` | `https://rafaelpousandres.github.io/entertain/manual/` (the App Store Support URL) |
| Catalan | `docs/manual/ca/index.md` | `…/entertain/manual/ca/` |
| Spanish | `docs/manual/es/index.md` | `…/entertain/manual/es/` |

Each page links to the other two languages and carries the **contact line**
(`SUPPORT_EMAIL` and the `WEB` strings in `content.py`): Apple requires the
support page to offer a way to contact the developer. **Never edit these pages
by hand**: change the `content*.py` modules and regenerate. The test
`test/web_manual_single_source_test.dart` runs `web.py --check` in the suite (and
CI), so a hand edit or a content change without regenerating turns the gate red.
