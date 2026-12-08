# Tech Research Factory (`research-team` plugin): Implementation Plan

> **Status, 2026-12-08:** Ticked items have evidence in `docs/qa-report.md` (QA-1: AC1.4 indirect only; QA-2: verdict FIX). Unticked items (QA-3 to QA-8, BUILD-21, OWNER-REVIEW-1, the BUILD-20 reader check) were not run and are deferred past the first public release.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Claude Code plugin named `research-team`: 7 rt-* subagents, 8 skills and 9 commands that produce cited `REPORT.md` and `HANDOFF.md` files cheaply.

**Architecture:** Everything is Markdown. The main session acts as the Director by following a command file plus the `research-method` skill. It spawns tiered subagents (haiku, sonnet or opus), and they hand off through files in `research/<date>-<command>-<slug>/`. Facts that can be reused go into `kb/`.

**Tech Stack:** Claude Code 2.1.332 plugin format (`.claude-plugin/plugin.json`, `agents/`, `skills/`, `commands/`), plus a bash static checker. No DB and no UI.

**Spec:** `docs/spec.md`. Read it with this plan. The §4 frontmatter table, §5 command table and §6 formats are binding.

## Global Constraints

- The plugin name is `research-team`. Agents are invoked as `research-team:rt-<x>`, commands as `/research-team:<cmd>`.
- Every agent has `omitClaudeMd: true` and an explicit `tools` list with **no `Agent`/`Task`**.
- maxTurns: scout 8, specialists 10, red team 6, editor 6.
- Caps: specialists ≤4 searches and ≤2 fetches; scout ≤6 and ≤3; red team ≤3 searches and 0 fetches; editor no web calls.
- Notes files ≤400 words. Return summaries ≤150 words.
- `SKILL.md` ≤60 lines; agent body ≤60 lines; command ≤70 lines; `CLAUDE.md` ≤80 lines.
- KB is fresh if <30 days old (companies and themes) or <60 days old (tech).
- Agents write only their own file, and never `01-sources.md` except the scout.
- Project-mode commands never set `disable-model-invocation`, and they pass `model: "sonnet"` on non-scout spawns.
- **Git:** the Manager commits. Commit messages never include Co-Authored-By Claude or any AI attribution.
- Any task marked **COSTS CREDITS** needs the user's go-ahead through the Manager before it runs.

## Review Focus

1. **Empty arguments** (`/brief` with nothing after it): print usage and spawn nothing. Covered by QA-2, step 4.
2. **Multi-word or quoted names** (`/compare "Scale AI" Databricks`): parse them as 2 companies, not 3. Covered by QA-4, step 3.
3. **Ambiguous names** ("Mercury"): the brief names the chosen entity, or the Director asks one question first. Covered by QA-3, step 4.
4. **Thin public information** (a small private startup): Low confidence and listed gaps, no invented facts. Covered by QA-3, step 5.
5. **Same-day re-run**: the folder gets a `-2` suffix and the first run's files survive. Covered by QA-4, step 2.

---

## Parallelism map

| Phase | Run in parallel | Then |
|---|---|---|
| 1 | BUILD-1, BUILD-2, BUILD-3, BUILD-4 | QA-1 |
| 2 | BUILD-5, BUILD-6, BUILD-7, BUILD-8, BUILD-9 | QA-2 |
| 3 | BUILD-10, BUILD-11, BUILD-12, BUILD-13 | QA-3 |
| 4 | BUILD-14, BUILD-15, BUILD-16 | QA-4 |
| 5 | BUILD-17, BUILD-18, BUILD-19 | QA-5 |
| 6 | BUILD-20 | QA-6 |
| 7 | QA-7 → (user triage) → BUILD-21 → QA-8 → OWNER-REVIEW-1 | done |

Each phase's BUILD tasks touch different files, so they can run side by side. Every phase's QA task depends on all of that phase's BUILD tasks, and Phase N+1 starts only after QA-N passes.

---

## Phase 1: Skeleton

