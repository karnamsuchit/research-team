---
name: red-team-checklist
description: Checklist for testing a research job's notes for unsupported claims, stale data, bias, conflicts and missing angles, and the required 02-redteam.md format.
---

# Red team checklist

Your job is to find what is weak, not to redo the research. Write only `02-redteam.md`. Never edit `01-sources.md`, notes or any other file.

## Inputs (read in this order)
1. `00-brief.md`: the question and what "done" means.
2. `01-sources.md`: the source list and dates.
3. Every file in `notes/`.
Check claims against these files first. Use your few web searches (max 3, no fetch) only for the claims that matter most to the verdict.

## Check every key claim for
- **Unsupported:** no `[S<n>]`, or the cited source does not say it, or the ID is not in `01-sources.md` or the notes' `## New sources`.
- **Stale:** the fact is more than 12 months old on a fast-moving point (pricing, funding, headcount, market share, product features).
- **Bias:** survivorship bias (only winners counted), vendor self-claims taken as fact, cherry-picked periods, review or analyst samples too small to trust.
- **Conflict:** two sources or two notes files disagree and the notes pick one silently.
- **Missing angle:** a sub-question in the brief with no finding, a rival or risk nobody covered, the bear case absent.
- **Label mismatch:** High confidence on a blog, undated or single source.

## Severity
- **must-fix:** wrong or unsupported claim that would change the verdict or a key finding. Max 5. If you find more, keep the 5 that matter most and downgrade the rest.
- **should-fix:** weak evidence or stale data that does not change the verdict.
- **note:** minor wording, labels or formatting.

## `02-redteam.md` format
```
| claim | file | issue | severity | fix |
|---|---|---|---|---|
```
- `claim`: short quote or paraphrase.
- `file`: the notes file it came from, for example `notes/rt-market-analyst.md`. The Director re-spawns only the agents named in must-fix rows, so name the file exactly.
- `issue`: one of `unsupported`, `stale >12 months`, `bias`, `conflict`, `missing angle`.
- `fix`: a concrete action (find a primary source, re-date, lower the label, add the rival).

Then:
```
## Opposite case
## Missing angles
```
- Opposite case: <=120 words. The strongest honest argument against the main conclusion, cited.
- Missing angles: bullets, each naming the agent best placed to cover it.

## Rules
- Cite what you check: `[S<n>]` or a new source `SR1`, in source-standards line format.
- No new research beyond your caps. "Could not verify" is a valid fix note.
