---
description: Answer one research question cheaply, from the knowledge base if it can, otherwise with a single best-fit agent.
argument-hint: <question>
allowed-tools: Bash(mkdir:*)
---

Use the `research-team:research-method` and `research-team:report-standards` skills. You are the Director.

The question is: $ARGUMENTS

## Steps

1. **Empty arguments.** If `$ARGUMENTS` is empty or only whitespace, print this usage line and stop. Spawn nothing and create no folder:
   `Usage: /research-team:ask <question>`

2. **KB check.** Pick the likely slug and read the matching file under `kb/companies/`, `kb/themes/` or `kb/tech/` (see `research-method` section 3).
   - If a fresh entry answers the question, answer from it. Cite each fact with its URL and date from the KB line. Say the answer came from the KB and give its `updated` date. Stop here: spawn nothing, create no folder.
   - If the entry is stale or missing, go on.

3. **Job folder.** Create `research/YYYY-MM-DD-ask-<slug>/notes/` (lowercase kebab-case slug, at most 40 characters; add `-2`, `-3` if the folder exists). Write no `00-brief.md`.

4. **Pick one agent** and state the choice in one line, with the reason. Spawn exactly one:
   - `research-team:rt-business-strategist` for business model, pricing, funding, competitors, strategy.
   - `research-team:rt-tech-architect` for stack, APIs, security, open source, scalability.
   - `research-team:rt-scout` for a plain fact lookup that needs no analysis.

5. **Spawn prompt.** Give the agent:
   - the job folder path and the exact question;
   - the KB path, if a stale entry exists;
   - that there is no brief and no `01-sources.md`, so it works from the question;
   - its caps: at most 4 searches and 2 fetches (scout: 6 and 3);
   - to write only `notes/<agent-name>.md` (the scout writes `notes/rt-scout.md` here, not `01-sources.md`);
   - to return at most 150 words and at most 8 bullets in the `report-standards` return format.

6. **Answer.** Read the agent's notes file and reply in chat in at most 300 words, as at most 8 bullets or at most 3 short paragraphs:
   - lead with the direct answer;
   - every claim carries a source link or `[S<n>]` ID and a date, plus its confidence label;
   - list gaps plainly, and never fill them with guesses.
   End with the path to the notes file.
