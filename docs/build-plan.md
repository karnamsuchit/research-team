# Tech Research Factory — Build Plan

> **Update, 2026-12-08:** Sonnet is now the highest model used by agents and commands. Where this document says Opus, read Sonnet. The agent files and `scripts/check-plugin.sh` are current.

A multi-agent research team for researching tech companies, built on Claude Code subagents with model tiering. It is packaged as a **plugin** so a future **Software Factory** can reuse the same team for project research.

---

## 1. How it works

You give a research question or a company name to the **Research Director**. The Director:

1. Writes a research brief.
2. Sends a fast **Scout** to gather raw sources.
3. Runs the **specialists** in parallel, each covering its own area.
4. Has a **Red Team** reviewer check their findings for gaps and errors.
5. Has an **Editor** turn everything into one final report.

Each agent is a Claude Code subagent: a Markdown file in `agents/` whose YAML frontmatter sets its `model`, `effort`, `tools`, `skills` and `maxTurns`.

**Important:** the Director is *not* a separate agent. Its orchestration steps live inside the slash commands and the `research-method` skill, so whichever main session runs a command acts as the director. That session is the research project's own session, or the Software Factory's lead agent once the plugin is installed there.

---

## 2. The team (model tiers)

All agent names carry the `rt-` prefix, so they don't clash with Software Factory agents.

| Agent | Model | Effort | What it does | Preloaded skills |
|---|---|---|---|---|
| **Research Director** (main session, via commands) | opus | high | Scopes the question, writes the brief, assigns work, resolves conflicts, signs off | research-method, report-standards |
| `rt-business-strategist` | opus | high | Business model, competitive moat, go-to-market, strategy, partnerships, M&A | business-frameworks, source-standards |
| `rt-tech-architect` | opus | high | Tech stack, architecture, engineering quality, open source, patents, AI/infra choices, technical risk | tech-due-diligence, source-standards |
| `rt-market-analyst` | sonnet | medium | Market size (TAM/SAM/SOM), competitor map, trends, regulation | market-sizing, source-standards |
| `rt-product-analyst` | sonnet | medium | Features, pricing, user experience, reviews, roadmap signals | product-teardown, source-standards |
| `rt-scout` | haiku | low | Fast first sweep: news, websites, filings, docs. Saves raw sources only, no analysis | source-standards |
| `rt-red-team` | opus | high | Fact-checks claims, finds weak evidence, argues the opposite case, flags gaps | source-standards, red-team-checklist |
| `rt-editor` | sonnet | medium | Writes the final report in the house format and keeps citations intact | report-standards |

**Why the models are split this way:**
- **Opus** handles judgment: strategy, architecture, adversarial review.
- **Sonnet** handles structured analysis.
- **Haiku** handles high-volume gathering.

**Tools:**
- Subagents get `WebSearch, WebFetch, Read, Write`.
- `rt-red-team` gets `Read, WebSearch` and no Write except its own notes file.
- No subagent gets the `Agent` tool. Only the main session spawns agents, so nothing spawns a chain of helpers.

---

## 3. Credit-saving rules (apply to every agent)

- `omitClaudeMd: true` on every subagent, so each spawn skips loading CLAUDE.md.
- Set `maxTurns` on every agent: Scout 8, specialists 10, Red Team 6, Editor 6.
- Caps in every agent prompt: **≤4 searches and ≤2 page fetches** for specialists, **≤6 searches and ≤3 fetches** for the Scout. Use search snippets first and fetch only primary sources.
- **Fetch once, reuse.** Specialists read `01-sources.md` before they search anything.
- **Short handoffs.** Agents write details to their notes file (≤400 words, bullets) and return a summary of **≤150 words** to the main session.
- **Small skills.** Keep each `SKILL.md` under about 60 lines, because preloaded skills are injected in full at every spawn.
- **Knowledge base first.** Check `kb/` before any web search and reuse recent entries.
- Start a fresh session for each research job.
- **Budget option:** if credits run short, move `rt-business-strategist` and `rt-tech-architect` to `sonnet` and keep Opus only for the Director and Red Team.

---

## 4. Skills library (`skills/<name>/SKILL.md`)

| Skill | Contents |
|---|---|
| `source-standards` | Source ranking (primary > reputable press > blogs), citation format, a date on every fact, confidence labels High/Med/Low, search-before-fetch rule |
| `research-method` | Director playbook: brief template, how to break a question into parts, agent assignment, when to stop, the pipeline steps |
| `business-frameworks` | Porter's Five Forces, 7 Powers, business model canvas, SWOT. Short guidance each |
| `tech-due-diligence` | Stack, scalability, security posture, tech debt signals, GitHub activity, patents, AI capabilities |
| `market-sizing` | Top-down and bottom-up TAM/SAM/SOM, competitor matrix template |
| `product-teardown` | Feature matrix, pricing breakdown, how to mine reviews |
| `red-team-checklist` | Unsupported claims, stale data, survivorship bias, conflicting sources, missing angles |
| `report-standards` | `REPORT.md` layout, `HANDOFF.md` layout, 150-word summary format |

---

## 5. Commands

### Company and market research

