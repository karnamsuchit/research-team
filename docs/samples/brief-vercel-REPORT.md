# Vercel: One-Page Snapshot
2026-12-08

## Executive summary
Treat Vercel as a well-funded company with real security risks to check before relying on it. It was valued at $9.3 billion in September 2025. Recent yearly revenue figures disagree, and none is audited. In 2026 it had a security breach, and its main software framework, Next.js, needed urgent fixes.

## Key findings
- Series F raised $300M, co-led by Accel and GIC, at a $9.3B valuation. [S2] (2025-09-30) (stale?) - Med
- Revenue run-rate conflicts: reportedly company-announced $500M+ (July), reported $600M (October). Unaudited. [SB3] (2026) - Low
- Sacra instead estimates $700M annualized revenue (November), up from $305M at end-2025. [S15] (2026) - Low
- An April breach compromised some customers' non-sensitive environment variables (stored settings). [S1] (2026-04-19) - High
- Competitive moat looks moderate (inference): Next.js fit helps, but price rivals are strong. [SB8] (undated) - Low

## Business
- Pricing: free Hobby; Pro $20/month with $20 usage credit, $20 developer seats and metered overages; custom Enterprise. [S3] (undated) - Low
- Rivals include Netlify, Cloudflare and AWS Amplify. Replit and Lovable compete with v0, Vercel's AI app builder. [SB8] (undated) - Low
- Netlify offers unlimited paid seats. Cloudflare competes on price and latency, with weaker Next.js support. [SB8] (undated) - Low

### Money & people
- Malte Ubl is reportedly CTO. [SB6] (undated) - Low
- Former Datadog president Amit Agarwal reportedly joined the board. [SB6] (2026-08-06) - Low
- Third-party headcount estimates conflict: about 600, 800 or 1,022. [SB6] (undated) - Low

## Technology
- The April breach began at Context.ai, a third-party AI tool, and led to takeover of an employee's Google Workspace account. [S1] (2026-04-19) - High
- Vercel reports none of its npm (code library) packages were compromised. The incident closed 2026-10-16. [S1] (2026-04-19) - High
- October brought an out-of-band Next.js patch for two critical remote-code-execution flaws (CVSS severity 9.5). [ST3] (2026-10-14) - Med

## Risks
- Next.js/React flaws are a High risk (judgment). [ST3] (2026-12-08) - Low
- Third-party access and exposed secrets are a Medium risk (judgment). [S1] (2026-12-08) - Low
## Open questions
- How many customers did the April incident affect?
- Not found: any repricing of the $9.3B valuation, profitability, margins or market share.
- Left out for space (see notes/): IPO signals, certifications, AI products, GitHub activity, acquisitions, CEO and COO.

## Sources
1. [S1] Vercel April 2026 security incident (bulletin), https://vercel.com/kb/bulletin/vercel-april-2026-security-incident.md (2026-04-19)
2. [S2] Vercel Series F, https://vercel.com/blog/series-f (2025-09-30)
3. [S3] Vercel Pricing, https://vercel.com/pricing (undated)
4. [S15] Sacra Vercel profile, https://sacra.com/c/vercel/ (undated)
5. [SB3] Vercel Revenue: reported $600M run rate, https://okara.ai/blog/vercel-revenue-growth (undated)
6. [SB6] Vercel org chart and talent flow, https://research.crustdata.com/company/vercel (undated)
7. [SB8] Vercel vs Netlify vs Cloudflare Pages 2026, https://tech-insider.org/vercel-vs-netlify-vs-cloudflare-pages-2026/ (undated)
8. [ST3] Next.js ships out-of-band patch, https://thehackernews.com/2026/10/nextjs-ships-out-of-band-patch-for-two.html (2026-10)
