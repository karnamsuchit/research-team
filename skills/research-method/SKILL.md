---
name: research-method
description: Director playbook for research-team commands, covering job folders, KB check, brief template, spawning, caps, fix-up rule and sign-off.
---

# Research method (Director playbook)

The main session is the Director. Follow the command file for its steps, and use this skill for the shared rules. Do the orchestration yourself and delegate the research to the agents.

## 1. Arguments
- If the arguments are empty or invalid, print the command's usage line (from `argument-hint`) and stop. Spawn nothing, create no folder.

## 2. Job folder
- Path: `research/YYYY-MM-DD-<command>-<slug>/` in the current project, with a `notes/` subfolder. `<slug>` is lowercase ASCII kebab-case, at most 40 characters. Build it the same way every time: lowercase, delete dots and apostrophes ("Next.js" gives `nextjs`), turn every other run of non-alphanumerics into one hyphen, and keep every word of the input.
- If the folder exists, use `-2`, then `-3`. Never touch or overwrite an earlier run.

## 3. KB check (before any spawn)
- List the KB folder first. A file whose name matches the slug when hyphens are ignored is the same topic: use its name as the slug.
- Read the matching file: `kb/companies/<slug>.md`, `kb/themes/<slug>.md` or `kb/tech/<slug>.md`.
- Fresh means `updated` is under 30 days old (companies, themes) or under 60 days old (tech).
- Fresh: pass the KB path to the agents, and limit the research to what changed since `updated`. Stale or missing: research in full. Note the status in the brief.

## 4. Ambiguous names
- If a name could mean several entities (for example "Mercury"), the brief names the chosen entity and why. If the input can't settle it, ask the user one question before spawning anything.

## 5. Brief (`00-brief.md`)
Headings in order: `## Question`, `## Entity` (disambiguation), `## KB status` (fresh, stale or none, plus the date), `## Sub-questions` (table: sub-question | owner agent), `## Done means`, and `## Architecture decision: yes/no` (project mode only).

## 6. Spawning
- Spawn by full name: `research-team:rt-scout`, `research-team:rt-business-strategist`, and so on.
- Launch parallel agents in one message, with several Agent calls in it. Never spawn them one by one.
- Each prompt gives the job folder, the sub-questions the agent owns, its caps and the KB path if there is one.
- Caps to pass: specialists at most 4 searches and 2 fetches. Scout at most 6 and 3. Red team at most 3 searches and no fetches. Editor makes no web calls.
- Notes files stay at or under 400 words (Findings, Gaps, Open questions; New sources excluded). Each agent returns at most 150 words and 8 bullets. Each agent writes only its own file; only the scout writes `01-sources*.md`.

## 7. One fix-up rule
- After the red team, run at most one fix-up round.
- Map each must-fix row to its owner by the `file` column: `notes/<agent>.md` goes to that agent, `01-sources.md` to the scout.
- Re-spawn only those agents, with the rows to fix. Then go on to the editor.
- A failed sign-off gets no second round. Fix trivial format slips yourself. Otherwise sign off anyway, with each unmet item listed under Open questions.

## 8. Sign-off checklist
- All headings from `report-standards` are present, in order.
- Every finding has a citation (`[S<n>]` or an agent-added ID such as `[SB1]`) and a date.
- Confidence labels are kept, and gaps are listed rather than guessed.
- The Editor writes `03-report-draft.md`. Promote it with one call, never retype it: `mv <job>/03-report-draft.md <job>/REPORT.md`.
- Run `wc -w <job>/REPORT.md`. Caps: brief 600; deep-dive, compare and landscape 2,000. If over by more than 10%, do one trim pass yourself with Edit: cut low-value bullets, do not rewrite, do not respawn the Editor. Then sign off.
- Print at most 150 words plus the output path.

## 9. KB write-back (after sign-off; the Director writes it, no agent)
- Path: `kb/companies/<slug>.md`, `kb/themes/<slug>.md` or `kb/tech/<slug>.md`, the same file the KB check read. Run `mkdir -p` on its folder first.
- Frontmatter: `updated: YYYY-MM-DD` (today) and `last_job: research/<folder>`.
- Body: at most 40 bullets, each `<fact> — (YYYY-MM-DD, <url>)`, taken only from the signed-off output and its Sources. No unsourced or undated facts.
- Existing entry: replace facts that changed, keep the rest, drop the oldest if over 40. Never delete the file.

## 10. Project mode (`/tech-select`, `/api-research`, `/feature-scan`, `/feasibility`)
- The Director runs on the caller's model. Pass `model: "sonnet"` on every non-scout spawn; the scout keeps its own model (haiku).
- Tech architect: always `model: "sonnet"`.
- Red team only when `--review` is in the arguments. Strip `--review` from the topic before slugging. Without it, never spawn the red team.
- KB: `kb/tech/<slug>.md`, fresh under 60 days. Output: the Editor writes `HANDOFF.md` directly (no rename) in the `report-standards` layout; sign-off checks its 6 headings and `wc -w` at most 500.
