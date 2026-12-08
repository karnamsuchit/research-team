---
description: Research a third-party API or service and write a one-page, cited HANDOFF.md on auth, rate limits, pricing, SDKs and known problems.
argument-hint: <service> [--review]
allowed-tools: Bash(wc:*), Bash(mkdir:*)
---

Use the `research-team:research-method` and `research-team:report-standards` skills. You are the Director. This is a project-mode command: follow `research-method` section 10.

The input is: $ARGUMENTS

## Steps

1. **Review flag.** If `--review` appears anywhere in $ARGUMENTS, set review = yes and remove it. The rest is the service. If the service is then empty or only whitespace, print this usage line and stop. Spawn nothing and create no folder:
   `Usage: /research-team:api-research <service> [--review]`

2. **Slug.** Make a lowercase kebab-case slug of the service (at most 40 characters, without `--review`). If it is too vague to research and the input cannot settle it, ask the user one question before anything else.

3. **KB check.** Read `kb/tech/<slug>.md`. Fresh means `updated` is under 60 days old. If fresh, pass its path to every agent and limit the research to what changed since `updated`.

4. **Job folder.** Create `research/YYYY-MM-DD-api-research-<slug>/notes/` (add `-2`, `-3` if it exists; never touch an earlier run).

5. **Brief.** Write `00-brief.md` with all the headings from `research-method` section 5, including `## Architecture decision: yes/no`. Always `no`. Sub-questions for the tech architect: auth methods, rate limits, pricing and free tier, official SDKs and their versions, known problems (outages, breaking changes, common complaints), and 1 or 2 alternatives.

6. **Scout.** Spawn `research-team:rt-scout` alone, with **no** `model` override (it stays on haiku). Give it the job folder and KB path (if any). Caps: at most 6 searches and 3 fetches. It writes `01-sources.md`. Wait for it.

7. **Tech architect.** Spawn `research-team:rt-tech-architect` with `model: "sonnet"` (always `sonnet` for this command, even if the brief said yes). Tell it to prefer the service's own docs, status page and changelog.
   Each prompt gives the job folder, the agent's sub-questions, its caps (at most 4 searches and 2 fetches), the KB path (if any), and the rule to write only `notes/<agent-name>.md`.

8. **Red team (only if review = yes).** Spawn `research-team:rt-red-team` with `model: "sonnet"`, the job folder and caps (at most 3 searches, no fetches). It writes only `02-redteam.md`. There is no fix-up round in project mode: the editor carries open must-fix items into Risks. If review = no, skip this step and spawn no red team.

9. **Editor.** Spawn `research-team:rt-editor` with `model: "sonnet"` and the job folder. Tell it to write `HANDOFF.md` (directly; no rename) in the `report-standards` layout: exactly the 6 headings, at most 500 words, no web calls. Options considered is a table with one row per service (the service first, then any alternatives): service | auth | rate limits | pricing | SDKs | known problems. Recommendation says in one line whether to use the service and how.

10. **Sign-off.** Run `wc -w <job>/HANDOFF.md`. Check the 6 headings in order, the one-line Recommendation, and that every row and finding is cited and dated. The table has the auth, rate limits, pricing, SDKs and known problems columns. If it is over 550 words or a format slip is trivial, fix it yourself with one Edit pass; do not respawn the editor. Print at most 150 words (the Recommendation and any gaps) plus the path to `HANDOFF.md`.

11. **KB write-back.** Update `kb/tech/<slug>.md` as in `research-method` section 9: frontmatter `updated` and `last_job`, at most 40 dated, sourced facts from `HANDOFF.md`. Replace facts that changed and keep the rest.
