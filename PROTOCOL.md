# Lesson protocol

**DRAFT 2026-09-24 (#6). Ben reviewed it on 09-24 and accepted the proposed rules; what remains is pending in other issues.** Written from
`notes/protocol-decisions.md` and `notes/protocol-inputs-2026-09-24.md`. Every rule
is marked by its standing:

- no mark: decided with Ben (the issue number says where);
- **[pending #n]**: waiting on a decision in that issue.

Once nothing is marked, this file replaces `notes/protocol-decisions.md` as the
record.

This protocol is for Claude drafting lessons. It uses fixed counts and ends with a
checklist that a lesson must pass before its `status` in `lessons.yml` becomes `done`.

---

## 1. Workflow

1. **Outline.** Every lesson gets an outline, `outlines/<id>.md`, before any lesson is
   drafted (extensions too). Copy `outlines/_template.md`; `outlines/rasch.md` is
   the worked example. Ben's answers to the outline questions are in
   `notes/open-questions.md`, and each outline carries them before drafting starts.
2. **Draft in tranche order, in waves (Ben, 09-24).** Lessons come in three tranches
   (`tranche:` in `lessons.yml`): *preliminary*, *core*, *extension*. Draft a tranche
   before the next. Within a tranche, a wave is the lessons whose prerequisites are
   already drafted; each lesson in a wave is drafted by its own session, in its own
   worktree, with its own PR. Before drafting, read the *drafted text* of every
   prerequisite (not only its outline) and every thread that touches the lesson (§4).
   Mark the lesson `status: draft`.
3. **Cross-check each wave, front to back.** After a wave, one pass reads the new
   drafts against the lessons before them: each later lesson uses what the earlier
   ones actually say (Recalls point at real text; nothing is re-taught; nothing is
   assumed that wasn't taught), and the outlines of the next wave are updated to
   match. `python3 tools/crosscheck.py` gives the mechanical part.
4. **Record threads as lessons are drafted.** A drafting session adds the threads
   its lesson starts or picks up to `lessons.yml` (§4). The build checks them.
5. **Review.** Run the checklist (§9). Anything only Ben can decide goes into pinned
   issue #62 with the `needs-ben` label. Mark the lesson `done` when the checklist passes
   and Ben has signed off.

**The lesson list is frozen (Ben, 09-24).** No new lessons, splits or merges without an
explicit decision from Ben.

Curriculum changes (splitting a lesson, moving an idea between lessons, changing
prerequisites) are made at the outline stage, not while drafting.

---

## 2. Principles

- **A first course.** Preliminary and core lessons stay at first-course level. Deeper
  material is either an extension lesson or a collapsible callout.
- **Widgets, then simulation, then data.** Each lesson moves from interactive widgets
  (build intuition) to a simulation in webR (generate data from the model and recover
  it) to real IRW data (see what happens when the model meets the world).
- **The real-data section finds something.** Choose tables for what they teach: an
  item that misfits, a keying problem you can't see in the data, a "how many factors"
  answer that differs from the design. Write the prose around the actual output. Never
  assert a pattern the output doesn't show.
- **Lessons are in conversation.** An idea introduced in one lesson is returned to,
  tested, relaxed or shown to fail in later ones. The outline and threads make these
  connections explicit.
- **Broad data, always cited.** Draw on a broad swathe of the IRW rather than a few
  familiar tables, and always cite and link the original data source, not only the
  IRW table (§5).
- **Gentle about the data.** Never be especially critical of the empirical data we
  use. These datasets were shared by people who did the hard work of collecting
  them. Note issues (missing responses, a keying problem, an item the model doesn't
  describe) plainly and gently, as facts about fit or design, not as faults in the
  data or its authors. A "failure case" is a case where the *model* fails.
- **No criticism of other researchers' models (Ben, 09-24).** The course is public.
  Where a slide dismisses a model ("I don't much like this model"), the lesson instead
  asks what the model assumes and lets the data say whether the assumptions hold.
  First-person verdicts (§6, rule A) are about the choice a practitioner faces, not
  about whose model is better.
- **Show, don't assert.** When the text says
  what software does ("`mirt` fixes the mean ability at 0"), show it in a small example.
  When it mentions a result from the literature (the 1.7 scaling constant), cite and
  link the source.
- **Be extremely generous with citations.** Cite, inline and with a link (DOI where
  there is one), every idea, result, method, figure, instrument, quotation, dataset and
  R package the lesson uses, including the classics everyone "just knows" (Cronbach
  1951, Lord & Novick 1968) and the source of any example borrowed from slides or
  papers. When in doubt, cite. *Going further* adds reading; it doesn't replace inline
  citations. Verify every reference (Crossref, the publisher, or IRW biblio for data),
  never from memory, and say so in the outline when a source is still unverified.
- **Written in Ben's voice** (§6).

---

## 3. Lesson anatomy (#2)

### Section order

Fixed, all required, as H2 headings in this order:

| Section | What goes in it |
|---|---|
| *(header box)* | Generated by `lesson_header()`: module, prerequisites, next lessons, threads, and a note that the lesson was written largely by Claude (#70). |
| What this is for | One paragraph. Opens on the verdict or the problem, not on a definition. Picks up from the prerequisite lesson. |
| Goals | "By the end of this lesson you should be able to:" and 4–6 bullets, each something the reader can do. |
| Core ideas | One H3 per core idea from the outline. "Try it" widgets (H4) inline; quick checks after the major subsections; collapsible depth callouts. |
| Simulate | A webR cell that generates data from the model, fits it and compares with the truth; what to change and what to watch for; a download link. |
| With real data | IRW tables (§5), with code folded but shown; the one predict-then-check; the finding the section is built around. |
| Problems | 6 problems (§5). |
| Ask Claude | Generated by `ask_claude()` in `_course.R`. |
| Across the IRW | **Deep-dive lessons only** (§5): the precomputed result across many IRW tables, with its code, then a pointer to the vignette. Omitted otherwise. |
| Going further | Readings and IRW vignettes, each with one line on why to read it. |
| For instructors | Source (EDUC 252 slides and code), timing, what is held back and where it went, solutions status. |

If a section doesn't fit a lesson (e.g. Simulate in a conceptual lesson), don't drop
it silently. Raise it in the outline's **Open questions** and in #62; record any agreed
exception in §10.

### Length

One lesson is one class session. Target **2,000–3,000 words of prose**, excluding code
and collapsibles (the pilots run 2,200–2,650). Over length: move material into
collapsibles or *Going further* first. Splitting is a curriculum change (§1).

---

## 4. Threads

A thread is an idea introduced in one lesson and returned to in later ones (e.g.
specific objectivity, introduced in `rasch`, shown failing in `1pl-to-4pl`).

- **Record.** `lessons.yml` has a `threads:` list; each entry has `id`, `idea`,
  `introduced` (a lesson id) and `returns` (a list of `{lesson, how}`).
- **Display.** The header box shows "Starts threads" and "Picks up threads", with links.
- **Check.** `check_course()` fails on an unknown lesson id in a thread, and on a
  thread that returns to a lesson that comes before its introduction in prerequisite
  order.
- **Drafting rule.** Before writing a lesson, read every thread that touches it. Pay
  off each thread it owes with a **Recall** callout that links back to where the idea
  was introduced. Register any new assumption or promise as a thread.
- **Lessons that aren't ancestors (digest E2).** A lesson may recall a lesson outside its
  prerequisite chain only briefly, as "if you've done X", restating what it needs.
  Such Recalls aren't threads and don't appear in the header box.

Seed threads from the pilots are in `notes/protocol-decisions.md`; the cross-checks
(#9) settle the final list.

---

## 5. Content rules

### Tables (#12)

- **At most 3** IRW tables per lesson, each with a job (main example, contrast or
  failure case) given in one sentence where the table is introduced. The ceiling
  governs worked examples: a deep dive's corpus and a sanity table (below) don't count
  against it (#4).
- **Breadth.** A table appears in one lesson only, unless the reuse is deliberate (a
  thread returning to the same data) and recorded: the later lesson lists the table
  under `reuses:` in `lessons.yml`. `Rscript check_tables.R` flags any other reuse.
- **Loads, not links.** `tables:` lists the tables a lesson *loads*. A link to a
  table's landing page alone is a mention and needs no entry (09-24).
- **Tokenless CSV only.** Use only tables with a tokenless CSV on their IRW landing
  page. Redivis serves those only under 100 MB. When a lesson genuinely needs a
  larger dataset, a teaching subsample is stored in this repo under `lessons/data/`,
  with a provenance note (the source IRW table and version, how the sample was
  drawn, and its citation). So far that's only ENEM, for `equating` if needed (#15).
- **Citation.** Always cite and link the original data: every table is cited where it
  is introduced, with the DOI or URL of the original source from IRW biblio
  (`get_citation`), never from memory, plus a link to its IRW landing page. A
  generated **Data sources** block (`data_sources("<id>")`, just before *For
  instructors*) closes each lesson. After adding a table, run `Rscript check_tables.R`
  to refresh `lessons/_citations.yml` and commit it; a lesson whose table has no
  cached citation fails to render.

### Quizzes (#1)

- **Quick checks:** 2–4 per lesson, all in *Core ideas*, one after each major
  subsection (not every subsection). None in *With real data* or *Problems*.
- **Predict-then-check:** exactly **one required**, in *With real data*, immediately
  before the output that answers it, and about the finding that section turns up.
  At most one more in *Core ideas*, tied to a widget.
- Notation and terminology follow `notes/notation.md` (θ, a, b, c, u; no $D$ in
  formulas; "respondent"; item-rest correlation).
- Use `quiz()` and `predict()` from `lessons/widgets/quiz.js`. Every
  wrong option's feedback says why it is wrong.

### Widgets

- 3–5 "Try it" widgets per lesson (the pilots have 3–5), each tied to
  one core idea, each followed by a sentence or two saying what the reader should
  have seen.
- Math inside OJS `md` strings isn't typeset; use words there. Quiz text supports
  `$...$`.

### Problems and solutions

- **6 problems** per lesson. Mix: derivation; real data with a twist; judgment;
  design; challenge (open problems allowed, "I don't know the answer" included).
- **Solutions** are held back, one worked solution per problem, in the gitignored
  `solutions/<id>.qmd`. Open problems get a "what we know so far" note.

### Depth components (Go deeper)

- **0–2 per lesson**, always in a collapsible callout, never in the main line.
- **Criterion: load-bearing, not merely elegant.** Go deep where many later lessons
  pick the idea up.
- Self-contained, with its assumptions stated at the top.
- The alpha lower-bound proof in `ctt-reliability` is the model.
- Agreed first target: **sufficiency** in `rasch` (factorize the likelihood so it
  depends on θ only through r; conditioning on r removes θ, which gives conditional
  ML and makes specific objectivity a theorem; converse per Andersen). The other
  candidates wait for the depth pass (#10).

### IRW vignettes and deep dives

- IRW vignettes are **linked, not embedded**, where relevant: in the text where the
  question comes up, and again in *Going further*. `check_links.R` confirms each
  linked vignette exists (#72).
- A few lessons carry a **deep dive**: a result across the whole IRW corpus (#4).
  Candidates are #18–#26. It has three parts:
  1. a miniature on one table, in *With real data*;
  2. the precomputed corpus result with its code, in its own H2, **Across the IRW**,
     after *Ask Claude* and before *Going further*;
  3. a pointer to the vignette, at the end of that section and again in *Going further*.
- **Exception to the table ceiling.** The corpus doesn't count against the 3 tables.
- **Compute, then render (#4).** Borrowed from the IRW vignettes (`irw-vignette` skill,
  `dimensionality_compute.R`). The lesson never fits the corpus itself:
  - `deepdives/<lesson-id>/compute.R` is run by hand (it may take hours, but
    needs no Redivis login with the redivis client 0.12.14 or later) and writes one
    committed `deepdives/<lesson-id>/results.rds`. The render only reads that file.
  - The script has a fixed `set.seed()`; the `irw_filter()` call with the reason for
    each threshold in a comment; a `PILOT <- TRUE/FALSE` flag; each table's fit in
    `tryCatch`, so a failing table is logged and dropped; and one cache file per
    table (`deepdives/<lesson-id>/fits/<table>.rds`, gitignored), so an interrupted run
    resumes.
  - The pilot runs on 1–3 **known-good tables** (ones whose answer is obvious, e.g.
    `psychtools_bfi` for dimensionality) plus a small random top-up, so it checks the
    pipeline rather than only shrinking the sample.
  - `results.rds` holds at least `summary`, `candidate_tables`, `n_all_candidates`,
    `failed`, `pilot`, `date_run` and `session`.
  - The page reads `results.rds` in a folded chunk and links `compute.R`. It shows a
    *Results not computed* callout when the file is missing and a *Partial run: n of N
    tables* callout for a pilot, so a draft can go up for review before the full run
    finishes. It states the date of the run and how many tables failed.
- **Sanity tables.** Any lesson whose real-data section rests on a model fit first
  checks the pipeline on a table whose answer is known. Name it in the outline's
  Tables section. It needn't appear in the lesson and doesn't count against the
  ceiling.

---

## 6. Voice (#3)

Write as Ben (see the `domingue-voice` skill). The six rules below come from
`notes/voice-audit-2026-09-24.md`; Ben adopted all six on 2026-09-24.

- **A. Judgements, not rules** (revised by Ben, 09-30). Lessons don't hand out hard
  rules, in the closing judgement or anywhere else: it is hard to know which model
  works best. Where a lesson weighs in on a practitioner's choice (which model, which
  coefficient, which rotation), it sets out what each option assumes and what evidence
  would decide, in a conditional register ("in the case that ..., X may be sufficient
  for some purposes"), not "I do X". For choices between models, the acid test is
  prediction of held-out responses (the IMV, from `fit-prediction`); the reader should
  leave able to run that comparison and confident deciding from it.
- **B. Graded adverbs, not enthusiasm.** No *remarkable, beautiful, magic, special,
  striking, vivid*. Size claims with *fairly, quite, rather, somewhat, not especially*.
- **C. Question pivots.** A section turns on a short question the text then answers.
  No "Here is a fact that...".
- **D. No coy verdicts.** Never ask the reader to compare without saying what they
  should see. Each lesson may end its core argument with one aphorism.
- **E. State the baseline.** Say what an evaluative size word (wide, clean, high,
  typical) is compared against. The IRW usually supplies the baseline.
- **F. No softeners.** No *honest(ly), genuinely, truly*. At most one "worth
  [verb]ing" per lesson.

**Prose rules.** What the prose may quote, borrow and say about techniques is in
`PROSE.md` (Ben, 09-24).

Already in voice, keep: verdict-first openings; the fair setup followed by a blunt
landing; "merits comment"; at most one wry aside per lesson; one concrete anchor per
lesson (chess, the Mach IV, a reading RCT, the BFI-2).

---

## 7. Mechanics (#5)

From what broke while building the pilots and the draft site. Source:
`notes/protocol-mechanics.md`.

**Working in the repo**
- Each session works in its own git worktree, one per issue, outside Dropbox:
  `git worktree add -b <issue>-<slug> ~/worktrees/irw-course-<issue>-<slug> origin/main`.
  Push the branch; merge to `main` when the work is ready for Ben. The Dropbox
  checkout stays on `main` for Ben.
- Stage explicit paths, never `git add -A`. Use lowercase file names (Dropbox's
  case-insensitive sync turns `_TEMPLATE.md` vs `_template.md` into a conflict copy).

**Code**
- The lesson's R code lives in `lessons/code/<id>-sim.R` (the simulation) and
  `lessons/code/<id>-irw.R` (the real data), as a single source that readers can also
  download. The page includes the sim file into a webR cell, and reads the irw file's
  `## ---- label` chunks with `knitr::read_chunk`.
- The first chunk of every lesson runs `source("_course.R")`. It registers the knitr
  engine that passes `{webr}` cells through; without it, knitr silently drops the
  cells or strips `context: setup`. Every webR cell comes after it, and no cell needs
  `#| echo: true`.

**webR**
- Lessons using `mirt` include `code/_webr-setup.R` (generated by
  `webr/build_repo.R`). Others install their own packages in a `context: setup` cell
  and set `options(mc.cores = 1)`, because `parallel::mclapply` hangs in webR.
- webR has no system `tar`: use `untar(..., tar = "internal")`.
- Keep browser simulations to seconds, not minutes, and say how to scale them up
  locally. The first run of a `mirt` page takes 20–30 seconds; say so in Simulate.
- `lessons/widgets/webr-run-guard.html` (included for every lesson via
  `lessons/_metadata.yml`) replays a Run click that arrives before the editor exists.
  **[pending #13]** On some loads the editor never initialises on pages that also
  carry OJS widgets or math; until #13 closes, run the browser check three times.

**Widgets and quizzes**
- Shared widget math is in `lessons/widgets/irt.js` (pure functions). A drafting
  session puts new helpers in its own `lessons/widgets/<id>.js` and never edits
  `irt.js`, which parallel drafts would all conflict on; helpers another lesson
  needs are moved into `irt.js` between waves (09-24).
- Widget colours come from `palette` in `irt.js` (`main`, `contrast`, `light`,
  `guide` for dashed reference lines, …), never a colour literal in the lesson (#71).
- Simulated samples in widgets use the seeded `rng(seed)` from `irt.js`, so the
  picture is stable on reload and changes only when a control moves.
- Math inside OJS `md` strings isn't typeset: use words there. Text passed to
  `quiz()` and `predict()` may use `$...$`.
- Check every number a quiz or predict-then-check states against the widget (run
  its code in node) or the real-data output.

**Data and citations**
- Read version-pinned CSV URLs from `irw_csv_url()`. Drop all-missing respondents.
- Before using a table, read its processing notes (`get_processing_notes`, IRW MCP
  server): e.g. `gilbert_meta_9` turned out to have waves.
- Check keying and waves before item analysis or FA: the Mach IV arrives unkeyed and
  the BFI-2 keyed, and neither says so in its metadata.
- Citations come from IRW biblio (`get_citation` via the IRW MCP server, or the
  landing page), never from memory: two first-draft pilot citations were wrong.
- Item text comes from `irw::irw_itemtext()`, no Redivis login needed (redivis client
  0.12.14 or later). **[pending #63]** Proposed: a stored snapshot
  with a provenance manifest.
- `mirt` parameterizations differ from the lesson's notation (e.g. `d` is an
  easiness): say so where the code converts.

**Render and publish**
- `lessons/.Rprofile` isolates renders from the renderer's own `~/.Rprofile` (R
  reads it in place of the user's), so pages print what a fresh R session prints.
  Set seeds in the lesson code (09-24).
- `freeze: auto` caches the empirical results in `_freeze/`, which is committed. The
  publish workflow has no R, so **every page must have an up-to-date `_freeze/` entry**:
  render any page you add or edit (and every page, after editing `lessons.yml`, since
  the header boxes come from it) and commit its `_freeze/` directory. `python3
  tools/check_freeze.py` fails on a missing or stale entry (a missing one broke the
  publish on 09-24, run 36051532494). **This includes one-line edits:** any PR that
  touches `lessons/<id>.qmd` re-renders that lesson and commits `_freeze/lessons/<id>/`
  in the same PR, and check_freeze passes before it opens (an unrendered one-line edit
  broke the publish on 09-28, #197 → #199). Render lessons one file at a time
  (`quarto render lessons/<id>.qmd`): a project-wide `quarto render` reuses frozen
  output, so header, thread and citation changes from `lessons.yml`, `_course.R` or
  `_citations.yml` don't reach unchanged pages. Don't commit `_freeze/index` from a
  lesson PR.
- **Preview for Ben.** One local server serves every worktree:
  `python3 ~/worktrees/.preview_server.py` (127.0.0.1:4400; it sends no-store, so
  browsers don't keep stale widget code). Start it if it isn't running. After rendering, the PR description links the page at
  `http://127.0.0.1:4400/<worktree-dir>/_site/lessons/<id>.html`. Widgets, quizzes and
  webR need a server: a self-contained HTML opened from disk shows text, math, code and
  the real-data output, but Quarto disables the widgets and webR on `file://` pages.
  Render with no IRW token. The first render fetches data, and a transient network
  error (`Error in scan()`) can fail it: re-run.
- Publishing is by hand, never on push: the **Run workflow** button on
  `.github/workflows/publish.yml`, or locally
  `quarto publish gh-pages --no-prompt --no-render`.

---

## 8. Outline template

`outlines/_template.md`, with fixed headings: Core ideas · Picks up · Promises /
leaves open · Tables · Widget / simulation / problem ideas · Go deeper · Open
questions. See the template's comments for what goes under each.

---

## 9. Review checklist (#5)

A lesson moves to `status: done` only when every box is ticked.

**Structure**
- [ ] H2 sections present and in the order of §3.
- [ ] 2,000–3,000 words of prose (code and collapsibles excluded).
- [ ] Every core idea from the outline is taught; anything dropped is recorded in the
      outline.

**Threads**
- [ ] Every thread this lesson owes is paid off with a Recall callout linking back.
- [ ] Any new promise or assumption is registered as a thread.

**Content**
- [ ] At most 3 tables, each job stated in one sentence; none reused outside a recorded
      thread. A deep dive's corpus and the sanity table don't count.
- [ ] Deep dive (if any): *Across the IRW* after *Ask Claude*; `compute.R` and a full
      (not pilot) `results.rds` committed; neither the missing-results nor the
      partial-run callout shows; run date and failed-table count stated.
- [ ] Every table cited from IRW biblio, with a landing-page link; Data sources block
      present.
- [ ] 2–4 quick checks in Core ideas; exactly one predict-then-check in With real data.
- [ ] 6 problems covering the mix; 6 worked solutions in `solutions/<id>.qmd`.
- [ ] 0–2 depth callouts, collapsible, self-contained.
- [ ] Every claim in With real data matches the rendered output.
- [ ] Every number the text reports from the lesson's own analysis is printed in the
      page's output. Numbers from the literature are cited instead, widget numbers are
      shown by the widget, and simple arithmetic is shown in the text (Ben, 09-24).
- [ ] Issues with the data are noted gently, never as criticism of the data or its
      authors.
- [ ] Software behaviour and literature results are shown or cited, not just asserted.
- [ ] Citations are generous: every idea, result, method, figure, instrument, quotation
      and package the lesson uses is cited inline with a link, and every reference has
      been verified (none from memory).

**Voice**
- [ ] No hard rules: choices framed by assumptions and evidence (held-out comparison
      for models), not prescriptions; none of the banned words; every size word
      has its baseline.

**Prose** (`PROSE.md`)
- [ ] At most one quotation (items under analysis, titles and invented speech
      excepted), 25 words or fewer, and only where the wording is the point.
- [ ] Every quotation and every piece of quoted item wording is cited inline,
      and checked word for word against its source.
- [ ] No evaluative judgement of a technique; each technique discussed gets a sentence
      on when it is a reasonable choice; limitations are shown, not asserted.
- [ ] No run of about eight or more words shared with a source.
- [ ] No unsourced claims about what people commonly think or do.
- [ ] Disagreements set out as assumptions before any verdict.
- [ ] Bold only where a term is defined in its home lesson and recurs later;
      other lessons link back instead. Italics only for a needed contrast; no
      emphasis for stress.
- [ ] Asides (notation elsewhere, software settings, reconciled numbers) in footnotes;
      anything that qualifies a result in the text.

**Data**
- [ ] Processing notes read for every table; keying and waves checked.

**Mechanics**
- [ ] Renders cleanly with no IRW token.
- [ ] `python3 tools/check_page.py <page URL> "<regex only the cell's output can
      match>"` passes on the local preview and, once published, on the live site
      (three times each while #13 is open). It clicks Run once webR is Ready, waits
      for the output and saves a screenshot for the visual check.
- [ ] No colour literal in a widget: every colour comes from `palette` (#71).
- [ ] Every widget changes its output when each control moves; seeded samples are
      stable on reload.
- [ ] Quiz and predict text with math is typeset (no raw `$`), and every number they
      state matches the widget or the output.
- [ ] The downloadable `code/<id>-sim.R` and `code/<id>-irw.R` run unchanged in local
      R and give the numbers the page shows.
- [ ] `python3 tools/check_freeze.py` passes, and the PR links the preview (§7).
- [ ] `check_course()`, `Rscript check_tables.R` and `Rscript check_links.R` pass. The
      last checks every IRW vignette and table link in the lessons (#72).

**Sign-off**
- [ ] Every open question is in #62; Ben has signed off.

---

## 10. Agreed exceptions

None yet.
