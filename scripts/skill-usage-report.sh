#!/usr/bin/env bash
# Reads ~/.claude/logs/usage.jsonl and reports skill/workflow usage frequency,
# recency, and which skills/workflows have never been invoked.
# Output: ranked table to stdout.
#
# Usage:
#   scripts/skill-usage-report.sh [OPTIONS]
#
# Options:
#   --project=NAME   Filter to a single project (default: all projects)
#   --markdown        Output as markdown summary report

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/preflight.sh
source "$SCRIPT_DIR/lib/preflight.sh"
# shellcheck source=lib/skill-paths.sh
source "$SCRIPT_DIR/lib/skill-paths.sh"
require_command jq

# Parse options
PROJECT_FILTER=""
MARKDOWN=0
for arg in "$@"; do
  case "$arg" in
    --project=*) PROJECT_FILTER="${arg#--project=}" ;;
    --markdown) MARKDOWN=1 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

USAGE_LOG="${USAGE_LOG_FILE:-$HOME/.claude/logs/usage.jsonl}"
# Default to project-local directories; override with env vars for testing
SKILLS_DIR="${SKILLS_DIR:-$(cd "$(dirname "$0")/.." && pwd)/skills}"
WORKFLOWS_DIR="${WORKFLOWS_DIR:-$(cd "$(dirname "$0")/.." && pwd)/workflows}"

# --- Collect known skills and workflows ---

# Skills live in two layouts: skills/<name>.md (flat / legacy) and
# skills/<name>/SKILL.md (directory layout). extract_skill_name resolves both
# and ignores other files under a skill directory.
known_skills=()
if [ -d "$SKILLS_DIR" ]; then
  for f in "$SKILLS_DIR"/*.md "$SKILLS_DIR"/*/SKILL.md; do
    [ -f "$f" ] || continue
    # Classify the path relative to SKILLS_DIR so the helper sees skills/…
    # regardless of what the directory is actually called (e.g. a test tmpdir).
    name=$(extract_skill_name "skills/${f#"$SKILLS_DIR"/}")
    [ -n "$name" ] || continue
    known_skills+=("skill:$name")
  done
fi

known_workflows=()
if [ -d "$WORKFLOWS_DIR" ]; then
  for f in "$WORKFLOWS_DIR"/*.md; do
    [ -f "$f" ] || continue
    name="${f##*/}"
    name="${name%.md}"
    known_workflows+=("workflow:$name")
  done
fi

all_known=(${known_skills[@]+"${known_skills[@]}"} ${known_workflows[@]+"${known_workflows[@]}"})

# --- Parse log ---

