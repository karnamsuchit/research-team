# QA Report: research-team plugin

> **Note, 2026-12-08:** Results below dated 2026-11-27 were recorded when some agents and the Director ran on Opus. Models and costs differ now.

## Phase 1: Skeleton (QA-1)

Date: 2026-11-27. Tester: QA engineer. No live research runs, no credits spent.
Scope: `.claude-plugin/plugin.json`, `CLAUDE.md`, `README.md`, `.gitignore`, `kb/*/.gitkeep`, `scripts/check-plugin.sh`, and skills `source-standards`, `report-standards`, `research-method`.

### Verdict: SHIP

All five acceptance criteria pass. AC1.4 passed on indirect evidence only (see its row). Four minor content bugs (P1-B1 to P1-B4) are logged. None blocks Phase 2, but fix P1-B1 first, because `rt-scout` preloads `source-standards`.

### Acceptance criteria

| AC | Result | Evidence |
|---|---|---|
| AC1.1 `claude plugin validate .` passes, with only the CLAUDE.md warning | PASS | Exit 0, last line `Validation passed with warnings`. The one plugin warning is `root: CLAUDE.md at the plugin root is not loaded as project context` (expected, F12). `Provides: skills: research-team:report-standards, research-team:research-method, research-team:source-standards`. See the note below about the extra directory-profile output. |
| AC1.2 `plugin.json` has name, version, description, author.name | PASS | File content: `"name": "research-team"`, `"version": "0.1.0"`, `"description": "A team of tiered research subagents ..."`, `"author": {"name": "karnamsuchit"}`. No component path keys. The checker `manifest` rule passes. |
| AC1.3 Three skills exist, each at most 60 lines with a one-sentence description, and CLAUDE.md at most 80 lines | PASS | `wc -l`: source-standards 38, report-standards 47, research-method 54, CLAUDE.md 72. Each description is one sentence. All files are ASCII with no CRLF. |
| AC1.4 `claude --plugin-dir .` lists the three `research-team:*` skills in the `/` menu | PASS (indirect, interactive menu not exercised) | I can't drive the interactive TUI in this environment. The validator's loader output lists all three as `research-team:<name>`, and each `SKILL.md` has a matching `name:` frontmatter. Re-confirm by eye on first interactive launch. |
| AC1.5 `check-plugin.sh` exits 0 on the Phase 1 tree and reports FAIL when a copy breaks a rule | PASS | Real tree: 8 lines of `PASS` (manifest, agent-frontmatter, agent-no-agent-tool, skill-size, command-frontmatter, command-agent-names, project-command-invocable, agent-skills-exist), exit 0. Negative tests are in the table below. |

Note on AC1.1: the validator also printed a "plugin directory" section. It reports `LICENSE_MISSING` as a refusal and `ICON_MISSING` as a warning, plus README install-line advice. The output states these "do not change the result", and they only matter for marketplace submission, which is a v1 non-goal. They are not counted as failures. They would fail with `--profile directory`, which I did not run.

### Checker negative tests (AC1.5)

Run on scratch copies in the scratchpad folder. Product files were not touched.

| Test | Expected | Actual |
|---|---|---|
| SKILL.md at exactly 60 lines | pass | exit 0 |
| SKILL.md at 61 lines | FAIL | `FAIL skill-size: skills/source-standards/SKILL.md: 61 lines (max 60)`, exit 1 |
| CLAUDE.md at 81 lines | FAIL | `FAIL skill-size: CLAUDE.md: 81 lines (max 80)`, exit 1 |
| Invalid JSON in plugin.json | FAIL | `FAIL manifest: ... does not parse as JSON`, exit 1 |
| Wrong manifest name | FAIL | `FAIL manifest: ... name is not "research-team"`, exit 1 |
| Skill with no description | FAIL | `FAIL skill-size: ...report-standards/SKILL.md: no description in frontmatter`, exit 1 |
| Fake agent with `Agent` in tools | FAIL | `FAIL agent-no-agent-tool` plus `FAIL agent-frontmatter` (tools mismatch), exit 1 |
| Fake agent correct per spec §4 | pass | exit 0 |
| Fake agent preloading a missing skill | FAIL | `FAIL agent-skills-exist: ... skill 'nope' not found`, exit 1 |
| Command that names `rt-scout` without `research-team:` | FAIL | `FAIL command-agent-names: commands/brief.md: ... (line 5)`, exit 1 |
| `tech-select` command with `disable-model-invocation` | FAIL | `FAIL project-command-invocable: commands/tech-select.md`, exit 1 |

