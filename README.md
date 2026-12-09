<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/banner-dark.svg">
  <img src="docs/assets/banner-light.svg" alt="research-team: a Claude Code plugin. One command, a cited research report, a team of seven agents." width="100%">
</picture>

**Type one slash command, get a research report where every claim has a source, a date and a trust label.** A tiered team of seven AI agents does the work, and a red-team agent attacks the weak claims before you see them.

[![plugin checks](https://github.com/karnamsuchit/research-team/actions/workflows/check.yml/badge.svg)](https://github.com/karnamsuchit/research-team/actions/workflows/check.yml) [![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE) ![version](https://img.shields.io/badge/version-0.1.0-3dbdaa) ![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-3dbdaa)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/assets/research-dark.svg">
  <img src="docs/assets/research-light.svg" alt="A small pixel-art robot researcher tosses source cards onto a report, then stamps it CITED." width="520">
</picture>

```text
/research-team:brief Vercel     →  a one-page company snapshot, about 600 words, sources attached
```

![Replay of a real brief run: agents spawning, then the report summary](docs/assets/brief-replay.gif)

### Try it in 3 steps

1. Install and sign in to [Claude Code](https://docs.claude.com/en/docs/claude-code). Live runs use your Claude credits (a brief cost about $0.75 in my last test).
2. Run `claude --plugin-dir /path/to/research-team` from the folder where you want results.
3. Type `/research-team:brief <a company>`. It takes a few minutes. Allow web search and fetch when Claude asks, or the agents cannot gather sources.

Full setup and the cheaper `/ask` command are in [Quickstart](#quickstart).

---

## Why it exists

Asking a chat model "tell me about company X" or "which auth library should I use?" gets you a fluent answer with no sources, no dates and no sign of how sure it is. You can't tell a stale funding figure from a fresh one, or a vendor's own claim from an independent report.

research-team treats research as a pipeline with rules. Sources are gathered first, specialists analyse only what they can cite, an adversarial reviewer attacks the weak claims, and an editor assembles a report in a fixed layout. Model tiers, turn caps and search caps keep the cost bounded and visible, and a small knowledge base makes repeat questions cheaper.

## What it does

- **9 slash commands** in two families: company and market research (writes `REPORT.md`) and project decisions (writes a one-page `HANDOFF.md`).
- **7 specialised subagents** on mixed model tiers (Haiku for gathering, Sonnet for analysis and review), each with an explicit tool allow-list and none able to spawn other agents.
- **8 skills** that hold the shared rules: source ranking, citation format, report layouts, the red-team checklist and analysis frameworks.
- **Every claim is cited and dated**, for example `Series F ... [S1][S2][S3] (2025-09-30) - High`. Facts older than 12 months are flagged `(stale?)`, and gaps are listed instead of guessed.
- **A red team** fact-checks the notes, flags unsupported, stale, biased or conflicting claims, and argues the opposite case. One bounded fix-up round follows.
- **A knowledge base** (`kb/`): signed-off facts are written back with dates and URLs, and reused for 30 days (companies, themes) or 60 days (tech).
- **Hard cost controls**: per-agent `maxTurns`, per-agent search and fetch caps, word caps on notes and returns, and cheaper models for project commands.
- **Never overwrites**: each run gets its own dated folder (`-2`, `-3` on re-runs), with every intermediate file kept for audit.

## Commands

**Company and market research → `REPORT.md`**

| Command | What you get | Agents used |
|---|---|---|
| `/research-team:ask <question>` | A short answer in chat (at most 300 words) with links. Answers from the KB if it's fresh, otherwise uses exactly one agent. | one of: scout, business strategist, tech architect |
| `/research-team:brief <company>` | A one-page company snapshot (at most 600 words). | scout → business + tech (parallel) → editor |
| `/research-team:deep-dive <company>` | A full report (at most 2,000 words), red-teamed, with one fix-up round. | scout → 4 specialists (parallel) → red team → editor |
| `/research-team:compare <A> <B> [C]` | 2 or 3 companies side by side, with a comparison table. | scout → 4 specialists → editor |
| `/research-team:landscape <theme>` | A map of a market's players, with a sector-map table. | scout → 4 specialists → editor |

**Project decisions → `HANDOFF.md`** (add `--review` to bring in the red team)

| Command | What you get | Agents used |
|---|---|---|
| `/research-team:tech-select <need>` | 3 to 5 options compared, with one recommendation. | scout → tech architect → editor |
| `/research-team:api-research <service>` | Auth, rate limits, pricing, SDKs and known problems for an API. | scout → tech architect → editor |
| `/research-team:feature-scan <idea>` | Competitor features ranked by MoSCoW, plus a one-line MVP scope. | scout → market + product → editor |
| `/research-team:feasibility <idea>` | GO / NO-GO / GO WITH CONDITIONS, with an S/M/L/XL effort signal. | scout → business + tech → editor |

Running any command with no arguments prints its usage line and does nothing else: no spawns, no folder.

## Agents

<details>
<summary>The seven agents: model, role, tools and caps</summary>

| Agent | Model | Role (one line) | Tools | Caps |
|---|---|---|---|---|
| `rt-scout` | Haiku | Gathers and ranks raw sources into `01-sources.md`, primary first, with no analysis. | WebSearch, WebFetch, Read, Write | 6 searches, 3 fetches, 8 turns |
| `rt-business-strategist` | Sonnet | Business model, moat, go-to-market, partnerships, M&A, and a "Money & people" checklist. | WebSearch, WebFetch, Read, Write | 4 / 2, 10 turns |
| `rt-tech-architect` | Sonnet | Stack, architecture, engineering quality, AI and infra choices, technical risk, and project-mode option comparisons. | WebSearch, WebFetch, Read, Write | 4 / 2, 10 turns |
| `rt-market-analyst` | Sonnet | TAM/SAM/SOM, competitor map, trends and regulation. | WebSearch, WebFetch, Read, Write | 4 / 2, 10 turns |
| `rt-product-analyst` | Sonnet | Features, pricing, UX, review mining and roadmap signals. | WebSearch, WebFetch, Read, Write | 4 / 2, 10 turns |
| `rt-red-team` | Sonnet | Adversarial reviewer: fact-checks notes, flags weak or stale evidence, argues the opposite case. | Read, WebSearch, Write | 3 searches, 0 fetches, 6 turns |
| `rt-editor` | Sonnet | Merges notes into the report draft or `HANDOFF.md`. Adds no new claims and makes no web calls. | Read, Write | 6 turns |

Every agent sets `omitClaudeMd: true` and has an explicit `tools` list with no `Agent` or `Task`, so no subagent can spawn subagents. The main session acts as the **Director**: it plans, spawns, enforces caps and signs off.

</details>

## Skills

<details>
<summary>The eight skills that hold the shared rules</summary>

| Skill | One line |
|---|---|
| `research-method` | The Director's playbook: job folders, KB check, brief template, parallel spawning, caps, the one-fix-up rule, sign-off and KB write-back. |
| `source-standards` | How to rank, cite, date and label sources (`S<n>` line format, confidence rules, the thin-information rule). |
| `report-standards` | Fixed `REPORT.md` / `HANDOFF.md` layouts, word budgets per section, and the 150-word agent return format. |
| `red-team-checklist` | What counts as unsupported, stale, biased, conflicting or a missing angle, plus the `02-redteam.md` table format. |
| `business-frameworks` | Five Forces, 7 Powers, business model canvas, SWOT and the Money & people checklist. |
| `tech-due-diligence` | A checklist for judging a company's technology, and a rubric for comparing technology options. |
| `market-sizing` | Top-down and bottom-up TAM/SAM/SOM, a competitor matrix, and trend and regulation checks. |
| `product-teardown` | Feature matrix, pricing breakdown, review mining and roadmap signals. |

</details>

## Architecture

The `/deep-dive` pipeline, the fullest path:

```mermaid
flowchart TD
    U["User: /research-team:deep-dive Vercel"] --> D

    subgraph Director["Director (main session, research-method skill)"]
        D["Parse args, slug, disambiguate"] --> KB{"KB entry fresh?<br/>(&lt;30 days)"}
        KB -- yes --> DELTA["Research only what changed"]
        KB -- "no / stale" --> FULL["Full research"]
        DELTA --> BRIEF["Write 00-brief.md<br/>sub-questions → owner agents"]
        FULL --> BRIEF
    end

    BRIEF --> S["rt-scout · Haiku<br/>≤6 searches, ≤3 fetches (3 and 1 if KB fresh)<br/>→ 01-sources.md (≤25, primary first)"]

    S --> B["rt-business-strategist · Sonnet"]
    S --> T["rt-tech-architect · Sonnet"]
    S --> M["rt-market-analyst · Sonnet"]
    S --> P["rt-product-analyst · Sonnet"]

    B & T & M & P --> NOTES[("notes/*.md<br/>cited, dated, labelled<br/>≤400 words each")]

    NOTES --> R["rt-red-team · Sonnet<br/>≤3 searches, 0 fetches<br/>→ 02-redteam.md (≤5 must-fix)"]
    R --> FIX{"Must-fix rows?"}
    FIX -- yes --> REFIX["One fix-up round:<br/>re-spawn only the named agents"]
    FIX -- no --> E
    REFIX --> E["rt-editor · Sonnet<br/>no web calls<br/>→ 03-report-draft.md"]

    E --> SIGN["Director: mv → REPORT.md,<br/>wc -w, sign-off checklist"]
    SIGN --> OUT["REPORT.md"]
    SIGN --> WB[("kb/companies/vercel.md<br/>≤40 dated, sourced facts")]
```

**Data flow.** Agents hand off through files, not chat. Each agent writes only its own file (`01-sources.md` is the scout's alone; specialists write `notes/<agent>.md`) and returns at most 150 words to the Director, which keeps the main context small. The run folder is a complete audit trail:

```
research/2026-11-27-deep-dive-vercel/
  00-brief.md        the plan: question, entity, KB status, sub-questions → owners
  01-sources.md      every source: S<n> | title | url | publisher | date | type | snippet
  notes/             each specialist's cited findings, gaps and open questions
  02-redteam.md      claim | file | issue | severity | fix, plus the opposite case
  REPORT.md          the deliverable
```

**Project mode** (`/tech-select`, `/api-research`, `/feature-scan`, `/feasibility`) uses the same pipeline with fewer agents. The Director passes `model: "sonnet"` to every non-scout spawn. The red team runs only with `--review`.

## How sources are verified

Verification is built into the rules every agent loads, not left to the final report.

1. **Ranked sources.** Primary sources (company site, docs, filings, official repos, changelogs, pricing pages, patents) come first, then reputable press and analysts. Blogs and forums only fill gaps and can never support High confidence on their own.
2. **One source list, one owner.** The scout writes `01-sources.md` in a fixed line format with a publish date or `undated`. Specialists add new sources only in their own notes under IDs such as `SB1` or `ST1`, so every citation resolves to exactly one line.
3. **Every claim is cited, dated and labelled.**
   - **High**: a primary source, or two independent reputable sources, and less than 12 months old.
   - **Med**: one reputable secondary source, or a primary source older than 12 months.
   - **Low**: a blog, an undated source, a single unverified source, a conflict or an inference. Undated sources are capped at Low, and facts older than 12 months are flagged `(stale?)`.
4. **Conflicts are shown, not resolved silently.** When sources disagree, both are stated with their citations. You can see this in the sample's Open questions (two different ARR figures).
5. **Gaps are findings.** "Not found" is valid. Missing facts go under `## Gaps` and are never filled with a guess or an unsourced memory.
6. **Red team.** A Sonnet reviewer checks every key claim for six problems: unsupported, stale, biased (survivorship, vendor self-claims, small samples), conflicting, missing angle and label mismatch. It names the exact notes file for each must-fix, and only those agents are re-spawned.
7. **Sign-off checklist.** Before promoting the draft, the Director checks headings, citations, dates and labels, and runs `wc -w` against the word cap. The KB only stores facts from signed-off output, each with a date and URL.

## Sample output

An excerpt from a real `/research-team:brief Vercel` run (2026-12-08). The [full report](docs/samples/brief-vercel-REPORT.md) is 465 words, against a 600-word cap.

```markdown
## Executive summary
Treat Vercel as a well-funded company with real security risks to check before relying on it. It was valued at $9.3 billion in September 2025. Recent yearly revenue figures disagree, and none is audited. In 2026 it had a security breach, and its main software framework, Next.js, needed urgent fixes.

## Key findings
- Series F raised $300M, co-led by Accel and GIC, at a $9.3B valuation. [S2] (2025-09-30) (stale?) - Med
- Revenue run-rate conflicts: reportedly company-announced $500M+ (July), reported $600M (October). Unaudited. [SB3] (2026) - Low
- Sacra instead estimates $700M annualized revenue (November), up from $305M at end-2025. [S15] (2026) - Low
- An April breach compromised some customers' non-sensitive environment variables (stored settings). [S1] (2026-04-19) - High
- Competitive moat looks moderate (inference): Next.js fit helps, but price rivals are strong. [SB8] (undated) - Low
```

The labels show how far to trust each line: the primary-source security bulletin is **High**, while conflicting revenue estimates and the analyst's own inference are **Low**.

![The sample report rendered on GitHub](docs/assets/report-on-github.png)

With `--review`, the red team writes a table of problems ([full file](docs/samples/tech-select-02-redteam.md)):

![Red-team table with claim, file, issue, severity and fix](docs/assets/redteam-table.png)

## Quickstart

**Prerequisites:** [Claude Code](https://docs.claude.com/en/docs/claude-code) installed and signed in. Live runs use your Claude credits.

```bash
git clone https://github.com/karnamsuchit/research-team.git
cd your-project                                                # results are written here
claude --plugin-dir /path/to/research-team
```

Then, inside Claude Code:

```text
/research-team:ask "What does Vercel charge for its Pro plan?"   # cheapest
/research-team:brief Vercel
/research-team:tech-select "auth for a Next.js app" --review
```

Results land in `research/<date>-<command>-<topic>/`. After editing plugin files during a session, run `/reload-plugins`.

**Keeping costs down:** start with `/ask` or `/brief`. For a cheaper Director, use `claude --model sonnet --plugin-dir /path/to/research-team`; the agents keep their own model settings.

## Tests and quality gates

```bash
bash scripts/check-plugin.sh     # static rules checker (bash + awk, no Python)
claude plugin validate .         # Claude Code's own manifest and frontmatter check
```

`scripts/check-plugin.sh` enforces the spec as code with 8 rules:
- every agent's model, effort, tools, skills and `maxTurns` match the spec table;
- no agent can hold `Agent` or `Task`;
- size limits are met (skills ≤60 lines, agent bodies ≤60, commands ≤70);
- agents are referenced by their fully qualified names;
- project commands stay model-invocable;
- every preloaded skill exists.

QA proved the rules fail on deliberately broken copies: 9 negative tests plus 2 boundary checks, in `docs/qa-report.md`. Note that the checker validates frontmatter fields with awk, not a YAML parser, so `claude plugin validate .` is the authoritative check.

**Live runs** (2026-12-08, one each; costs are the CLI's estimates at API prices):

| Run | Cost (USD) | Wall time | Agents spawned |
|---|---|---|---|
| `/brief Vercel` | 0.77 | ~211 s | 4 (scout, business, tech, editor) |
| `/tech-select "auth for a Next.js app"` | 0.59 | ~170 s | 3 (scout, tech, editor) |

In these runs one agent made 5 searches against a cap of 4: search caps are instructions, not enforced limits. Earlier QA, including the bugs found and their root causes, is in `docs/qa-report.md`.

## How it was built

I built this plugin the way it works: with a team of AI agents under written rules and review gates. I directed it in Claude Code, acting as the manager.

- **Spec first.** `docs/build-plan.md` → `docs/spec.md` (binding; it opens with 8 open questions, each with a recommended default) → `docs/tasks.md`, split into 7 build phases. Each phase has a QA task with numbered acceptance criteria.
- **Separate roles.** The plan was executed task by task with subagent-driven development, and a separate QA engineer verified each phase, handing off through `docs/` files. QA never fixed code: each bug was routed back to its owning `BUILD-n` task, with fix options for the manager.
- **The spec is executable.** The agent roster table in the spec is also encoded in `scripts/check-plugin.sh`, so drift between design and implementation fails the check.
- **Real-world evidence over claims.** Live runs recorded cost, turns and tool calls per agent from the CLI's JSON events. When the editor couldn't write its file, the QA engineer traced the cause into Claude Code's own validation logic instead of guessing.
- **Designed for cost.** Model tiering, caps, a single fix-up round and KB reuse were all decisions made in the spec, with trade-offs recorded (for example, `/deep-dive`, `/compare` and `/landscape` are checked statically rather than run live, to save credits).
- **Decisions I made:** I built this to help me research skills and tools before choosing them. I wanted answers I could check, so findings carry sources, dates and confidence levels. A cheap model gathers the sources, and a red-team agent can challenge the conclusions.

**Known limitations.** `/brief` and `/tech-select` have been run live on the current version, and `/ask` on an earlier one. The other six commands are only checked statically. The red team has been run live once, through `/tech-select --review`. Agents can't count words, so word caps rely on section budgets plus a Director `wc -w` pass. There are no paid data sources (web only, by design for v1).

## Tech stack

Claude Code plugin system (`.claude-plugin/plugin.json`, `agents/`, `commands/`, `skills/`) · Claude Sonnet and Haiku subagents · WebSearch / WebFetch tools · Markdown prompt engineering · Bash + awk static checker

## Status and roadmap

**Status:** v0.1.0. Phases 1–2 QA'd, plus a post-fix smoke run. All 9 commands, 7 agents and 8 skills are implemented and pass the static checker.

**Roadmap** (from the spec and QA report):
- [ ] Live QA for `/deep-dive`, `/compare` and `/landscape` (ambiguous names, thin information, `-2` re-runs).
- [ ] CI: also run `claude plugin validate .` (CI runs `check-plugin.sh` today).
- [ ] Optional paid data sources via MCP (spec Q1, deferred).
- [ ] Callable by a "Software Factory" lead agent through `HANDOFF.md` (the spec's secondary user).

## License

[MIT](LICENSE)
