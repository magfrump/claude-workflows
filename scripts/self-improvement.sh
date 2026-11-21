#!/bin/bash
# Automated self-improvement loop for the claude-workflows repo.
# Runs multiple rounds of: generate ideas → select tasks → implement in
# worktrees → validate → merge approved changes. Stops when ideas are
# exhausted or problem convergence is detected.
#
# Usage:
#   scripts/self-improvement.sh [--seed-file FILE]
#
# Options:
#   --seed-file FILE   Provide a file of seed ideas for the first round's
#                      divergent-design brainstorm. The file contents are
#                      injected into the idea-generation prompt as starting
#                      points (they count toward the idea total). Only used
#                      in round 1; subsequent rounds build on prior results.
#
# Environment variables:
#   CONVERGENCE_THRESHOLD  Percent overlap (0-100) of diagnosed problems
#                          with prior rounds that triggers early stop
#                          (default: 80)
#   TMPDIR                 Temp dir for mktemp; used if writable, else the run
#                          uses <repo>/.worktrees/si-tmp (set up as below).
#
# Configuration (near top of main block):
#   MAX_ROUNDS=3           Maximum number of improvement rounds (hardcoded)
# The next two are overridable via env var:
#   REPO_DIR               Repo to operate on. Defaults to the repo containing
#                          this script (scripts/ sits at the repo root), so the
#                          loop follows the checkout wherever it lives.
#   WORKTREE_BASE          Prefix for git worktree directories. Defaults to
#                          <repo>/.worktrees/si-wt (worktrees si-wt-<task>),
#                          the gitignored directory build loops use, made with
#                          its .gitignore of "*" when missing. It moved out of
#                          .claude/, where Claude Code asks before every write.
#
# Prerequisites:
#   - jq
#   - claude CLI
#   - git worktree support
#
# Outputs:
#   docs/working/feature-ideas-round-N.md   DD output per round
#   docs/working/tasks-round-N.json         Selected tasks per round
#   docs/working/round-N-report.json        Structured log per round
#   docs/working/round-history.json         Cumulative round history
#   docs/working/completed-tasks.md         Running list of approved work
#   docs/working/hypothesis-log.md          Hypothesis tracking table (Run column = SI_RUN_ID)
#   docs/working/si-run-id.txt              This run's id (YYYY-MM-DD-HHMMSS; archive prefix)

set -euo pipefail

# --- JSON logging helpers ---

