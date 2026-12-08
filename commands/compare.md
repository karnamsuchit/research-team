---
description: Compare 2 or 3 companies side by side in one cited report (at most 2,000 words) with a comparison table.
argument-hint: '"<A>" "<B>" ["<C>"]'
model: sonnet
effort: high
allowed-tools: Bash(wc:*), Bash(mv:*), Bash(mkdir:*), Edit
---

Use the `research-team:research-method` and `research-team:report-standards` skills. You are the Director.

The full input is: $ARGUMENTS
Company A: $0
Company B: $1
Company C (optional): $2

## Steps

1. **Parse the names.** Quoted multi-word names are one argument, so `"Scale AI" Databricks` is 2 companies. Count the non-empty names among A, B and C. If $ARGUMENTS holds more than 3 names, or fewer than 2, print this usage line and stop. Spawn nothing and create no folder:
   `Usage: /research-team:compare "<A>" "<B>" ["<C>"]  (2 or 3 companies; quote multi-word names)`

2. **Slugs and entities.** Make a lowercase kebab-case slug (at most 40 characters) for each company. If any name is ambiguous and the input cannot settle it, ask the user one question before anything else.

3. **KB check, per company.** Read `kb/companies/<slug>.md` for each. Fresh means `updated` is under 30 days old. Pass each fresh path to the agents, and limit that company to what changed since `updated`.

4. **Job folder.** Create `research/YYYY-MM-DD-compare-<slugA>-vs-<slugB>[-vs-<slugC>]/notes/` (keep the folder slug at most 40 characters; add `-2`, `-3` if it exists).

5. **Brief.** Write `00-brief.md` with the headings from `research-method` section 5 (no architecture heading). Under `## Entity`, name each company and why. Sub-questions are the same for every company, so the answers line up:
   - business strategist: business model, moat, go-to-market, money and people;
   - tech architect: stack, engineering quality, AI and infra choices, technical risk;
   - market analyst: segment, target customer, size signals, overlap between the companies;
   - product analyst: feature matrix, pricing, reviews.

6. **Scouts, in parallel.** In a single message, spawn one `research-team:rt-scout` per company. Each prompt gives the job folder, its one company and slug, the KB path (if any), and the rule to write only `01-sources-<slug>.md`. Caps: at most 6 searches and 3 fetches each. Wait for all of them.

7. **Specialists, in parallel.** In a single message, make all four Agent calls:
   - `research-team:rt-business-strategist`
   - `research-team:rt-tech-architect`
   - `research-team:rt-market-analyst`
   - `research-team:rt-product-analyst`
   Each prompt gives the job folder, the agent's sub-questions, the list of every `01-sources-<slug>.md` file to read (there is no `01-sources.md`), its caps (at most 4 searches and 2 fetches in total, not per company), the KB paths (if any), and the rule to write only `notes/<agent-name>.md`. Tell each to compare the companies on the same dimensions, one bullet per dimension where it can.

8. **Editor.** Spawn `research-team:rt-editor` with the job folder. Tell it to write `03-report-draft.md` (not `REPORT.md`) in the full variant: all headings, at most 2,000 words, no web calls, with a comparison table in `## Key findings` (one column per company, one row per dimension, each cell cited).

9. **Promote and count.** Run `mv <job>/03-report-draft.md <job>/REPORT.md`, then `wc -w <job>/REPORT.md`. If it is over 2,200 words, do one trim pass yourself with Edit (cut, do not rewrite) and do not respawn the editor.

10. **Sign-off.** Check `REPORT.md` against the `research-method` section 8 checklist, and check that the comparison table is present. Fix trivial format slips yourself. Print at most 150 words (which company leads on what, and any gaps) plus the path to `REPORT.md`.

11. **KB write-back, per company.** Update `kb/companies/<slug>.md` for each company as in `research-method` section 9. Each file holds only facts about its own company.