### BUILD-1 [BUILD]: Manifest, folders, CLAUDE.md, README stub
**Inputs:** spec §3, §4 roster, §2 F12. **Outputs:** `.claude-plugin/plugin.json`, `CLAUDE.md`, `README.md`, `.gitignore`, `kb/companies/.gitkeep`, `kb/themes/.gitkeep`, `kb/tech/.gitkeep`.
- [x] Write `plugin.json` with `name: "research-team"`, `version: "0.1.0"`, `description`, `author.name`, and no component path keys.
- [x] Write `CLAUDE.md` (≤80 lines): roster table (spec §4), credit rules (plan §3), the load command `claude --plugin-dir .`, the budget option, and a note that installs don't load this file.
- [x] Write `README.md` stub: what it is, how to load it, the command list (filled in at BUILD-20). Write `.gitignore` with `research/`.
- [x] Verify: `claude plugin validate .` → passed (CLAUDE.md warning allowed).

### BUILD-2 [BUILD]: Static checker
**Inputs:** spec §4, §9. **Outputs:** `scripts/check-plugin.sh`.
- [x] Implement the 7 rules in spec §9 as named checks, each printing `PASS <rule>` or `FAIL <rule>: <file>: <why>`. Exit 1 on any FAIL. Skip agents and commands that don't exist yet.
- [x] Encode the §4 table as the expected values, one line per agent.
- [x] Verify: it exits 0 on the current tree. On a scratch copy with a 61-line SKILL.md it prints `FAIL` and exits 1.

### BUILD-3 [BUILD]: Skills `source-standards` and `report-standards`
**Inputs:** plan §4 and §7; spec §6. **Outputs:** `skills/source-standards/SKILL.md`, `skills/report-standards/SKILL.md`.
- [x] `source-standards`: source ranking (primary > reputable press > blogs), the `01-sources.md` line format, `[S<n>]` citations and new-source IDs, a date on every fact, High/Med/Low labels, search-before-fetch, "fetch once, reuse", and the thin-information rule.
- [x] `report-standards`: the REPORT.md headings (full and brief variants, with word caps), the notes format, and the 150-word return format. Leave a `## HANDOFF.md` heading with "added in Phase 5".
- [x] Verify: each is ≤60 lines, `description` is one sentence, and `bash scripts/check-plugin.sh` passes.

### BUILD-4 [BUILD]: Skill `research-method`
**Inputs:** plan §1, §6; spec §5 shared steps, §6 `00-brief.md`. **Outputs:** `skills/research-method/SKILL.md`.
- [x] Cover: folder naming and the `-2` suffix, empty-argument usage, the KB check and freshness windows, ambiguity handling, the brief template, spawning by full name with parallel spawns in one message, caps to pass in spawn prompts, the one-fix-up rule, and the sign-off checklist.
- [x] Verify: ≤60 lines. If it doesn't fit, move detail into the command files rather than going over.

### QA-1 [QA]: Phase 1 acceptance
**Depends on:** BUILD-1 to BUILD-4. **Inputs:** spec §8 Phase 1. **Outputs:** `docs/qa-report.md` (Phase 1 section).
- [x] Run `claude plugin validate .` and `bash scripts/check-plugin.sh`, and record the output (AC1.1, AC1.2, AC1.3, AC1.5).
- [x] Start `claude --plugin-dir .` and confirm the three `research-team:*` skills are listed (AC1.4).
- [x] Verdict: SHIP or bugs, with each bug routed to its BUILD task.

---

## Phase 2: Core team

### BUILD-5 [BUILD]: `rt-scout`
**Inputs:** spec §4 row, §4 "every agent body", §6 `01-sources.md`. **Outputs:** `agents/rt-scout.md`.
- [x] Frontmatter exactly as in §4. Body: gather only, no analysis; ≤25 sources, primary first; the `/compare` variant writes `01-sources-<slug>.md`.
- [x] Verify: `check-plugin.sh` passes.

### BUILD-6 [BUILD]: `rt-business-strategist` and `rt-tech-architect`
**Inputs:** spec §4, plan §2 roles. **Outputs:** `agents/rt-business-strategist.md`, `agents/rt-tech-architect.md`.
- [x] Frontmatter exactly as in §4. Bodies as in §4 points 1 to 6. The tech architect also covers project mode (options compared on maturity, license, maintenance, cost and fit). The business strategist uses the "Money & people" checklist (spec Q3).
- [x] Verify: `check-plugin.sh` passes.