| Command | Who runs | Use for |
|---|---|---|
| `/ask <question>` | Main session + the single best-fit agent | Anything ad hoc. Cheapest |
| `/brief <company>` | Scout → Business + Tech (parallel) → Editor | Quick 1-page snapshot |
| `/deep-dive <company>` | Scout → Business, Tech, Market, Product → Red Team → Editor | Investment- or partnership-grade report |
| `/compare <A> <B> [C]` | One Scout pass per company → specialists compare from the files | Head-to-head comparison |
| `/landscape <theme>` | Scout → Market + Tech lead, others support → Editor | Sector maps, e.g. "AI coding tools" |

### Project research (used by the Software Factory)

These run on cheaper models by default: Scout on Haiku, everything else on Sonnet. Use per-invocation model overrides so the Tech Architect runs on Opus only for architecture decisions. Red Team runs only with `--review`.

| Command | Lead + support | Produces |
|---|---|---|
| `/tech-select <need>` | Tech Architect + Scout | Comparison of libraries, frameworks or services on maturity, license, maintenance, cost and fit, with one recommendation |
| `/api-research <service>` | Scout + Tech Architect | Auth, rate limits, pricing, SDKs, known problems |
| `/feature-scan <product idea>` | Product + Market | Competitors' features and pricing, turned into a list of requirements |
| `/feasibility <idea>` | Business + Tech (+ Red Team with `--review`) | Go / no-go, with risks and an effort signal |

---

## 6. Pipeline (`/deep-dive`)

1. **Knowledge-base check:** read `kb/companies/<name>.md`. If it is under 30 days old, research only what has changed.
2. **Scope:** write `00-brief.md`. It holds the question, the sub-questions, which agent owns each one, and what "done" means.
3. **Gather:** `rt-scout` saves links and key snippets to `01-sources.md`.
4. **Analyze:** Business, Tech, Market and Product run in parallel. Each reads `01-sources.md`, fills gaps within its caps, and writes `notes/<agent>.md` with findings, evidence, confidence and open questions.
5. **Challenge:** `rt-red-team` reviews the notes and writes `02-redteam.md`. At most **one** fix-up round for must-fix items.
6. **Synthesize:** `rt-editor` writes `REPORT.md`, and the main session signs off.
7. **Remember:** update `kb/companies/<name>.md` with the key facts and their dates.

Project modes follow the same flow with fewer agents. They end with `HANDOFF.md` and an update to `kb/tech/` (entries under 60 days old are reused).

---

## 7. Output formats

### `REPORT.md` (company research)

Executive summary → Key findings → Business → Technology → Market → Product → Risks → Open questions → Sources.

### `HANDOFF.md` (project research — one page max, fixed headings)

```
## Recommendation      (one line)
## Options considered  (table)
## Constraints         (licenses, limits, costs, versions)
## Risks
## Open questions
## Sources
```

The Software Factory's planner or architect reads only `HANDOFF.md`, never the raw notes.

---

## 8. Folder structure

```
research-factory/                 # plugin source + test workspace
├── .claude-plugin/plugin.json    # plugin manifest (name: research-team)
├── agents/                       # 7 rt-* subagent .md files
├── skills/<name>/SKILL.md        # 8 skills
├── commands/                     # ask, brief, deep-dive, compare, landscape,
│                                 # tech-select, api-research, feature-scan, feasibility
├── CLAUDE.md                     # short (≤80 lines): roster, rules, caps
├── research/<date>-<slug>/       # one folder per job (in the project that runs it)
│   ├── 00-brief.md  01-sources.md  02-redteam.md
│   ├── notes/<agent>.md
│   ├── REPORT.md  or  HANDOFF.md
└── kb/
    ├── companies/                # company facts, reused across runs
    ├── themes/                   # sector/landscape notes
    └── tech/                     # libraries, APIs, services, reused across projects
```

`research/` and `kb/` are created in whichever project runs the command.

---

## 9. Build phases for Claude Code

1. **Skeleton:** plugin manifest, folders, short `CLAUDE.md`, the `source-standards`, `report-standards` and `research-method` skills.
2. **Core team:** `rt-scout`, `rt-business-strategist`, `rt-tech-architect`, `rt-editor`, plus `/ask` and `/brief`. Test on one company and check the credit usage.
3. **Full team:** `rt-market-analyst`, `rt-product-analyst`, `rt-red-team`, the remaining skills, and `/deep-dive`.
4. **More modes:** `/compare`, `/landscape`, and writing back to the knowledge base.
5. **Project modes:** `/tech-select`, `/api-research`, `/feature-scan`, `/feasibility`, plus the `HANDOFF.md` template and `kb/tech/`.
6. **Plugin test:** install the plugin in an empty dummy repo and run `/tech-select "auth for a Next.js app"`. Check that `HANDOFF.md` comes out right and how many credits the run used.
7. **Tuning:** check cost and quality per agent. Lower the effort or model tier wherever quality holds, and raise it only where output is weak.

---

## 10. Open decisions

- **Data sources:** web only, or connect paid sources (e.g. Crunchbase, SEC APIs) through MCP servers? This changes the Scout setup.
- **Audience:** is the output for you, investors or a team? This sets the report tone and length.
- **Coverage gap:** there is no Financial or Talent analyst. If funding, revenue or leadership info is wanted, add it as a checklist section in `business-frameworks`.

---

## 11. Next: Software Factory integration

- Install the `research-team` plugin in the Software Factory repo.
- The Software Factory's planner or architect agent calls the project-research commands.
- Its requirements and design documents link to the relevant `HANDOFF.md`.
