---
name: source-standards
description: Rules for ranking, citing, dating and labelling sources in every research-team job.
---

# Source standards

## Rank sources (best first)
1. Primary: company site, docs, filings, official repos, changelogs, pricing pages, patents.
2. Reputable press and analyst reports.
3. Blogs, forums, social posts (use only to fill gaps; never alone for High confidence).

## Search before fetch; fetch once
- If they exist, read `00-brief.md`, then `01-sources.md`, before any web call, and reuse what is there. Missing file: skip it, do not stall.
- Scout: you create `01-sources.md`; read only `00-brief.md` (if present) and any KB path given. Run searches first, then write the file.
- /ask has no brief or sources file: use the question and any KB path given.
- Use search snippets first. Fetch only primary sources, and only within your caps.
- Never fetch a URL already listed in `01-sources.md`. Never re-fetch your own pages.

## `01-sources.md` line format (Scout writes; max 25, primary first)
`S<n> | <title> | <url> | <publisher> | published YYYY-MM-DD (or "undated") | type: primary/press/blog | <key snippet, <=40 words>`

## Citing
- Every claim ends with `[S<n>]` and a date: `Vercel raised $250M Series E [S3] (2024-11-26) - High`.
- Dated means the source's publish date or the fact's as-of date. Unknown: write `undated` and cap confidence at Low.
- A fact older than 12 months is flagged `(stale?)`.
- Specialists never edit `01-sources.md`. Put new sources in your own notes under `## New sources`.
- New-source IDs: `S<agent initials><n>`: `SB1` business, `ST1` tech, `SM1` market, `SP1` product, `SR1` red team.
- Same line format as `01-sources.md`. Cite them as `[SB1]`.

## Confidence labels
- High: primary source, or two independent reputable sources agree, and under 12 months old.
- Med: one reputable secondary source, or a primary that is older than 12 months.
- Low: blog or single unverified source, undated, conflicting, or inferred.
- Sources that disagree: state both with their citations; do not pick silently.

## Thin information
- If sources are scarce, say so plainly and label the finding Low.
- List the missing facts under `## Gaps`. Never fill a gap with a guess, an estimate presented as fact, or memory without a source.
- "Not found" is a valid finding. Say what you searched.
