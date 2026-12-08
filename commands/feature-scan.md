---
description: Scan competing products for a product idea and write a one-page, cited HANDOFF.md with a MoSCoW requirements table and a one-line MVP scope.
argument-hint: <product idea> [--review]
allowed-tools: Bash(wc:*), Bash(mkdir:*)
---

Use the `research-team:research-method` and `research-team:report-standards` skills. You are the Director. This is a project-mode command: follow `research-method` section 10.

The input is: $ARGUMENTS

## Steps

1. **Review flag.** If `--review` appears anywhere in $ARGUMENTS, set review = yes and remove it. The rest is the product idea. If the product idea is then empty or only whitespace, print this usage line and stop. Spawn nothing and create no folder:
   `Usage: /research-team:feature-scan <product idea> [--review]`

2. **Slug.** Make a lowercase kebab-case slug of the product idea (at most 40 characters, without `--review`). If it is too vague to research and the input cannot settle it, ask the user one question before anything else.

3. **KB check.** Read `kb/tech/<slug>.md`. Fresh means `updated` is under 60 days old. If fresh, pass its path to every agent and limit the research to what changed since `updated`.

4. **Job folder.** Create `research/YYYY-MM-DD-feature-scan-<slug>/notes/` (add `-2`, `-3` if it exists; never touch an earlier run).

5. **Brief.** Write `00-brief.md` with all the headings from `research-method` section 5, including `## Architecture decision: yes/no`. Always `no`. Sub-questions: product analyst owns which competitors exist and which features each has, their pricing and review complaints; market analyst owns the target customer, segment size signals and any regulation.

6. **Scout.** Spawn `research-team:rt-scout` alone, with **no** `model` override (it stays on haiku). Give it the job folder and KB path (if any). Caps: at most 6 searches and 3 fetches. It writes `01-sources.md`. Wait for it.

7. **Specialists, in parallel.** In a single message, make both Agent calls, each with `model: "sonnet"`:
   - `research-team:rt-product-analyst`: include the requirements table from `product-teardown`.
   - `research-team:rt-market-analyst`
   Each prompt gives the job folder, the agent's sub-questions, its caps (at most 4 searches and 2 fetches), the KB path (if any), and the rule to write only `notes/<agent-name>.md`.

8. **Red team (only if review = yes).** Spawn `research-team:rt-red-team` with `model: "sonnet"`, the job folder and caps (at most 3 searches, no fetches). It writes only `02-redteam.md`. There is no fix-up round in project mode: the editor carries open must-fix items into Risks. If review = no, skip this step and spawn no red team.

9. **Editor.** Spawn `research-team:rt-editor` with `model: "sonnet"` and the job folder. Tell it to write `HANDOFF.md` (directly; no rename) in the `report-standards` layout: exactly the 6 headings, at most 500 words, no web calls. Options considered is the requirements table: feature | competitors that have it | MoSCoW priority. Recommendation is the one-line MVP scope (the Must features).

10. **Sign-off.** Run `wc -w <job>/HANDOFF.md`. Check the 6 headings in order, the one-line Recommendation, and that every row and finding is cited and dated. Every row has a MoSCoW priority, and the Recommendation is a one-line MVP scope. If it is over 550 words or a format slip is trivial, fix it yourself with one Edit pass; do not respawn the editor. Print at most 150 words (the Recommendation and any gaps) plus the path to `HANDOFF.md`.

11. **KB write-back.** Update `kb/tech/<slug>.md` as in `research-method` section 9: frontmatter `updated` and `last_job`, at most 40 dated, sourced facts from `HANDOFF.md`. Replace facts that changed and keep the rest.