The agent and command rules are vacuous on the real Phase 1 tree, because no agents or commands exist yet. The synthetic tests above show they work.

### Other files

- `.gitignore` contains `research/`. PASS.
- `kb/companies/.gitkeep`, `kb/themes/.gitkeep` and `kb/tech/.gitkeep` all exist. PASS.
- `CLAUDE.md` roster matches the spec §4 table, and the caps and freshness windows match the spec. It says installs don't load it. PASS.
- `README.md` is a stub, as BUILD-1 allows. Its command list says "filled in at BUILD-20". Not a bug for Phase 1. BUILD-20 must replace it.
- The working directory is not a git repository. Task instructions say the Manager commits, so I note it for the Manager only.

### Content review against BUILD-3, BUILD-4 and the spec

BUILD-3 checklist: source ranking, the `01-sources.md` line format, `[S<n>]` and new-source IDs, a date on every fact, High/Med/Low, search-before-fetch, "fetch once, reuse", and the thin-information rule are all present. The report-standards headings (full and brief variants, with word caps), notes format, 150-word return format and the HANDOFF "Phase 5" placeholder are all present.

BUILD-4 checklist: folder naming and `-2`, empty-argument usage, KB check and windows (30 and 60 days), ambiguity, brief template (headings match spec §6), spawning by full name with parallel spawns in one message, caps, the one-fix-up rule and the sign-off checklist are all present.

Cross-checks:
- Agent names are `research-team:rt-*` throughout. No bare `rt-*` agent names were found.
- Caps, word limits, freshness windows and headings agree between the three skills and `CLAUDE.md`.
- Citation and confidence formats agree between `source-standards` and `report-standards`.

### Bugs

| ID | Severity | Owner | Summary |
|---|---|---|---|
| P1-B1 | minor (fix before Phase 2) | BUILD-3 (with a note for BUILD-9) | `source-standards` tells every agent to read `00-brief.md` then `01-sources.md` before any web call, with no "if present" qualifier. |
| P1-B2 | minor | BUILD-3 | `report-standards` template code fences carry inline annotations that an Editor may copy into headings. |
| P1-B3 | minor | BUILD-4 | `research-method` leaves the fix-up routing and the sign-off failure path undefined. |
| P1-B4 | minor | BUILD-4 | The sign-off checklist demands `[S<n>]`, which a strict reading rejects for valid `[SB1]` citations. |

**P1-B1: files that don't exist yet**
- Steps: read `skills/source-standards/SKILL.md`, lines 14-15 ("Read `00-brief.md`, then `01-sources.md`, before any web call").
- Expected: the rule applies only when those files exist. The Scout creates `01-sources.md`, so it can't read it first, and `/ask` has no `00-brief.md` (spec §5).
- Actual: an unqualified instruction. `rt-scout` and the `/ask` agent preload this skill and may attempt reads that fail, or stall on a missing file. This would waste turns against `maxTurns: 8`, and it is likely to show up in QA-2.
- Evidence: SKILL.md lines 14-16, and spec §5 `/ask` ("with no brief file"). `research-method` §5 also describes a brief with no `/ask` exception. The `/ask` command file must override it, which BUILD-9 should state.
- Suggested layer: wording. Add "if they exist" to the skill.

**P1-B2: annotated template fences**
- Steps: read `skills/report-standards/SKILL.md`, lines 11-23.
- Expected: the fenced REPORT.md template contains only the headings, so a copy produces valid headings.
- Actual: the lines read `## Executive summary   (<=120 words, ...)`, `## Business            (includes "Money & people" subsection)` and `## Sources             (merged, deduplicated, numbered)`. If the Editor copies a line, the heading text becomes non-matching, and sign-off ("all headings present") fails. The notes template, lines 30-35, has the same pattern.
- Suggested layer: wording. Put the annotations in the bullets below the fence.

