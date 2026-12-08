---
name: product-teardown
description: Feature matrix, pricing breakdown, review mining and roadmap signals for product analysis in research-team jobs.
---

# Product teardown

Primary sources first: product site, docs, pricing page, changelog. Every line cites a source and a date (see source-standards).

## Feature matrix
`feature | <product> | <rival 1> | <rival 2> | ... | source`
- Cells: `yes`, `no`, `partial`, `paid add-on` or `not found`. Never guess.
- 6-12 features that matter to the buyer in the brief, not a full spec sheet.
- Mark features in beta or preview as `partial (beta)`.

## Pricing breakdown
`plan | price (per unit, billing period) | key limits | who it is for | source (date)`
- Note the pricing unit (seat, usage, request, GB) and any free tier.
- Flag usage-based overages and "contact sales" tiers.
- Pricing pages change often: always give the as-of date.

## Review mining
- Sources: G2, Capterra, app stores, Reddit, Hacker News, GitHub issues. These are blog-tier: label Low unless patterns repeat across sources.
- Use search snippets; do not fetch review sites.
- Report themes, not single quotes: `theme | sentiment (+/-) | how often seen | example source`.
- Max 3 praise themes and 3 complaint themes.
- Watch for bias: vendor-incentivised reviews, old reviews, small samples. Say so.

## User experience
- Onboarding: sign-up to first value, steps, time to first result if documented.
- Integrations and platforms supported.
- Only what docs, demos or reviews show. No invented walkthroughs.

## Roadmap signals
- Changelog cadence (releases per month, last release date).
- Public roadmap, job posts, beta programs and launch announcements, each cited.
- Label inferred direction Low.

## Requirements table (`/feature-scan`)
`feature | competitors that have it | MoSCoW (Must/Should/Could/Won't) | why`
- Must = most rivals have it or reviews demand it. Then a one-line MVP scope.

## Output
- Lead with where the product wins and loses against rivals, then the evidence.
- Missing pricing, hidden tiers and unreviewed products go under `## Gaps`.
