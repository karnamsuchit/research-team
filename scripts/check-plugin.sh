#!/bin/bash
# Static checker for the research-team plugin (spec section 9).
# Usage: bash scripts/check-plugin.sh [plugin-root]   (default: parent of scripts/)
# Prints "PASS <rule>" or "FAIL <rule>: <file>: <why>" per rule; exit 1 on any FAIL.
# Only checks files that exist, so it runs in every phase. CRLF-safe. No Python.

ROOT="${1:-$(cd "$(dirname "$0")/.." && pwd)}"
cd "$ROOT" || { echo "FAIL setup: $ROOT: cannot cd"; exit 1; }

# Expected values from spec section 4 (one line per agent).
# file|model|effort|tools|skills|maxTurns
EXPECTED='rt-scout.md|haiku|low|WebSearch,WebFetch,Read,Write|source-standards|8
rt-business-strategist.md|sonnet|high|WebSearch,WebFetch,Read,Write|business-frameworks,source-standards|10
rt-tech-architect.md|sonnet|high|WebSearch,WebFetch,Read,Write|tech-due-diligence,source-standards|10
rt-market-analyst.md|sonnet|medium|WebSearch,WebFetch,Read,Write|market-sizing,source-standards|10
rt-product-analyst.md|sonnet|medium|WebSearch,WebFetch,Read,Write|product-teardown,source-standards|10
rt-red-team.md|sonnet|high|Read,WebSearch,Write|source-standards,red-team-checklist|6
rt-editor.md|sonnet|medium|Read,Write|report-standards|6'
PROJECT_CMDS="tech-select api-research feature-scan feasibility"

TOTAL_FAIL=0
RULE_FAIL=0
fail() { echo "FAIL $RULE: $1: $2"; RULE_FAIL=1; }
begin() { RULE="$1"; RULE_FAIL=0; }
end_rule() { if [ "$RULE_FAIL" = 0 ]; then echo "PASS $RULE"; else TOTAL_FAIL=1; fi; }

clean() { tr -d '\r' < "$1"; }
nlines() { clean "$1" | awk 'END{print NR}'; }
# Frontmatter lines (between line-1 '---' and the next '---').
frontmatter() { clean "$1" | awk 'NR==1{if($0!="---")exit; next} /^---[ \t]*$/{exit} {print}'; }
body_lines() { clean "$1" | awk 'NR==1&&$0=="---"{fm=1;next} fm&&/^---[ \t]*$/{fm=0;next} !fm{n++} END{print n+0}'; }
# Field value, normalised: brackets/quotes/spaces removed, list items comma-joined, sorted.
fm_field() { # file key
  frontmatter "$1" | awk -v k="$2" '
    $0 ~ "^"k"[ \t]*:" { sub("^"k"[ \t]*:[ \t]*",""); v=$0; found=1; inblock=(v==""); next }
    found && inblock && /^[ \t]*-[ \t]/ { sub("^[ \t]*-[ \t]*",""); v=v (v==""?"":",") $0; next }
    found && inblock && /^[ \t]*$/ { next }
    found { exit }
    END { if (found) print v }' |
    sed -e 's/[][" '"'"']//g' | tr ',' '\n' | grep -v '^$' | sort | paste -sd, -
}
fm_has() { frontmatter "$1" | grep -qE "^$2[ \t]*:"; }
fm_raw() { frontmatter "$1" | awk -v k="$2" '$0 ~ "^"k"[ \t]*:" {sub("^"k"[ \t]*:[ \t]*",""); gsub(/[ \t]+$/,""); print; exit}'; }
sorted() { echo "$1" | tr ',' '\n' | sort | paste -sd, -; }

# 1. manifest
begin manifest
M=.claude-plugin/plugin.json
if [ ! -f "$M" ]; then fail "$M" "missing"
else
  if command -v node >/dev/null 2>&1; then
    node -e 'const j=JSON.parse(require("fs").readFileSync(process.argv[1],"utf8"));process.exit(j.name==="research-team"?0:3)' "$M" 2>/dev/null
    case $? in 0) ;; 3) fail "$M" 'name is not "research-team"';; *) fail "$M" "does not parse as JSON";; esac
  else
    clean "$M" | grep -qE '"name"[ \t]*:[ \t]*"research-team"' || fail "$M" 'no "name": "research-team"'
  fi
fi
end_rule