# Clean up temp files and any leftover worktrees on early exit.
# Validation steps (e.g., self-eval) can leave untracked files in the worktree,
# so `git worktree remove` without --force fails silently and leaves orphans —
# always pass --force when cleaning up. RUN_WORKTREES tracks every worktree
# created by this invocation so a crash mid-run cleans them up too.
ROUND_LOG_FILE=""
RUN_WORKTREES=()
RUN_BRANCHES=()
# PIDs of the background implementer subshells still running. Global so the
# trap can stop them: removing a worktree out from under a live `claude` leaves
# an orphan that keeps editing (and committing into) a deleted directory.
RUN_PIDS=()
CLEANUP_DONE=""
# Set only while this run has a `git merge` of its own in flight, so cleanup
# never aborts a merge the user had in progress when the run was refused.
RUN_MERGING=""
cleanup() {
    # Run once: the INT/TERM/HUP traps exit, which fires EXIT again.
    [ -z "$CLEANUP_DONE" ] || return 0
    CLEANUP_DONE=1
    # A second INT/TERM/HUP while blocked in `wait` below would run `exit`
    # inside this trap and cut cleanup short for good (CLEANUP_DONE is set).
    trap '' INT TERM HUP
    if [ -n "$ROUND_LOG_FILE" ] && [ -f "$ROUND_LOG_FILE" ]; then
        rm -f "$ROUND_LOG_FILE"
    fi
    # Stop implementers BEFORE removing their worktrees. bash usually execs
    # the subshell's last command, so the tracked PID is often `claude` itself
    # (kill) and pkill -P reaches its direct children; if the subshell did not
    # exec, kill stops the subshell and pkill -P its `claude`. Deeper
    # descendants (a tool shell's own children) depend on claude exiting them.
    local p
    for p in "${RUN_PIDS[@]:-}"; do
        [ -n "$p" ] || continue
        pkill -TERM -P "$p" 2>/dev/null || true
        kill "$p" 2>/dev/null || true
    done
    for p in "${RUN_PIDS[@]:-}"; do
        [ -n "$p" ] || continue
        wait "$p" 2>/dev/null || true
    done
    RUN_PIDS=()
    # A crash (or signal) mid-merge would otherwise leave main wedged with
    # MERGE_HEAD and conflict markers in the working tree. Only when the merge
    # is ours: a refused run (dirty tree) must not discard the user's own merge.
    if [ -n "$RUN_MERGING" ] && [ -d "${REPO_DIR:-}" ] && git -C "$REPO_DIR" rev-parse -q --verify MERGE_HEAD >/dev/null 2>&1; then
        git -C "$REPO_DIR" merge --abort 2>/dev/null || true
    fi
    # Force-remove any worktrees this run created that are still around.
    # Run inside the main repo so `git worktree` commands target it (we may
    # have been cd'd elsewhere when the trap fires).
    if [ ${#RUN_WORKTREES[@]} -gt 0 ] && [ -d "${REPO_DIR:-}" ]; then
        for wt in "${RUN_WORKTREES[@]}"; do
            [ -d "$wt" ] || continue
            git -C "$REPO_DIR" worktree remove --force "$wt" 2>/dev/null || true
        done
        for br in "${RUN_BRANCHES[@]:-}"; do
            [ -n "$br" ] || continue
            git -C "$REPO_DIR" show-ref --verify --quiet "refs/heads/$br" || continue
            git -C "$REPO_DIR" branch -D "$br" 2>/dev/null || true
        done
        git -C "$REPO_DIR" worktree prune 2>/dev/null || true
    fi
}

# Drop a worktree dir and branch from the run-tracking arrays. Called after a
# worktree/branch has been deliberately disposed of (deleted, or intentionally
# retained for manual recovery) so the EXIT trap does not re-process it — either
# redundantly re-removing an already-gone path, or force-deleting work we chose
# to keep. Args: $1 = worktree dir, $2 = branch name.
untrack_worktree_and_branch() {
    local wt=$1 br=$2 i
    local new_wt=() new_br=()
    for i in "${RUN_WORKTREES[@]:-}"; do
        [ -n "$i" ] && [ "$i" != "$wt" ] && new_wt+=("$i")
    done
    for i in "${RUN_BRANCHES[@]:-}"; do
        [ -n "$i" ] && [ "$i" != "$br" ] && new_br+=("$i")
    done
    RUN_WORKTREES=("${new_wt[@]}")
    RUN_BRANCHES=("${new_br[@]}")
}

# Drop only a branch from RUN_BRANCHES, leaving its worktree tracked. Used at
# approval time: from then on a crash must keep the approved branch (the work
# survives for a manual merge) while its worktree dir can still be removed.
# Args: $1 = branch name.
untrack_branch() {
    local br=$1 i
    local new_br=()
    for i in "${RUN_BRANCHES[@]:-}"; do
        [ -n "$i" ] && [ "$i" != "$br" ] && new_br+=("$i")
    done
    RUN_BRANCHES=("${new_br[@]}")
}

# Create a task worktree on a new branch off main and register both for the
# EXIT trap. Refuses (returns 1, with a warning) when the branch or dir already
# exists: those are an earlier run's leftovers — e.g. an approved branch kept
# as conflict_unresolved for manual merge — and tracking them would let this
# run's trap force-delete that work. Tracking happens only after a successful
# add, so everything tracked was created by this run.
# Args: $1 = worktree dir, $2 = branch name. Runs git in the current directory.
create_task_worktree() {
    local wt=$1 br=$2
    if git show-ref --verify --quiet "refs/heads/$br" || [ -e "$wt" ]; then
        echo "Warning: $br or $wt already exists (earlier run?) — skipping task, leaving it intact" >&2
        return 1
    fi
    if ! git worktree add "$wt" -b "$br" main 2>/dev/null; then
        echo "Warning: could not create worktree $wt, skipping" >&2
        # Neither existed before the add, so any partial leftovers are ours.
        remove_worktree_and_branch "$wt" "$br" -D
        return 1
    fi
    RUN_WORKTREES+=("$wt")
    RUN_BRANCHES+=("$br")
}

# Make the default worktree directory, $1/.worktrees, the way
# `scripts/build-loop.sh --worktree-base` makes it (same layout and the same
# .gitignore of "*" when none is there, an existing one left as it is; that
# script roots it at git's main worktree, this one at $1), and
# check that git ignores what will be put there. It does not call that script:
# build-loop.sh is gate code and refuses outside its own caller checks.
# Refuses (returns 1, naming the gap and a way forward) on a symbolic link or
# non-directory, a .gitignore that is a link or not a plain file, or an ignore
# setup that would leave a task worktree visible to `git status` — a visible
# checkout is one `git add -A` away from being committed to main.
# Known gap, shared with wt_base: check-ignore tests one representative name
# ($2-x), so an existing .gitignore that ignores itself and only some $2-*
# names (say ".gitignore" and "si-wt-?") passes; a fresh "*" file has no such
# gap.
# Args: $1 = repo dir (absolute), $2 = name prefix under .worktrees (si-wt; si-tmp/tmp),
#       $3 = the way forward the errors name (default: set WORKTREE_BASE).
ensure_worktree_dir() {
    local repo=$1 prefix=$2 b g out rc=0
    b="$repo/.worktrees"; g="$b/.gitignore"
    local fix="${3:-or set WORKTREE_BASE to a directory prefix of your own}"
    if [ -L "$b" ] || { [ -e "$b" ] && [ ! -d "$b" ]; }; then
        echo "Error: $b is a symbolic link or not a directory; remove it, $fix" >&2
        return 1
    fi
    if ! mkdir -p -- "$b" 2>/dev/null; then
        echo "Error: could not make the worktree directory $b; $fix" >&2
        return 1
    fi
    if [ -L "$g" ] || { [ -e "$g" ] && [ ! -f "$g" ]; }; then
        echo "Error: $g is a symbolic link or not a plain file; remove it, $fix" >&2
        return 1
    fi
    # set -C (noclobber): never write through a file or link that appeared
    # after the test above; losing that race leaves the winner's file, which
    # the ignore check below then judges.
    if [ ! -e "$g" ] && ! ( set -C; printf '*\n' > "$g" ) 2>/dev/null && { [ ! -f "$g" ] || [ -L "$g" ]; }; then
        echo "Error: could not write $g; $fix" >&2
        return 1
    fi
    # Two reads: nothing under .worktrees shows in `git status`, and a new
    # task worktree's name there is ignored too. check-ignore takes no
    # pathspec magic, so an inherited GIT_LITERAL_PATHSPECS=1 (the dev-cycle
    # reader exports it) is turned off for its one fixed name, as wt_base does.
    out=$(git -C "$repo" status --porcelain --untracked-files=normal -- .worktrees 2>/dev/null) || rc=128
    [ "$rc" -ne 0 ] || GIT_LITERAL_PATHSPECS=0 git -C "$repo" check-ignore -q -- ".worktrees/$prefix-x" 2>/dev/null || rc=$?
    if [ "$rc" -gt 1 ]; then
        echo "Error: git could not say whether it ignores $b (git status or check-ignore failed); $fix" >&2
        return 1
    fi
    if [ "$rc" -eq 1 ] || [ -n "$out" ]; then
        echo "Error: git does not ignore everything in $b (its .gitignore, or a negation in another one); make it ignore the directory's contents, as a .gitignore of * does, $fix" >&2
        return 1
    fi
}

# Initialize a round log object as a temp file; sets ROUND_LOG_FILE
init_round_log() {
    local round=$1
    ROUND_LOG_FILE=$(mktemp)
    jq -n --argjson round "$round" --arg ts "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
        '{round: $round, timestamp: $ts, ideas: {}, tasks: {}, validation: {}, merges: {}, outcome: "incomplete"}' \
        > "$ROUND_LOG_FILE"
    # Truncate per-round validation log so re-runs of the same round don't
    # accumulate stale entries from prior runs.
    : > "$WORKING_DIR/validation-round-${round}.log"
}

# Update a top-level field in the round log
update_round_log() {
    local path=$1 value=$2
    jq_update_inplace "$ROUND_LOG_FILE" --argjson v "$value" "$path = \$v"
}

# Record a gate result for a task
record_gate() {
    local task_id=$1 gate=$2 status=$3
    jq_update_inplace "$ROUND_LOG_FILE" --arg tid "$task_id" --arg g "$gate" --arg s "$status" \
        '.validation[$tid][$g] = $s'
}

# Record structured failure details for a gate
# Args: $1 = task_id, $2 = gate name, $3 = JSON object with detail fields
record_gate_detail() {
    local task_id=$1 gate=$2 detail_json=$3
    local detail_key="${gate}_detail"
    jq_update_inplace "$ROUND_LOG_FILE" --arg tid "$task_id" --arg dk "$detail_key" --argjson detail "$detail_json" \
        '.validation[$tid][$dk] = $detail'
}

# Write per-round report and append to round-history.json
finalize_round_log() {
    local round=$1
    # Write per-round report
    cp "$ROUND_LOG_FILE" "$WORKING_DIR/round-${round}-report.json"

    # Append to round-history.json
    jq_update_inplace "$ROUND_HISTORY" --slurpfile entry "$ROUND_LOG_FILE" '. += $entry'

    rm -f "$ROUND_LOG_FILE"

    # Refresh the morning summary after every round so canceled or crashed
    # runs still leave a partial summary on disk.
    if declare -f generate_morning_summary >/dev/null 2>&1; then
        generate_morning_summary "${START_ROUND:-1}" "$round" \
            "$WORKING_DIR/morning-summary.md" "$WORKING_DIR" >/dev/null 2>&1 || true
    fi
}

# --- Shared utility functions (sourced from lib) ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/preflight.sh
source "$SCRIPT_DIR/lib/preflight.sh"
# shellcheck source=lib/json-utils.sh
source "$SCRIPT_DIR/lib/json-utils.sh"
# shellcheck source=lib/si-functions.sh
source "$SCRIPT_DIR/lib/si-functions.sh"
# shellcheck source=lib/si-input.sh
source "$SCRIPT_DIR/lib/si-input.sh"
# shellcheck source=lib/si-morning-summary.sh
source "$SCRIPT_DIR/lib/si-morning-summary.sh"
# shellcheck source=lib/si-commit.sh
source "$SCRIPT_DIR/lib/si-commit.sh"

# --- Round summary printer ---
# Reads the current ROUND_LOG_FILE to print a one-line human-readable summary.
# Args: $1 = round number, $2 = validation log path
# Output format: Round N: X launched, Y approved, Z rejected (failure modes: ...)
print_round_summary() {
    local round=$1
    local validation_log=$2

    local launched approved rejected failure_modes summary_line
    launched=$(jq '[.validation | to_entries[] | select(.value.verdict != null)] | length' "$ROUND_LOG_FILE")
    approved=$(jq '[.validation | to_entries[] | select(.value.verdict == "approved")] | length' "$ROUND_LOG_FILE")
    rejected=$(jq '[.validation | to_entries[] | select(.value.verdict == "rejected")] | length' "$ROUND_LOG_FILE")

    # Extract failure modes: for each rejected task, find gates that failed
    failure_modes=$(jq -r '
        [.validation | to_entries[] | select(.value.verdict == "rejected") |
         .value | to_entries[] | select(.value == "fail" and .key != "verdict") | .key
        ] | unique | join(", ")' "$ROUND_LOG_FILE")

    if [ -z "$failure_modes" ]; then
        summary_line="Round ${round}: ${launched} launched, ${approved} approved, ${rejected} rejected"
    else
        summary_line="Round ${round}: ${launched} launched, ${approved} approved, ${rejected} rejected (failure modes: ${failure_modes})"
    fi

    echo "$summary_line"
    echo "$summary_line" >> "$validation_log"
}

# --- Headless (`claude -p`) confinement flags ---
# Headless sessions do NOT inherit the interactive session's defaults, and the
# two differences below silently break prompts that read fine to a human:
#
#   1. Write/Edit are DENIED by default in `claude -p`. A prompt that says
#      "write the rubric to docs/reviews/" runs to completion, reports
#      success, and persists nothing. `--permission-mode acceptEdits` is what
#      makes the file actually appear.
#   2. Read is CONFINED to the session's cwd. An orchestrator skill told to
#      read its critics' `skills/<name>/SKILL.md` from outside cwd gets
#      BLOCKED on each read and silently falls back to briefing the critics
#      from its own paraphrase of the role — a materially weaker reviewer than
#      the one the prompt believes it is invoking (see
#      archive/docs/2026-08-06-experiment-results-code-review-2026-07-29.md Result 8a:
#      the role skill, not the model tier, is the load-bearing element).
#      `--add-dir` per out-of-cwd root is what makes those reads resolve.
#
# Both verified empirically 2026-07-30. Every `claude -p` below that writes
# files, or reads outside its cwd, must carry the corresponding flags.
#
# Args: $@ = extra directories that must be readable beyond cwd. Empty or
#            non-existent entries are dropped so the flag list never names a
#            directory the CLI would reject.
# Output: one flag token per line — collect with `mapfile -t arr < <(...)`.
claude_headless_flags() {
    local dir
    printf '%s\n' "--permission-mode" "acceptEdits"
    for dir in "$@"; do
        [ -n "$dir" ] || continue
        [ -d "$dir" ] || continue
        printf '%s\n' "--add-dir" "$dir"
    done
}

# --- Rubric selection for the advisory rubric/sentinel cross-check ---
# The archive is populated by copying `$WT_DIR/docs/reviews/*.md` wholesale, and
# these repos carry rubrics from *previous* branches in-tree. The old selector
# was `ls -1 .../code-review-rubric*.md | head -1`, which returns the
# lexicographically first name — for date-stamped rubrics that is the OLDEST
# one, i.e. reliably the wrong file whenever any prior rubric is committed. Two
# measurement batches were discarded to that bug (docs/thoughts/
# code-review-evaluation-state.md §5.4 trap 1). It was also the outstanding
# SC2012 shellcheck finding; globbing instead of parsing `ls` clears it.
#
# Select by CONTENT: a rubric belongs to this run only if it names the reviewed
# commit or the run date. Filenames count too, since the skill encodes both the
# date and (often) the commit range in the name. Scoring: commit match is worth
# more than date match, because a stale rubric written today by a concurrent run
# would tie on date alone.
#
# Emits nothing — deliberately — when no candidate matches, or when the best
# score is a tie. The cross-check this feeds is advisory, so "no cross-check"
# is a safe answer and a guess is not; the whole point of the fix is to stop
# silently reading someone else's rubric.
#
# Args: $1 = archive dir, $2 = reviewed commit SHA (full or short, may be empty),
#       $3 = run date as YYYY-MM-DD (may be empty).
# Output: the single matching rubric path, or nothing.
select_run_rubric() {
    local dir=${1:-} sha=${2:-} run_date=${3:-}
    [ -d "$dir" ] || return 0
    local short=""
    [ -n "$sha" ] && short=${sha:0:7}
    local f haystack score best="" best_score=0 ties=0
    for f in "$dir"/code-review-rubric*.md; do
        [ -f "$f" ] || continue
        # Basename first so a commit range encoded only in the filename counts.
        haystack=$(printf '%s\n' "${f##*/}"; cat "$f")
        score=0
        # Here-strings, not `printf | grep -q`: under this script's pipefail,
        # grep -q exits at its first match, printf dies of SIGPIPE writing the
        # rest, and the pipeline's 141 silently drops the point. That broke ties
        # under load, and dropped any point whose match was followed by more
        # text than the pipe absorbs (always from about 128 KiB on the dev host)
        # (docs/working/research-2026-11-20-rubric-selection-flake.md).
        if [ -n "$short" ] && grep -qiE "(^|[^0-9a-fA-F])${short}[0-9a-fA-F]*([^0-9a-fA-F]|$)" <<< "$haystack"; then
            score=$((score + 2))
        fi
        if [ -n "$run_date" ] && grep -qF -- "$run_date" <<< "$haystack"; then
            score=$((score + 1))
        fi
        [ "$score" -gt 0 ] || continue
        # What decides a tie: the score alone (commit match 2, date match 1),
        # computed from the file's name and content. Two files on the best score
        # are a tie and emit nothing; glob order, mtimes and run timing never
        # pick between them.
        if [ "$score" -gt "$best_score" ]; then
            best_score=$score
            best=$f
            ties=1
        elif [ "$score" -eq "$best_score" ]; then
            ties=$((ties + 1))
        fi
    done
    [ "$best_score" -gt 0 ] || return 0
    [ "$ties" -eq 1 ] || return 0
    printf '%s\n' "$best"
}

# --- File-scope gate match ---
# Is a changed path covered by the task's declared files_touched list? Whole-
# path match: the old `grep -qF` substring test let `a.sh` pass on a declared
# `scripts/a.sh.bak`, or `foo.md` on `docs/foo.md`. A declared entry ending in
# `/` (or naming a directory without one, e.g. `skills/foo`) covers
# everything beneath it; a leading `./` is ignored.
# Args: $1 = changed path, $2 = declared paths, one per line.
# Returns: 0 if in scope, 1 otherwise.
file_in_declared_scope() {
    local file=$1 declared=$2 entry
    while IFS= read -r entry; do
        # The task schema accepts `./x` and directory entries with or without
        # a trailing slash; normalise both, then match the path exactly or as
        # something beneath the entry.
        entry=${entry#./}
        entry=${entry%/}
        [ -n "$entry" ] || continue
        [ "$file" = "$entry" ] && return 0
        [[ "$file" == "$entry/"* ]] && return 0
    done <<< "$declared"
    return 1
}

# --- Main execution guard ---
# Allows sourcing this file for its functions (e.g., in tests) without
# running the top-level loop.
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then

# Traps are installed only when run as a script: a sourcing bats test that
# inherits them loses its own EXIT/ERR handlers, and a failing test then
# vanishes from the TAP output. EXIT only, not ERR: under `set -e` every ERR
# is immediately followed by the exit (same firing conditions), so ERR just
# ran cleanup twice. The signal traps turn INT/TERM/HUP into an ordinary exit
# so EXIT → cleanup runs deterministically, including while blocked in `wait`.
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

# Parse arguments
SEED_FILE=""
while [ $# -gt 0 ]; do
    case "$1" in
        --seed-file)
            if [ -z "${2:-}" ]; then
                echo "Error: --seed-file requires a file path argument" >&2
                exit 1
            fi
            SEED_FILE="$2"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1" >&2
            exit 1
            ;;
    esac
done

if [ -n "$SEED_FILE" ] && [ ! -f "$SEED_FILE" ]; then
    echo "Error: seed file not found: $SEED_FILE" >&2
    exit 1
fi

# Configuration
# REPO_DIR: derive from the script's own location (scripts/ lives at the repo
# root) rather than hardcoding a home path. The 2026-07 sandbox move relocated
# the checkout from ~/claude-workflows to the project workspace, and writes
# outside the project + scratchpad are denied — a hardcoded ~ path breaks both
# the `cd` below and every worktree create. Overridable for tests/cron.
REPO_DIR="${REPO_DIR:-$(cd "$SCRIPT_DIR/.." && pwd)}"
# Canonicalize to an absolute path. The default already is (cd/pwd), but an env
# override may be relative — and WORKTREE_BASE, the EXIT-trap's `git -C`, and
# the `cd "$REPO_DIR"` below all build on it, so a relative value would resolve
# against the wrong base once we cd into it. A non-existent override fails the
# cd loudly here rather than misbehaving later.
REPO_DIR="$(cd "$REPO_DIR" && pwd)"
# WORKTREE_BASE: per-task worktrees must land inside the sandbox write-allowlist
# (project + scratchpad); the old ~/wt sits outside it. The default is
# .worktrees/si-wt-<task>, beside the build loops' worktrees
# (build-loop.sh --worktree-base). It used to be .claude/wt-<task>, but Claude
# Code asks before a write under .claude/ other than its own .claude/worktrees/,
# and an allow rule does not stop it, so every write in such a worktree could
# ask the owner. ensure_worktree_dir (main block) makes the directory and its
# .gitignore of "*" and refuses if git would see a worktree there. A
# WORKTREE_BASE other than the default is used as given, with no such setup
# or check (the TMPDIR fallback below still sets up .worktrees/ for itself).
SI_DEFAULT_WORKTREE_BASE="$REPO_DIR/.worktrees/si-wt"
WORKTREE_BASE="${WORKTREE_BASE:-$SI_DEFAULT_WORKTREE_BASE}"
MAX_ROUNDS=3
WORKING_DIR="$REPO_DIR/docs/working"
ROUND_HISTORY="$WORKING_DIR/round-history.json"

# Check required dependencies (preflight.sh sourced earlier via lib/)
require_command jq

CONVERGENCE_THRESHOLD=${CONVERGENCE_THRESHOLD:-80}  # percent overlap to trigger convergence
HISTORY_FILE="$REPO_DIR/docs/working/problem-history.json"

# Worktrees fork from main and approved branches merge into HEAD, so the run
# only makes sense on a clean main. Checked before the first write below so a
# refused run leaves nothing behind. See require_clean_main().
(cd "$REPO_DIR" && require_clean_main) || exit 1
# Before any other write, so a refusal here leaves at most .worktrees/ and
# the .gitignore it made there behind.
if [ "$WORKTREE_BASE" = "$SI_DEFAULT_WORKTREE_BASE" ]; then
    ensure_worktree_dir "$REPO_DIR" "${SI_DEFAULT_WORKTREE_BASE##*/}" || exit 1
fi

# The sandbox write-allowlist covers the project and scratchpad, not bare /tmp.
# mktemp honours $TMPDIR but falls back to /tmp when it is unset, which may be
# unwritable under the hardened sandbox. Fire the fallback when $TMPDIR is unset
# OR points at a non-writable dir (a parent may export TMPDIR=/tmp, which the
# sandbox denies); otherwise the first mktemp aborts the whole run under set -e.
# The fallback, .worktrees/si-tmp, is set up and checked as the worktrees are
# (it was .claude/tmp, where Claude Code asks before every write).
# The ignore check probes a name inside si-tmp/, where mktemp's files land.
if [ -z "${TMPDIR:-}" ] || [ ! -d "${TMPDIR}" ] || [ ! -w "${TMPDIR}" ]; then
    SI_TMP_FIX="or export TMPDIR as a writable directory of your own"
    SI_TMP="$REPO_DIR/.worktrees/si-tmp"
    if [ -L "$SI_TMP" ]; then
        echo "Error: $SI_TMP is a symbolic link; remove it, $SI_TMP_FIX" >&2
        exit 1
    fi
    ensure_worktree_dir "$REPO_DIR" si-tmp/tmp "$SI_TMP_FIX" || exit 1
    export TMPDIR="$SI_TMP"
    if ! mkdir -p -- "$TMPDIR" 2>/dev/null; then
        echo "Error: $TMPDIR is a symbolic link or could not be made; remove it, $SI_TMP_FIX" >&2
        exit 1
    fi
fi

mkdir -p "$WORKING_DIR"
touch "$WORKING_DIR/completed-tasks.md"

# Run identifier (Q-047). Round numbers restart every run, so hypothesis-log
# rows carry this id in their Run column to say which run they belong to. It
# is the prefix archive-working-docs.sh gives this run's files when they are
# archived — that script reads si-run-id.txt for its default prefix, so the
# two agree even when the archive happens on a later day. The default
# (si_default_run_id) carries the start time as well as the date, so two runs
# on one day do not share an id. Override with SI_RUN_ID — it becomes a
# file-name prefix and a markdown cell, so only [A-Za-z0-9._-] is accepted.
SI_RUN_ID="${SI_RUN_ID:-$(si_default_run_id)}"
if [[ ! "$SI_RUN_ID" =~ ^[A-Za-z0-9._-]+$ ]]; then
    echo "Error: SI_RUN_ID must match [A-Za-z0-9._-]+ (got: $SI_RUN_ID)" >&2
    exit 1
fi
printf '%s\n' "$SI_RUN_ID" > "$WORKING_DIR/si-run-id.txt"

# Initialize round-history.json if it doesn't exist
if [ ! -f "$ROUND_HISTORY" ]; then
    echo '[]' > "$ROUND_HISTORY"
fi

if [ ! -f "$HISTORY_FILE" ]; then
    echo '{}' > "$HISTORY_FILE"
fi

cd "$REPO_DIR"

# --- Pre-run input ---
# Parse user feedback, priorities, and constraints from si-input.md.
# Variables SI_FEEDBACK, SI_PRIORITIES, SI_OFF_LIMITS, SI_CONTEXT are set
# (empty strings if file is missing or sections are blank).
parse_si_input "$WORKING_DIR/si-input.md" || true

# Decision 012 pillar 3: pre-commitment hypotheses attached to priorities.
# Extracts the structured (priority, hypothesis) pairs the planner should
# inherit verbatim. Empty array when the user attached none — free-form prose
# in SI_PRIORITIES continues to flow through the unchanged injection below.
SI_PRIORITY_HYPOTHESES_JSON=$(parse_si_priority_hypotheses)

# Build user input context for injection into prompts
USER_INPUT_CONTEXT=""
if [ -n "$SI_FEEDBACK" ]; then
    USER_INPUT_CONTEXT+="
## User feedback

${SI_FEEDBACK}
"
fi
if [ -n "$SI_PRIORITIES" ]; then
    USER_INPUT_CONTEXT+="
## User priorities

${SI_PRIORITIES}
"
fi
if [ -n "$SI_OFF_LIMITS" ]; then
    USER_INPUT_CONTEXT+="
## Off-limits — do not propose ideas touching these topics or files

${SI_OFF_LIMITS}
"
fi
if [ -n "$SI_CONTEXT" ]; then
    USER_INPUT_CONTEXT+="
## User context

${SI_CONTEXT}
"
fi

# --- Test-gate baseline (failure isolation) ---
# Capture which bats tests already fail on the base commit BEFORE any task
# runs. The `tests` gate (Gate 1e) charges a task only for failures it adds on
# top of this baseline — otherwise one pre-existing breakage (e.g. a deleted
# file still referenced by a test) would reject every task in the run, as
# happened on 2026-05-19 when all 14 tasks were rejected for an unrelated
# bug-diagnosis.md regression. Approved tasks only merge when green, so the
# baseline captured here stays valid across mid-run merges.
# REPO_ROOT is the same checkout as REPO_DIR (both derive from the script's
# location); alias it so the test-baseline path can't drift from WORKING_DIR.
REPO_ROOT="$REPO_DIR"
TEST_BASELINE_FILE="$WORKING_DIR/test-baseline.txt"
: > "$TEST_BASELINE_FILE"
if [ -d "$REPO_ROOT/test" ] && command -v bats &>/dev/null; then
    (cd "$REPO_ROOT" && bats test/ 2>&1) | tap_failing_names > "$TEST_BASELINE_FILE" || true
    # grep -c already prints 0 on no match (exit 1); `|| echo 0` inside the
    # substitution appended a second 0, giving "0\n0".
    BASELINE_COUNT=$(grep -c . "$TEST_BASELINE_FILE" 2>/dev/null) || true
    BASELINE_COUNT=${BASELINE_COUNT:-0}
    if [ "$BASELINE_COUNT" -gt 0 ]; then
        echo "############################################################" >&2
        echo "WARNING: $BASELINE_COUNT test(s) ALREADY FAIL on the base commit." >&2
        echo "These pre-existing failures will NOT be charged against tasks;" >&2
        echo "tasks are rejected only for NEW failures they introduce. Fix the" >&2
        echo "baseline so it cannot mask a real regression:" >&2
        sed 's/^/  - /' "$TEST_BASELINE_FILE" >&2
        echo "############################################################" >&2
    fi
fi

# Track which round we start at (for morning summary)
START_ROUND=1

for ROUND in $(seq 1 $MAX_ROUNDS); do
    echo "=== Round $ROUND ==="
    init_round_log "$ROUND"

    # -------------------------------------------------------
    # Step 0b: Build prior-round context for idea generation
    # -------------------------------------------------------
    PRIOR_CONTEXT=""
    if [ "$ROUND" -gt 1 ]; then
        PREV=$((ROUND - 1))
        PREV_TASKS_FILE="$WORKING_DIR/tasks-round-$PREV.json"

        # Categorize prior-round tasks by validation verdict. Read this run's
        # per-round report, not round-history.json: history accumulates across
        # runs while round numbers restart at 1, so `select(.round == N)`
        # matched several runs' entries and yielded a multi-line verdict.
        PREV_REPORT="$WORKING_DIR/round-$PREV-report.json"
        APPROVED_LIST=""
        REJECTED_LIST=""
        if [ -f "$PREV_TASKS_FILE" ]; then
            while IFS= read -r TID; do
                [ -z "$TID" ] && continue
                VERDICT=$(jq -r --arg tid "$TID" \
                    '.validation[$tid].verdict // "unknown"' \
                    "$PREV_REPORT" 2>/dev/null) || VERDICT="unknown"

                TDESC=$(jq -r --arg tid "$TID" '.[] | select(.id==$tid) | .description' "$PREV_TASKS_FILE" 2>/dev/null) || TDESC=""

                if [ "$VERDICT" = "approved" ]; then
                    APPROVED_LIST="${APPROVED_LIST}
  - ${TID}: ${TDESC}"
                elif [ "$VERDICT" = "rejected" ]; then
                    FAIL_GATE=$(jq -r --arg tid "$TID" \
                        '[.validation[$tid] | to_entries[] | select(.value == "fail") | .key] | join(", ")' \
                        "$PREV_REPORT" 2>/dev/null) || FAIL_GATE="unknown"
                    REJECTED_LIST="${REJECTED_LIST}
  - ${TID} (failed: ${FAIL_GATE}): ${TDESC}"
                fi
                # Skip tasks with "unknown" verdict — they were never validated
            done < <(jq -r '.[].id' "$PREV_TASKS_FILE" 2>/dev/null)
        fi

        # Assemble context block — only include sections that have content
        PRIOR_CONTEXT=""
        CONTEXT_SECTIONS=""
        if [ -n "$APPROVED_LIST" ]; then
            CONTEXT_SECTIONS="${CONTEXT_SECTIONS}
APPROVED (already implemented, do not re-propose):${APPROVED_LIST}
"
        fi
        if [ -n "$REJECTED_LIST" ]; then
            CONTEXT_SECTIONS="${CONTEXT_SECTIONS}
REJECTED (failed validation — consider re-proposing with improvements):${REJECTED_LIST}
"
        fi
        if [ -n "$CONTEXT_SECTIONS" ]; then
            PRIOR_CONTEXT="
## Prior round ($PREV) results — use this to guide your ideas

Note: This covers only the most recent round. See docs/working/completed-tasks.md
for the complete history of all approved work across all rounds.
${CONTEXT_SECTIONS}
Focus on: (1) re-attempting rejected ideas with fixes for their failure reasons,
or (2) identifying genuinely new problems. Re-attempts count as valid ideas — do
not dismiss them as 'already proposed'. Only ideas listed as APPROVED are
off-limits."
        fi
    fi

    # -------------------------------------------------------
    # Step 1: Generate ideas
    # -------------------------------------------------------

    # Build seed context (only for round 1)
    SEED_CONTEXT=""
    if [ "$ROUND" -eq 1 ] && [ -n "$SEED_FILE" ]; then
        SEED_CONTENT=$(cat "$SEED_FILE")
        SEED_CONTEXT="
## Seed ideas — use these as starting points

The following ideas have been provided as seeds. Include them in your
brainstorm (they count toward your idea total) and expand on them, but
also generate additional ideas beyond these seeds.

${SEED_CONTENT}
"
    fi

    echo "Generating ideas (round $ROUND)..."
    # The ideas file is gitignored and outlives the run; a leftover from an
    # earlier run would pass the "did claude write it" check below.
    rm -f "$WORKING_DIR/feature-ideas-round-$ROUND.md"
    # Writes docs/working/feature-ideas-round-$ROUND.md; reads only the repo's
    # own workflows/ under cwd. See claude_headless_flags().
    mapfile -t IDEAS_FLAGS < <(claude_headless_flags)
    claude -p "${IDEAS_FLAGS[@]}" "Follow the divergent-design workflow in workflows/divergent-design.md.

Generate feature improvement ideas for the workflows in this repo.
Review docs/working/completed-tasks.md for what has already been done.
${PRIOR_CONTEXT}${SEED_CONTEXT}${USER_INPUT_CONTEXT}

IMPORTANT — External-impact requirement:
At least 3 of your generated ideas MUST directly improve a workflow or
skill that is used in external projects. Examples of external-facing
artifacts include: divergent-design, research-plan-implement, pr-prep,
user-testing-workflow, codebase-onboarding, and skills
like fact-check, ui-visual-review, cowen-critique, and
yglesias-critique. Remaining idea slots may target internal SI
infrastructure. Mark each idea with [EXTERNAL] or [INTERNAL] so this
constraint is verifiable.

If you cannot generate at least 3 genuinely new and valuable ideas that
are not already completed or in progress, write only the word DONE on the
first line of your output and stop. Note: re-attempts of rejected ideas
count as genuinely new ideas.

Otherwise, write the full divergent design output to
docs/working/feature-ideas-round-$ROUND.md.

ROUND-LEVEL CLAIM — required final section (decision 012 pillar 1b):

After the standard DD output, append a section titled exactly:

  ## Hypothesis: this round's claim

The body is one paragraph of pillar-2 adversarial framing — name the most
likely way THIS ROUND (taken as a whole, across all selected ideas) fails
to deliver value, and the concrete observation that would tell you that
failure happened. A claim that just restates a single idea's hypothesis is
not a round claim; the claim must cover the round as a unit.

After the paragraph, declare four structured fields verbatim, in this
order, as a bulleted list (field names match the per-task schema):

  - evaluator: script | user
  - requires: { metric_logged?: <name>, invocations?: <int>, days_elapsed?: <int> }
  - hypothesis_window: <integer rounds before this claim can be evaluated>
  - hypothesis_source: user | planner

Field semantics (same as per-task hypotheses — see decision 012 pillars 1
and 3):

  - evaluator: pick \"script\" when a future round-claim evaluator can
    decide from the invocation log at ~/.claude/logs/usage.jsonl without
    a human judgement call; pick \"user\" when only a human observation
    can decide. Both are first-class; do not default to one to dodge the
    choice.
  - requires: preconditions the round-claim evaluator checks before
    deciding. Use only the keys metric_logged, invocations, days_elapsed.
    When unmet, the verdict is INCONCLUSIVE (never auto-REFUTED).
  - hypothesis_window: pick 1-5 rounds using the same scale as per-task
    hypotheses — 1 if the failure is observable in next round's
    artifacts, 2-3 if it requires accumulated usage, 4-5 if it requires
    real-world adoption.
  - hypothesis_source: set to \"user\" only when a matching si-input.md
    priority's attached hypothesis covers this round's overall direction
    and you have copied that hypothesis verbatim. Otherwise set
    \"planner\".

The separate round-claim evaluator consumes this structured section; the
DD content above is unchanged."

    # Check for termination
    IDEAS_FILE="$WORKING_DIR/feature-ideas-round-$ROUND.md"
    if [ ! -f "$IDEAS_FILE" ] || head -1 "$IDEAS_FILE" | grep -qi "DONE"; then
        echo "No more good ideas. Stopping after $((ROUND - 1)) rounds."
        update_round_log '.ideas' '{"generated": false, "count": 0}'
        update_round_log '.outcome' '"exhausted"'
        finalize_round_log "$ROUND"
        break
    fi

    # Count ideas from the ideas file (lines starting with a numbered list pattern)
    # Not `|| echo 0` inside $(): grep -c prints 0 itself on no match, and the
    # resulting "0\n0" is invalid JSON for --argjson below (aborts the run).
    IDEA_COUNT=$(grep -cE '^\s*[0-9]+\.' "$IDEAS_FILE" 2>/dev/null) || true
    IDEA_COUNT=${IDEA_COUNT:-0}
    IDEAS_JSON=$(jq -n --argjson count "$IDEA_COUNT" --arg file "feature-ideas-round-$ROUND.md" \
        '{generated: true, count: $count, file: $file}')
    update_round_log '.ideas' "$IDEAS_JSON"

    # -------------------------------------------------------
    # Step 1b: Convergence detection
    # -------------------------------------------------------
    # Extract diagnosed problems from the DD output and compare against
    # prior rounds. If >= CONVERGENCE_THRESHOLD% of problems overlap, stop.
    echo "Checking for convergence (round $ROUND)..."

    # --- DD Output Format Contract: Diagnose Section ---
    # Asks Claude to extract diagnosed problems from the DD output file.
    #
    # Expected DD output structure (from divergent-design.md step 2):
    #   ## 2. Diagnose
    #   <prose listing concrete problems, requirements, and constraints>
    #
    # The prompt instructs Claude to find a heading like "## 2. Diagnose"
    # (or similar) and extract each problem as a one-line summary, returning
    # a JSON array of strings. Example:
    #   ["Session continuity is fragile", "No feedback loop from usage"]
    #
    # Post-processing:
    #   - Leading whitespace is stripped (sed)
    #   - Only the first line matching a JSON array (^\[) is kept
    #   - Result is validated with jq; falls back to [] on parse failure
    #
    # The extracted PROBLEMS_JSON is used in two places:
    #   1. Convergence detection (immediately below) — compared against
    #      problem-history.json to detect repeated problem sets
    #   2. Problem history update (step 4b) — approved tasks' problems are
    #      recorded so future rounds can detect convergence
    #
    # If the DD output omits the Diagnose section or changes its heading
    # format, Claude may return [], skipping convergence detection for
    # that round.
    # ---
    PROBLEMS_JSON=$(claude -p "Read docs/working/feature-ideas-round-$ROUND.md.

Find the Diagnose section (usually '## 2. Diagnose' or similar).
Extract each diagnosed problem into a short one-line summary (just the core issue, no elaboration).

Output ONLY a JSON array of strings, nothing else. Example:
[\"Session continuity is fragile\", \"No feedback loop from usage\"]

If there is no Diagnose section, output an empty array: []" 2>/dev/null | sed 's/^[[:space:]]*//' | grep -E '^\[' | head -1) || true

    # Validate we got a JSON array; default to empty if extraction failed
    if ! echo "$PROBLEMS_JSON" | jq empty 2>/dev/null; then
        echo "  Warning: could not extract problems, skipping convergence check"
        PROBLEMS_JSON="[]"
    fi

    PROBLEM_COUNT=$(echo "$PROBLEMS_JSON" | jq 'length')

    # --- DD Output Format Contract: Convergence Detection ---
    # Uses the PROBLEMS_JSON extracted above (a JSON array of problem strings)
    # to detect whether this round's diagnosed problems overlap with prior
    # rounds' problems beyond a threshold (CONVERGENCE_THRESHOLD, default 80%).
    #
    # Data flow:
    #   1. PROBLEMS_JSON (current round) — extracted from DD's Diagnose section
    #   2. PRIOR_PROBLEMS — flattened from problem-history.json, which stores
    #      per-round arrays keyed by round number: {"1": [...], "2": [...]}
    #      Only problems addressed by approved tasks are in the history.
    #   3. Claude compares current vs prior problems for semantic overlap,
    #      returning a single integer (0-100) representing overlap percentage
    #   4. If overlap >= CONVERGENCE_THRESHOLD, the loop breaks (no more rounds)
    #
    # This means convergence is only triggered by re-diagnosing problems that
    # were already solved, not by recurring unsolved problems.
    # ---
    PRIOR_PROBLEMS=$(jq -r '[.[]] | add // [] | .[]' "$HISTORY_FILE" 2>/dev/null | sort -u) || true
    if [ "$PROBLEM_COUNT" -gt 0 ] && [ -n "$PRIOR_PROBLEMS" ]; then
        echo "  Comparing $PROBLEM_COUNT problems against prior rounds..."

        # Use Claude to assess semantic overlap between current and prior problems.
        # Variable parts are assigned first, then a quoted heredoc provides the
        # static instruction text — preventing accidental shell expansion of
        # special characters in PRIOR_PROBLEMS.
        OVERLAP_PROMPT="You are comparing two sets of problem descriptions to detect convergence.

CURRENT ROUND PROBLEMS:
${PROBLEMS_JSON}

ALL PRIOR ROUND PROBLEMS:
${PRIOR_PROBLEMS}

"
        read -r -d '' _CONVERGENCE_BODY <<'CONVERGENCE_EOF' || true
For each current problem, determine if it is semantically equivalent to (or a minor restatement of) any prior problem. Two problems overlap if they describe the same underlying issue, even if worded differently.

Output ONLY a single integer: the percentage of current problems that overlap with prior problems (0-100). Nothing else.
CONVERGENCE_EOF
        OVERLAP_PROMPT+="$_CONVERGENCE_BODY"
        OVERLAP_RESULT=$(claude -p "$OVERLAP_PROMPT" 2>/dev/null | grep -oP '\d+' | head -1) || true

        if [ -n "$OVERLAP_RESULT" ] && check_convergence_threshold "$OVERLAP_RESULT" "$CONVERGENCE_THRESHOLD"; then
            echo "Convergence detected: ${OVERLAP_RESULT}% of problems overlap with prior rounds (threshold: ${CONVERGENCE_THRESHOLD}%)."
            echo "Stopping before round $ROUND implementation ($((ROUND - 1)) rounds completed)."
            echo "[round-$ROUND] CONVERGED: ${OVERLAP_RESULT}% problem overlap" >> "$WORKING_DIR/validation-round-$ROUND.log"
            # Finalize like every other early exit, so the round still gets a
            # report and a round-history entry.
            update_round_log '.outcome' '"converged"'
            finalize_round_log "$ROUND"
            break
        elif [ -n "$OVERLAP_RESULT" ]; then
            echo "  Overlap: ${OVERLAP_RESULT}% (threshold: ${CONVERGENCE_THRESHOLD}%), continuing."
        fi
    fi

    # Problem history is updated after validation (step 4b) so that only
    # problems addressed by approved tasks are recorded.

    # -------------------------------------------------------
    # Step 2: Filter into independent tasks
    # -------------------------------------------------------
    echo "Filtering ideas into tasks..."
    # Build off-limits constraint for task filtering
    TASK_OFF_LIMITS=""
    if [ -n "$SI_OFF_LIMITS" ]; then
        TASK_OFF_LIMITS="

Do not create tasks that touch these topics or files:
${SI_OFF_LIMITS}"
    fi

    # Decision 012 pillar 3: surface user-attached hypotheses for inheritance.
    # When the array is non-empty, the planner is told to copy the matching
    # hypothesis verbatim instead of inventing one. Empty array → no block;
    # the planner authors all hypotheses under the pillar-2 adversarial framing.
    TASK_USER_HYPOTHESES=""
    if [ -n "$SI_PRIORITY_HYPOTHESES_JSON" ] && [ "$SI_PRIORITY_HYPOTHESES_JSON" != "[]" ]; then
        TASK_USER_HYPOTHESES="

User-attached hypotheses (decision 012 pillar 3). The user wrote these as
pre-commitments in si-input.md. For each task you create that derives from
one of these priorities, copy the matching hypothesis VERBATIM into the
task's \"hypothesis\" field and set \"hypothesis_source\": \"user\". Do not
paraphrase, summarise, or reframe — the user wants to evaluate the claim
they actually wrote. Match by topic overlap, not exact string match.

${SI_PRIORITY_HYPOTHESES_JSON}"
    fi

    # Writes docs/working/tasks-round-$ROUND.json; reads only under cwd.
    # See claude_headless_flags().
    mapfile -t TASKS_FLAGS < <(claude_headless_flags)
    # Same stale-file hazard as the ideas file above.
    rm -f "$WORKING_DIR/tasks-round-$ROUND.json"
    claude -p "${TASKS_FLAGS[@]}" "Read docs/working/feature-ideas-round-$ROUND.md.

For each surviving idea from the tradeoff matrix, assess whether it can be
implemented independently in a single Claude Code session (~10-15 minutes
of autonomous work).

Output a JSON array to docs/working/tasks-round-$ROUND.json with fields:
{\"id\": \"short-kebab-case\", \"description\": \"one paragraph task description\",
\"files_touched\": [\"list of files\"], \"independent\": true/false,
\"hypothesis\": \"one-sentence falsifiable claim\",
\"hypothesis_window\": <integer rounds before this can be evaluated>,
\"hypothesis_source\": \"user\" | \"planner\",
\"evaluator\": \"script\" | \"user\",
\"requires\": { \"metric_logged\"?: \"<name>\", \"invocations\"?: <int>, \"days_elapsed\"?: <int> }}

Only include tasks where independent is true. Discard tasks that depend on
other tasks in this round.

Hypothesis guidance (decision 012 pillar 2 — adversarial / red-team framing):

Each task must carry a falsifiable claim that names the most likely *failure*
mode of this work, NOT a prediction of its success. Optimism bias makes
success-framed hypotheses easy to write and hard to evaluate honestly;
failure-framed ones are sharper, more memorable, and align with the
failure-driven-design priority in si-input.md.

A well-formed hypothesis answers both:
  1. What is the most likely way this task fails to deliver value in practice?
  2. What concrete observation would tell you that failure happened?

Examples:

  ✗ AVOID — success-framed, vague:
      \"If we add skill X, code review will catch more bugs.\"
  ✓ PREFER — failure-framed, observable:
      \"The most likely failure of skill X is that it triggers on every PR and
       adds noise without surfacing new issues. We'd see that as: thumbs-down
       rate > 30% in the first 10 invocations.\"

  ✗ AVOID — restates what the task does:
      \"Adding the precondition gate will make hypothesis evaluation work.\"
  ✓ PREFER — names a plausible failure:
      \"The most likely failure of the precondition gate is that it defers so
       often no hypothesis ever reaches CONFIRMED/REFUTED. We'd see that as:
       ≥80% INCONCLUSIVE rate across 5 rounds.\"

Name the failure that would actually matter — not the failure that's easy to
prevent or rule out. If you cannot articulate a plausible failure mode, the
task probably lacks a clear value claim and should be reconsidered before
adding.

Pick a hypothesis_window of 1-5 rounds:
  - 1 round: the failure (or its absence) is observable in the next run's artifacts
  - 2-3 rounds: requires accumulated usage or repeated cycles to assess
  - 4-5 rounds: requires real-world adoption in external projects
The loop will not evaluate hypotheses autonomously; they are logged for the
user to assess from the morning summary.

Evaluator guidance (decision 012 pillar 1):
  - \"script\" — the morning summary can decide the outcome from the invocation
    log at ~/.claude/logs/usage.jsonl (counts, durations, metrics). Use this
    when the claim is structural and externally observable without a human
    judgement call.
  - \"user\" — only a human observation can decide. Use this when the claim
    depends on whether the user would have noticed something, found a tool
    useful, or made a different decision.
Pick one. Both are first-class; do not default to one to dodge the choice.

Requires guidance (only meaningful when evaluator is \"script\"):
  - metric_logged: the named metric must appear in the invocation log
  - invocations: the named skill/workflow must have been invoked at least N times
  - days_elapsed: at least N days must have passed since hypothesis creation
The script defers (marks INCONCLUSIVE, never auto-REFUTED) when these
preconditions are unmet. Declare what would make the script's verdict
trustworthy, not what would make it favorable.

Hypothesis_source guidance (decision 012 pillar 3):
  - \"user\" — the hypothesis was lifted verbatim from a user-attached
    pre-commitment under si-input.md's Priorities section. Only use this
    value when a matching user-attached hypothesis appears in the block
    below; do not retrofit it onto planner-authored framing.
  - \"planner\" — the hypothesis was authored by you under the adversarial
    framing above. The morning summary surfaces these with a review-framing
    tag so the user can spot optimistic phrasing.${TASK_USER_HYPOTHESES}${TASK_OFF_LIMITS}"

    TASKS_FILE="$WORKING_DIR/tasks-round-$ROUND.json"
    if [ ! -f "$TASKS_FILE" ]; then
        echo "No tasks file generated. Skipping round."
        update_round_log '.tasks' '{"count": 0, "ids": []}'
        update_round_log '.outcome' '"no_tasks"'
        finalize_round_log "$ROUND"
        continue
    fi

    TASK_IDS=$(jq -r '.[].id' "$TASKS_FILE")
    if [ -z "$TASK_IDS" ]; then
        echo "No independent tasks found. Skipping round."
        update_round_log '.tasks' '{"count": 0, "ids": []}'
        update_round_log '.outcome' '"no_tasks"'
        finalize_round_log "$ROUND"
        continue
    fi

    TASK_COUNT=$(jq 'length' "$TASKS_FILE")
    TASK_IDS_JSON=$(jq '[.[].id]' "$TASKS_FILE")
    TASKS_JSON=$(jq -n --argjson count "$TASK_COUNT" --argjson ids "$TASK_IDS_JSON" \
        '{count: $count, ids: $ids}')
    update_round_log '.tasks' "$TASKS_JSON"

    # -------------------------------------------------------
    # Step 2b: Validate task JSON schema
    # -------------------------------------------------------
    echo "Validating task JSON schema..."
    SCHEMA_STDERR=$(mktemp)
    VALID_TASKS_JSON=$(validate_task_json "$TASKS_FILE" 2>"$SCHEMA_STDERR")
    VALID_COUNT=$(echo "$VALID_TASKS_JSON" | jq 'length')
    REJECTED_SCHEMA_COUNT=$((TASK_COUNT - VALID_COUNT))

    if [ "$REJECTED_SCHEMA_COUNT" -gt 0 ]; then
        echo "  Schema validation: $REJECTED_SCHEMA_COUNT of $TASK_COUNT tasks rejected"
        echo "[round-$ROUND] SCHEMA: $REJECTED_SCHEMA_COUNT rejected, $VALID_COUNT valid" >> "$WORKING_DIR/validation-round-$ROUND.log"

        # Record schema gate results with failure details
        for TASK_ID in $TASK_IDS; do
            if echo "$VALID_TASKS_JSON" | jq -e ".[] | select(.id == \"$TASK_ID\")" >/dev/null 2>&1; then
                record_gate "$TASK_ID" "schema" "pass"
            else
                record_gate "$TASK_ID" "schema" "fail"
                # Extract the specific schema error from captured stderr
                SCHEMA_ERR=$(grep -F "[$TASK_ID]" "$SCHEMA_STDERR" | sed 's/.*SCHEMA REJECT \[[^]]*\]: //' || echo "unknown schema error")
                record_gate_detail "$TASK_ID" "schema" "$(jq -n --arg err "$SCHEMA_ERR" '{error: $err}')"
            fi
        done
        rm -f "$SCHEMA_STDERR"

        # Overwrite tasks file with valid tasks only
        echo "$VALID_TASKS_JSON" > "$TASKS_FILE"

        # Rebuild task variables
        TASK_IDS=$(jq -r '.[].id' "$TASKS_FILE")
        TASK_COUNT=$(jq 'length' "$TASKS_FILE")
        TASK_IDS_JSON=$(jq '[.[].id]' "$TASKS_FILE")

        if [ "$VALID_COUNT" -eq 0 ]; then
            echo "No tasks passed schema validation. Skipping round."
            update_round_log '.outcome' '"all_schema_rejected"'
            finalize_round_log "$ROUND"
            continue
        fi
    else
        rm -f "$SCHEMA_STDERR"
        echo "  All $TASK_COUNT tasks passed schema validation"
        for TASK_ID in $TASK_IDS; do
            record_gate "$TASK_ID" "schema" "pass"
        done
    fi

    # -------------------------------------------------------
    # Step 3: Implement in parallel worktrees
    # -------------------------------------------------------
    echo "Launching parallel implementation..."
    # RUN_PIDS (not a loop-local array) so cleanup() can stop these on a signal.
    RUN_PIDS=()
    LAUNCHED_TASKS=""
    for TASK_ID in $TASK_IDS; do
        DESC=$(jq -r ".[] | select(.id==\"$TASK_ID\") | .description" "$TASKS_FILE")
        FILES_TOUCHED=$(jq -r ".[] | select(.id==\"$TASK_ID\") | .files_touched[]" "$TASKS_FILE" | paste -sd', ')
        WT_DIR="$WORKTREE_BASE-$TASK_ID"

        TASK_BRANCH="feat/r${ROUND}-${TASK_ID}"
        create_task_worktree "$WT_DIR" "$TASK_BRANCH" || continue

        LAUNCHED_TASKS="${LAUNCHED_TASKS:+$LAUNCHED_TASKS }$TASK_ID"

        # Check prior round reports for failed attempts of the same task ID
        PRIOR_FAILURE_BLOCK=""
        for PRIOR_REPORT in "$WORKING_DIR"/round-*-report.json; do
            [ -f "$PRIOR_REPORT" ] || continue
            # Skip the current round's report (it doesn't exist yet, but guard anyway)
            PRIOR_FAILURE_REASON=$(jq -r --arg tid "$TASK_ID" '
                .validation[$tid] // empty |
                select(.verdict == "rejected") |
                # Prefer verdict_detail.reject_reason, fall back to gate-level details
                (.verdict_detail.reject_reason // "") as $reason |
                # Collect structured detail from any failed gate
                ([to_entries[] | select(.key | endswith("_detail")) | .value |
                  to_entries[] | "\(.key): \(.value)"] | join("; ")) as $details |
                if $reason != "" then
                    if $details != "" then "\($reason) [details: \($details)]"
                    else $reason end
                elif $details != "" then $details
                else "unknown failure reason" end
            ' "$PRIOR_REPORT" 2>/dev/null) || continue
            if [ -n "$PRIOR_FAILURE_REASON" ]; then
                PRIOR_ROUND_NUM=$(jq -r '.round' "$PRIOR_REPORT" 2>/dev/null) || PRIOR_ROUND_NUM="?"
                PRIOR_FAILURE_BLOCK="
PRIOR ATTEMPT FAILED — READ THIS BEFORE STARTING:
This task was attempted in round ${PRIOR_ROUND_NUM} and rejected.
Prior attempt failed because: ${PRIOR_FAILURE_REASON}
Address this specifically in your implementation to avoid the same failure.

"
                # Use the most recent failure (last file in glob order)
            fi
        done

        echo "  Started: $TASK_ID"
        # The implementing agent's whole job is to edit files, so headless
        # acceptEdits is mandatory (see claude_headless_flags()). It gets no
        # Bash grant to commit: it writes $SI_COMMIT_MSG_FILE and Gate 1a's
        # si_commit_child_work commits for it (Q-146 [1]).
        # No --add-dir: every path this prompt names — workflows/, skills/,
        # docs/ — is inside the worktree it cds into.
        mapfile -t IMPL_FLAGS < <(claude_headless_flags)
        (
            cd "$WT_DIR"
            claude -p "${IMPL_FLAGS[@]}" "You are in /away mode. Do not run git commit: the loop commits your work after you exit.

User goal: Improve the claude-workflows repo through this round of automated self-improvement by implementing the selected tasks as standalone branches that pass validation gates. The loop validates and merges each branch locally; do NOT push to any remote.
Current task: $DESC
Success criterion: your changes in this worktree plus a descriptive commit message in ${SI_COMMIT_MSG_FILE} (no push)
${PRIOR_FAILURE_BLOCK}
FILE SCOPE CONSTRAINT — READ THIS BEFORE STARTING:
You may ONLY create or modify the following files: $FILES_TOUCHED
Files under docs/working/, docs/decisions/, docs/reviews/, and docs/thoughts/
are also allowed — these are the process/learning artifacts this repo's own dev
process expects you to produce (research/plan docs, decision records, review
reports, retros). Do NOT edit docs/failure-patterns.md directly; the
loop appends failure-pattern entries after merge to avoid parallel-branch
conflicts on that append-only file.
You MUST NOT create or modify any other files. If during implementation you
discover a need to touch an unlisted file, STOP and document the reason in
docs/working/scope-exception-${TASK_ID}.md instead of making the change.

Follow the research-plan-implement workflow in workflows/research-plan-implement.md.
Proceed through research and plan without waiting for human review.
Per RPI step 2, before planning, grep docs/failure-patterns.md for
prior root-caused bugs in your area (symptom keywords, touched-file names); a
hit is a strong prior on what can go wrong — test the recorded fix shape first.

Implement the plan, then — before you write your commit message — run this repo's own
pre-ship sequence, the same one pr-prep.md prescribes:
  1. Verify (pr-prep step 3): exercise the changed behavior end-to-end and
     confirm it does what the task intends (the /verify skill covers this).
     Analytical review is not a substitute for observing the change run. Fix
     any failure before step 2.
  2. Review-fix loop (workflows/review-fix-loop.md): run the code-review skill
     (skills/code-review/SKILL.md) on your diff, fix Must-Fix findings, re-test,
     re-review. HARD-CAPPED at 3 iterations — do not begin a 4th; if Must-Fix
     findings remain after 3, stop and record them in your retro (below) rather
     than churning. The loop that validates you re-runs code-review as a merge
     gate and rejects red findings, so clearing them here is what gets you merged.
  3. Retro (pr-prep step 7): write a few sentences to
     docs/thoughts/retro-r${ROUND}-${TASK_ID}.md — plan vs. reality, any workflow
     steps you skipped and why, and surprises. These compound across rounds.
  4. If your change fixes a root-caused bug, add a one-line 'Failure pattern:'
     note (symptom / cause / fix) to that retro doc; the loop harvests these into
     docs/failure-patterns.md after merge. Do NOT edit that file yourself.

COMMITTING: do NOT run git add, git commit or git push. When you are done, write
your commit message to the file ${SI_COMMIT_MSG_FILE} at the root of this worktree
(your current directory). After you exit, the loop stages every change you made
(except that file) and commits it with that file as the message (git commit -F),
then validates the branch and merges it into local main. Without the file the
commit message is the task description. The subject line (the file's first line)
is used as the round summary, so make it descriptive (one clear sentence;
conventional-commit prefix preferred).

You are acting in /away mode, so the message body MUST follow this repo's
Autonomous Commit Format (see CLAUDE.md): include a 'Confidence: high|medium|low'
line and a 'Notes:' line recording any judgement calls made without human input."
        ) &
        RUN_PIDS+=($!)
    done

    # Wait for all parallel tasks to finish. Drop each PID once reaped so the
    # trap never signals a recycled PID belonging to an unrelated process.
    echo "Waiting for ${#RUN_PIDS[@]} tasks to complete..."
    for PID_IDX in "${!RUN_PIDS[@]}"; do
        PID=${RUN_PIDS[$PID_IDX]}
        wait "$PID" || echo "Warning: task $PID exited with non-zero status"
        unset "RUN_PIDS[$PID_IDX]"
    done
    echo "All tasks complete."

    # -------------------------------------------------------
    # Step 4: Validate implemented features
    # -------------------------------------------------------
    # Tiered validation pipeline (see docs/decisions/005-validation-step-self-improvement.md)
    #   Phase 1: Structural checks (deterministic, fast)
    #   Phase 2: Claude judge with rubric (TODO)
    #   Phase 3: Self-eval for skill changes (implemented)

    MAX_DIFF_LINES=500
    APPROVED_TASKS=""
    echo "Validating implemented features..."

    for TASK_ID in $LAUNCHED_TASKS; do
        BRANCH="feat/r${ROUND}-${TASK_ID}"
        WT_DIR="$WORKTREE_BASE-$TASK_ID"
        REJECT_REASON=""

        echo "  Checking: $TASK_ID"

        # --- Gate 1a: Did the branch get any commits? ---
        # The children cannot run `git commit` (no Bash grant), so the loop
        # commits each one's work first (Q-146 [1]; scripts/lib/si-commit.sh).
        DESC=$(jq -r --arg id "$TASK_ID" '.[] | select(.id==$id) | .description' "$TASKS_FILE") || DESC=""
        SI_COMMIT_RC=0
        # An inherited GIT_LITERAL_PATHSPECS=1 is handled inside the lib.
        SI_COMMIT_ERR=$(si_commit_child_work "$WT_DIR" "$DESC" "$REPO_DIR" 2>&1) || SI_COMMIT_RC=$?
        COMMIT_COUNT=$(git rev-list --count "main..$BRANCH" 2>/dev/null || echo 0)
        if [ "$SI_COMMIT_RC" -ne 0 ] && [ "$SI_COMMIT_RC" -ne 3 ]; then
            REJECT_REASON="implementer commit failed: $SI_COMMIT_ERR"
            record_gate "$TASK_ID" "commits" "fail"
        elif [ "$SI_COMMIT_RC" -eq 0 ] && [ "$COMMIT_COUNT" -eq 0 ]; then
            REJECT_REASON="implementer commit failed: the commit did not land on $BRANCH"
            record_gate "$TASK_ID" "commits" "fail"
        elif [ "$COMMIT_COUNT" -eq 0 ]; then
            REJECT_REASON="no commits on branch (implementer left no changes)"
            record_gate "$TASK_ID" "commits" "fail"
        else
            record_gate "$TASK_ID" "commits" "pass"
        fi

        # Collect diff metadata once for use across gates 1b-1f
        if [ -z "$REJECT_REASON" ]; then
            SHORTSTAT=$(git diff --shortstat "main..$BRANCH")
            CHANGED_FILES=$(git diff --name-only "main..$BRANCH")
            DELETED_FILES=$(git diff --name-only --diff-filter=D "main..$BRANCH")
        fi

        # --- Gate 1b: Diff size cap ---
        if [ -z "$REJECT_REASON" ]; then
            INS=$(echo "$SHORTSTAT" | grep -oP '\d+(?= insertion)' || echo 0)
            DEL=$(echo "$SHORTSTAT" | grep -oP '\d+(?= deletion)' || echo 0)
            TOTAL_CHANGED=$(( INS + DEL ))
            if [ "$TOTAL_CHANGED" -gt "$MAX_DIFF_LINES" ]; then
                REJECT_REASON="diff too large (${TOTAL_CHANGED} lines, max ${MAX_DIFF_LINES})"
                record_gate "$TASK_ID" "diff_size" "fail"
                record_gate_detail "$TASK_ID" "diff_size" "$(jq -n \
                    --argjson total "$TOTAL_CHANGED" --argjson max "$MAX_DIFF_LINES" \
                    '{total_changed: $total, max_allowed: $max}')"
            else
                record_gate "$TASK_ID" "diff_size" "pass"
            fi
        fi

        # --- Gate 1c: File scope enforcement ---
        if [ -z "$REJECT_REASON" ]; then
            DECLARED_FILES=$(jq -r ".[] | select(.id==\"$TASK_ID\") | .files_touched[]" "$TASKS_FILE" 2>/dev/null)

            # Check each actual file is either declared or in docs/working/
            SCOPE_VIOLATIONS=""
            for FILE in $CHANGED_FILES; do
                case "$FILE" in
                    # Process/learning artifacts the repo's own dev process expects
                    # tasks to produce are always in-scope, so a task never has to
                    # trip a scope exception just to record a decision, a review, or
                    # a retro. Mirrors the FILE SCOPE CONSTRAINT in the implement
                    # prompt below; docs/failure-patterns.md is not among them (the
                    # loop appends to it after merge).
                    docs/working/*|docs/decisions/*|docs/reviews/*|docs/thoughts/*) continue ;;
                esac
                if ! file_in_declared_scope "$FILE" "$DECLARED_FILES"; then
                    SCOPE_VIOLATIONS="${SCOPE_VIOLATIONS}  ${FILE}\n"
                fi
            done
            if [ -n "$SCOPE_VIOLATIONS" ]; then
                REJECT_REASON="files outside declared scope:\n${SCOPE_VIOLATIONS}"
                record_gate "$TASK_ID" "file_scope" "fail"
            else
                record_gate "$TASK_ID" "file_scope" "pass"
            fi
        fi

        # --- Gate 1d: Critical file protection ---
        if [ -z "$REJECT_REASON" ]; then
            for FILE in $DELETED_FILES; do
                # The CLAUDE.md arm is basename-keyed (`*/CLAUDE.md` as well as the bare
                # name) because the file has moved once already — it lives at
                # global-instructions/ since 2026-09-11 — and a path-keyed arm
                # silently stops protecting it the next time it moves. Code
                # review 2026-09-12, R1.
                case "$FILE" in
                    scripts/self-improvement.sh|docs/evaluation-rubric.md|CLAUDE.md|*/CLAUDE.md)
                        REJECT_REASON="deleted critical file: $FILE"
                        record_gate "$TASK_ID" "critical_files" "fail"
                        break
                        ;;
                esac
            done
            if [ -z "$REJECT_REASON" ]; then
                record_gate "$TASK_ID" "critical_files" "pass"
            fi
        fi

        # --- Gate 1e: Run tests if available ---
        if [ -z "$REJECT_REASON" ]; then
            if [ -d "$WT_DIR/test" ]; then
                if command -v bats &>/dev/null; then
                    if TEST_TAP=$(cd "$WT_DIR" && bats test/ 2>&1); then
                        record_gate "$TASK_ID" "tests" "pass"
                    else
                        # Non-zero exit. Charge the task only for failures it
                        # introduced beyond the run-start baseline; pre-existing
                        # baseline failures are not this task's fault.
                        NEW_FAILS=$(printf '%s\n' "$TEST_TAP" | tap_new_failures "${TEST_BASELINE_FILE:-}")
                        if [ -n "$NEW_FAILS" ]; then
                            REJECT_REASON="bats tests failed (new failures introduced by this task)"
                            record_gate "$TASK_ID" "tests" "fail"
                            record_gate_detail "$TASK_ID" "tests" \
                                "$(jq -n --arg f "$NEW_FAILS" '{new_failures: ($f | split("\n") | map(select(. != "")))}')"
                        else
                            # Only pre-existing baseline failures — pass the gate
                            # but record that it ran against a dirty baseline.
                            record_gate "$TASK_ID" "tests" "pass"
                            record_gate_detail "$TASK_ID" "tests" \
                                "$(jq -n --argjson n "${BASELINE_COUNT:-0}" '{baseline_only: true, baseline_failures: $n}')"
                        fi
                    fi
                else
                    record_gate "$TASK_ID" "tests" "skip"
                fi
            else
                record_gate "$TASK_ID" "tests" "skip"
            fi
        fi

        # --- Gate 1f: Shellcheck on changed .sh files ---
        if [ -z "$REJECT_REASON" ]; then
            if command -v shellcheck &>/dev/null; then
                CHANGED_SH=$(echo "$CHANGED_FILES" | grep '\.sh$' || true)
                if [ -n "$CHANGED_SH" ]; then
                    SHELLCHECK_PASSED=true
                    for SH_FILE in $CHANGED_SH; do
                        if [ -f "$WT_DIR/$SH_FILE" ]; then
                            if ! shellcheck "$WT_DIR/$SH_FILE" 2>&1; then
                                REJECT_REASON="shellcheck failed: $SH_FILE"
                                SHELLCHECK_PASSED=false
                                break
                            fi
                        fi
                    done
                    if $SHELLCHECK_PASSED; then
                        record_gate "$TASK_ID" "shellcheck" "pass"
                    else
                        record_gate "$TASK_ID" "shellcheck" "fail"
                    fi
                else
                    record_gate "$TASK_ID" "shellcheck" "skip"
                fi
            else
                record_gate "$TASK_ID" "shellcheck" "skip"
            fi
        fi

        # --- Gate 1g: Self-eval on changed skills/workflows ---
        if [ -z "$REJECT_REASON" ]; then
            CHANGED_SKILLS=$(echo "$CHANGED_FILES" | grep -E '^(skills|workflows)/.+\.md$' || true)
            if [ -n "$CHANGED_SKILLS" ]; then
                SELF_EVAL_PASSED=true
                SELF_EVAL_SKILL_PATH="skills/self-eval/SKILL.md"
                # self-eval writes a report file, so headless needs
                # acceptEdits (see claude_headless_flags()). No --add-dir: the
                # skill path is relative and lives inside each cwd (the
                # worktree, and the baseline temp dir that copies skills/ in).
                mapfile -t SE_FLAGS < <(claude_headless_flags)
                for SKILL_FILE in $CHANGED_SKILLS; do
                    if [ ! -f "$WT_DIR/$SKILL_FILE" ]; then
                        continue  # file was deleted, not added/modified
                    fi
                    echo "    Running self-eval on: $SKILL_FILE"

                    # --- Baseline comparison: evaluate HEAD version first ---
                    BASELINE_WEAK=0
                    IS_NEW_FILE=true
                    if git show "main:$SKILL_FILE" >/dev/null 2>&1; then
                        IS_NEW_FILE=false
                        BASELINE_TMP=$(mktemp -d)
                        # Recreate directory structure so self-eval can find the file
                        mkdir -p "$BASELINE_TMP/$(dirname "$SKILL_FILE")"
                        git show "main:$SKILL_FILE" > "$BASELINE_TMP/$SKILL_FILE"
                        # Copy self-eval skill into temp dir so claude can find it
                        if [ -d "$WT_DIR/skills" ]; then
                            cp -r "$WT_DIR/skills" "$BASELINE_TMP/skills" 2>/dev/null || true
                        fi
                        echo "    Running baseline self-eval on main version of: $SKILL_FILE"
                        BASELINE_OUTPUT=$(cd "$BASELINE_TMP" && claude -p "${SE_FLAGS[@]}" "Use the self-eval skill defined in $SELF_EVAL_SKILL_PATH to evaluate $SKILL_FILE.

After writing the report, output exactly one line in this format:
SELF_EVAL_RESULT: <number of Weak scores>

Count only the automated assessment scores (Testability investment, Trigger clarity, Overlap and redundancy, Test coverage, Pipeline readiness). Do not count human-review dimensions." 2>&1) || true
                        BASELINE_WEAK=$(echo "$BASELINE_OUTPUT" | grep -oP 'SELF_EVAL_RESULT: \K\d+' || echo "0")
                        if [ -z "$BASELINE_WEAK" ]; then
                            BASELINE_WEAK=0
                        fi
                        rm -rf "$BASELINE_TMP"
                        echo "    Baseline: $BASELINE_WEAK Weak scores on main"
                    else
                        echo "    New file (no baseline on main)"
                    fi

                    # --- Evaluate branch version ---
                    EVAL_OUTPUT=$(cd "$WT_DIR" && claude -p "${SE_FLAGS[@]}" "Use the self-eval skill defined in $SELF_EVAL_SKILL_PATH to evaluate $SKILL_FILE.

After writing the report, output exactly one line in this format:
SELF_EVAL_RESULT: <number of Weak scores>

Count only the automated assessment scores (Testability investment, Trigger clarity, Overlap and redundancy, Test coverage, Pipeline readiness). Do not count human-review dimensions." 2>&1) || true

                    WEAK_COUNT=$(echo "$EVAL_OUTPUT" | grep -oP 'SELF_EVAL_RESULT: \K\d+' || echo "")
                    # Parse Weak dimension names up front so we can apply the
                    # new-file Test Coverage exclusion before gating.
                    WEAK_DIMS=$(echo "$EVAL_OUTPUT" | grep -iP '^\|.*\|\s*Weak\s*\|' | sed 's/^|\s*//' | cut -d'|' -f1 | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | paste -sd',' || echo "")

                    # New files cannot have automated tests or documented
                    # real-world usage on the introducing commit, so Test
                    # Coverage Weak is the default state — gating on it
                    # penalizes the act of creation, not actual quality. We
                    # still record the raw score for the detail field.
                    EFFECTIVE_WEAK_COUNT="${WEAK_COUNT:-0}"
                    EXCLUSION_NOTE=""
                    if [ "$IS_NEW_FILE" = "true" ] && echo "$WEAK_DIMS" | grep -qi 'test coverage'; then
                        EFFECTIVE_WEAK_COUNT=$((EFFECTIVE_WEAK_COUNT - 1))
                        EXCLUSION_NOTE=" (Test Coverage Weak excluded for new file)"
                    fi

                    if [ -z "$WEAK_COUNT" ]; then
                        echo "    Warning: self-eval did not produce a parseable result for $SKILL_FILE"
                        echo "[$TASK_ID] WARNING: self-eval unparseable for $SKILL_FILE" >> "$WORKING_DIR/validation-round-$ROUND.log"
                    elif [ "$EFFECTIVE_WEAK_COUNT" -ge 2 ] && [ "$EFFECTIVE_WEAK_COUNT" -gt "$BASELINE_WEAK" ]; then
                        REJECT_REASON="self-eval: $SKILL_FILE has $WEAK_COUNT Weak automated scores (baseline: $BASELINE_WEAK)${EXCLUSION_NOTE}"
                        SELF_EVAL_DETAIL=$(jq -n \
                            --arg file "$SKILL_FILE" \
                            --argjson weak_count "$WEAK_COUNT" \
                            --argjson effective_weak_count "$EFFECTIVE_WEAK_COUNT" \
                            --arg weak_dimensions "$WEAK_DIMS" \
                            --argjson baseline_weak "$BASELINE_WEAK" \
                            --argjson is_new_file "$([ "$IS_NEW_FILE" = "true" ] && echo true || echo false)" \
                            '{file: $file, weak_count: $weak_count, effective_weak_count: $effective_weak_count, baseline_weak: $baseline_weak, is_new_file: $is_new_file, weak_dimensions: ($weak_dimensions | split(",") | map(select(length > 0)))}')
                        SELF_EVAL_PASSED=false
                        break
                    else
                        echo "    self-eval OK: $SKILL_FILE ($WEAK_COUNT Weak, baseline: $BASELINE_WEAK)${EXCLUSION_NOTE}"
                    fi
                done
                if $SELF_EVAL_PASSED; then
                    record_gate "$TASK_ID" "self_eval" "pass"
                else
                    record_gate "$TASK_ID" "self_eval" "fail"
                    if [ -n "${SELF_EVAL_DETAIL:-}" ]; then
                        record_gate_detail "$TASK_ID" "self_eval" "$SELF_EVAL_DETAIL"
                    fi
                fi
            else
                record_gate "$TASK_ID" "self_eval" "skip"
            fi
        fi

        # --- Gate 1h: Multi-critic code review (design-level parity) ---
        # The gates above check surface mechanics (size, scope, shellcheck,
        # bats). This gate runs the repo's OWN `code-review` skill on the branch
        # diff so every task — not just skills/workflows .md edits — is held to
        # the multi-critic bar pr-prep step 3 calls "required, not optional".
        # It gates only on red / Must-Fix findings, matching the review-fix
        # loop's exit condition; amber/green are advisory. The per-task agent
        # already self-reviews (its RPI→review-fix prompt), so this is the
        # independent reviewer pass — the author/reviewer split pr-prep models.
        # Parsing follows the self-eval precedent: the skill is asked to emit a
        # CODE_REVIEW_RED sentinel; unlike self-eval, a reviewer error or an
        # unparseable verdict FAILS CLOSED (see below and guides/validation-gates.md).
        # MODEL PINNING (measured 2026-07-29, docs/working/experiment-results-
        # code-review-2026-07-29.md Results 7-9). Model tier dominates blocking-
        # defect recall: on validated defects, haiku and sonnet generalists
        # recovered 0/6 while opus recovered 3/6, and haiku's only findings were
        # false positives — a weak reviewer's "no findings" is a false
        # attestation, which is exactly what this gate consumes. So the gate
        # must never inherit an arbitrary session default. Override with
        # SI_CODE_REVIEW_MODEL; `fable` is the reasonable alternative (it
        # recovered a red row opus missed 2/2, but runs leaner with lower
        # run-to-run consistency, so it is the diversity partner rather than the
        # single-gate pick).
        SI_CODE_REVIEW_MODEL="${SI_CODE_REVIEW_MODEL:-opus}"
        # SKILL SOURCE (security). Read the review skill from the image-baked,
        # root-owned payload (decision 022) rather than from $WT_DIR — the
        # worktree is the branch under review, so pointing the reviewer at its
        # copy lets a branch rewrite the critics that judge it. Fall back to the
        # worktree copy only when the baked payload is absent (non-cc-isolated
        # host), and say so, because that fallback re-opens the hole.
        CR_SKILL="/opt/claude-workflows/skills/code-review/SKILL.md"
        # Roots the reviewer must be able to Read beyond its cwd ($WT_DIR).
        # The baked payload holds both `skills/` (the orchestrator reads each
        # critic's SKILL.md verbatim into the critic's Agent prompt) and
        # `patterns/` (code-review's SKILL.md links ../../patterns/
        # orchestrated-review.md), so one root covers both. Empty in the
        # fallback case below, where the skill and patterns are inside the
        # worktree and cwd confinement already reaches them.
        CR_ADD_DIR="/opt/claude-workflows"
        if [ ! -r "$CR_SKILL" ]; then
            CR_SKILL="skills/code-review/SKILL.md"
            CR_ADD_DIR=""
            echo "    NOTE: baked review skill not found; falling back to the branch copy (untrusted)."
        fi
        # Per-run nonce so branch content cannot forge the verdict line. Not
        # derived from anything in the repo; regenerated for every task.
        CR_NONCE=$(od -An -tx1 -N8 /dev/urandom | tr -d ' \n')
        # Durable home for the review artifacts. The worktree is torn down with
        # `git worktree remove --force`, which deletes uncommitted files — so
        # every rubric this gate has ever produced was generated and then thrown
        # away, leaving one integer. That is why the repo has no pre-triage
        # review corpus to calibrate against (see docs/working/
        # experiment-results-code-review-2026-07-29.md, Result 6).
        # The corpus is LOCAL-ONLY: docs/working/reviews/round-*/ is
        # gitignored (Q-036, answered 2026-09-20), so it survives across runs
        # in this checkout but is never committed and is lost with the clone.
        # Copy it somewhere durable before discarding a checkout you calibrate
        # against.
        CR_ARCHIVE="$WORKING_DIR/reviews/round-$ROUND/$TASK_ID"
        # Identity of *this* review, used to pick this run's rubric out of an
        # archive that also holds rubrics committed on earlier branches.
        CR_COMMIT=$(git -C "$WT_DIR" rev-parse HEAD 2>/dev/null || true)
        CR_RUN_DATE=$(date +%F)
        if [ -z "$REJECT_REASON" ]; then
            if command -v claude >/dev/null 2>&1; then
                echo "    Running code-review on: $BRANCH (model: $SI_CODE_REVIEW_MODEL)"
                CR_STATUS=0
                # Headless confinement flags — see claude_headless_flags().
                # Without acceptEdits the "write the rubric to docs/reviews/"
                # instruction below is a no-op; without the add-dir the
                # orchestrator cannot Read the critics' SKILL.md files and
                # quietly briefs them from a paraphrase instead.
                mapfile -t CR_FLAGS < <(claude_headless_flags "$CR_ADD_DIR")
                CR_OUTPUT=$(cd "$WT_DIR" && claude -p "${CR_FLAGS[@]}" --model "$SI_CODE_REVIEW_MODEL" "Run the code-review skill defined in $CR_SKILL against this branch's diff versus main (git diff main...HEAD). Run non-interactively: do NOT pause at the fact-check gate — auto-select the applicable critics and proceed through all three stages to the rubric. Write the rubric to docs/reviews/ as usual.

Dispatch every critic sub-agent with an explicit strong model (--model $SI_CODE_REVIEW_MODEL on the Agent call); do not let sub-agents inherit a weaker default.

After the rubric, output exactly one final line in this format, and nothing after it:
CODE_REVIEW_RED[$CR_NONCE]: <number of red / Must-Fix rubric rows>

The bracketed token is a per-run identifier — reproduce it exactly. Count only rubric rows with red / 🔴 / Must-Fix status. Do not count amber or green rows." 2>&1) || CR_STATUS=$?

                # Rescue the artifacts BEFORE anything can tear the worktree
                # down, and regardless of how the gate resolves — a rejected
                # task's rubric is the most interesting one.
                if compgen -G "$WT_DIR/docs/reviews/*.md" > /dev/null 2>&1; then
                    mkdir -p "$CR_ARCHIVE"
                    cp -f "$WT_DIR"/docs/reviews/*.md "$CR_ARCHIVE/" 2>/dev/null || true
                    echo "    review artifacts archived: $CR_ARCHIVE"
                fi

                CR_RED=$(printf '%s\n' "$CR_OUTPUT" | parse_code_review_red "$CR_NONCE")
                if [ "$CR_STATUS" -ne 0 ]; then
                    # FAIL CLOSED. A crashing reviewer is indistinguishable from
                    # a reviewer a hostile branch induced to crash, and the old
                    # `|| true` turned "required, not optional" into a no-op for
                    # anything that could break the run.
                    REJECT_REASON="code-review: reviewer exited $CR_STATUS (no verdict)"
                    echo "    code-review ERROR (exit $CR_STATUS) — failing closed for $BRANCH"
                    echo "[$TASK_ID] ERROR: code-review exit $CR_STATUS for $BRANCH" >> "$WORKING_DIR/validation-round-$ROUND.log"
                    record_gate "$TASK_ID" "code_review" "fail"
                elif [ -z "$CR_RED" ]; then
                    # Also fail closed: a missing or conflicting nonced sentinel
                    # means we do not have a verdict, and "no verdict" must not
                    # read as "approved". Rejection here costs one re-run; the
                    # old `skip` silently waved the task through.
                    REJECT_REASON="code-review: no parseable verdict (nonced sentinel absent or conflicting)"
                    echo "    Warning: code-review produced no parseable result for $BRANCH — failing closed"
                    echo "[$TASK_ID] WARNING: code-review unparseable for $BRANCH" >> "$WORKING_DIR/validation-round-$ROUND.log"
                    record_gate "$TASK_ID" "code_review" "fail"
                else
                    # ADVISORY cross-check (archive/docs/2026-08-06-dd-review-gate-signal.md, candidate 13):
                    # does the rubric the reviewer wrote agree with the number it
                    # reported? Recorded, never blocking — the disagreement rate is
                    # unmeasured, and this repo's standing lesson is not to give an
                    # unvalidated mechanism authority. Promote to fail-closed only
                    # once the rate is known to be ~0.
                    # Pick the rubric by content (commit + run date), never by
                    # filename order — see select_run_rubric().
                    CR_RUBRIC_FILE=$(select_run_rubric "$CR_ARCHIVE" "$CR_COMMIT" "$CR_RUN_DATE")
                    if [ -z "$CR_RUBRIC_FILE" ] && compgen -G "$CR_ARCHIVE/code-review-rubric*.md" > /dev/null 2>&1; then
                        echo "    NOTE: rubric present but none matches commit ${CR_COMMIT:0:7} / $CR_RUN_DATE — cross-check unavailable"
                    fi
                    CR_RUBRIC_RED=$(count_rubric_red "$CR_RUBRIC_FILE")
                    CR_AGREE="unavailable"
                    if [ -n "$CR_RUBRIC_RED" ]; then
                        if [ "$CR_RUBRIC_RED" -eq "$CR_RED" ]; then
                            CR_AGREE="yes"
                        else
                            CR_AGREE="no"
                            echo "    NOTE: rubric shows $CR_RUBRIC_RED red row(s) but the sentinel reported $CR_RED (advisory)"
                            echo "[$TASK_ID] NOTE: code-review rubric/sentinel disagree ($CR_RUBRIC_RED vs $CR_RED) for $BRANCH" \
                                >> "$WORKING_DIR/validation-round-$ROUND.log"
                        fi
                    fi
                    # ADVISORY replication check (rubric C3, 2026-07-30 review).
                    # Stage 1 runs fact-check as k=3 replicates and stamps the
                    # merged report with a `**Replication:**` header field plus a
                    # `Commit:` line; without this check a degraded k=2 run (or a
                    # stale report carried in from an earlier commit) is invisible
                    # here, because the gate otherwise consumes one integer.
                    # Recorded and logged, never blocking — same stance as the
                    # rubric/sentinel cross-check above.
                    CR_FC_REPORT="$CR_ARCHIVE/code-fact-check-report.md"
                    CR_REPLICATION=""
                    if [ -r "$CR_FC_REPORT" ]; then
                        # First match only, read by sed itself (`q` ends it). Not
                        # `sed … | head -1`: under pipefail, many matching lines
                        # made sed die of SIGPIPE when head exited, so the
                        # assignment failed (141) and `set -e` ended the whole run
                        # (FP-175's mechanism). A sed read error still fails the run.
                        CR_REPLICATION=$(sed -n '/^\*\*Replication:\*\* */{s///p;q;}' "$CR_FC_REPORT")
                        # Accept both `Commit:` and `**Commit:**` (the merged-report
                        # header bolds its fields); strip any trailing bold marker.
                        CR_FC_COMMIT=$(sed -n -e '/^\*\*Commit:\*\* */{s///p;q;}' -e '/^Commit: */{s///p;q;}' "$CR_FC_REPORT" \
                            | tr -d '*' | tr -d ' ')
                        if [ -z "$CR_FC_COMMIT" ]; then
                            # Fail closed, not silent: a report with no Commit line
                            # cannot be tied to the reviewed commit at all.
                            echo "    NOTE: fact-check report has no Commit line — cannot verify freshness, replication field untrusted (advisory)"
                            echo "[$TASK_ID] NOTE: fact-check report commit-unknown for $BRANCH" \
                                >> "$WORKING_DIR/validation-round-$ROUND.log"
                            CR_REPLICATION="commit-unknown"
                        elif [ "${#CR_FC_COMMIT}" -lt 4 ]; then
                            # A 1-3 char "SHA" prefix-matches ~1/16 of commits by luck.
                            echo "    NOTE: fact-check report Commit line too short ($CR_FC_COMMIT) — treating as stale (advisory)"
                            CR_REPLICATION="stale"
                        elif [ -n "$CR_COMMIT" ] \
                            && [ "${CR_COMMIT#"$CR_FC_COMMIT"}" = "$CR_COMMIT" ]; then
                            echo "    NOTE: fact-check report Commit ($CR_FC_COMMIT) does not match reviewed commit ${CR_COMMIT:0:7} — stale report, replication field untrusted (advisory)"
                            echo "[$TASK_ID] NOTE: stale fact-check report ($CR_FC_COMMIT vs ${CR_COMMIT:0:7}) for $BRANCH" \
                                >> "$WORKING_DIR/validation-round-$ROUND.log"
                            CR_REPLICATION="stale"
                        fi
                    fi
                    case "$CR_REPLICATION" in
                        k=3*) : ;;  # full replication — nothing to report
                        stale|commit-unknown) : ;; # already logged above
                        "")
                            echo "    NOTE: merged fact-check report missing or lacks **Replication:** field — single-sample fact-check, not full k=3 (advisory)"
                            echo "[$TASK_ID] NOTE: fact-check replication field absent for $BRANCH" \
                                >> "$WORKING_DIR/validation-round-$ROUND.log"
                            ;;
                        *)
                            echo "    NOTE: fact-check ran degraded (Replication: $CR_REPLICATION) — advisory"
                            echo "[$TASK_ID] NOTE: degraded fact-check replication ($CR_REPLICATION) for $BRANCH" \
                                >> "$WORKING_DIR/validation-round-$ROUND.log"
                            ;;
                    esac
                    CR_DETAIL=$(jq -n --argjson red "$CR_RED" --arg agree "$CR_AGREE" \
                        --arg rubric "${CR_RUBRIC_RED:-}" --arg model "$SI_CODE_REVIEW_MODEL" \
                        --arg replication "${CR_REPLICATION:-absent}" \
                        '{red_findings: $red, model: $model, rubric_red: $rubric, rubric_sentinel_agree: $agree, fact_check_replication: $replication}')
                    if code_review_gate_verdict "$CR_RED"; then
                        echo "    code-review OK: $BRANCH ($CR_RED red findings)"
                        record_gate "$TASK_ID" "code_review" "pass"
                    else
                        REJECT_REASON="code-review: $CR_RED red (Must-Fix) finding(s)"
                        record_gate "$TASK_ID" "code_review" "fail"
                    fi
                    record_gate_detail "$TASK_ID" "code_review" "$CR_DETAIL"
                fi
            else
                # No reviewer binary at all. Still a coverage hole, but an
                # environment one rather than a branch-induced bypass — so it
                # skips rather than rejects, loudly, and lands in the round log
                # so a silent PATH problem cannot quietly disable the gate for
                # every task in a round.
                echo "    Warning: 'claude' not on PATH — code-review gate SKIPPED for $BRANCH"
                echo "[$TASK_ID] WARNING: code-review skipped (no claude binary) for $BRANCH" >> "$WORKING_DIR/validation-round-$ROUND.log"
                record_gate "$TASK_ID" "code_review" "skip"
            fi
        fi

        # --- Verdict ---
        if [ -n "$REJECT_REASON" ]; then
            echo "    REJECTED: $REJECT_REASON"
            echo "[$TASK_ID] REJECTED: $REJECT_REASON" >> "$WORKING_DIR/validation-round-$ROUND.log"
            record_gate "$TASK_ID" "verdict" "rejected"
            record_gate_detail "$TASK_ID" "verdict" "$(jq -n --arg reason "$REJECT_REASON" '{reject_reason: $reason}')"
            remove_worktree_and_branch "$WT_DIR" "$BRANCH" -D
            # Untrack the now-deleted pair so the EXIT trap doesn't redundantly
            # re-process it (Gap 3).
            untrack_worktree_and_branch "$WT_DIR" "$BRANCH"
        else
            echo "    APPROVED"
            echo "[$TASK_ID] APPROVED" >> "$WORKING_DIR/validation-round-$ROUND.log"
            record_gate "$TASK_ID" "verdict" "approved"
            APPROVED_TASKS="${APPROVED_TASKS:+$APPROVED_TASKS }$TASK_ID"
            # Approved work must survive a crash before it merges: stop the
            # trap from force-deleting this branch (its worktree dir may still
            # be removed). The merge step deletes it once it has landed.
            untrack_branch "$BRANCH"
        fi
    done

    if [ -z "$APPROVED_TASKS" ]; then
        echo "No tasks passed validation. Skipping merge."
        update_round_log '.outcome' '"all_rejected"'
        finalize_round_log "$ROUND"
        continue
    fi
    echo "Approved tasks: $APPROVED_TASKS"

    # -------------------------------------------------------
    # Step 5: Merge approved features
    # -------------------------------------------------------
    echo "Merging approved features..."
    declare -A BRANCH_TIP_SHAS=()
    # Tasks whose branch actually landed on main. Approved is not merged: a
    # conflict_unresolved task, or one skipped by the halt below, must not be
    # logged as completed work.
    MERGED_TASKS=""
    for TASK_ID in $APPROVED_TASKS; do
        BRANCH="feat/r${ROUND}-${TASK_ID}"
        WT_DIR="$WORKTREE_BASE-$TASK_ID"

        # Capture branch tip before merge so step 6 can derive a summary
        # from the commit subject after the branch is deleted.
        BRANCH_TIP_SHAS[$TASK_ID]=$(git rev-parse "$BRANCH" 2>/dev/null || echo "")

        echo "  Merging: $BRANCH"
        MERGE_STATUS="clean"
        RUN_MERGING=1
        git merge "$BRANCH" --no-edit || {
            echo "  Conflict in $BRANCH, attempting auto-resolve..."
            # Hand conflicts to Claude for resolution. Resolving a conflict
            # means editing the conflicted files, so headless needs
            # acceptEdits (see claude_headless_flags()); everything it touches
            # is in the current repo, so no --add-dir.
            mapfile -t MERGE_FLAGS < <(claude_headless_flags)
            # Capture the status: `set -e` still applies inside this `|| { }`
            # block, so a failing resolver would abort the run with main
            # mid-merge. The check below decides the outcome either way.
            RESOLVER_STATUS=0
            claude -p "${MERGE_FLAGS[@]}" "There are merge conflicts in the current repo.
Run git status to see conflicted files.
Resolve each conflict by preserving the intent of both sides.
Then git add the resolved files and git commit to complete the merge." || RESOLVER_STATUS=$?
            if [ "$RESOLVER_STATUS" -ne 0 ]; then
                echo "  Warning: conflict resolver exited $RESOLVER_STATUS for $BRANCH"
            fi
            # Verify the merge actually completed: the branch must be reachable
            # from HEAD. "No unmerged paths" alone also matches a merge git
            # refused outright, and a resolution staged but never committed —
            # see merge_landed().
            # Here-string, not a pipe: under pipefail a SIGPIPE 141 read as "no conflicts" (FP-175).
            if merge_landed "$BRANCH" && ! grep -q . <<< "$(git diff --name-only --diff-filter=U)"; then
                MERGE_STATUS="conflict_resolved"
            else
                MERGE_STATUS="conflict_unresolved"
                echo "  WARNING: Merge conflicts remain unresolved for $BRANCH"
                # Abort the half-finished merge so `main` is restored to a clean
                # state — otherwise the in-progress merge poisons the NEXT
                # approved task's `git merge` in this same loop (it would fail
                # because a merge is already in progress).
                git merge --abort 2>/dev/null || true
                # A2 guard: confirm the abort actually cleaned up. If MERGE_HEAD
                # still exists, the abort failed and `main` is wedged mid-merge —
                # merging the next approved branch onto it would mis-attribute or
                # tangle commits. Halt this round's merges loudly. Clear the
                # tracking arrays first so the EXIT trap RETAINS all remaining
                # worktrees/branches (including this one) for manual recovery
                # instead of force-discarding approved work.
                if git rev-parse -q --verify MERGE_HEAD >/dev/null 2>&1; then
                    echo "  ERROR: git merge --abort failed for $BRANCH — main left mid-merge." >&2
                    echo "  Halting round $ROUND merges; retaining all remaining worktrees/branches for manual recovery." >&2
                    echo "[$TASK_ID] MERGE_ABORT_FAILED: $BRANCH — halting round $ROUND merges" >> "$WORKING_DIR/validation-round-$ROUND.log"
                    RUN_WORKTREES=()
                    RUN_BRANCHES=()
                    break
                fi
            fi
        }

        # Settled: merged, resolved, aborted, or halted with main left for the
        # user (the break above skips this, so the trap still aborts that one).
        RUN_MERGING=""

        # Record merge outcome
        jq_update_inplace "$ROUND_LOG_FILE" --arg tid "$TASK_ID" --arg s "$MERGE_STATUS" \
            '.merges[$tid] = $s'

        if [ "$MERGE_STATUS" = "conflict_unresolved" ]; then
            # Approved work that could not be auto-merged. Do NOT silently
            # discard it: retain the branch and its worktree for manual merge,
            # and untrack them so the EXIT trap's force-delete leaves them
            # intact. The morning review surfaces the merge status.
            echo "  RETAINED for manual merge: branch $BRANCH (worktree $WT_DIR)"
            echo "[$TASK_ID] RETAINED (conflict_unresolved): $BRANCH" >> "$WORKING_DIR/validation-round-$ROUND.log"
            untrack_worktree_and_branch "$WT_DIR" "$BRANCH"
        else
            # Merged cleanly (or conflict auto-resolved): the branch is now
            # reachable from main, so a safe `-d` delete succeeds. Untrack the
            # pair so the EXIT trap doesn't redundantly re-remove it (Gap 3).
            remove_worktree_and_branch "$WT_DIR" "$BRANCH" -d
            untrack_worktree_and_branch "$WT_DIR" "$BRANCH"
            MERGED_TASKS="${MERGED_TASKS:+$MERGED_TASKS }$TASK_ID"
        fi
    done

    # -------------------------------------------------------
    # Step 4b: Update problem history with solved problems only
    # -------------------------------------------------------
    # Runs after the merge step and reads MERGED_TASKS: an approved task that
    # never landed (conflict_unresolved, or halted) did not solve anything, and
    # counting it would feed convergence a problem that is still open.
    # Use Claude to identify which diagnosed problems were addressed by the
    # merged tasks. Only those go into problem-history.json — unsolved
    # problems should recur in future rounds without triggering convergence.
    # Note: PROBLEMS_JSON and PROBLEM_COUNT were set in step 1b (problem extraction).
    echo "Updating problem history (solved problems only)..."
    TASK_DESCS=$(jq -r '.[] | "\(.id): \(.description)"' "$TASKS_FILE" 2>/dev/null) || true
    _SOLVED_PROMPT="You are given a list of diagnosed problems and a list of merged task IDs.

DIAGNOSED PROBLEMS (from this round's divergent design):
${PROBLEMS_JSON}

MERGED TASK IDS:
${MERGED_TASKS}

TASK DESCRIPTIONS (from docs/working/tasks-round-${ROUND}.json):
${TASK_DESCS}

FEATURE IDEAS FILE: docs/working/feature-ideas-round-${ROUND}.md

"
    read -r -d '' _SOLVED_BODY <<'SOLVED_EOF' || true
Determine which of the diagnosed problems are addressed by at least one merged task.
A problem is 'addressed' if a merged task was designed to solve it (check the match/prune table or tradeoff matrix in the feature ideas file if needed).

Output ONLY a JSON array of the problem strings that were addressed. Include only problems from the DIAGNOSED PROBLEMS list above, using their exact text. If no problems were addressed, output: []
SOLVED_EOF
    _SOLVED_PROMPT+="$_SOLVED_BODY"
    SOLVED_PROBLEMS_JSON=$(claude -p "$_SOLVED_PROMPT" 2>/dev/null | sed 's/^[[:space:]]*//' | grep -E '^\[' | head -1) || true

    # Validate JSON; fall back to empty array
    if ! echo "$SOLVED_PROBLEMS_JSON" | jq empty 2>/dev/null; then
        echo "  Warning: could not determine solved problems, storing none"
        SOLVED_PROBLEMS_JSON="[]"
    fi

    SOLVED_COUNT=$(echo "$SOLVED_PROBLEMS_JSON" | jq 'length')
    echo "  $SOLVED_COUNT of $PROBLEM_COUNT problems addressed by merged tasks"

    if [ "$SOLVED_COUNT" -gt 0 ]; then
        jq --argjson problems "$SOLVED_PROBLEMS_JSON" \
           --arg round "$ROUND" \
           '. + {($round): $problems}' "$HISTORY_FILE" > "${HISTORY_FILE}.tmp" \
           && mv "${HISTORY_FILE}.tmp" "$HISTORY_FILE"
    fi

    # Print human-readable round summary after merges
    print_round_summary "$ROUND" "$WORKING_DIR/validation-round-$ROUND.log"

    # -------------------------------------------------------
    # Step 5b: Harvest failure patterns from merged fix tasks
    # -------------------------------------------------------
    # pr-prep.md appends an FP-NNN entry to docs/failure-patterns.md
    # whenever a fix(...) commit ships, and RPI step 2 greps that file. The
    # per-task agents record a one-line 'Failure pattern:' in their retro docs
    # but do NOT touch the append-only library — parallel worktrees would
    # conflict on it. Harvest sequentially here (one claude call, after all
    # merges) so the library actually accrues cross-round debugging memory
    # instead of it living only in per-round JSON reports.
    FP_LIB="$REPO_DIR/docs/failure-patterns.md"
    FIX_RETROS=""
    for TASK_ID in $MERGED_TASKS; do
        TIP_SHA="${BRANCH_TIP_SHAS[$TASK_ID]:-}"
        [ -n "$TIP_SHA" ] || continue
        SUBJ=$(git log -1 --format=%s "$TIP_SHA" 2>/dev/null || echo "")
        case "$SUBJ" in
            fix:*|fix\(*) ;;    # only fix commits contribute failure patterns
            *) continue ;;
        esac
        RETRO="$REPO_DIR/docs/thoughts/retro-r${ROUND}-${TASK_ID}.md"
        [ -f "$RETRO" ] && FIX_RETROS="${FIX_RETROS} ${RETRO}"
    done
    if [ ! -f "$FP_LIB" ] && [ -f "$REPO_DIR/docs/thoughts/failure-patterns.md" ] && [ -n "$FIX_RETROS" ]; then
        # A repo not yet migrated (scripts/lib/migrations.sh, failure-patterns-out-of-thoughts).
        echo "Failure-pattern harvest skipped: the library is still at docs/thoughts/failure-patterns.md; run 'git mv docs/thoughts/failure-patterns.md docs/failure-patterns.md' from the repo root and commit" >&2
    elif [ -f "$FP_LIB" ] && [ -n "$FIX_RETROS" ] && command -v claude >/dev/null 2>&1; then
        echo "Harvesting failure patterns from fix tasks..."
        NEXT_FP=$(grep -oE 'FP-[0-9]+' "$FP_LIB" | sed 's/FP-//' | sort -n | tail -1 || true)
        NEXT_FP=$((10#${NEXT_FP:-0} + 1))
        # Appends to docs/failure-patterns.md, so headless needs
        # acceptEdits (see claude_headless_flags()). The retro docs it reads
        # are under $REPO_DIR, which is this process's cwd, so no --add-dir.
        mapfile -t FP_FLAGS < <(claude_headless_flags)
        claude -p "${FP_FLAGS[@]}" "Append failure-pattern entries to docs/failure-patterns.md.

Read the schema at the top of that file, then read each retro doc listed below.
For any retro whose 'Failure pattern:' note describes a genuine reusable
root-caused bug, append ONE schema-conformant entry per pattern to the end of
the list. Start numbering at FP-$(printf '%03d' "$NEXT_FP") and increment.
Use hyphenated single-token field values; set ref: to the fix commit or retro
path. Do not modify existing entries. If none describe a reusable pattern, make
no change.

Retro docs:${FIX_RETROS}" 2>/dev/null || true
        if ! git diff --quiet -- "$FP_LIB" 2>/dev/null; then
            git add "$FP_LIB"
            git commit -m "docs(failure-patterns): harvest FP entries from round ${ROUND} fix tasks" 2>/dev/null || true
        fi
    fi

    # Append merged tasks' hypotheses to the log. Outcome columns stay empty;
    # the morning summary surfaces matured rows as deferred questions for the
    # user to evaluate (the loop never auto-grades them — see Decision 010).
    echo "Logging hypotheses for merged tasks..."
    append_approved_hypotheses "$ROUND" "$TASKS_FILE" \
        "$WORKING_DIR/hypothesis-log.md" "$MERGED_TASKS" "$SI_RUN_ID"

    # -------------------------------------------------------
    # Step 6: Update completed tasks log
    # -------------------------------------------------------
    echo "Updating completed tasks log..."
    {
        echo ""
        echo "## Round $ROUND"
        echo ""
        for TASK_ID in $MERGED_TASKS; do
            SUMMARY=""
            TIP_SHA="${BRANCH_TIP_SHAS[$TASK_ID]:-}"
            if [ -n "$TIP_SHA" ]; then
                SUMMARY=$(git log -1 --format=%s "$TIP_SHA" 2>/dev/null) || SUMMARY=""
            fi
            if [ -z "$SUMMARY" ]; then
                SUMMARY_FILE="$WORKING_DIR/summary-${TASK_ID}.md"
                [ -f "$SUMMARY_FILE" ] && SUMMARY=$(cat "$SUMMARY_FILE")
            fi
            if [ -n "$SUMMARY" ]; then
                echo "- **$TASK_ID**: $SUMMARY"
            else
                echo "- **$TASK_ID**: (no summary generated)"
            fi
        done
    } >> "$WORKING_DIR/completed-tasks.md"

    # Finalize round log
    APPROVED_COUNT=0
    for _ in $APPROVED_TASKS; do APPROVED_COUNT=$((APPROVED_COUNT + 1)); done
    LAUNCHED_COUNT=0
    for _ in $LAUNCHED_TASKS; do LAUNCHED_COUNT=$((LAUNCHED_COUNT + 1)); done
    update_round_log '.outcome' '"completed"'
    SUMMARY_JSON=$(jq -n --argjson launched "$LAUNCHED_COUNT" --argjson approved "$APPROVED_COUNT" \
        --argjson rejected "$((LAUNCHED_COUNT - APPROVED_COUNT))" \
        '{launched: $launched, approved: $approved, rejected: $rejected}')
    update_round_log '.summary' "$SUMMARY_JSON"
    finalize_round_log "$ROUND"

    echo "Round $ROUND complete. Report: $WORKING_DIR/round-${ROUND}-report.json"
    echo ""
done

echo "=== All rounds complete ==="

# Morning summary is refreshed inside finalize_round_log after every round,
# so the file at $WORKING_DIR/morning-summary.md is already current.
echo "Completed tasks log: $WORKING_DIR/completed-tasks.md"
echo "Round history: $ROUND_HISTORY"
echo "Morning summary: $WORKING_DIR/morning-summary.md"

fi  # end main-execution guard