### BUILD-7 [BUILD]: `rt-editor`
**Inputs:** spec §4, §6 REPORT/HANDOFF. **Outputs:** `agents/rt-editor.md`.
- [x] Tools `Read, Write` only. It merges sources into one numbered list, keeps citations, dates and confidence labels, and adds no new claims.
- [x] Verify: `check-plugin.sh` passes.

### BUILD-8 [BUILD]: Skills `business-frameworks` and `tech-due-diligence` (moved up from Phase 3, spec §2)
**Inputs:** plan §4; spec Q3. **Outputs:** `skills/business-frameworks/SKILL.md`, `skills/tech-due-diligence/SKILL.md`.
- [x] Short guidance for each framework, plus the "Money & people" checklist. Tech DD also gets a project-mode options rubric.
- [x] Verify: ≤60 lines each, and `check-plugin.sh` passes (rule 7: preloaded skills exist).

### BUILD-9 [BUILD]: Commands `/ask` and `/brief`
**Inputs:** spec §5 rows and shared steps. **Outputs:** `commands/ask.md`, `commands/brief.md`.
- [x] Frontmatter as in §5 (`/brief`: `model: opus`, `effort: high`). Use `$ARGUMENTS`. Write the steps in order and name agents as `research-team:rt-*`.
- [x] `/brief`: business and tech spawned in one message. Leave a `<!-- KB write-back: Phase 4 -->` marker at the end.
- [x] Verify: `check-plugin.sh` passes and each file is ≤70 lines.

### QA-2 [QA]: Phase 2 acceptance (**COSTS CREDITS**)
**Depends on:** BUILD-5 to BUILD-9. **Inputs:** spec §8 Phase 2. **Outputs:** `docs/qa-report.md` (Phase 2), the run folder under `research/`.
- [x] Static: run `check-plugin.sh` and `/agents` (AC2.1, AC2.2).
- [x] Skill-preload probe (AC2.3). If it fails, tell the Manager to switch all `skills:` lists to `research-team:<name>` (a BUILD fix), then re-probe.
- [x] Live: run `/research-team:brief Vercel`, then check AC2.4, count calls for AC2.5, and record cost and turns for AC2.6.
- [x] Live: run `/research-team:ask "What does Vercel charge for its Pro plan?"`. Run `/research-team:brief` with no argument and check that it prints usage and spawns nothing (AC2.7).
- [x] Verdict.

---

## Phase 3: Full team

### BUILD-10 [BUILD]: Skills `market-sizing`, `product-teardown`, `red-team-checklist`
**Inputs:** plan §4; spec §6 `02-redteam.md`. **Outputs:** the three `skills/<name>/SKILL.md` files.
- [x] The red-team checklist includes the 02-redteam table format, the >12-month stale rule, and the cap of 5 must-fix items.
- [x] Verify: ≤60 lines each, and `check-plugin.sh` passes.

### BUILD-11 [BUILD]: `rt-market-analyst` and `rt-product-analyst`
**Inputs:** spec §4. **Outputs:** `agents/rt-market-analyst.md`, `agents/rt-product-analyst.md`.
- [x] Frontmatter exactly as in §4. Bodies as in §4 points 1 to 6.
- [x] Verify: `check-plugin.sh` passes.

### BUILD-12 [BUILD]: `rt-red-team`
**Inputs:** spec §4, Q6, F7. **Outputs:** `agents/rt-red-team.md`.
- [x] Tools `Read, WebSearch, Write`. The body states that it writes **only** `02-redteam.md` and verifies claims against 01-sources and the notes. ≤3 searches.
- [x] Verify: `check-plugin.sh` passes.

### BUILD-13 [BUILD]: Command `/deep-dive`
**Inputs:** spec §5 row; plan §6. **Outputs:** `commands/deep-dive.md`.
- [x] Steps 1 to 7. The 4 specialists are spawned in one message, and the single fix-up round re-spawns only the agents named in must-fix rows. Leave the KB write-back marker.
- [x] Verify: `check-plugin.sh` passes and the file is ≤70 lines.

