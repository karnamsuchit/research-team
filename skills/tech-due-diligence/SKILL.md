---
name: tech-due-diligence
description: Checklist for judging a company's technology, and a rubric for comparing technology options in project mode.
---

# Tech due diligence

Cite every claim with a source and a date (see source-standards). Prefer primary evidence: docs, repos, changelogs, status pages, patents. Mark inference as Low.

## Company mode checklist
- Stack: languages, frameworks, cloud, data stores. Sources: job posts, docs, engineering blog, repo languages.
- Scalability: published scale (users, requests, regions), architecture write-ups, outage history on the status page.
- Security posture: SOC 2, ISO 27001, pen-test or bug bounty, security page, past incidents or CVEs, disclosure policy.
- Tech debt signals: old major versions, long-open critical issues, slow release cadence, deprecated APIs, rewrite announcements.
- GitHub activity: commits in the last 90 days, release cadence, contributors, issue response time, stars as a weak signal only.
- Open source: what is open vs closed, license, governance, who funds it.
- Patents: count, topics, filing dates (primary: patent office records). Patents are not proof of a moat.
- AI capabilities: own models or vendor APIs, data advantage, evals or benchmarks published, vendor lock-in.

## Project mode: options rubric
Compare 2 to 4 options in one table. Score each criterion Low/Med/High with a cited fact.

| Criterion | Check |
|---|---|
| Maturity | Version (1.0+?), age, production users, breaking-change history |
| License | SPDX id, commercial use, copyleft or network clauses, patent grant |
| Maintenance | Last release, commits in 90 days, open vs closed issues, bus factor, backing company |
| Cost | Free tier limits, price at expected usage, hosting and ops effort, lock-in or exit cost |
| Fit | Matches the stated stack, constraints and scale; integration effort; team skills |

- Recommend one option in a line, with the deciding criterion.
- Name a fallback and the trigger to switch.
- Pin versions and prices with an as-of date.
- Any criterion you could not source goes under `## Gaps`, not in the table as a guess.

## Output
- Verdict first (sound / mixed / risky for companies, or the recommendation for projects), then evidence.
- Separate fact (cited) from judgment (yours).
- List the top 3 technical risks with severity.
