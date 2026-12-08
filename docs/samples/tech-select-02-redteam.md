| claim | file | issue | severity | fix |
|---|---|---|---|---|
| "Recommendation: Better Auth, deciding on cost without per-user fees" | notes/rt-tech-architect.md | unsupported | must-fix | Cited [ST1][ST2] (releases, acquisition) compare no costs. At small scale Clerk (50,000 MRU), Supabase (50,000 MAU) and Auth0 (25,000 MAU) also have free tiers [S1][S11][S6]. Count Better Auth's database, email delivery and patching effort, or give a different deciding reason. |
| "Critical OAuth-state account takeover (September 30)" given with no trigger or fixed version | notes/rt-tech-architect.md | missing angle | must-fix | It affects Magic Link plus social or generic OAuth, versions 1.4.0-beta.18 to before 1.7.7 [SR2]; the notes' own ST6 gives the fix as 1.7.7. The brief assumes email and social login, so say whether the pick uses magic links, and require 1.7.7 or later. |
| Better Auth chosen over Clerk, Supabase and Auth0 on maturity, maintenance, license and fit | notes/rt-tech-architect.md | missing angle | must-fix | The notes' Gaps admit no maturity or maintenance research for Clerk, Supabase or Auth0, no license check for them or Auth.js, and no Auth0 fit check. The brief's options table needs these. Fill from primary sources or mark each cell "not verified". |
| Security is Better Auth's "weak point"; Clerk "Critical bypass reported" (blog) | notes/rt-tech-architect.md | bias | should-fix | Not like for like. The Clerk CVE is confirmed (CVSS 9.1) but concerns middleware route gating; sessions are not compromised and users cannot be impersonated [SR3]. Cite this instead of blog ST7, close that gap, and state the difference in impact. Supabase and Auth0 advisories were not checked. |
| Fallback is Clerk "if the team cannot patch auth within days" | notes/rt-tech-architect.md | missing angle | should-fix | Clerk apps also had to upgrade the SDK for the April flaw [SR3]. Reword as who patches what: SDK only, or the whole auth server (judgment). |
| Fit "High" and pricing claims dated 2026-12-08 | notes/rt-tech-architect.md | unsupported | should-fix | S1, S6, S7, S9, S11 are undated; 2026-12-08 is not a publish date. Write "undated, accessed 2026-12-08" and apply the source-standards cap. Add dated S2 for Clerk's 50,000 MRU. Pricing was not re-verified here. |
| Auth.js rejected because "v5 still installs as beta" | notes/rt-tech-architect.md | missing angle | should-fix | v4 is not assessed, and no v4 end-of-life was found [S3]. Say whether v4 was considered and why not. |
| Auth0 "$35/month B2C Essentials is quoted at 500 MAU, a likely upgrade cliff" | notes/rt-tech-architect.md | unsupported | should-fix | S6's snippet gives no Essentials price near 25,000 MAU. Label the cliff as inference (Low) or find the price at that volume. |
| "Stable v1.7.30 released December 7 (year inferred)" labelled High | notes/rt-tech-architect.md | unsupported | note | Plausible, since 1.7.7 was already out by the autumn advisory [SR2], but not re-verified. Confirm the year or label Med. |
| "Vercel acquired it", dated 2026-07-09 | notes/rt-tech-architect.md | conflict | note | Acquisition confirmed. It was announced 2026-07-07 [SR1]; 07-09 is the press date. MIT and same-team statements agree with the notes. |
| "June 2026 had 13" advisories, ST8 shown as dated 2026-06-02 | notes/rt-tech-architect.md | unsupported | note | ST8 is an undated blog; 06-02 is the event date. Keep Low. |
| Critical Expo-plugin flaw (November 3) | notes/rt-tech-architect.md | unsupported | note | Could not verify within caps. Rests on the specialist's fetch of ST5; add the advisory ID. |
| Supabase "50,000 MAU free" | notes/rt-tech-architect.md | conflict | note | S12 records a "50 MAU included" snippet, probably a typo. Mention it or confirm on the pricing page. |

## Opposite case
Pick Clerk. It is free to 50,000 retained users [S1] (undated; S2, 2026-02-05) and supports `proxy.ts` [S10] (undated), so Better Auth's cost advantage may be nil for a small team. Better Auth showed 10 advisories between September 29 and November 3, including 2 Critical [ST5] (2026-11-03); one allowed account takeover with magic link plus social login [SR2]. Clerk's April flaw bypassed route gating without impersonating users [SR3]. A hosted service also leaves less auth code for the team to run (judgment). Against this: Clerk means vendor lock-in and fees beyond the free tier.

## Missing angles
- Total cost of self-hosting: database, transactional email, rate limiting, patch time (rt-tech-architect).
- Exit and lock-in: user and password-hash export from Clerk, Auth0 and Supabase; who holds user data (rt-tech-architect).
- Upgrade burden: whether security fixes are backported. The magic-link fix reportedly had no 1.6 backport (search snippet, Low), and 1.8 betas break things [ST1] (rt-tech-architect).
- Vercel ownership: effect on non-Vercel hosting and roadmap; rated Low with only the vendor's statement [ST2] (rt-tech-architect).
- Thin evidence: most sources are undated or snippet-only, and rivals got far less scrutiny than Better Auth (rt-tech-architect).

## New sources
SR1 | Better Auth joins Vercel | https://better-auth.com/blog/better-auth-joins-vercel | Better Auth | published 2026-07-07 (from search summary) | type: primary | Search summary: Vercel acquisition announced July 7, 2026; founder and core team join Vercel; terms undisclosed
SR2 | GHSA-965c-763c-88jm | https://osv.dev/vulnerability/GHSA-965c-763c-88jm | OSV | published undated | type: primary | Search summary: affects 1.4.0-beta.18 to before 1.7.7 with Magic Link plus social or Generic OAuth sign-in
SR3 | GHSA-vqx2-fgx2-5wq9 (CVE-2026-41248) | https://osv.dev/GHSA-vqx2-fgx2-5wq9 | OSV | published 2026-04 (day unknown) | type: primary | Search summary: CVSS 9.1; middleware gating bypass; sessions not compromised, no user impersonation
