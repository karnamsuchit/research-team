---
description: Produce a full, cited, red-teamed company report (at most 2,000 words) in a dated research folder.
argument-hint: <company>
model: sonnet
effort: high
allowed-tools: Bash(wc:*), Bash(mv:*), Bash(mkdir:*), Bash(ls:*), Edit
---

Use the `research-team:research-method` and `research-team:report-standards` skills. You are the Director.

The company is: $ARGUMENTS

## Steps

1. **Empty arguments.** If `$ARGUMENTS` is empty or only whitespace, print this usage line and stop. Spawn nothing and create no folder:
   `Usage: /research-team:deep-dive <company>`

2. **Slug and entity.** Make a lowercase kebab-case slug (at most 40 characters). If the name is ambiguous (for example "Mercury") and the input cannot settle it, ask the user one question before anything else.

3. **KB check.** Read `kb/companies/<slug>.md`. Fresh means `updated` is under 30 days old. If fresh, pass its path to every agent and limit the research to what changed since `updated`.

4. **Job folder.** Create `research/YYYY-MM-DD-deep-dive-<slug>/notes/` (add `-2`, `-3` if it exists; never touch an earlier run).

5. **Brief.** Write `00-brief.md` with the headings from `research-method` section 5 (no architecture heading). Name the chosen entity and why. Sub-questions and owners:
   - scout: gathers sources for every sub-question below;
   - business strategist: business model, moat, go-to-market, strategy, partnerships, M&A, money and people;
   - tech architect: stack, architecture, engineering quality, open source, patents, AI and infra choices, technical risk;
   - market analyst: TAM/SAM/SOM, competitor map, trends, regulation;
   - product analyst: features, pricing, user experience, reviews, roadmap signals.

6. **Scout.** Spawn `research-team:rt-scout` alone. Give it the job folder and KB path (if any). Caps: at most 6 searches and 3 fetches. It writes `01-sources.md`. Wait for it.

7. **Specialists, in parallel.** In a single message, make all four Agent calls:
   - `research-team:rt-business-strategist`
   - `research-team:rt-tech-architect`
   - `research-team:rt-market-analyst`
   - `research-team:rt-product-analyst`
   Each prompt gives the job folder, the agent's sub-questions, its caps (at most 4 searches and 2 fetches), the KB path (if any), and the rule to write only `notes/<agent-name>.md`. Each returns at most 150 words.

8. **Red team.** Run `ls -R <job>` and keep the listing. Spawn `research-team:rt-red-team` with the job folder and KB path (if any). Caps: at most 3 searches, no fetches. It writes only `02-redteam.md`, with at most 5 must-fix rows. Afterwards run `ls -R <job>` again: the only new file allowed is `02-redteam.md`. Note any stray file under Open questions in the sign-off.

9. **One fix-up round (at most).** Read the must-fix rows in `02-redteam.md`. Map each row to its owner by the `file` column (`notes/<agent>.md` to that agent, `01-sources.md` to the scout). If there are none, skip this step. Otherwise re-spawn only those agents, in one message, each with its own rows to fix and the same caps. Never run a second round, even if the fixes fall short.

10. **Editor.** Spawn `research-team:rt-editor` with the job folder. Tell it to write `03-report-draft.md` (not `REPORT.md`, which subagents cannot write) in the full variant: all headings, at most 2,000 words, no web calls. It uses `02-redteam.md` for Risks and Open questions, and lists unresolved must-fix items under Open questions.

11. **Promote and count.** Run `mv <job>/03-report-draft.md <job>/REPORT.md`, then `wc -w <job>/REPORT.md`. If it is over 2,200 words, do one trim pass yourself with Edit (cut, do not rewrite) and do not respawn the editor.

12. **Sign-off.** Check `REPORT.md` against the `research-method` section 8 checklist. Fix trivial format slips yourself. Print at most 150 words (the executive summary's conclusion, unresolved must-fix items and any gaps) plus the paths to `REPORT.md` and `02-redteam.md`.

13. **KB write-back.** Update `kb/companies/<slug>.md` as in `research-method` section 9: frontmatter `updated` and `last_job`, at most 40 dated, sourced facts from `REPORT.md`. Replace facts that changed and keep the rest.
