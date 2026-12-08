# research-team: dev and test workspace guide

This repo is both the `research-team` Claude Code plugin and its test workspace.
Note: a `CLAUDE.md` at a plugin root is NOT loaded when the plugin is installed
elsewhere. It only guides work in this repo. Every rule that must hold in an
install also lives in `skills/research-method` and in the agent prompts.

## Load the plugin

```
claude --plugin-dir .          # load from this folder
/reload-plugins                # after editing files
claude plugin validate .       # authoritative manifest check
bash scripts/check-plugin.sh   # static rules checker
```

Agents are `research-team:rt-<x>`. Commands are `/research-team:<cmd>`.
Skills are `research-team:<name>`.

## Roster (spec section 4)

| Agent | Model | Effort | Tools | Skills | maxTurns |
|---|---|---|---|---|---|
| rt-scout | haiku | low | WebSearch, WebFetch, Read, Write | source-standards | 8 |
| rt-business-strategist | sonnet | high | WebSearch, WebFetch, Read, Write | business-frameworks, source-standards | 10 |
| rt-tech-architect | sonnet | high | WebSearch, WebFetch, Read, Write | tech-due-diligence, source-standards | 10 |
| rt-market-analyst | sonnet | medium | WebSearch, WebFetch, Read, Write | market-sizing, source-standards | 10 |
| rt-product-analyst | sonnet | medium | WebSearch, WebFetch, Read, Write | product-teardown, source-standards | 10 |
| rt-red-team | sonnet | high | Read, WebSearch, Write | source-standards, red-team-checklist | 6 |
| rt-editor | sonnet | medium | Read, Write | report-standards | 6 |

Every agent has `omitClaudeMd: true` and an explicit `tools` list with no
`Agent` or `Task`. No subagent spawns subagents.

## Credit rules

- Search and fetch caps: specialists at most 4 searches and 2 fetches; scout at
  most 6 and 3; red team at most 3 searches and 0 fetches; editor no web calls.
- Notes: 400 words over Findings, Gaps, Open questions (New sources excluded). Returns: 150 words, 8 bullets.
- The Editor writes `03-report-draft.md`; the Director runs `mv` to `REPORT.md`
  (Claude Code blocks subagent writes to REPORT*.md).
- Search snippets first; fetch only primary sources; fetch once, reuse.
- Agents write only their own file. Only the scout writes `01-sources.md`.
- At most one fix-up round after the red team, re-spawning only the agents
  named in must-fix rows.
- Project-mode commands pass `model: "sonnet"` on every non-scout spawn.
- Reuse the KB: fresh if under 30 days (companies, themes) or 60 days (tech).
- Live runs cost credits. Cheap set only: `/ask`, `/brief`, and
  `/tech-select "auth for a Next.js app"`. Do not run `/deep-dive`,
  `/compare` or `/landscape` live; check them statically.

## Budget option

To cut cost further, run company commands with a cheaper Director, for example
`claude --model sonnet --plugin-dir .`, or set a lower `effort`. Agent models
stay as in the roster unless the spec section 4 table is changed along with
`scripts/check-plugin.sh`.

## Size limits

SKILL.md at most 60 lines; agent body at most 60 lines; command at most 70
lines; this file at most 80 lines. Skill and command `description` is one
sentence.

## Git

Commit small and often. Never add Co-Authored-By Claude or any AI attribution
to commits or pull requests. The `research/` folder is job output and is
git-ignored.

## Docs

- `docs/spec.md` is binding. `docs/tasks.md` is the plan.
- `docs/qa-report.md` and `docs/owner-review.md` hold test findings.