**P1-B3: fix-up routing and sign-off failure**
- Steps: read `skills/research-method/SKILL.md`, section 7 and section 8.
- Expected: a clear rule for mapping a must-fix row to an agent, and a clear action when sign-off fails.
- Actual: §7 says "re-spawn only the agents named in must-fix rows", but the spec §6 `02-redteam.md` table has a `file` column and no agent column. The Director must infer the agent from the notes file name. §8 doesn't say what to do when a check fails (re-spawn the Editor? fix inline? report?), and it doesn't say whether that counts against the one fix-up round. A Director could loop or silently ship a failing report.
- Suggested layer: wording. Say "agent = the owner of the notes file in the `file` column", and say what to do on a sign-off failure (for example, one Editor re-spawn, then report the gaps to the user).

**P1-B4: citation wording in the sign-off**
- Steps: read `skills/research-method/SKILL.md` line 51 ("citation `[S<n>]`") against `source-standards` lines 26-27, where specialists cite `[SB1]`, `[ST1]` and so on.
- Expected: the sign-off accepts both source ID forms.
- Actual: a literal reading rejects specialist-sourced citations. A minor related gap: the skill gives no way to get today's date for the `YYYY-MM-DD` folder name.
- Suggested layer: wording. Say "`[S<n>]` or a new-source ID such as `[SB1]`", and "use today's date".

No blockers or majors. No wrong agent or command names were found.

### Evidence log

- `claude plugin validate .` output was captured in full, exit 0, `✔ Validation passed with warnings`.
- `bash scripts/check-plugin.sh` printed 8 `PASS` lines and exited 0.
- Line counts come from `wc -l`.
- The negative tests ran in `~\AppData\Local\Temp\claude\abe15f036328b787\0d3b3013-782d-4a9d-b66b-d344b5bf8730\scratchpad\t`, which is outside the repo.
- Not tested: the interactive `/` menu (AC1.4), the checker on CRLF input, and `claude plugin validate . --profile directory`.


---

## Phase 2: Core team (QA-2)

