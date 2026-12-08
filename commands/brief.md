---
description: Produce a one-page, cited company snapshot (at most 600 words) in a dated research folder.
argument-hint: <company>
model: sonnet
effort: high
allowed-tools: Bash(wc:*), Bash(mv:*), Bash(mkdir:*), Edit
---

Use the `research-team:research-method` and `research-team:report-standards` skills. You are the Director.

The company is: $ARGUMENTS

## Steps

1. **Empty arguments.** If `$ARGUMENTS` is empty or only whitespace, print this usage line and stop. Spawn nothing and create no folder:
   `Usage: /research-team:brief <company>`

2. **Slug and entity.** Make a lowercase kebab-case slug (at most 40 characters). If the name is ambiguous (for example "Mercury") and the input cannot settle it, ask the user one question before anything else.

3. **KB check.** Read `kb/companies/<slug>.md`. Fresh means `updated` is under 30 days old. If fresh, pass its path to every agent and limit the research to what changed since `updated`.

4. **Job folder.** Create `research/YYYY-MM-DD-brief-<slug>/notes/` (add `-2`, `-3` if it exists; never touch an earlier run).

5. **Brief.** Write `00-brief.md` with the headings from `research-method` section 5 (no architecture heading). Name the chosen entity and why. Sub-questions: scout gathers sources; business strategist owns business model, pricing, funding, competitors, people; tech architect owns stack, security posture, GitHub activity, AI capabilities.

6. **Scout.** Spawn `research-team:rt-scout` alone. Give it the job folder and KB path (if any). Caps: at most 6 searches and 3 fetches. It writes `01-sources.md`. Wait for it.

7. **Specialists, in parallel.** In a single message, make both Agent calls:
   - `research-team:rt-business-strategist`
   - `research-team:rt-tech-architect`
   Each prompt gives the job folder, the agent's sub-questions, its caps (at most 4 searches and 2 fetches), the KB path (if any), and the rule to write only `notes/<agent-name>.md`. Each returns at most 150 words.

8. **Editor.** Spawn `research-team:rt-editor` with the job folder. Tell it to write `03-report-draft.md` (not `REPORT.md`, which subagents cannot write) in the brief variant: omit `## Market` and `## Product`, at most 600 words, no web calls.

9. **Promote and count.** Run `mv <job>/03-report-draft.md <job>/REPORT.md`, then `wc -w <job>/REPORT.md`. If it is over 660 words, do one trim pass yourself with Edit (cut, do not rewrite) and do not respawn the editor.

10. **Sign-off.** Check `REPORT.md` against the `research-method` section 8 checklist. Fix trivial format slips yourself. Print at most 150 words (the executive summary's conclusion and any gaps) plus the path to `REPORT.md`.

11. **KB write-back.** Update `kb/companies/<slug>.md` as in `research-method` section 9: frontmatter `updated` and `last_job`, at most 40 dated, sourced facts from `REPORT.md`. Replace facts that changed and keep the rest.