# 2. agent frontmatter vs spec section 4
begin agent-frontmatter
for f in agents/rt-*.md; do
  [ -f "$f" ] || continue
  b=$(basename "$f")
  [ "$(clean "$f" | head -n1)" = "---" ] || { fail "$f" "line 1 is not ---"; continue; }
  row=$(echo "$EXPECTED" | grep "^$b|")
  [ -n "$row" ] || { fail "$f" "not in the section 4 table"; continue; }
  IFS='|' read -r _ e_model e_effort e_tools e_skills e_turns <<EOF2
$row
EOF2
  [ "$(fm_field "$f" name)" = "${b%.md}" ] || fail "$f" "name is '$(fm_field "$f" name)', want '${b%.md}'"
  [ "$(fm_field "$f" model)" = "$e_model" ] || fail "$f" "model is '$(fm_field "$f" model)', want '$e_model'"
  [ "$(fm_field "$f" effort)" = "$e_effort" ] || fail "$f" "effort is '$(fm_field "$f" effort)', want '$e_effort'"
  [ "$(fm_field "$f" tools)" = "$(sorted "$e_tools")" ] || fail "$f" "tools is '$(fm_field "$f" tools)', want '$e_tools'"
  [ "$(fm_field "$f" skills)" = "$(sorted "$e_skills")" ] || fail "$f" "skills is '$(fm_field "$f" skills)', want '$e_skills'"
  [ "$(fm_field "$f" maxTurns)" = "$e_turns" ] || fail "$f" "maxTurns is '$(fm_field "$f" maxTurns)', want '$e_turns'"
  [ "$(fm_field "$f" omitClaudeMd)" = "true" ] || fail "$f" "omitClaudeMd is not true"
  [ "$(body_lines "$f")" -le 60 ] || fail "$f" "body is $(body_lines "$f") lines (max 60)"
done
end_rule

# 3. no Agent/Task tool
begin agent-no-agent-tool
for f in agents/rt-*.md; do
  [ -f "$f" ] || continue
  t=$(fm_field "$f" tools)
  [ -n "$t" ] || { fail "$f" "no explicit tools list (would inherit Agent)"; continue; }
  echo ",$t," | grep -qE ',(Agent|Task)(\([^,]*\))?,' && fail "$f" "tools contains Agent or Task"
done
end_rule

# 4. skills and CLAUDE.md size, description
begin skill-size
for f in skills/*/SKILL.md; do
  [ -f "$f" ] || continue
  n=$(nlines "$f")
  [ "$n" -le 60 ] || fail "$f" "$n lines (max 60)"
  [ -n "$(fm_raw "$f" description)" ] || fail "$f" "no description in frontmatter"
done
if [ -f CLAUDE.md ]; then
  n=$(nlines CLAUDE.md); [ "$n" -le 80 ] || fail CLAUDE.md "$n lines (max 80)"
fi
end_rule

# 5. commands: description, argument-hint, agent names fully qualified, <=70 lines
begin command-frontmatter
for f in commands/*.md; do
  [ -f "$f" ] || continue
  [ -n "$(fm_raw "$f" description)" ] || fail "$f" "no description"
  fm_has "$f" argument-hint || fail "$f" "no argument-hint"
  n=$(nlines "$f"); [ "$n" -le 70 ] || fail "$f" "$n lines (max 70)"
done
end_rule

begin command-agent-names
for f in commands/*.md; do
  [ -f "$f" ] || continue
  # an rt-<name> reference not preceded by "research-team:" (paths like notes/rt-x.md are allowed)
  bad=$(clean "$f" | grep -nE '(^|[^A-Za-z0-9:/<_.-])rt-[a-z]' | head -n1)
  [ -z "$bad" ] || fail "$f" "agent not referenced as research-team:rt-... (line ${bad%%:*})"
done
end_rule

# 6. project-mode commands stay model-invocable
begin project-command-invocable
for c in $PROJECT_CMDS; do
  f=commands/$c.md
  [ -f "$f" ] || continue
  clean "$f" | grep -q 'disable-model-invocation' && fail "$f" "contains disable-model-invocation"
done
end_rule

# 7. every skill an agent preloads exists
begin agent-skills-exist
for f in agents/rt-*.md; do
  [ -f "$f" ] || continue
  for s in $(fm_field "$f" skills | tr ',' ' '); do
    s=${s#research-team:}
    [ -f "skills/$s/SKILL.md" ] || fail "$f" "skill '$s' not found at skills/$s/SKILL.md"
  done
done
end_rule

[ "$TOTAL_FAIL" = 0 ] && exit 0 || exit 1