Date: 2026-11-27. Tester: QA engineer. Plugin loaded with `claude --plugin-dir D:\try\research-factory` from the test workspace `D:\try\rt-test`. Three approved live runs, each executed exactly once, no re-runs. Raw evidence: `D:\try\rt-test\_runs\*.jsonl` (stream-json), the run folders under `D:\try\rt-test\research\`, and the subagent transcripts under `~\.claude\projects\D--try-rt-test\06f22f4f-c4b0-4441-8443-5cf3e0b1995c\subagents\`. Sample: `docs/samples/brief-vercel-REPORT.md`.

### Verdict: FIX

The pipeline runs end to end and costs little, and skill preload works. But the Editor cannot write `REPORT.md` (a Claude Code built-in block), so the Director had to write the report itself, and the notes files break the 400-word cap in 3 of 3 cases. Fix P2-B1 to P2-B3 before Phase 3, because `/deep-dive` uses the same Editor and the same notes rules.

### Acceptance criteria

| AC | Result | Evidence |
|---|---|---|
| AC2.1 Four agent files match spec §4; none lists `Agent`; all `omitClaudeMd: true` | PASS | `bash scripts/check-plugin.sh` printed 8 `PASS` lines, exit 0. Frontmatter grep: scout haiku/low/8, business and tech opus/high/10, editor sonnet/medium/6, tools as in §4, every file `omitClaudeMd: true`. The runtime `meta.json` of each spawn shows the model actually used: haiku, opus, opus, sonnet. |
| AC2.2 The four agents are listed | PASS | The `system:init` event of the live run lists `research-team:rt-business-strategist`, `-editor`, `-scout`, `-tech-architect`. `claude plugin validate` lists them too. (`claude agents` in 2.1.332 is a session list, not an agent list, and needs a TTY.) |
| AC2.3 Skill preload works with bare names | PASS | See "AC2.3 probe" below. No switch to namespaced names is needed. |
| AC2.4 Live `/brief Vercel`: folder contents, brief headings, at most 600 words, `[S..]` and date on every Key finding | PASS with caveats | Folder `research/2026-11-27-brief-vercel/` has `00-brief.md`, `01-sources.md` (22 sources), `notes/rt-business-strategist.md`, `notes/rt-tech-architect.md`, `REPORT.md`. REPORT is 573 words (`wc -w`); Executive summary is 63 words. Headings in order: title, date line, Executive summary, Key findings, Business (with "Money & people"), Technology, Risks, Open questions, Sources; no Market or Product. All 6 Key findings have `[S..]`, a date field and High/Med/Low (one is `(undated)`, which `source-standards` allows). Caveats: the Director wrote the file, not the Editor (P2-B1); the Editor's first draft was 860 words (P2-B2); the Sources section has no URLs (P2-B4). |
| AC2.5 Caps held: scout at most 6 searches and 3 fetches, specialists at most 4 and 2; notes at most 400 words; summaries at most 150 words | FAIL (search and fetch caps PASS; word caps FAIL) | Tool calls counted from the transcripts: scout 6 WebSearch and 3 WebFetch; business 4 and 2; tech 4 and 2; the `/ask` agent 3 and 2. The Editor made no web calls and has no web tools. No agent used Agent or Task. maxTurns held (table below). Notes word counts: business 614, tech 742 (`wc -w`; 505 and 629 counting word tokens only), `/ask` notes 600. All are over 400 (P2-B3). Return summaries: scout 111, tech 137, business 147 words, OK. The Editor's return was 940 words, because it returned its whole draft after the Write block (P2-B1). The `/ask` agent's return was 155 words (P2-B5). |
| AC2.6 Credit and turn readings recorded | PASS | Cost tables below, from the `result` event (`total_cost_usd`, `num_turns`, `duration_ms`, `modelUsage`) and each subagent's `task_notification` usage (`total_tokens`, `tool_uses`). |
| AC2.7 `/ask` spawns exactly one agent and answers in at most 300 words with citations; empty `/brief` prints usage and spawns nothing | `/ask` length FAIL; the rest PASS | `/ask`: `subagent_stats.spawned = 1` (business-strategist). It printed the one-line agent choice with a reason, wrote no `00-brief.md`, and every claim carries a link, a date and a confidence label. The answer is 346 words (about 330 without URLs), over the 300 cap (P2-B5). Empty `/brief`: result text is exactly `Usage: /research-team:brief <company>`, no `subagent_stats` spawns, zero tool calls, no folder created, cost $0.13. |

### AC2.3 probe (no extra paid run)

The preloaded skills show up in each spawned agent's saved transcript, so the check needed no new spawn. In each `subagents/agent-*.jsonl`, entries 1 and 2 are meta user messages (`isMeta`) carrying `<skill-format>` content. I extracted the skill name and the first H1 of each:

| Agent | Preloaded skill messages | First H1 |
|---|---|---|
| rt-scout | source-standards | `# Source standards` |
| rt-business-strategist | business-frameworks, source-standards | `# Business frameworks`, `# Source standards` |
| rt-tech-architect | tech-due-diligence, source-standards | `# Tech due diligence`, `# Source standards` |
| rt-editor | report-standards | `# Report standards` |

`skills/source-standards/SKILL.md` has `# Source standards` as its heading, which matches. This confirms that bare names in `skills:` work for plugin agents in 2.1.332 and that no silent skip happened. The scout did not stall on a missing `01-sources.md` (it read the brief once and wrote its file in 5 API turns), so P1-B1 did not bite in practice.

### Cost and turn readings (AC2.6)

| Run | total_cost_usd | Director num_turns | Wall time (sum of `duration_ms`) | API time | Subagents |
|---|---|---|---|---|---|
| `/brief Vercel` | 1.4334 | 10 (the stream has three `result` events with 11, 1 and 10 turns, because background-task notifications re-entered the session) | about 207 s | 388 s | 4 |
| `/ask "What does Vercel charge for its Pro plan?"` | 0.4180 | 9 | 83.8 s | 91 s | 1 |
| `/brief` (empty) | 0.1317 | 1 | 3.5 s | 3.2 s | 0 |
| **Total** | **1.9831** | | | | |