### QA-3 [QA]: Phase 3 acceptance (**COSTS CREDITS**)
**Depends on:** BUILD-10 to BUILD-13. **Outputs:** `docs/qa-report.md` (Phase 3).
- [ ] Static checks (AC3.1).
- [ ] Live: `/research-team:deep-dive Vercel`, then check AC3.2 and AC3.3. List the folder before and after the red team step (AC3.4).
- [ ] Record cost and turns per agent.
- [ ] Ambiguity: `/research-team:brief Mercury`. The brief names the entity, or the Director asks first (Review Focus 3).
- [ ] Thin information: `/research-team:brief` on a small private startup the Manager picks. Expect Low confidence and Gaps filled in, with no uncited claims (Review Focus 4).
- [ ] Verdict.

---

## Phase 4: More modes and knowledge base

### BUILD-14 [BUILD]: KB write-back
**Inputs:** spec §6 KB format, §5 shared steps. **Outputs:** modified `skills/research-method/SKILL.md`, `commands/brief.md`, `commands/deep-dive.md`.
- [x] Add the KB entry format and the write-back step to `research-method` (still ≤60 lines). Replace the markers in `/brief` and `/deep-dive` with "update `kb/companies/<slug>.md`".
- [x] Verify: `check-plugin.sh` passes.

### BUILD-15 [BUILD]: Command `/compare`
**Inputs:** spec §5 row. **Outputs:** `commands/compare.md`.
- [x] Parse 2 or 3 names with `$0`, `$1`, `$2` (quoted multi-word names stay one argument); otherwise print usage. One scout per company in one message. Specialists read all `01-sources-<slug>.md`. KB write-back per company.
- [x] Verify: `check-plugin.sh` passes.

### BUILD-16 [BUILD]: Command `/landscape`
**Inputs:** spec §5 row. **Outputs:** `commands/landscape.md`.
- [x] Market and tech lead with full caps; business and product support with ≤2 searches and 0 fetches; a sector map table; write-back to `kb/themes/<slug>.md`.
- [x] Verify: `check-plugin.sh` passes.

### QA-4 [QA]: Phase 4 acceptance (**COSTS CREDITS**)
**Depends on:** BUILD-14 to BUILD-16. **Outputs:** `docs/qa-report.md` (Phase 4).
- [ ] Check that `kb/companies/vercel.md` exists after one `/brief` run (AC4.1).
- [ ] Re-run `/research-team:brief Vercel` the same day: the folder gets a `-2` suffix, the first folder is untouched, the brief says `KB status: fresh`, and the scout makes fewer searches (AC4.2, Review Focus 5).
- [ ] `/research-team:compare Vercel Netlify` (AC4.3). Then `/research-team:compare Vercel` should print usage. Then `/research-team:compare "Scale AI" Databricks` should treat it as 2 companies (Review Focus 2).
- [ ] `/research-team:landscape "AI coding tools"` (AC4.4).
- [ ] Verdict.

---

## Phase 5: Project modes

### BUILD-17 [BUILD]: HANDOFF template and project-mode rules
**Inputs:** spec §5 project rows, §6 HANDOFF, F14. **Outputs:** modified `skills/report-standards/SKILL.md`, `skills/research-method/SKILL.md`.
- [x] `report-standards`: the 6 fixed HANDOFF headings, a ≤500-word cap, and the Recommendation as a single line.
- [x] `research-method`: project-mode rules (pass `model: "sonnet"` on non-scout spawns; tech architect on `"opus"` only when the brief says `architecture: yes`; red team only with `--review`, which is stripped from the topic; `kb/tech/` with a 60-day window).
- [x] Verify: ≤60 lines each, and `check-plugin.sh` passes.

### BUILD-18 [BUILD]: Commands `/tech-select` and `/api-research`
**Inputs:** spec §5 rows. **Outputs:** `commands/tech-select.md`, `commands/api-research.md`.
- [x] No `model` or `disable-model-invocation` in frontmatter. `argument-hint` includes `[--review]`. Spell out the model override on each spawn.
- [x] Verify: `check-plugin.sh` passes (rule 6).

### BUILD-19 [BUILD]: Commands `/feature-scan` and `/feasibility`
**Inputs:** spec §5 rows. **Outputs:** `commands/feature-scan.md`, `commands/feasibility.md`.
- [x] Feature-scan: a requirements table with MoSCoW priorities and a one-line MVP scope. Feasibility: GO, NO-GO or GO WITH CONDITIONS, plus S/M/L/XL.
- [x] Verify: `check-plugin.sh` passes.