if [ ! -f "$USAGE_LOG" ] || [ ! -s "$USAGE_LOG" ]; then
  if [ "$MARKDOWN" -eq 1 ]; then
    echo "# Skill Usage Report"
    echo ""
    echo "No usage data found at \`$USAGE_LOG\`"
    echo ""
    if [ ${#all_known[@]} -gt 0 ]; then
      echo "## Unused Skills & Workflows"
      echo ""
      for item in "${all_known[@]}"; do
        echo "- ${item#*:} (${item%%:*})"
      done
    fi
  else
    echo "No usage data found at $USAGE_LOG"
    echo ""
    if [ ${#all_known[@]} -gt 0 ]; then
      echo "Never invoked:"
      for item in "${all_known[@]}"; do
        echo "  ${item#*:} (${item%%:*})"
      done
    fi
  fi
  exit 0
fi

# Extract frequency and last-used per event+name pair, with project list
# Output: lines of "count event name last_ts projects"
# Use unit separator (\x1f) as internal key delimiter to avoid issues with
# names containing colons or other common characters
SEP=$'\x1f'

# Every jq pass reads the log with -R + `fromjson?`: plain `jq` stops at the
# first unparseable line, and under pipefail + set -e one truncated line (a hook
# killed mid-write) aborted the whole report with no output — which a caller
# (then flag-removal-candidates.sh, since retired) read as "no removal
# candidates". Bad lines
# are skipped and counted on stderr instead. `objects` drops valid non-object
# JSON (a bare number would otherwise fail `.event` the same way).
# Blank lines are skipped, not counted: jq 1.6 rejects `"" | fromjson`.
bad_lines=$(jq -R 'select(test("\\S")) | try (fromjson | if type == "object" then empty else 1 end) catch 1' "$USAGE_LOG" | wc -l)
if [ "$bad_lines" -gt 0 ]; then
  echo "WARNING: skipped $bad_lines malformed line(s) in $USAGE_LOG" >&2
fi

usage_data=$(jq -rR --arg pf "$PROJECT_FILTER" \
  'fromjson? | objects | select(.event and .name and (if $pf != "" then .project == $pf else true end)) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
  | awk -F'\t' -v sep="$SEP" '{
      key = $1 sep $2
      count[key]++
      if ($3 > last[key]) last[key] = $3
      # Track unique projects per key
      proj_key = key sep $4
      if (!(proj_key in seen_proj)) {
        seen_proj[proj_key] = 1
        if (projects[key] == "")
          projects[key] = $4
        else
          projects[key] = projects[key] ", " $4
      }
    }
    END {
      for (k in count) {
        split(k, parts, sep)
        printf "%d\t%s\t%s\t%s\t%s\n", count[k], parts[1], parts[2], last[k], projects[k]
      }
    }' \
  | sort -t$'\t' -k1,1nr -k4,4r)

# --- Compute date range from log ---

date_range=""
if [ -n "$usage_data" ]; then
  # Compute earliest/latest ts in a single slurped jq pass. ISO-8601 strings
  # sort chronologically, so first/last of the sorted array are the bounds.
  # Avoids the `sort | head -1` pattern, which raises SIGPIPE (head closes the
  # pipe before sort finishes writing) and, under `pipefail` + `set -e`, aborts
  # the whole script before any output is printed.
  read -r earliest latest < <(jq -rRn --arg pf "$PROJECT_FILTER" \
    '[ inputs | fromjson? | objects | select(.event and .name and .ts and (if $pf != "" then .project == $pf else true end)) | .ts ]
     | sort
     | if length > 0 then "\(.[0]) \(.[-1])" else "" end' "$USAGE_LOG")
  if [ -n "$earliest" ] && [ -n "$latest" ]; then
    date_range="${earliest} to ${latest}"
  fi
fi

# --- Compute workflow completion rates ---
# The hook logs workflow *reads* (file opens), not explicit start/finish events.
# As a rough proxy: count unique branches per workflow — a branch that read a
# workflow likely attempted to follow it.  Without explicit completion signals
# this is the best available heuristic.

declare -A wf_branches  # workflow -> unique branch count
declare -A wf_total     # workflow -> total reads

if [ -n "$usage_data" ]; then
  while IFS=$'\t' read -r _count event name _last_ts _projects; do
    if [ "$event" = "workflow" ]; then
      wf_total["$name"]=$_count
    fi
  done <<< "$usage_data"

  # Count unique branches per workflow from raw log.
  # ${wf_total[*]+x} expands to "x" only when at least one key has been
  # assigned — safe under `set -u` on bash versions where ${#arr[@]} on
  # an unpopulated associative array triggers "unbound variable".
  if [ -n "${wf_total[*]+x}" ]; then
    while IFS=$'\t' read -r wf_name branch_count; do
      wf_branches["$wf_name"]=$branch_count
    done < <(jq -rR --arg pf "$PROJECT_FILTER" \
      'fromjson? | objects | select(.event == "workflow" and .name and (if $pf != "" then .project == $pf else true end)) | [.name, .branch] | @tsv' "$USAGE_LOG" \
      | sort -u | awk -F'\t' '{ count[$1]++ } END { for (k in count) printf "%s\t%d\n", k, count[k] }')
  fi
fi

# --- Build output ---

declare -A seen

if [ "$MARKDOWN" -eq 1 ]; then
  # --- Markdown output ---

  echo "# Skill Usage Report"
  echo ""

  if [ -n "$PROJECT_FILTER" ]; then
    echo "**Project:** $PROJECT_FILTER"
    echo ""
  fi

  if [ -n "$date_range" ]; then
    echo "**Date range:** $date_range"
    echo ""
  fi

  echo "## Invocation Counts"
  echo ""
  echo "| Name | Type | Count | Last Used | Projects |"
  echo "|------|------|------:|-----------|----------|"

  if [ -n "$usage_data" ]; then
    while IFS=$'\t' read -r count event name last_ts projects; do
      echo "| $name | $event | $count | $last_ts | $projects |"
      # Sub-agent dispatches of a skill are logged as agent_skill; they are
      # still uses of that skill, so they clear its "never invoked" entry.
      [ "$event" = "agent_skill" ] && event=skill
      seen["$event:$name"]=1
    done <<< "$usage_data"
  fi

  # Never-invoked
  never_invoked=()
  for item in "${all_known[@]}"; do
    if [ -z "${seen[$item]:-}" ]; then
      never_invoked+=("$item")
    fi
  done

  if [ ${#never_invoked[@]} -gt 0 ]; then
    echo ""
    echo "## Unused Skills & Workflows"
    echo ""
    for item in "${never_invoked[@]}"; do
      echo "- ${item#*:} (${item%%:*})"
    done
  fi

  # Workflow completion rates
  echo ""
  echo "## Workflow Completion Rates"
  echo ""

  # ${wf_total[*]+x}, not ${#wf_total[@]}: the latter is "unbound" under
  # set -u when no workflow was ever read (see the branch-count pass above).
  if [ -n "${wf_total[*]+x}" ]; then
    echo "| Workflow | Reads | Unique Branches | Reads/Branch |"
    echo "|----------|------:|----------------:|-------------:|"
    for wf in $(echo "${!wf_total[@]}" | tr ' ' '\n' | sort); do
      reads=${wf_total[$wf]}
      branches=${wf_branches[$wf]:-0}
      if [ "$branches" -gt 0 ]; then
        ratio=$(awk "BEGIN { printf \"%.1f\", $reads / $branches }")
      else
        ratio="—"
      fi
      echo "| $wf | $reads | $branches | $ratio |"
    done
    echo ""
    echo "_Note: Hook logs record workflow file reads, not explicit start/finish events. Reads/Branch approximates engagement depth._"
  else
    echo "_No workflow usage data available._"
  fi

else
  # --- Plain text output (original) ---

  if [ -n "$PROJECT_FILTER" ]; then
    echo "Project: $PROJECT_FILTER"
    echo ""
  fi

  printf "%-30s %-10s %8s  %-20s  %s\n" "Name" "Type" "Count" "Last Used" "Projects"
  printf "%-30s %-10s %8s  %-20s  %s\n" "----" "----" "-----" "---------" "--------"

  if [ -n "$usage_data" ]; then
    while IFS=$'\t' read -r count event name last_ts projects; do
      printf "%-30s %-10s %8d  %-20s  %s\n" "$name" "$event" "$count" "$last_ts" "$projects"
      # Sub-agent dispatches of a skill are logged as agent_skill; they are
      # still uses of that skill, so they clear its "never invoked" entry.
      [ "$event" = "agent_skill" ] && event=skill
      seen["$event:$name"]=1
    done <<< "$usage_data"
  fi

  # Never-invoked items
  never_invoked=()
  for item in "${all_known[@]}"; do
    if [ -z "${seen[$item]:-}" ]; then
      never_invoked+=("$item")
    fi
  done

  if [ ${#never_invoked[@]} -gt 0 ]; then
    echo ""
    echo "Never invoked:"
    for item in "${never_invoked[@]}"; do
      printf "  %-30s (%s)\n" "${item#*:}" "${item%%:*}"
    done
  fi
fi