Cost by model (`modelUsage`; the CLI does not split cost per subagent):

| Run | opus-5-5 (Director plus opus specialists) | haiku-5-5 (scout plus web-tool helper calls) | sonnet-5-5 (editor) |
|---|---|---|---|
| `/brief Vercel` | $1.1442 (out 21,012 tokens) | $0.1833 (in 259,607 / out 27,920) | $0.1060 (out 6,388) |
| `/ask` | $0.3797 (out 5,254) | $0.0383 | none |
| `/brief` (empty) | $0.1317 | none | none |

Per agent, `/brief Vercel` (transcripts and `task_notification`):

| Agent | Model | maxTurns | API turns used | Tool uses | total_tokens | Duration | Output tokens |
|---|---|---|---|---|---|---|---|
| rt-scout | haiku | 8 | 5 | 11 (6 search, 3 fetch, 1 read, 1 write) | 22,997 | 38.9 s | 5,742 |
| rt-business-strategist | opus | 10 | 5 | 9 (4 search, 2 fetch, 2 reads, 1 write) | 26,528 | 75.9 s | 4,743 |
| rt-tech-architect | opus | 10 | 5 | 9 (4 search, 2 fetch, 2 reads, 1 write) | 22,509 | 55.5 s | 4,483 |
| rt-editor | sonnet | 6 | 3 | 5 (4 reads, refused write) | 19,242 | 35.9 s | 6,388 |
| Director (main) | opus | n/a | 16 | 31 assistant entries | n/a | n/a | n/a |
| `/ask` rt-business-strategist | opus | 10 | 6 entries | 6 (3 search, 2 fetch, 1 write) | 15,466 | 51.1 s | n/a |

No agent hit maxTurns. The opus share ($1.14 of $1.43) is the biggest cost. It covers the 16-turn Director session plus two opus specialists, and includes the Director rewriting the whole report (P2-B1, P2-B2). Opus alone cost about 4x the haiku and sonnet shares combined.

### Run folder inspection (`/brief Vercel`)

- `00-brief.md`: 265 words. Has Question, Entity (names Vercel Inc. and why), KB status, Sub-questions table with owners, Done means. Matches spec §6.
- `01-sources.md`: 22 sources, at most 25. Format matches `S<n> | title | url | publisher | date | type | snippet`, and a `Gaps:` line is present. Primary-first ordering is loose (S1 primary, S2 and S3 press, then S4 primary); minor, not logged separately. 743 words (no word cap exists for this file).
- `notes/*.md`: the headings `## Findings`, `## New sources`, `## Gaps`, `## Open questions` are all present. IDs `SB1..SB8` and `ST1..ST10`. Each finding has a source, a date and a confidence label. Content quality is good: conflicts (ARR, CVSS) are shown, not hidden, and thin data is labelled Low. Length breaks the cap (P2-B3).
- Stray files: none. Each agent wrote only its own file. No `research/` folder was created in `D:\try\research-factory`.
- `REPORT.md`: see AC2.4. A copy is at `docs/samples/brief-vercel-REPORT.md`.

### Other observations (not bugs)

- The business and tech specialists were spawned in one Director message and ran as background tasks, as the command asks.
- The Director's word counting tried `wc` and PowerShell, which were not in the test's `--allowedTools`, so two attempts were denied before a third worked (`permission_denials` in the result). It is a test-config effect, but see P2-B6.
- The Pro-plan answer flags a real conflict between the pricing page and a changelog (10M requests), which is the behaviour the anti-goals ask for.

### Bugs