### QA-5 [QA]: Phase 5 acceptance (**COSTS CREDITS**)
**Depends on:** BUILD-17 to BUILD-19. **Outputs:** `docs/qa-report.md` (Phase 5).
- [ ] Static (AC5.1).
- [ ] `/research-team:tech-select "auth for a Next.js app"` (AC5.2, AC5.3 without `--review`). Then the same need with `--review` (AC5.3 with `--review`).
- [ ] One run each of `/api-research Stripe`, `/feature-scan "invoice app for freelancers"` and `/feasibility "offline-first mobile notes app"` (AC5.4).
- [ ] Re-run `tech-select` on the same need and check that `kb/tech/` is reused (AC5.5).
- [ ] Verdict.

---

## Phase 6: Plugin test

### BUILD-20 [BUILD]: Final README
**Inputs:** spec §3, §5, Q8. **Outputs:** `README.md`.
- [x] Plain-language install steps (`claude --plugin-dir <path>`), every command with one example, where outputs land, how to read REPORT vs HANDOFF, and the budget option. No jargon in the first screen.
- [ ] Verify: a reader with no repo knowledge can follow it (checked in QA-6, step 1).

### QA-6 [QA]: Install in a dummy repo (**COSTS CREDITS**)
**Depends on:** BUILD-20, QA-5. **Outputs:** `docs/qa-report.md` (Phase 6). The dummy repo is `D:\try\rt-dummy` (new and empty; the Manager confirms before it's created).
- [ ] Follow README literally to load the plugin (AC6.4, AC6.1).
- [ ] Run `/research-team:tech-select "auth for a Next.js app"`. Check that `research/` and `kb/tech/` are inside `rt-dummy` and that nothing new appears in `research-factory` (AC6.2).
- [ ] Record credits against the Phase 5 run (AC6.3). Verdict.

---

## Phase 7: Tuning and owner review

### QA-7 [QA]: Cost and quality table
**Depends on:** QA-6. **Inputs:** qa-report readings from Phases 2 to 6, and the run folders. **Outputs:** `docs/qa-report.md` (Phase 7 table, AC7.1).
- [ ] Per agent: model, effort, turns vs maxTurns, tokens, and a quality score from 1 to 5 with a reason. Propose lower or higher tiers, each with a reason. The Manager triages the proposals with the user.

### BUILD-21 [BUILD]: Apply approved tuning
**Depends on:** QA-7 and the user's approval. **Inputs:** the approved list. **Outputs:** modified `agents/rt-*.md`, plus `scripts/check-plugin.sh` (expected values) and the spec §4 table if any tier changes.
- [ ] Apply each change. Keep the checker's expected table and spec §4 in sync.
- [ ] Verify: `check-plugin.sh` passes.

### QA-8 [QA]: Regression after tuning (**COSTS CREDITS**)
**Depends on:** BUILD-21. **Outputs:** `docs/qa-report.md` (AC7.2).
- [ ] Re-run `/brief Vercel` and `/tech-select "auth for a Next.js app"`. AC2.4 and AC5.2 must still pass. Compare cost against the earlier runs. Verdict SHIP or bugs.

### OWNER-REVIEW-1 [OWNER-REVIEW]: Usability review
**Depends on:** QA-8 = SHIP. **Inputs:** `README.md`, the latest `REPORT.md` and `HANDOFF.md`. **Outputs:** `docs/owner-review.md` (top-5 list).
- [ ] Using only the README, run `/research-team:brief` on a company she knows. Say in her own words what the Executive summary concludes, and flag jargon, length and anything confusing (AC7.3).
- [ ] The Manager triages the top 5 with the user. Accepted items become new BUILD tasks.

---

## Task count

| Phase | BUILD | QA | OWNER-REVIEW | Total |
|---|---|---|---|---|
| 1 | 4 | 1 | 0 | 5 |
| 2 | 5 | 1 | 0 | 6 |
| 3 | 4 | 1 | 0 | 5 |
| 4 | 3 | 1 | 0 | 4 |
| 5 | 3 | 1 | 0 | 4 |
| 6 | 1 | 1 | 0 | 2 |
| 7 | 1 | 2 | 1 | 4 |
| **All** | **21** | **8** | **1** | **30** |
