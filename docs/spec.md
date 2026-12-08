# Tech Research Factory (`research-team` plugin): Spec

> **Update, 2026-12-08:** Sonnet is now the highest model used by agents and commands. Where this document says Opus, read Sonnet. The agent files and `scripts/check-plugin.sh` are current.

Source plan: `docs/build-plan.md`. This spec settles what gets built, the exact file contents each file must carry, and how each build phase is accepted. Where this spec differs from the plan, it says so and gives the reason (mostly in "Platform facts verified").

---

## 0. Open questions for the user

Each item has a recommended default. If the user doesn't answer, the build goes ahead with the default.

| # | Question | Recommended default | What it changes |
|---|---|---|---|
| Q1 | **Data sources** (plan §10): web only, or paid sources (Crunchbase, SEC APIs) via MCP? | **Web only** for v1. MCP servers can't be declared in a plugin agent's frontmatter (it's ignored). They would have to be plugin-level `.mcp.json`, and some need paid keys. Revisit after Phase 7. | Scout tools and prompt. |
| Q2 | **Audience** (plan §10): you, investors, or a team? | **You plus a small internal team**: plain, decision-first, short. `/brief` ≤ 600 words, `/deep-dive` ≤ 2,000 words, every claim cited. | Report tone and length caps in `report-standards`. |
| Q3 | **Financial/talent coverage** (plan §10): add funding, revenue and leadership info? | **Yes, as a short "Money & people" checklist** in `business-frameworks` (funding rounds, revenue signals, headcount trend, key leaders), public sources only, Low confidence unless there's a primary source. No new agent. | One more checklist in a skill, one more subsection under Business in REPORT.md. |
| Q4 | **Live test runs cost credits.** Phases 2 to 7 each need real runs (`/brief`, `/deep-dive`, and so on). May QA run them, and is there a spend ceiling? | Yes, one run per command per phase, plus one re-run after fixes. The Manager asks before each phase's live runs. Ceiling to be set by the user (no default). | Whether the QA tasks marked **COSTS CREDITS** can run. |
| Q5 | **Test company** for the Phase 2 to 4 runs. | One well-documented public tech company the user knows well, so the owner can judge accuracy. Default: **Vercel** for `/brief` and `/deep-dive`, **Vercel vs Netlify** for `/compare`, **"AI coding tools"** for `/landscape`. | Test inputs only. |
| Q6 | **Red Team write limit.** Claude Code can't limit Write to a single file (see F7). | Give `rt-red-team` `Read, WebSearch, Write`. Its prompt says it may write only `02-redteam.md`, and QA checks for stray files. Alternative: no Write at all, and the main session saves the review text, which costs more main-session tokens. | `rt-red-team` tools. |
| Q7 | **Command format.** Claude Code now calls `commands/` the "older format" and prefers skills (F9). | **Keep `commands/*.md`** as the plan says. It's fully supported, takes the same frontmatter, and keeps commands visibly separate from the 8 knowledge skills. | File layout only. |
| Q8 | **Phase 6 install method.** | `claude --plugin-dir <path-to-research-factory>` in the dummy repo. A local marketplace (`/plugin install`) is out of scope until the Software Factory work (plan §11). | Phase 6 steps. |

---

## 1. Problem and goal

The user wants repeatable, cited tech-company and project research that costs as little as possible. The approach is a team of Claude Code subagents on mixed model tiers, run from slash commands. The team ships as a plugin (`research-team`) so a later **Software Factory** repo can install it and call the project-research commands, then read only `HANDOFF.md`.

**Users**
- **The owner/researcher** (primary): runs company and market commands in a fresh session.
- **The Software Factory lead agent** (secondary, later): calls `/tech-select`, `/api-research`, `/feature-scan` and `/feasibility`, and reads `HANDOFF.md`.
- **A non-technical reader** (for example, a busy business owner): reads `REPORT.md` and must understand the summary without jargon.

**Goals**
1. One command gives a cited report in a fixed layout.
2. Credit use stays bounded: model tiering, turn caps, search caps, short handoffs, and knowledge-base reuse.
3. The plugin works the same in this repo and in any other repo that installs it.

**Non-goals (v1)**
- Paid data sources or MCP servers (unless the user decides otherwise on Q1).
- A Financial or Talent analyst agent (covered by the checklist instead, Q3).
- Any UI, database, scheduling, or automatic re-research.
- Publishing to a marketplace.

**Anti-goals** (failure even if it technically runs)
- Claims with no source or no date.
- Agents inventing facts when sources are thin, instead of marking gaps.
- Subagents spawning their own subagents.
- One run quietly burning far more than the cost caps allow.

---

## 2. Platform facts verified

Checked against the official Claude Code docs on 2026-11-27. Installed version: **2.1.332**, which meets every minimum below.

| # | Plan assumption | Verdict | Exact fact | Source |
|---|---|---|---|---|
| F1 | Subagent `model` field | **Supported** | `sonnet`, `opus`, `haiku`, `fable`, a full model ID, or `inherit`. | https://code.claude.com/docs/en/sub-agents |
| F2 | `effort` field | **Supported** | `low`, `medium`, `high`, `xhigh`, `max`. Overrides the session effort, but not the `CLAUDE_CODE_EFFORT_LEVEL` env var. | https://code.claude.com/docs/en/sub-agents |
| F3 | `tools` field | **Supported** | Allowlist, as a comma-separated string or YAML list. If omitted, the agent inherits all tools, **including `Agent`**. `disallowedTools` is the denylist. | https://code.claude.com/docs/en/sub-agents |
| F4 | `skills` field (preload) | **Supported, with one uncertainty** | Injects the full skill content at startup (up to 32 names). A missing skill is skipped with only a debug-log warning. The docs don't say whether a plugin agent must list plugin skills by **bare name** or as **`research-team:<skill>`**. A third-party issue tracker reports a Feb 2026 bug (marked fixed) where plugin agents silently failed to preload plugin skills. **Workaround:** use bare names, and QA-2 tests it empirically. If the skill content isn't injected, switch every agent to `research-team:<skill>`. | https://code.claude.com/docs/en/sub-agents ; https://claudeissues.com/issue/25834-plugin-agent-skills-frontmatter-silently-fails-to-inject-skill-content |
| F5 | `maxTurns` | **Supported** (camelCase, exact spelling) | When the cap is hit, the agent stops and its output is marked partial. | https://code.claude.com/docs/en/sub-agents |
| F6 | `omitClaudeMd: true` | **Supported** (v2.1.271+) | Skips user, project and local CLAUDE.md. Managed policy files still load. | https://code.claude.com/docs/en/sub-agents |
| F7 | Red Team "no Write except its own notes file" | **Not supported as stated** | `tools` takes tool names only, with no path scoping. Plugin agents ignore `hooks`, so a per-agent PreToolUse guard isn't possible. **Workaround:** see Q6 (a prompt rule plus a QA check). | https://code.claude.com/docs/en/sub-agents ; https://code.claude.com/docs/en/plugins/components |
| F8 | "No subagent gets `Agent`" | **Supported, but must be explicit** | By default a subagent *can* spawn subagents, up to 3 levels deep. Every rt-* agent therefore **must** have an explicit `tools` list without `Agent`. (`Task` is the old name, still accepted as an alias.) | https://code.claude.com/docs/en/sub-agents |
| F9 | Plugin layout and manifest | **Supported** | The manifest is at `.claude-plugin/plugin.json`, and only `name` is required. `agents/`, `skills/<name>/SKILL.md` and `commands/` sit at the plugin root and are auto-discovered. `commands/` is the "older format; prefer skills" but still works and takes the same frontmatter as skills. `claude plugin validate .` is the authoritative check. | https://code.claude.com/docs/en/plugins-reference ; https://code.claude.com/docs/en/plugins/components |
| F10 | Namespacing | **Supported, affects naming** | Everything is namespaced under the plugin name. Agents are `research-team:rt-scout`, commands are `/research-team:brief`, and skills are `research-team:source-standards`. A bare `/brief` also works if nothing else uses that name. **Commands must spawn agents by their full name `research-team:rt-<x>`.** | https://code.claude.com/docs/en/plugins/components ; https://code.claude.com/docs/en/skills |
| F11 | Plugin agent fields | **Mostly supported** | Supported in plugin agents: `name, description, model, effort, maxTurns, tools, disallowedTools, skills, memory, background, omitClaudeMd, isolation, color`. **Ignored**: `permissionMode, hooks, mcpServers, initialPrompt`. | https://code.claude.com/docs/en/plugins/components |
| F12 | Short `CLAUDE.md` shipped in the plugin | **Not supported as plugin context** | "A `CLAUDE.md` at the plugin root isn't loaded as context", and `claude plugin validate` warns about it. **Workaround:** keep `CLAUDE.md` (≤80 lines) as the dev and test-workspace guide for *this* repo, where it loads as project CLAUDE.md. Every rule that must hold when the plugin is installed elsewhere also lives in `research-method` and in the agent prompts. The validator warning for CLAUDE.md is expected and accepted. | https://code.claude.com/docs/en/plugins/components |
| F13 | `$ARGUMENTS` in commands | **Supported** | `$ARGUMENTS` is the full argument string. `$ARGUMENTS[N]` and `$N` give 0-based positional arguments. If no placeholder is used, Claude Code appends `ARGUMENTS: <input>`. Frontmatter: `description`, `argument-hint`, `model`, `effort`, `allowed-tools`, `disable-model-invocation`. | https://code.claude.com/docs/en/skills |
| F14 | "Per-invocation model overrides" for spawned agents | **Supported** | The Agent tool call takes a `model` parameter (**aliases only**: `sonnet`, `opus`, `haiku`, not full IDs or `inherit`) and an `effort` parameter (v2.1.292+). Both override the agent's frontmatter. Commands do this by **telling the main session in prose** to pass `model: "sonnet"` when spawning. | https://code.claude.com/docs/en/sub-agents |
| F15 | Small skills (≤60 lines) | **Fine** | The docs' limit is 500 lines. Keeping ≤60 still matters because preloaded skills are injected in full at every spawn. Every non-hidden skill's description also sits in context on every turn, so keep descriptions to 1 or 2 lines. | https://code.claude.com/docs/en/skills |
| F16 | Local testing | **Supported** | `claude --plugin-dir <path>` loads the plugin, `/reload-plugins` reloads it after edits, and `claude plugin validate <path>` checks it. | https://code.claude.com/docs/en/plugins/components |
| F17 | Editor writes `REPORT.md` | **Blocked** (found in QA-2) | Claude Code refuses any subagent Write to a file named `^(REPORT\|SUMMARY\|FINDINGS\|ANALYSIS).*\.md$` (case-insensitive). The Editor writes `03-report-draft.md` and the Director renames it with `mv` to `REPORT.md`. | QA-2 binary check |

**Consequences built into this spec**
- Each agent has an explicit `tools` list, with no `Agent`.
- Commands reference agents as `research-team:rt-*`.
- `business-frameworks` and `tech-due-diligence` move **from Phase 3 to Phase 2**, because the Phase 2 agents preload them (F4 skips missing skills silently).
- Project-research commands must **not** set `disable-model-invocation: true`, because the Software Factory's agent must be able to invoke them. Company commands may set it to save context.

---

## 3. Files to produce

All paths are relative to the repo root `D:\try\research-factory\`, which is both the plugin root and the test workspace.

| Path | Purpose | Phase |
|---|---|---|
| `.claude-plugin/plugin.json` | Manifest: `name: research-team`, `version: 0.1.0`, `description`, `author.name`. No component path keys, so the default folders are scanned. | 1 |
| `CLAUDE.md` | ≤80 lines. Dev/test-workspace guide: roster table, credit rules, caps, how to load the plugin (`claude --plugin-dir .`), the budget option. Not loaded by installs (F12). | 1 |
| `README.md` | Plain-language guide: what it is, install, each command with one example, where the outputs land, the budget option. Written so a non-technical reader can run `/research-team:brief`. | 1 (stub), 6 (final) |
| `.gitignore` | Ignores `research/` (job output). | 1 |
| `kb/companies/.gitkeep`, `kb/themes/.gitkeep`, `kb/tech/.gitkeep` | KB skeleton for this test workspace. | 1 |
| `scripts/check-plugin.sh` | Static checker (bash). Checks the rules in §9 and prints `PASS`/`FAIL` per check, exiting non-zero on any FAIL. Not a plugin component. | 1 |
| `skills/source-standards/SKILL.md` | Source ranking, citation format, dates, confidence labels, search-before-fetch, 01-sources format. | 1 |
| `skills/report-standards/SKILL.md` | REPORT.md layout, 150-word summary format, notes format, HANDOFF.md layout (from Phase 5). | 1 (+5) |
| `skills/research-method/SKILL.md` | Director playbook: folder naming, KB check, brief template, assignment, caps to pass, fix-up rule, sign-off checklist, KB write-back (Phase 4), project-mode model rules (Phase 5). | 1 (+4, +5) |
| `skills/business-frameworks/SKILL.md` | Five Forces, 7 Powers, business model canvas, SWOT, and the "Money & people" checklist (Q3). | 2 |
| `skills/tech-due-diligence/SKILL.md` | Stack, scalability, security posture, tech debt signals, GitHub activity, patents, AI capabilities; for project mode, maturity, license, maintenance, cost and fit. | 2 |
| `skills/market-sizing/SKILL.md` | Top-down and bottom-up TAM/SAM/SOM, competitor matrix template. | 3 |
| `skills/product-teardown/SKILL.md` | Feature matrix, pricing breakdown, review mining. | 3 |
| `skills/red-team-checklist/SKILL.md` | Unsupported claims, stale data, survivorship bias, conflicting sources, missing angles; 02-redteam format. | 3 |
| `agents/rt-scout.md` | Scout. | 2 |
| `agents/rt-business-strategist.md` | Business specialist. | 2 |
| `agents/rt-tech-architect.md` | Tech specialist. | 2 |
| `agents/rt-editor.md` | Editor. | 2 |
| `agents/rt-market-analyst.md` | Market specialist. | 3 |
| `agents/rt-product-analyst.md` | Product specialist. | 3 |
| `agents/rt-red-team.md` | Red Team. | 3 |
| `commands/ask.md`, `commands/brief.md` | Commands. | 2 |
| `commands/deep-dive.md` | Command. | 3 |
| `commands/compare.md`, `commands/landscape.md` | Commands. | 4 |
| `commands/tech-select.md`, `commands/api-research.md`, `commands/feature-scan.md`, `commands/feasibility.md` | Project-mode commands. | 5 |
| `docs/qa-report.md` | QA results per phase, including credit/turn readings (QA owns it). | 1 to 7 |
| `docs/owner-review.md` | Owner usability review (business-owner-mom). | 7 |

Size rules: each `SKILL.md` ≤60 lines (including frontmatter), each agent body ≤60 lines, each command ≤70 lines, `CLAUDE.md` ≤80 lines. Skill and command `description` values are one sentence.

---

## 4. Agent frontmatter (exact)

All rt-* agents share `omitClaudeMd: true` and an explicit `tools` list with no `Agent`. Skills are listed by bare name (F4 fallback: `research-team:<name>`).

| File | `name` | `model` | `effort` | `tools` | `skills` | `maxTurns` |
|---|---|---|---|---|---|---|
| rt-scout.md | rt-scout | haiku | low | WebSearch, WebFetch, Read, Write | [source-standards] | 8 |
| rt-business-strategist.md | rt-business-strategist | opus | high | WebSearch, WebFetch, Read, Write | [business-frameworks, source-standards] | 10 |
| rt-tech-architect.md | rt-tech-architect | opus | high | WebSearch, WebFetch, Read, Write | [tech-due-diligence, source-standards] | 10 |
| rt-market-analyst.md | rt-market-analyst | sonnet | medium | WebSearch, WebFetch, Read, Write | [market-sizing, source-standards] | 10 |
| rt-product-analyst.md | rt-product-analyst | sonnet | medium | WebSearch, WebFetch, Read, Write | [product-teardown, source-standards] | 10 |
| rt-red-team.md | rt-red-team | opus | high | Read, WebSearch, Write (Q6) | [source-standards, red-team-checklist] | 6 |
| rt-editor.md | rt-editor | sonnet | medium | Read, Write | [report-standards] | 6 |

**Planner's call:** the Editor gets no web tools. It only synthesizes, and adding web tools would invite new, unchecked claims. Tell me if you want it to have them.

`description`: one sentence saying what the agent does and that it is spawned by research-team commands. Example: "Fast first-pass source gatherer for research-team jobs; saves raw sources only, no analysis."

**Every agent body must state:**
1. Its role and owned sub-questions (taken from the plan's §2 table).
2. **Caps:** specialists get ≤4 WebSearch and ≤2 WebFetch. Scout gets ≤6 and ≤3. Red Team gets ≤3 WebSearch, no fetch. Editor makes no web calls. Use search snippets first, and fetch only primary sources.
3. **Inputs:** the job folder path given in the spawn prompt. It reads `00-brief.md`, then `01-sources.md`, before any search ("fetch once, reuse"), and reads the KB entry path if one is given.
4. **Writes:** only its own file. Scout writes `01-sources.md` (or `01-sources-<slug>.md` in `/compare`), specialists write `notes/<agent-name>.md`, Red Team writes `02-redteam.md`, Editor writes `03-report-draft.md` (the Director renames it to `REPORT.md`) or `HANDOFF.md`. **No agent edits another agent's file**, including `01-sources.md`, because specialists run in parallel.
5. **Return:** a summary of ≤150 words in the format from `report-standards`.
6. **Thin information:** if sources are scarce, say so, label confidence Low, and list the gaps. Never fill gaps with guesses.

---

## 5. Command behaviours

All commands are in `commands/<name>.md` with frontmatter `description` and `argument-hint`. In this repo they are invoked as `/research-team:<name>`, or bare `/<name>` when there's no name clash. The main session acts as the **Director**. Each command body starts: "Use the `research-team:research-method` and `research-team:report-standards` skills."

**Shared steps (from `research-method`):**
- **Empty or invalid arguments:** print the usage line from `argument-hint` and stop, without spawning anything.
- **Job folder:** `research/YYYY-MM-DD-<command>-<slug>/` in the current project. `<slug>` is lowercase ASCII kebab-case, ≤40 chars. If the folder exists, add `-2`, `-3`, and so on.
- **KB check:** before any spawn, read the matching KB file. Companies and themes are fresh if <30 days old, tech entries if <60 days. If fresh, pass the KB path to the agents, and the brief limits research to "what changed since `updated`".
- **Ambiguous names** (for example, "Mercury"): the brief states which entity is meant and why. If that can't be decided from the input, ask the user one question before spawning.
- **Spawning:** agents are spawned by full name (`research-team:rt-…`). Parallel steps are spawned in one message. Each spawn prompt gives the job folder, the sub-questions the agent owns, and its caps.
- **Sign-off:** the Director checks the output against the `report-standards` layout (all headings present, every finding cited and dated) and then prints ≤150 words plus the output path.

| Command | Frontmatter extras | Flow | Output |
|---|---|---|---|
| `/ask <question>` | `argument-hint: <question>` | KB check. If the KB answers the question, answer from it and stop. Otherwise spawn **one** best-fit agent (the Director's choice, stated in one line), with no brief file. | Chat answer ≤300 words (≤8 bullets or ≤3 short paragraphs) with citations, plus `research/<…>-ask-<slug>/notes/<agent>.md` |
| `/brief <company>` | `argument-hint: <company>`, `model: opus`, `effort: high` | KB check → `00-brief.md` → scout → business + tech (parallel) → editor → sign-off → KB write-back (from Phase 4) | `REPORT.md`, "brief" variant (≤600 words) |
| `/deep-dive <company>` | `argument-hint: <company>`, `model: opus`, `effort: high` | The plan's §6 steps 1 to 7: KB → brief → scout → business, tech, market, product (parallel) → red team → **at most one** fix-up round (re-spawn only the specialists with must-fix items) → editor → sign-off → KB write-back | Full `REPORT.md` (≤2,000 words), `02-redteam.md` |
| `/compare <A> <B> [C]` | `argument-hint: "<A>" "<B>" ["<C>"]`, `model: opus`, `effort: high` | Parse 2 or 3 names. Multi-word names must be quoted. If there are fewer than 2 or more than 3, print usage and stop. KB check per company → brief → one scout per company (parallel) → business, tech, market, product compare across all `01-sources-<slug>.md` files (parallel) → editor → KB write-back per company | `REPORT.md` with a comparison table in Key findings |
| `/landscape <theme>` | `argument-hint: <theme>`, `model: opus`, `effort: high` | KB check (`kb/themes/`) → brief → scout → market + tech lead (full caps), business + product support (≤2 searches, 0 fetches) (all parallel) → editor → KB write-back to `kb/themes/<slug>.md` | `REPORT.md` with a sector map table (player, segment, positioning) |
| `/tech-select <need>` | `argument-hint: <need> [--review]` | KB check (`kb/tech/`) → brief (includes `architecture: yes/no`) → scout (haiku) → tech architect (`model: "sonnet"`, or `"opus"` if `architecture: yes`) → optional red team (`model: "sonnet"`) only with `--review` → editor (`model: "sonnet"`) → KB write-back | `HANDOFF.md`: options table with maturity, license, maintenance, cost, fit; one recommendation |
| `/api-research <service>` | `argument-hint: <service> [--review]` | Same as tech-select. Tech architect always on `"sonnet"`. | `HANDOFF.md`: auth, rate limits, pricing, SDKs, known problems |
| `/feature-scan <product idea>` | `argument-hint: <product idea> [--review]` | KB → brief → scout → product + market (`"sonnet"`, parallel) → optional red team → editor | `HANDOFF.md`: Options considered = requirements table (feature, competitors that have it, MoSCoW priority); Recommendation = one-line MVP scope |
| `/feasibility <idea>` | `argument-hint: <idea> [--review]` | KB → brief → scout → business + tech (`"sonnet"`; tech `"opus"` if `architecture: yes`, parallel) → red team only with `--review` → editor | `HANDOFF.md`: Recommendation = `GO` / `NO-GO` / `GO WITH CONDITIONS` + effort signal `S`/`M`/`L`/`XL` |

Project-mode commands set no `model` or `disable-model-invocation` (the caller's model runs the Director). They pass `model: "sonnet"` explicitly on every non-scout spawn, because the agent frontmatter defaults are tuned for company research. The `--review` flag is detected in `$ARGUMENTS` and removed from the topic text.

**Planner's call:** company commands set `model: opus`, `effort: high` to match the plan's "Director = opus/high". `/ask` sets neither, so it stays cheapest.

---

## 6. Output formats

**`01-sources.md`** (Scout): one line per source:
`S<n> | <title> | <url> | <publisher> | published YYYY-MM-DD (or "undated") | type: primary/press/blog | <key snippet ≤40 words>`
Primary sources come first. Max 25 entries.

**`00-brief.md`** (Director): `## Question`, `## Entity` (disambiguation), `## KB status` (fresh/stale/none + date), `## Sub-questions` (table: sub-question | owner agent), `## Done means`, and for project mode `## Architecture decision: yes/no`.

**`notes/<agent>.md`** (specialists): bullets only. The 400-word cap covers Findings, Gaps and Open questions, and excludes the `## New sources` list (≤8 one-line entries). Findings: ≤10 bullets of ≤30 words. Headings: `## Findings` (each bullet: claim, `[S<n>]` or a new source ID, date, confidence `High`/`Med`/`Low`), `## New sources` (IDs `S<agent-initial(s)><n>`, for example `SB1`, `ST1`, `SM1`, `SP1`, in the same line format as 01-sources), `## Gaps`, `## Open questions`.

**Return summary** (every agent to the main session): ≤150 words and ≤8 bullets: `Done: <file written>` / `Top findings (3 bullets)` / `Confidence: H/M/L` / `Gaps: <one line>`.

**`02-redteam.md`** (Red Team): table: `claim | file | issue (unsupported / stale >12 months / bias / conflict / missing angle) | severity (must-fix / should-fix / note) | fix`. Then `## Opposite case` (≤120 words) and `## Missing angles`. Must-fix items are capped at 5.

**`REPORT.md`** (Editor drafts it as `03-report-draft.md`; the Director runs `mv` to `REPORT.md`, then `wc -w`; if over the cap by more than 10%, the Director trims once with Edit): headings in this order: `# <Title>`, a date line, `## Executive summary` (≤120 words, plain language, no jargon), `## Key findings`, `## Business` (with a "Money & people" subsection if Q3 is accepted), `## Technology`, `## Market`, `## Product`, `## Risks`, `## Open questions`, `## Sources` (merged, deduplicated, numbered; each entry has its ID, title, URL and date). Word caps count the whole file. The Editor follows structural budgets (brief: summary ≤4 sentences, Key findings ≤5 bullets, other sections ≤3 bullets, Sources ≤8). `/brief` omits Market and Product. Every finding carries a citation and a date, and confidence labels are kept.

**`HANDOFF.md`** (Editor, project mode): one page (≤500 words), exactly these headings in order: `## Recommendation` (one line), `## Options considered` (table), `## Constraints` (licenses, limits, costs, versions), `## Risks`, `## Open questions`, `## Sources`.

**KB entries** (Director writes): `kb/companies/<slug>.md`, `kb/themes/<slug>.md`, `kb/tech/<slug>.md`. Frontmatter: `updated: YYYY-MM-DD`, `last_job: research/<folder>`. Body: ≤40 bullets, each `fact — (YYYY-MM-DD, <url>)`. On update, replace facts that changed and keep the rest.

---

## 7. User stories

1. As the researcher, I run `/brief Vercel` and get a one-page cited snapshot in a dated folder.
2. As the researcher, I run `/deep-dive <company>` and get a red-teamed full report.
3. As the researcher, I compare 2 or 3 companies, or map a sector, with one command.
4. As the researcher, I re-run on a company within 30 days, and the team reuses the KB instead of researching everything again.
5. As the Software Factory lead agent, I run `/tech-select "<need>"` in another repo and read only `HANDOFF.md`.
6. As a budget-conscious owner, I see roughly what each run cost and which agent cost the most.
7. As a non-technical reader, I understand a REPORT's executive summary without help.

---

## 8. Acceptance criteria per phase

"Static" checks are run by `scripts/check-plugin.sh` and `claude plugin validate .`. "Live" checks need a real run (**COSTS CREDITS**, Q4).

**Phase 1: Skeleton**
- AC1.1 `claude plugin validate .` → "Validation passed", or "passed with warnings" where the only warning is the CLAUDE.md one (F12).
- AC1.2 `plugin.json` has `"name": "research-team"`, `version`, `description`, `author.name`.
- AC1.3 The three skills exist, each ≤60 lines with a one-sentence `description`. `CLAUDE.md` ≤80 lines.
- AC1.4 `claude --plugin-dir .` session: the `/` menu lists `research-team:source-standards`, `research-team:report-standards` and `research-team:research-method`.
- AC1.5 `scripts/check-plugin.sh` runs and exits 0 on the Phase 1 tree. It reports FAIL when a test copy breaks a rule (for example, a 61-line skill).

**Phase 2: Core team**
- AC2.1 Four agent files match the §4 table exactly (static). None lists `Agent`. All have `omitClaudeMd: true`.
- AC2.2 `/agents`, or the Agent tool's list, shows `research-team:rt-scout`, `-business-strategist`, `-tech-architect` and `-editor`.
- AC2.3 **Skill preload works in a plugin agent (F4):** a probe spawn of `rt-scout` ("quote the first heading of your preloaded source-standards skill, do not search") returns the right heading. If it fails, switch to namespaced names and re-test. Record the result in qa-report.
- AC2.4 Live `/brief Vercel`: the folder `research/<date>-brief-vercel/` contains `00-brief.md`, `01-sources.md`, `notes/rt-business-strategist.md`, `notes/rt-tech-architect.md` and `REPORT.md`. REPORT has the brief-variant headings, ≤600 words, and every Key finding has `[S…]` and a date.
- AC2.5 Caps held: the scout made ≤6 searches and ≤3 fetches, each specialist ≤4 and ≤2 (count from the transcript tool calls). No notes file is over 400 words. Each returned summary is ≤150 words.
- AC2.6 Credit/turn readings for the run are recorded in qa-report (session cost readout plus each subagent's token/tool-use summary).
- AC2.7 Live `/ask "<question>"` spawns exactly one agent and answers in ≤300 words (≤8 bullets or ≤3 short paragraphs) with citations. Empty `/brief` prints usage and spawns nothing.

**Phase 3: Full team**
- AC3.1 Three more agents and three more skills match §3 and §4 (static).
- AC3.2 Live `/deep-dive Vercel`: all four notes files, `02-redteam.md` in the §6 format, and the full REPORT with all 9 sections in order (≤2,000 words).
- AC3.3 At most one fix-up round ran. It re-spawned only the specialists named in must-fix items.
- AC3.4 Red Team wrote no file other than `02-redteam.md` (folder listing before and after).

**Phase 4: More modes and KB**
- AC4.1 After `/brief` or `/deep-dive`, `kb/companies/<slug>.md` exists in the §6 KB format.
- AC4.2 Re-running `/brief Vercel` within 30 days: `00-brief.md` shows `KB status: fresh` and scopes research to changes, and the scout's search count is lower than the first run.
- AC4.3 `/compare Vercel Netlify`: one `01-sources-<slug>.md` per company and a comparison table in REPORT. `/compare Vercel` (one name) prints usage and stops. A quoted multi-word name (for example, `"Scale AI"`) is parsed as one company.
- AC4.4 `/landscape "AI coding tools"`: REPORT has a sector map table, and `kb/themes/ai-coding-tools.md` is written.

**Phase 5: Project modes**
- AC5.1 Four commands pass static checks. None sets `disable-model-invocation`.
- AC5.2 Live `/tech-select "auth for a Next.js app"`: `HANDOFF.md` has exactly the 6 headings in order, ≤500 words, a one-line Recommendation, and an options table with maturity, license, maintenance, cost and fit columns. `kb/tech/<slug>.md` is written.
- AC5.3 In the transcript, non-scout spawns pass `model: "sonnet"`, except the tech architect on `"opus"` when the brief says `architecture: yes`. No red team spawn happens without `--review`, and one happens with it.
- AC5.4 `/api-research`, `/feature-scan` and `/feasibility` each produce a valid HANDOFF. Feasibility's Recommendation starts with GO, NO-GO or GO WITH CONDITIONS and includes an effort signal.
- AC5.5 A second `/tech-select` on the same need within 60 days reuses `kb/tech/`.

**Phase 6: Plugin test**
- AC6.1 In a new empty git repo outside this one, `claude --plugin-dir D:\try\research-factory` loads the plugin, and `/research-team:tech-select "auth for a Next.js app"` runs.
- AC6.2 `research/` and `kb/tech/` are created **in the dummy repo**, not in the plugin folder. HANDOFF passes AC5.2's checks.
- AC6.3 Credits used are recorded and compared against the Phase 5 run.
- AC6.4 README's install steps alone were enough to do AC6.1 (QA follows the README literally).

**Phase 7: Tuning**
- AC7.1 qa-report has a per-agent table (agent, model, effort, turns used vs maxTurns, tokens, quality 1–5 with reason) across the Phase 2 to 6 runs.
- AC7.2 Each tuning change (lower or raise a model or effort) has a reason. A regression re-run of `/brief` and `/tech-select` keeps the AC2.4 and AC5.2 checks green.
- AC7.3 Owner review: a non-technical reader can say, in her own words, what the Executive summary concludes, and can run `/research-team:brief` from the README without help. Findings are in `docs/owner-review.md` (top-5 list).

---

## 9. Static rules checked by `scripts/check-plugin.sh`

1. `.claude-plugin/plugin.json` parses and has `"name": "research-team"`.
2. Every `agents/rt-*.md` starts with `---` on line 1 and has frontmatter values matching the §4 table (name, model, effort, tools, skills, maxTurns, `omitClaudeMd: true`).
3. No agent `tools` line contains `Agent` or `Task`.
4. Every `skills/*/SKILL.md` is ≤60 lines and has a `description`. `CLAUDE.md` is ≤80 lines.
5. Every `commands/*.md` has `description` and `argument-hint` and references agents only as `research-team:rt-…`.
6. Project-mode commands don't contain `disable-model-invocation`.
7. Every skill named in an agent's `skills` exists under `skills/`.

The checker only checks files that exist, so it can run in every phase. It needs no Python. If Python is ever added, it goes in a project `.venv`.

---

## 10. Left to the builder

The wording of agent prompts and skill guidance, the README tone (plain language), and the checker's implementation details, within the rules above.

---

## Decisions (approved by the user, 2026-11-27)

- Q1 data sources: web only.
- Q2 audience: the user plus a small team; `/brief` ≤600 words, `/deep-dive` ≤2,000 words.
- Q3 money & people: short "Money & people" checklist in `business-frameworks`; no new agent.
- Q4 live runs: QA may run, without asking, the **cheap set only**: `/ask`, `/brief`, and the Phase 6 `/tech-select "auth for a Next.js app"`. **Do not run** `/deep-dive`, `/compare` or `/landscape` live. Check those statically, by reviewing the files and doing a dry walk-through.
- Q5 test inputs: Vercel; Vercel vs Netlify; "AI coding tools"; "auth for a Next.js app".
- Q6 Red Team: gets Write, limited by its prompt to its own notes file; QA checks for stray files.
- Q7: keep `commands/`.
- Q8: Phase 6 install via `claude --plugin-dir`.