| ID | Severity | Owner | Summary |
|---|---|---|---|
| P2-B1 | major (blocks Phase 3 unless fixed) | BUILD-7, BUILD-9 (and spec §3/§6 file name) | Claude Code refuses a subagent `Write` to `REPORT.md`, so `rt-editor` can never write the deliverable. |
| P2-B2 | major | BUILD-7 | The Editor ignores the 600-word brief cap (860-word draft) because it cannot count words. |
| P2-B3 | major | BUILD-6 (spec §6 wording) | Specialist notes are 614 and 742 words against a 400-word cap. |
| P2-B4 | minor | BUILD-7 / BUILD-3 | REPORT Sources section has no URLs and does not renumber. |
| P2-B5 | minor | BUILD-9 (`ask.md`), BUILD-6 | `/ask` answer is 346 words (cap 300); the agent's return is 155 words (cap 150). |
| P2-B6 | minor | BUILD-9 | The Director has no sanctioned way to count words. |

**P2-B1: Editor cannot write REPORT.md**
- Steps: run `/research-team:brief Vercel` (any command that reaches the Editor step).
- Expected: `rt-editor` writes `research/<job>/REPORT.md` (spec §4 point 4, §6).
- Actual: the Editor's Write returned `Subagents should return findings as text, not write report files. Include this content in your final response instead.` (`rt-editor` transcript, entries 28 to 30; it tried twice, then returned its 940-word draft as text). The Director, an Opus session, then wrote the file itself.
- Root cause (verified in the binary): `claude.exe` 2.1.332 `Write.validateInput` has `if(g.agentId && /^(REPORT|SUMMARY|FINDINGS|ANALYSIS).*\.md$/i.test(basename)) return {result:false, message:"Subagents should return findings as text, not write report files..."}` (telemetry event `tengu_subagent_md_report_blocked`). It applies to any subagent in any run mode, not only headless. It is a built-in guard, not a user hook (no hook in `~/.claude/settings.json` or in the plugin). File names that start with REPORT, SUMMARY, FINDINGS or ANALYSIS are blocked, case-insensitive. By the pattern, `HANDOFF.md`, `01-sources.md`, `02-redteam.md` and `notes/rt-*.md` pass (HANDOFF.md not tested live).
- Layer: agent design (BUILD-7 and BUILD-9), plus a spec filename decision. Fix options for the Manager: (a) the Editor writes a non-matching name such as `final.md` and the Director copies it to `REPORT.md` (needs `Bash(cp:*)` or `mv` in the command's `allowed-tools`); this keeps the work on Sonnet. (b) The Editor returns the text and the Director saves it (the "return at most 150 words" rule must change, and Opus cost rises). (c) Rename the deliverable in the spec. The same block hits the `/deep-dive` Editor.
- Evidence: `D:\try\rt-test\_runs\brief-vercel.jsonl` (Director's process note: "A hook blocked the editor from writing the report file") and the Editor transcript `agent-acc7423606ccff709.jsonl`.

**P2-B2: Editor over length and unable to count**
- Steps: as above. Expected: brief REPORT at most 600 words (`rt-editor.md` says "Count words before you finish").
- Actual: the draft was 860 words per the Director's count, while the Editor said "about 560 words by my estimate. I didn't run a word count." The Director rewrote the whole report to reach 573 words (a second full Opus Write plus 3 count attempts).
- Root cause: the Editor's tools are `Read, Write` only (spec §4), so "count words" is impossible for it. It also left the Sources list out of its own estimate.
- Suggested layer: wording. Replace "count words" with a per-section word budget (for example summary 100, key findings 200, business 100, technology 100, risks and open questions 60, sources included).

**P2-B3: Notes over 400 words**
- Steps: read `notes/rt-business-strategist.md` and `notes/rt-tech-architect.md` in the run folder, and the `/ask` notes file. Expected: at most 400 words each (spec §6, Global Constraints). Actual: 614, 742 and 600 words.
- Root cause: the cap is stated but the agents cannot count, and `## New sources` (8 to 10 lines, about 150 to 200 words) counts toward the file. Findings alone were 330 and 425 words. The spec does not say whether New sources counts toward the cap.
- Suggested layer: wording. Either say the 400 words cover Findings, Gaps and Open questions only and cap New sources at N one-line entries, or tell agents "at most 12 finding bullets and 8 new sources". Spec §6 needs the same clarification.

**P2-B4: Sources section is not self-contained**
- Steps: read `docs/samples/brief-vercel-REPORT.md`, `## Sources`. Expected: a merged, deduplicated, numbered list (spec §6) a reader can follow. Actual: lines such as `S1 Vercel blog, Series F (2025-09-30)` with no URL, and the closing note "URLs in `01-sources.md` and `notes/`". Original IDs were kept, not renumbered, and have gaps (S7, S9 and others are missing). A reader of REPORT.md alone cannot open any source.
- Likely cause: the Director's rewrite cut the list to hit the word cap (a consequence of P2-B1 and P2-B2). Tell the Editor that URLs and the Sources list are budgeted separately, or exclude `## Sources` from the cap in `report-standards`.

**P2-B5: `/ask` length caps**
- Steps: `/research-team:ask "What does Vercel charge for its Pro plan?"`. Expected: answer at most 300 words (spec §5), agent return at most 150. Actual: final answer 346 words (about 330 without URLs), agent return 155 words. The answer ran to long "Recent changes" and "Gaps" lists.
- Suggested layer: wording in `commands/ask.md` step 6 (for example "at most 6 bullets, at most 300 words") and the same budget idea as P2-B2.

**P2-B6: Director word counting**
- In a non-interactive run the Director's `wc` and PowerShell calls were denied (not in `--allowedTools`) and it needed a third attempt. Suggest `allowed-tools: Bash(wc:*)` in `commands/brief.md` frontmatter, or a rule that does not need a tool, so sign-off can verify the cap anywhere.

### Not tested

- Interactive `/agents` (needs a TTY; the init event and validator list were used).
- Whether the Editor can write `HANDOFF.md` (only the pattern was read; Phase 5 must confirm).
- The fresh-KB path of `/ask` (no KB entries exist yet; Phase 4).
- Ambiguous names, thin information and the `-2` suffix (QA-3 and QA-4).
- Interactive-mode behaviour of the REPORT.md block (the guard has no interactive exception in the code, but only `-p` was run).

### Evidence log

- `bash scripts/check-plugin.sh`: 8 PASS, exit 0.
- Live runs: three, each once, all exit 0. Total spend $1.9831.
- Run files in `D:\try\rt-test\_runs\`: `brief-vercel.jsonl`, `ask-pro.jsonl`, `brief-empty.jsonl`.
- Binary check: `grep -a` of `~\.local\bin\claude.exe` for the refusal string.

---

## Post-fix smoke run (2026-12-08)

Claude Code 2.1.339, Director on Sonnet, one run each, empty workspaces, no `--review`.

| Check | `/brief Vercel` | `/tech-select "auth for a Next.js app"` |
|---|---|---|
| Result | success, `REPORT.md` 465 words (cap 600) | success, `HANDOFF.md` 400 words (cap 500) |
| Cost (CLI estimate) / time | $0.77 / 211 s | $0.59 / 170 s |
| Agents | scout, business, tech, editor | scout, tech, editor |
| Search and fetch caps | held | tech architect made 5 searches (cap 4) |
| Notes under 400 words (New sources excluded) | 326, 371 | 316 |
| Sources carry URLs | yes | yes |

- P2-B1 to P2-B4: not seen in this run.
- P2-B5 (`/ask` length): not re-tested.
- P2-B6: `wc` was denied in both runs because a local shell hook rewrote the command; the Director counted another way. Not tested without the hook.
- New, minor: the search cap overrun above. Caps are instructions to the agent, not enforced limits.
- Not checked: the report's facts against the linked pages.

### Red-team run (2026-12-08)

`/tech-select "auth for a Next.js app" --review`: success, $0.75 (CLI estimate), about 273 s.
- The red team ran on Sonnet, made 3 searches (cap 3) and no fetches, and wrote `02-redteam.md` with 3 must-fix rows. The editor carried all 3 into Risks. `HANDOFF.md` is 399 words (cap 500). All agents held their search and fetch caps.
- New, minor: the same need got the slug `auth-for-a-next-js-app` here and `auth-for-a-nextjs-app` in the earlier run, so a `kb/tech/` entry could be missed on a re-run.
- Fix for the slug bug (2026-12-08): `research-method` now fixes how slugs are built and matches existing KB files ignoring hyphens. Checked statically only, not re-run live.
