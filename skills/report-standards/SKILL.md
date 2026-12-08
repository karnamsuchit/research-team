---
name: report-standards
description: Required layouts and length caps for REPORT.md, notes files and the 150-word agent return summary.
---

# Report standards

Plain language, decision first, short. Every finding has a citation `[S<n>]`, a date and a confidence label.

## `REPORT.md` (Editor drafts as `03-report-draft.md`; Director renames it), headings in this order
```
# <Title>
<date line>
## Executive summary
## Key findings
## Business
## Technology
## Market
## Product
## Risks
## Open questions
## Sources
```
- Full (`/deep-dive`, `/compare`, `/landscape`): all headings, <=2,000 words total.
- Brief (`/brief`): omit `## Market` and `## Product`; <=600 words total.
- `/compare` puts a comparison table in Key findings; `/landscape` a sector map table (player | segment | positioning).
- Executive summary: plain language, no jargon. Business includes a "Money & people" subsection.
- Word caps count the whole file (`wc -w`), Sources included. Budgets: brief = summary <=4 sentences, Key findings <=5 bullets, other sections <=3 bullets, Sources <=8. Full = summary <=6 sentences, each section <=6-8 bullets of <=30 words, Sources <=25.
- Sources: merged, deduplicated, numbered. Each entry has its ID, title, full URL and date: `1. [S3] <title>, <url> (YYYY-MM-DD)`.
- Keep confidence labels. Do not add claims that are not in notes or sources.

## `notes/<agent-name>.md` (specialists write), bullets only
The 400-word cap covers Findings, Gaps and Open questions. The `## New sources` list is excluded (<=8 one-line entries). Findings: <=10 bullets of <=30 words.
```
## Findings
## New sources
## Gaps
## Open questions
```
Each Findings bullet: `<claim> [S<n>] (YYYY-MM-DD) - High|Med|Low`. New-source IDs like SB1, same line format as 01-sources.md.

## Return summary (every agent to the main session), <=150 words and <=8 bullets
```
Done: <file written>
Top findings: <3 bullets>
Confidence: H/M/L
Gaps: <one line>
```
Details go in your file, not in the return.

## `HANDOFF.md` (project mode; the Editor writes it directly), at most 500 words, one page
Exactly these headings, in this order: `## Recommendation`, `## Options considered`, `## Constraints`, `## Risks`, `## Open questions`, `## Sources`. No title line or other headings.
- Recommendation: a single line. `/feasibility`: `GO`, `NO-GO` or `GO WITH CONDITIONS`, then effort `S`/`M`/`L`/`XL`. `/feature-scan`: the one-line MVP scope.
- Options considered: a table. `/tech-select`: option | maturity | license | maintenance | cost | fit. `/api-research`: auth | rate limits | pricing | SDKs | known problems. `/feature-scan`: feature | competitors that have it | MoSCoW.
- Constraints: licenses, limits, costs, versions. Sources: same format as REPORT, at most 10.
