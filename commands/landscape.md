---
description: Map the players in a sector or theme in one cited report (at most 2,000 words) with a sector map table.
argument-hint: <theme>
model: sonnet
effort: high
allowed-tools: Bash(wc:*), Bash(mv:*), Bash(mkdir:*), Edit
---

Use the `research-team:research-method` and `research-team:report-standards` skills. You are the Director.

The theme is: $ARGUMENTS

## Steps

1. **Empty arguments.** If `$ARGUMENTS` is empty or only whitespace, print this usage line and stop. Spawn nothing and create no folder:
   `Usage: /research-team:landscape <theme>`

2. **Slug and scope.** Make a lowercase kebab-case slug (at most 40 characters). If the theme is too broad or ambiguous to map (for example "AI"), and the input cannot narrow it, ask the user one question before anything else.

3. **KB check.** Read `kb/themes/<slug>.md`. Fresh means `updated` is under 30 days old. If fresh, pass its path to every agent and limit the research to what changed since `updated`.

4. **Job folder.** Create `research/YYYY-MM-DD-landscape-<slug>/notes/` (add `-2`, `-3` if it exists; never touch an earlier run).

5. **Brief.** Write `00-brief.md` with the headings from `research-method` section 5 (no architecture heading). Under `## Entity`, define the sector's boundary: what is in, what is out. Sub-questions and owners:
   - market analyst (lead): who the players are, segments, market size, trends, regulation;
   - tech architect (lead): technical approaches, open source versus closed, infra and AI choices, where the tech is heading;
   - business strategist (support): business models and funding of the main players;
   - product analyst (support): pricing models and standout features.

6. **Scout.** Spawn `research-team:rt-scout` alone. Give it the job folder, the theme and the KB path (if any). Caps: at most 6 searches and 3 fetches. Ask it to cover 8 to 15 players across segments. It writes `01-sources.md`. Wait for it.

7. **Specialists, in parallel.** In a single message, make all four Agent calls. Each prompt gives the job folder, the agent's sub-questions, its caps, the KB path (if any), and the rule to write only `notes/<agent-name>.md`:
   - `research-team:rt-market-analyst`: lead, at most 4 searches and 2 fetches.
   - `research-team:rt-tech-architect`: lead, at most 4 searches and 2 fetches.
   - `research-team:rt-business-strategist`: support, at most 2 searches and 0 fetches.
   - `research-team:rt-product-analyst`: support, at most 2 searches and 0 fetches.

8. **Editor.** Spawn `research-team:rt-editor` with the job folder. Tell it to write `03-report-draft.md` (not `REPORT.md`) in the full variant: all headings, at most 2,000 words, no web calls, with a sector map table in `## Key findings` (player | segment | positioning, each row cited).

9. **Promote and count.** Run `mv <job>/03-report-draft.md <job>/REPORT.md`, then `wc -w <job>/REPORT.md`. If it is over 2,200 words, do one trim pass yourself with Edit (cut, do not rewrite) and do not respawn the editor.

10. **Sign-off.** Check `REPORT.md` against the `research-method` section 8 checklist, and check that the sector map table is present. Fix trivial format slips yourself. Print at most 150 words (the shape of the sector and any gaps) plus the path to `REPORT.md`.

11. **KB write-back.** Update `kb/themes/<slug>.md` as in `research-method` section 9: frontmatter `updated` and `last_job`, at most 40 dated, sourced facts from `REPORT.md`. Replace facts that changed and keep the rest.
