#!/bin/bash
# Maintain the running-questions documents: docs/working/questions.md (live,
# open questions only) and docs/working/questions-archive.md (answered).
#
# Why a script and not a convention: this repo's own evidence is that an
# unenforced instruction does not execute — docs/failure-patterns.md
# holds 0 entries against 104 eligible fix commits, and the code-review override
# log went unwritten for nine runs, both because only prose asked for them.
# An index that must be hand-maintained would drift the same way. Here `index`
# regenerates it, `archive` keeps the live file compact, and `check` fails the
# health check when structure breaks, so the drift is caught rather than trusted.
#
# Entry grammar (enforced by `check`):
#
#     ### Q-NNN · <slug>
#     **Needs:** <route> · **Opened:** YYYY-MM-DD · **Status:** OPEN|ANSWERED
#
#     <question, then the decision card's bullets>
#
# Routes: ROUTES below is the one list (check, the sort order, the route
# tables `init` writes and `migrate` all read it). Four are the owner's
# (decision 040): you: judgment, you: walkthrough, you: terminal, you: fyi
# (answered `seen`). The others live elsewhere (ROUTE_HOME): `agent` in
# docs/roadmap.md, watches (`deferred`, `trigger`) in docs/working/watching.md,
# same grammar, closed ones (ANSWERED) under its `## Closed`. `check` refuses
# them in questions.md; `migrate` moves them out losslessly.
#
# Usage:
#   ~/.claude/scripts/questions.sh check      validate both files (exit 1 on problems); an owner entry in
#                                             questions.md outside `## Open` is named with its heading,
#                                             or with why it could not be placed (only warned if opened
#                                             before 2026-10-30, LEGACY_BEFORE below); warns, and never
#                                             fails, on an open `you: judgment` entry in questions.md
#                                             with no options table, or one the fence reader stopped in or right after
#   ~/.claude/scripts/questions.sh index      regenerate the index tables in place
#   ~/.claude/scripts/questions.sh archive    move ANSWERED entries to the archive, reindex
#   ~/.claude/scripts/questions.sh next-id    print the next free Q-NNN, one past the highest in any
#                                             `#` heading that starts with an ID, malformed or fenced ones
#                                             included (and, on stderr, the path of the rules for entries);
#                                             refused, with no ID, when a file cannot be read or that
#                                             number has more than 18 digits
#   ~/.claude/scripts/questions.sh open       list live entries and open watches, one per line (ID, route, slug)
#   ~/.claude/scripts/questions.sh migrate    move agent/deferred/trigger entries out of questions.md
#                                             (refused, with nothing written, when one holds a heading
#                                             line inside a code fence, or holds or comes after a line
#                                             the fence reader refuses), then drop each `##` heading
#                                             there (never Index or Open) left with nothing but blank
#                                             lines under it, and name each entry left outside `## Open`
#   ~/.claude/scripts/questions.sh init       create empty live/archive/watching files if absent
#   ~/.claude/scripts/questions.sh counts --since YYYY-MM-DD [--until YYYY-MM-DD]
#                                             the weekly digest's ask counter for that window; an entry
#                                             answered before its Opened date is counted as opened and
#                                             answered, adds no wait, and is named on stderr and on
#                                             the "No wait" line. The `build go` row is the owner's go
#                                             on a brief before its build starts, or runs again (a
#                                             judgment entry, slug approve-STEM or reapprove-N-STEM);
#                                             `real choice` is every judgment entry no other row holds
#   (In claude-workflows, scripts/questions.sh is the same file.)
#
# Which files: the docs/working/ of the git repo you run it FROM (the toplevel
# of $PWD; $PWD itself outside a git repo), not of the repo the script lives
# in. Installed as ~/.claude/scripts/questions.sh, it serves every project;
# run from this repo, it resolves to this repo's docs/working/ as before.
# QUESTIONS_LIVE / QUESTIONS_ARCHIVE override either path; the watching file
# is QUESTIONS_WATCHING, else watching.md beside the live file. A missing
# watching file reads as empty (it holds no entry to check); `init` creates it.
#
# Every command except `init` needs both files to exist and fails, pointing at
# `init`, when they don't: a project without a questions doc is the normal case
# now that the script runs in every repo, and reporting "Q-001" or "0 archived"
# there would be a success claim about files that were never read.
#
# Writes never go through a symlinked questions file or docs/working/ dir,
# and, for the default paths, never land outside the git toplevel or inside
# its .git/. That check, not the per-file one, is what catches an ancestor
# symlink: a symlinked docs/ that leads outside the repo or into .git/ is
# refused, while one that stays in the working tree (docs -> ./site/docs, a
# real layout) is followed and written through (iter3 N5). Explicit
# QUESTIONS_LIVE/ARCHIVE paths get only the symlink checks. Because the
# script runs inside arbitrary cloned repos, docs/working/ and its files are
# attacker-authored input: a planted symlink would otherwise turn `archive`,
# `index` or `init` into an append/overwrite/create of any file the user can
# write (security review 2026-09-21, finding 2). See assert_write_target.

set -euo pipefail

# Byte-oriented text handling throughout. The container has no usable UTF-8
# locale (`locale` errors on LC_CTYPE), and under a broken locale grep treats a
# file containing any invalid multi-byte sequence as binary and returns nothing
# at all — not a zero count, no output. Every grep-based assertion over such a
# file then passes vacuously. LC_ALL=C plus `grep -a` makes that impossible;
# `check` additionally verifies UTF-8 validity so a corrupt file is loud.
export LC_ALL=C

# Resolve from the caller's project, not from the script's own location: the
# script is installed once (~/.claude/scripts, via link-claude-home.sh or the
# README symlink) and used from every project, and resolving next to itself sent
# every project's questions into claude-workflows' own doc (Q-025).
# The command name every message tells the user to run. The canonical spelling
# is the installed path, the one the global instructions use.
# shellcheck disable=SC2088  # a display string, deliberately not expanded
QS_CMD='~/.claude/scripts/questions.sh'

# The path of the rules for entries. guides/ sits beside scripts/ in a checkout
# and in an installed ~/.claude alike, so it is found from this file.
guide() { realpath -m -- "$(dirname -- "${BASH_SOURCE[0]}")/../guides/owner-questions.md"; }

die() { echo "  ✗ questions.sh: $*" >&2; exit 1; }

# Inside .git/ there is no toplevel, so the $PWD fallback below would create
# .git/docs/working/ — a questions doc nobody would ever find.
if [[ "$(git -C "$PWD" rev-parse --is-inside-git-dir 2>/dev/null || true)" == "true" ]]; then
    die "\$PWD ($PWD) is inside a .git directory; run from the working tree instead"
fi

PROJECT_ROOT="$(git -C "$PWD" rev-parse --show-toplevel 2>/dev/null || pwd)"
LIVE="${QUESTIONS_LIVE:-$PROJECT_ROOT/docs/working/questions.md}"
ARCHIVE="${QUESTIONS_ARCHIVE:-$PROJECT_ROOT/docs/working/questions-archive.md}"
WATCHING="${QUESTIONS_WATCHING:-$(dirname "$LIVE")/watching.md}"
# Agent entries `migrate` leaves for the roadmap's owner (the dev cycle's layout).
LISTING="$(dirname "$LIVE")/roadmap-from-questions.md"
# Derived from an overridden live path, these are the operator's choice too.
WATCHING_OVERRIDE="${QUESTIONS_WATCHING:-${QUESTIONS_LIVE:-}}"

# --- Refuse a write destination that is, or resolves through, a symlink ---
# Checked for the file itself (-L is true for a dangling link too, which -e
# misses — that gap is how `init` used to create files at a link's target) and
# for its directory. A default path must also resolve inside $PROJECT_ROOT
# and outside its .git/, which catches a symlinked ancestor such as
# docs/ -> /elsewhere or docs/ -> .git. An explicit
# QUESTIONS_LIVE/QUESTIONS_ARCHIVE is the operator's choice, so it is exempt
# from the containment check but not from the symlink check.
assert_write_target() {
    local file="$1" overridden="$2" dir root resolved
    dir="$(dirname "$file")"
    [[ -L "$file" ]] && die "refusing to write: $file is a symlink"
    [[ -L "$dir" ]] && die "refusing to write: directory $dir is a symlink"
    if [[ -z "$overridden" ]]; then
        root="$(realpath -m -- "$PROJECT_ROOT")"
        resolved="$(realpath -m -- "$file")"
        [[ "$resolved" == "$root"/* ]] \
            || die "refusing to write: $file resolves to $resolved, outside $root"
        # e.g. docs -> .git: a questions doc there is one nobody would find (as
        # for a $PWD inside .git, above).
        [[ "$resolved" != "$root"/.git/* ]] \
            || die "refusing to write: $file resolves to $resolved, inside $root/.git"
    fi
    return 0
}

assert_write_targets() {
    assert_write_target "$LIVE" "${QUESTIONS_LIVE:-}"
    assert_write_target "$ARCHIVE" "${QUESTIONS_ARCHIVE:-}"
    assert_write_target "$WATCHING" "$WATCHING_OVERRIDE"
}

# --- Atomically replace $target with the output of "$@" ---
# The temp file comes from mktemp in the target's own directory (O_EXCL, so a
# pre-planted name cannot redirect it — unlike the fixed `questions.md.tmp`
# this replaced), takes the target's mode, and is renamed over the target only
# after the symlink checks pass again immediately before the rename.
replace_with() {
    local target="$1" tmp; shift
    tmp="$(mktemp "$(dirname "$target")/.questions.XXXXXX")"
    if ! "$@" > "$tmp"; then rm -f "$tmp"; return 1; fi
    chmod --reference="$target" "$tmp" 2>/dev/null || true
    if [[ -L "$target" || -L "$(dirname "$target")" ]]; then
        rm -f "$tmp"; die "refusing to write: $target became a symlink"
    fi
    mv -fT -- "$tmp" "$target"  # -T: never into a planted directory
}

# Every command but `init` reads both files; missing ones mean the project has
# no questions doc, which is an error to report, not an empty result.
require_files() {
    local missing=0 file
    for file in "$LIVE" "$ARCHIVE"; do
        [[ -f "$file" ]] || { echo "  ✗ missing: $file" >&2; missing=1; }
    done
    [[ $missing -eq 0 ]] || die "no questions doc here — run \`$QS_CMD init\` first"
}

INDEX_START='<!-- index:start -->'
INDEX_END='<!-- index:end -->'

# --- The routes, in sort order: what an entry costs the owner, most first ---
# One list (repo S3): VALID_ROUTES, route_rank and init's route table are all
# derived from it, so a route added here is accepted, sorted and documented
# together. ROUTE_MEANING is the table's text, one line per route, same order.
# Alphabetical order would put `deferred` and `trigger`, which cost the owner
# nothing, above their asks; walkthrough ranks above terminal because it takes
# the owner's time and attention, where a terminal entry is one batched paste.
ROUTES=('you: judgment' 'you: walkthrough' 'you: terminal' 'you: fyi' 'agent' 'deferred' 'trigger')
# shellcheck disable=SC2016  # literal backticks: markdown code spans, not commands
ROUTE_MEANING=(
    'Needs your taste or authority: a decision only you can make.'
    'Needs your hands on the product: a walkthrough or playtest only you can do.'
    'Needs your machine, not your mind: a command to run, collected into one paste.'
    'A quick read to acknowledge, not decide. Answer `seen`; an agent records a batched answer one entry at a time.'
    'Agent work, not yours: an item for the project'"'"'s roadmap.'
    'Waiting on an event that has not happened.'
    'A condition being watched, not a question yet.'
)
# Each route's home outside questions.md, same order; empty for an owner route.
WATCH_HOME='docs/working/watching.md'
ROUTE_HOME=('' '' '' '' 'docs/roadmap.md' "$WATCH_HOME" "$WATCH_HOME")
VALID_ROUTES="$(IFS='|'; echo "${ROUTES[*]}")"
# A length mismatch would make `init` die mid-write and leave a partial file
# that a re-run then keeps ("= exists"), so it is refused before any command.
(( ${#ROUTES[@]} == ${#ROUTE_MEANING[@]} )) || die "ROUTES and ROUTE_MEANING differ in length"
(( ${#ROUTES[@]} == ${#ROUTE_HOME[@]} )) || die "ROUTES and ROUTE_HOME differ in length"

# A non-owner entry in questions.md opened before this date only warns; from
# it on, it is refused. Older entries exist that only the owner may move, and
# refusing them would turn the health check red at the merge. Backdating
# Opened: evades it, a deliberate act this does not defend against
# (docs/working/research-2026-10-29-questions-watching-file.md). The same date
# splits warning from refusal for an owner entry outside `## Open` and for an
# entry of questions.md that check cannot place (section_problem); one it
# cannot place in watching.md is refused whatever its date.
LEGACY_BEFORE='2026-10-30'

# route_home ROUTE: its ROUTE_HOME (empty for an owner or unknown route).
route_home() {
    local i
    for i in "${!ROUTES[@]}"; do
        [[ "${ROUTES[i]}" == "$1" ]] && { printf '%s' "${ROUTE_HOME[i]}"; return 0; }
    done
}

# --- Emit "ID<TAB>route<TAB>date<TAB>status<TAB>slug<TAB>summary" per entry ---
# summary is the first non-empty prose line after the header pair, truncated.
# Parsing is line-oriented on purpose: the grammar is two fixed lines, so no
# markdown parser is needed and a malformed entry surfaces as a missing field
# rather than as silently skipped output.
parse_entries() {
    local file="$1"
    [[ -f "$file" ]] || return 0
    awk '
        function flush() {
            if (id != "") {
                printf "%s\t%s\t%s\t%s\t%s\t%s\n", id, route, opened, status, slug, summary
            }
            id = ""; route = ""; opened = ""; status = ""; slug = ""; summary = ""
            want_summary = 0
        }
        /^### Q-[0-9]+ / {
            flush()
            line = $0
            sub(/^### /, "", line)
            split(line, parts, " · ")
            id = parts[1]
            slug = parts[2]
            want_summary = 1
            next
        }
        /^\*\*Needs:\*\*/ {
            if (id == "") next
            line = $0
            gsub(/\*\*/, "", line)
            n = split(line, f, " · ")
            for (i = 1; i <= n; i++) {
                if (f[i] ~ /^Needs:/)  { route  = substr(f[i], 8) }
                if (f[i] ~ /^Opened:/) { opened = substr(f[i], 9) }
                if (f[i] ~ /^Status:/) { status = substr(f[i], 9) }
            }
            next
        }
        # First prose line after the header pair becomes the index summary.
        want_summary && status != "" && /[^[:space:]]/ && !/^\*\*/ && !/^###/ && !/^</ {
            summary = $0
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", summary)
            if (length(summary) > 110) {
                summary = substr(summary, 1, 107)
                # substr is byte-oriented here (the container has no usable
                # UTF-8 locale), so a cut can land inside a multi-byte
                # character. Left in place that writes invalid UTF-8 to the
                # index, which makes grep treat the whole file as binary and
                # silently return nothing — i.e. it turns `check` into a
                # vacuous assertion. Drop any trailing sequence that could be
                # incomplete; the cost is at most one visible character before
                # the ellipsis.
                sub(/[\302-\364][\200-\277]*$/, "", summary)
                summary = summary "..."
            }
            want_summary = 0
            next
        }
        END { flush() }
    ' "$file"
}

# --- Prefix each parsed line with a sort rank for its route ---
# Rank ascending = costs the user most first: the position in ROUTES. An
# unknown route sorts last (rank 99); `check` reports it.
route_rank() {
    awk -F'\t' -v routes="$VALID_ROUTES" '
        BEGIN { n = split(routes, x, "|"); for (i = 1; i <= n; i++) r[x[i]] = i }
        { printf "%02d\t%s\n", (($2 in r) ? r[$2] : 99), $0 }
    '
}

# --- Extract one entry's full text (header through the line before the next) ---
extract_entry() {
    local file="$1" want="$2"
    awk -v want="$want" '
        /^### Q-[0-9]+ / {
            line = $0; sub(/^### /, "", line)
            split(line, parts, " · ")
            inside = (parts[1] == want)
        }
        /^## / && !/^### / { inside = 0 }
        inside { print }
    ' "$file"
}

# --- The dev cycle's reader lib: FENCE_AWK (check, migrate), ANSWER_AWK (counts) ---
# One fence model for the readers that model fences (repo S3): the lib's, which
# --check-answer already applies to questions.md. Here those are the section
# readers (entry_sections, live_without_empty_headings), split_by_fence and
# counts' answer reader. The entry readers (parse_entries, extract_entry,
# live_without_entry, and archive, which is built on them) and
# watching_with_entry read every line as text. Missing, the command stops and
# names it (H2) rather than reading sections without fences.
# need_lib COMMAND WHY WHAT-IS-SKIPPED
need_lib() {
    local lib
    lib="$(dirname -- "${BASH_SOURCE[0]}")/lib/dev-cycle-read.sh"
    [[ -f "$lib" ]] || die "$1 needs $lib ($2); $3"
    # shellcheck source=lib/dev-cycle-read.sh
    source "$lib"
}

# An options table is known by one row, at column 0 (so not in a table quoted
# with "> "), whose first cell starts with what the owner answers: the [1] of the
# guide's format, bold or not, or a letter, as an older entry has (Q-170).
OPTION_ROW='^\\|[ \\t]*[*]*\\[([0-9]+|[A-Za-z])\\]'

# --- Each entry's section: "ID<TAB>h<TAB>heading" or "ID<TAB>u<TAB>why" ---
# The heading is the last `## ` line above the entry (empty above the first),
# both read outside code fences (FENCE_AWK), so a fenced `## ` line opens no
# section and a `### Q-` line in a fence that closes gets no line here (the
# entry readers still take it for an entry). An entry the reader cannot place
# is printed with u: at or after a line FENCE_AWK refuses ("odd LINE CODE",
# CODE as oddwhy takes it; this reason wins when both apply), or inside a
# fence that never closes ("open LINE", the fence's first line). An entry with
# a section and no OPTION_ROW outside a fence also gets "ID<TAB>n<TAB>why": why
# is empty, or one of those two reasons when the reader stopped before or at the
# line that ends the entry, so a table may be there unread. Last comes
# one line "*<TAB>f<TAB>why" when the dev cycle's answer reader would read no
# entry of the file (check_answer in the lib): why is one of those two, or
# "quoted LINE", the first `### Q-` line inside a fence. Needs need_lib first.
entry_sections() {
    awk -v row="$OPTION_ROW" "$FENCE_AWK"'
        function ends() {   # the entry being read ends here
            if (cur != "" && !tabled) print cur "\tn\t" (odd ? "odd " odd " " oddwhy : infence ? "open " fline : "")
            cur = ""
        }
        { l = $0; sub(/\r$/, "", l); was = infence; f = fence(l) }
        was && !infence { np = 0 }   # the fence closed: what was inside is text
        !f && l ~ /^## / { ends(); head = l; next }
        !f && l ~ row { tabled = 1 }
        l ~ /^### Q-[0-9]+ / {
            id = l; sub(/^### /, "", id); split(id, p, " · ")
            if (!f) { ends(); cur = p[1]; tabled = 0; print p[1] "\th\t" head }
            else if (odd) print p[1] "\tu\todd " odd " " oddwhy
            else { pend[++np] = p[1]; if (!quoted) quoted = NR }
        }
        END {
            ends()
            if (infence) for (i = 1; i <= np; i++) print pend[i] "\tu\t" (odd ? "odd " odd " " oddwhy : "open " fline)
            if (odd) print "*\tf\todd " odd " " oddwhy
            else if (infence) print "*\tf\topen " fline
            else if (quoted) print "*\tf\tquoted " quoted
        }
    ' "$1"
}

# unplaced_why WHY: entry_sections' u or f reason, in words.
unplaced_why() {
    local w="$1"
    if [[ "$w" == open\ * ]]; then
        echo "the code fence opened at line ${w#open } is never closed"
    elif [[ "$w" == quoted\ * ]]; then
        echo "line ${w#quoted } is a question heading inside a code fence"
    else
        w="${w#odd }"
        echo "line ${w%% *} $(oddwhy "${w#* }")"
    fi
}

# section_problem RC FILE ID OPENED TEXT: report an entry that is not where
# its file's sections say it should be (TEXT says how), as an error, or only a
# warning when it was opened before LEGACY_BEFORE: entries appended under
# a stale heading exist in older projects (behemoth-arsenal F-001), and
# refusing them all at once would fail every such clone's check at the next
# install (failure pattern FP-113). Prints the new rc.
section_problem() {
    if [[ "$4" < "$LEGACY_BEFORE" ]]; then
        echo "  ⚠ $3 in $(basename "$2"): $5 (opened before $LEGACY_BEFORE, so not refused)" >&2
        echo "$1"
    else
        echo "  ✗ $3 in $(basename "$2"): $5" >&2
        echo 1
    fi
}

cmd_check() {
    local rc=0 file seen_ids="" id route opened status slug home kind text place h secs
    local -a files=("$LIVE" "$ARCHIVE")
    local -A sect=() tableless=()
    need_lib check "its FENCE_AWK finds the code fences" "stopped before reading either file"
    # The watching file is optional (no file, no entry to check); present but
    # not a plain file, it is reported like a missing questions file.
    if [[ -e "$WATCHING" || -L "$WATCHING" ]]; then
        files+=("$WATCHING")
    fi

    for file in "${files[@]}"; do
        [[ -f "$file" ]] || { echo "  ✗ missing: $file" >&2; rc=1; continue; }

        # Each entry's section (entry_sections), kept for the live and watching
        # files: an entry fenced as text has none and is not placed. Into a
        # variable first, so a reader that fails is reported, not read as a
        # file whose entries have no section to check.
        sect=(); tableless=()
        if secs="$(entry_sections "$file")"; then
            while IFS=$'\t' read -r id kind text; do
                [[ -n "$id" ]] || continue
                if [[ "$kind" == n ]]; then
                    [[ "$file" != "$LIVE" ]] || tableless[$id]="$kind$text"
                elif [[ "$kind" != f ]]; then
                    [[ "$file" == "$ARCHIVE" ]] || sect[$id]="$kind$text"
                elif [[ "$file" != "$WATCHING" ]]; then
                    # The answer reader reads the live file and the archive, from
                    # the default branch. Not refused: such files exist in older
                    # projects (FP-113), and an entry of the live file that could
                    # not be placed is named below.
                    echo "  ⚠ $(basename "$file"): $(unplaced_why "$text"); while the default branch's copy of this file is like this, the dev cycle reads no answer (scripts/dev-cycle.sh --check-answer)" >&2
                fi
            done <<<"$secs"
        else
            echo "  ✗ $(basename "$file"): its sections could not be read, so where each entry sits is unchecked" >&2; rc=1
        fi

        # Precondition for every other assertion below. An invalid byte makes
        # grep report the file as binary and emit nothing, so without this the
        # rest of `check` would pass on a corrupt file rather than fail on it.
        if ! python3 -c 'import sys; open(sys.argv[1],"rb").read().decode("utf-8")' "$file" 2>/dev/null; then
            echo "  ✗ $(basename "$file"): not valid UTF-8 — later checks cannot be trusted" >&2
            rc=1
        fi

        # A heading that looks like an entry but does not match the grammar is
        # the failure this catches: it would vanish from the index silently.
        while IFS= read -r line; do
            if [[ ! "$line" =~ ^\#\#\#\ Q-[0-9]{3}\ ·\ [a-z0-9-]+$ ]]; then
                echo "  ✗ $(basename "$file"): malformed entry heading: $line" >&2
                rc=1
            fi
        done < <(grep -a '^### Q-' "$file" || true)

        while IFS=$'\t' read -r id route opened status slug _; do
            [[ -n "$id" ]] || continue
            if [[ " $seen_ids " == *" $id "* ]]; then
                echo "  ✗ duplicate id: $id" >&2; rc=1
            fi
            seen_ids="$seen_ids $id"

            if [[ ! "$route" =~ ^($VALID_ROUTES)$ ]]; then
                echo "  ✗ $id: invalid route '$route' (want one of: ${VALID_ROUTES//|/, })" >&2; rc=1
            fi
            if [[ ! "$opened" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
                echo "  ✗ $id: invalid Opened date '$opened'" >&2; rc=1
            fi
            if [[ "$status" != "OPEN" && "$status" != "ANSWERED" ]]; then
                echo "  ✗ $id: invalid status '$status'" >&2; rc=1
            fi
            if [[ -z "$slug" ]]; then
                echo "  ✗ $id: missing slug" >&2; rc=1
            fi
            # The live file is for open questions; answered ones belong in the
            # archive. This is what keeps the live file compact by construction
            # rather than by anyone remembering to move things.
            if [[ "$file" == "$LIVE" && "$status" == "ANSWERED" ]]; then
                echo "  ⚠ $id is ANSWERED but still in questions.md — run: $QS_CMD archive" >&2
            fi
            if [[ "$file" == "$ARCHIVE" && "$status" == "OPEN" ]]; then
                echo "  ✗ $id is OPEN but lives in the archive" >&2; rc=1
            fi
            home="$(route_home "$route")"
            if [[ "$file" == "$LIVE" && -n "$home" ]]; then
                if [[ "$opened" < "$LEGACY_BEFORE" ]]; then
                    echo "  ⚠ $id: route '$route' belongs in $home, not questions.md (opened before $LEGACY_BEFORE, so not refused) — run: $QS_CMD migrate" >&2
                else
                    echo "  ✗ $id: route '$route' is refused in questions.md; it belongs in $home — run: $QS_CMD migrate" >&2; rc=1
                fi
            fi
            # Only a warning: no session should stop on this. An entry that could
            # not be placed is named below, and one inside a fence is an example.
            if [[ "$status" == OPEN && "$route" == "${ROUTES[0]}" && -n "${tableless[$id]-}" ]]; then
                text="${tableless[$id]#n}"
                if [[ -n "$text" ]]; then
                    echo "  ⚠ $id: whether it has an options table is unchecked: $(unplaced_why "$text"); the format: $(guide)" >&2 || true
                else
                    echo "  ⚠ $id has no options table: no row outside a code fence starts like '| **[1] name**'. A question with no options to weigh goes to 'you: terminal' instead. The format: $(guide)" >&2 || true
                fi
            fi
            place="${sect[$id]-}"
            if [[ "$place" == u* && "$file" == "$WATCHING" ]]; then
                # Strict here, as before this reader was fence-aware: the
                # watching file is newer than LEGACY_BEFORE's reason, and an
                # unplaced watch would otherwise skip the ## Closed rule below.
                echo "  ✗ $id in watching.md: not placed in a section, so whether it sits under ## Closed is unchecked: $(unplaced_why "${place#u}")" >&2; rc=1
            elif [[ "$place" == u* ]]; then
                rc="$(section_problem "$rc" "$file" "$id" "$opened" "not placed in a section, so where it sits is unchecked: $(unplaced_why "${place#u}")")"
            elif [[ "$file" == "$LIVE" && -z "$home" && "$place" == h* && ! "${place#h}" =~ ^\#\#\ Open[[:space:]]*$ ]]; then
                # Only `## Open` holds entries (init writes Index, then Open):
                # one under any other heading, such as a route heading a
                # migration left behind, is misfiled where nobody looks. A
                # non-owner route is left to the route check above, whose
                # remedy (migrate) moves it out of the file altogether.
                h="${place#h}"
                rc="$(section_problem "$rc" "$file" "$id" "$opened" "sits $([[ -n "$h" ]] && echo "under '$h'" || echo 'above every ## heading'), not under ## Open — move it there")"
            fi
            if [[ "$file" == "$WATCHING" ]]; then
                if [[ "$home" != "$WATCH_HOME" ]]; then
                    echo "  ✗ $id: route '$route' does not belong in watching.md (only deferred and trigger watches do)" >&2; rc=1
                fi
                if [[ "$place" == h* ]]; then
                    [[ "${place#h}" =~ ^\#\#\ Closed[[:space:]]*$ ]] && h=1 || h=0
                    if [[ "$h" == 1 && "$status" == "OPEN" ]]; then
                        echo "  ✗ $id is OPEN but sits under watching.md's ## Closed" >&2; rc=1
                    elif [[ "$h" == 0 && "$status" == "ANSWERED" ]]; then
                        echo "  ✗ $id is ANSWERED (closed) but sits above watching.md's ## Closed" >&2; rc=1
                    fi
                fi
            fi
        done < <(parse_entries "$file")
    done

    # An index that disagrees with the entries is worse than no index, because
    # it is read instead of the entries.
    for file in "${files[@]}"; do
        [[ -f "$file" ]] || continue
        local want_ids have_ids
        want_ids="$(parse_entries "$file" | cut -f1 | sort)"
        # First column only: a summary may itself mention another entry's ID.
        have_ids="$(sed -n "/$INDEX_START/,/$INDEX_END/p" "$file" | grep -ao '^| \[Q-[0-9]\{3\}\]' | grep -ao 'Q-[0-9]\{3\}' | sort -u || true)"
        if [[ "$want_ids" != "$have_ids" ]]; then
            echo "  ✗ $(basename "$file"): index is stale — run: $QS_CMD index" >&2
            rc=1
        fi
    done

    if [[ ! -f "$LIVE" || ! -f "$ARCHIVE" ]]; then
        echo "  ✗ no questions doc here — run \`$QS_CMD init\` first" >&2
    fi
    [[ $rc -eq 0 ]] && echo "  ✓ questions: structure valid, indexes current"
    return $rc
}

# --- Regenerate the index table between the markers, in place ---
render_index() {
    local file="$1" kind="$2" tmp
    [[ -f "$file" ]] || return 0
    grep -aqF "$INDEX_START" "$file" || { echo "  ✗ $(basename "$file"): no $INDEX_START marker" >&2; return 1; }

    # The table is scratch data awk reads back, never renamed anywhere, so the
    # system temp dir is fine for it; the file rewrite goes via replace_with.
    tmp="$(mktemp)"
    {
        if [[ "$kind" == "live" ]]; then
            echo "| ID | Needs | Question | Opened |"
            echo "|---|---|---|---|"
            # Ordered by how much of the user this costs, most first, so the
            # index answers "what is mine?" in one glance. Alphabetical would
            # put `deferred` and `trigger` — the two that cost nothing — on top.
            parse_entries "$file" | route_rank | sort -t$'\t' -k1,1 -k2,2 | cut -f2- \
              | while IFS=$'\t' read -r id route opened _ slug summary; do
                printf '| [%s](#%s--%s) | %s | %s | %s |\n' \
                    "$id" "${id,,}" "$slug" "$route" "$summary" "$opened"
            done
        else
            echo "| ID | Question | Opened |"
            echo "|---|---|---|"
            parse_entries "$file" | sort -t$'\t' -k1,1 | while IFS=$'\t' read -r id _ opened _ slug summary; do
                printf '| [%s](#%s--%s) | %s | %s |\n' \
                    "$id" "${id,,}" "$slug" "$summary" "$opened"
            done
        fi
    } > "$tmp"

    replace_with "$file" awk -v start="$INDEX_START" -v end="$INDEX_END" -v tbl="$tmp" '
        index($0, start) { print; while ((getline l < tbl) > 0) print l; skip = 1; next }
        index($0, end)   { skip = 0 }
        !skip
    ' "$file" || { rm -f "$tmp"; return 1; }
    rm -f "$tmp"
}

cmd_index() {
    require_files
    assert_write_targets
    render_index "$LIVE" live
    render_index "$ARCHIVE" archive
    render_index "$WATCHING" live
    echo "  ✓ indexes regenerated"
}

# Archive plus one entry, blank-line terminated — the new archive content.
archive_with_entry() {
    cat -- "$ARCHIVE"
    extract_entry "$LIVE" "$1"
    echo
}

live_without_entry() {
    awk -v want="$1" '
        /^### Q-[0-9]+ / {
            line = $0; sub(/^### /, "", line)
            split(line, parts, " · ")
            dropping = (parts[1] == want)
        }
        /^## / && !/^### / { dropping = 0 }
        !dropping
    ' "$LIVE"
}

cmd_archive() {
    local moved=0 id status
    require_files
    assert_write_targets
    while IFS=$'\t' read -r id _ _ status _ _; do
        [[ "$status" == "ANSWERED" ]] || continue

        # Append to the archive before removing from the live file, so an
        # interrupted run duplicates an entry (which `check` reports) rather
        # than losing one.
        # Both writes rebuild the file and rename it into place rather than
        # appending with >>, which would follow a symlink.
        replace_with "$ARCHIVE" archive_with_entry "$id"
        replace_with "$LIVE" live_without_entry "$id"

        moved=$((moved + 1))
        echo "  → archived $id"
    done < <(parse_entries "$LIVE")

    cmd_index
    echo "  ✓ archived $moved entr$([[ $moved -eq 1 ]] && echo y || echo ies)"
}

# A heading's ID is read by its digits alone: `$(( ))` runs a command hidden in
# what it is given, and parse_entries' ID is everything up to the first " · ".
cmd_next_id() {
    local max ids; local -a files=("$LIVE" "$ARCHIVE")
    require_files
    if [[ -f "$WATCHING" ]]; then files+=("$WATCHING")
    elif [[ -e "$WATCHING" || -L "$WATCHING" ]]; then die "not a regular file: $WATCHING; no ID given"; fi
    # grep exits 1 for no heading (the first ID) and 2 for a file it cannot read.
    ids="$(grep -ahoE '^ {0,3}#+[[:blank:]]+Q-[0-9]+' -- "${files[@]}")" || (( $? == 1 )) \
        || die "cannot read one of ${files[*]}; no ID given"
    max="$(sed 's/.*Q-//' <<<"$ids" | sort -n | tail -1)"
    # Past 18 digits bash arithmetic can wrap, and give an ID in use.
    (( ${#max} <= 18 )) || die "Q-$max is too long to add to; no ID given: correct that heading, in one of ${files[*]}"
    # 10# forces base 10: IDs are zero-padded, and bash reads a leading zero as
    # octal, so a bare $((021 + 1)) yields 18 rather than 22 — and silently,
    # which would hand out an ID that is already in use.
    printf 'Q-%03d\n' $(( 10#${max:-0} + 1 ))
    # The ID is out: a closed or full stderr does not fail the command.
    echo "  → the rules for entries: $(guide)" >&2 || true
}

# --- migrate: move every non-owner entry out of questions.md, losing no text ---
# Destinations are written first, as in `archive`: an interrupted run
# duplicates an entry (`check` reports it) rather than losing one.

# entry_text ID: the entry from the live file, trailing blank lines dropped.
entry_text() {
    extract_entry "$LIVE" "$1" | awk 'length($0) { while (gap-- > 0) print ""; gap = 0; print; next } { gap++ }'
}

# watching_with_entry ENTRYFILE CLOSED: the watching file with the entry
# inserted at the end of its `## Open` section (CLOSED=0) or at the end of the
# file, under `## Closed` (CLOSED=1; the heading is added if absent).
watching_with_entry() {
    awk -v entry="$1" -v want_closed="$2" '
        function emit(   l) {
            if (prev != "") print ""
            while ((getline l < entry) > 0) print l
            print ""; done = 1; prev = ""
        }
        # Open: before `## Closed`; closed: before the heading after it, if any.
        !done && /^## / && !/^### / && (want_closed ? have_closed : /^## Closed[[:space:]]*$/) { emit() }
        /^## Closed[[:space:]]*$/ { have_closed = 1 }
        { print; prev = $0 }
        END {
            if (done) exit
            if (want_closed && !have_closed) { if (prev != "") print ""; print "## Closed"; prev = "" }
            emit()
        }
    ' "$WATCHING"
}

listing_with_entry() {
    cat -- "$LISTING" && cat -- "$1" && echo
}

# live_without_empty_headings [1]: the live file without each `## ` heading,
# other than `## Index` and `## Open`, whose section holds nothing but blank
# lines, and without those blank lines; with 1, only those headings, one per
# line. Such a heading is what a migration leaves behind (a route heading
# from before decision 040), and a later entry appended under it is misfiled
# (behemoth-arsenal F-001). Any other line under it, prose included, keeps
# it: nothing but a heading and blank lines is ever dropped. Headings are read
# outside code fences (FENCE_AWK); a line it refuses, and all after it, count
# as content, so no heading at or after that line is dropped (one whose
# section ends above it still is). Needs need_lib first.
live_without_empty_headings() {
    awk -v list="${1:-0}" "$FENCE_AWK"'
        { l = $0; sub(/\r$/, "", l); f = fence(l) }
        cand && !f && l ~ /^[ \t]*$/ { buf = buf $0 "\n"; next }
        cand && !f && l ~ /^##? / { if (list) print head; cand = 0 }   # empty: dropped
        cand { if (!list) printf "%s", buf; cand = 0 }                 # content: kept
        !f && l ~ /^## / && l !~ /^## (Index|Open)[ \t]*$/ { cand = 1; head = l; buf = $0 "\n"; next }
        !list { print }
        END { if (cand && list) print head }
    ' "$LIVE"
}

# split_by_fence: "ID<TAB>LINE<TAB>KIND" for each entry of the live file that
# the entry readers could cut wrong, by the lib's fence reader and no model of
# our own (S3; two such models were tried here and each let a shape through).
# The entry readers take every `### Q-` line for an entry's start and every
# `## ` line for its end, whatever it sits in. KIND h: LINE is such a line
# that fence() says is inside a code fence (one left open included), and ID
# the entry it would start and the entry it would cut short. KIND o CODE:
# LINE is the first line fence() refuses (CODE as oddwhy takes it). It reads
# nothing after such a line, so where an entry that holds it, or starts after
# it, begins and ends cannot be told: ID is each of those. An entry wholly
# above that line, with no h line in it, is not printed. Needs need_lib first.
split_by_fence() {
    awk "$FENCE_AWK"'
        function hit(id, n, kind) { if (id != "") print id "\t" n "\t" kind }
        { l = $0; sub(/\r$/, "", l); was = odd; f = fence(l) }
        odd && !was { hit(cur, odd, "o " oddwhy) }
        l ~ /^### Q-[0-9]+ / {
            if (f && !odd) hit(cur, NR, "h")
            cur = l; sub(/^### /, "", cur); split(cur, p, " · "); cur = p[1]
            if (odd) hit(cur, odd, "o " oddwhy); else if (f) hit(cur, NR, "h")
            next
        }
        !odd && l ~ /^## / { if (f) hit(cur, NR, "h"); else cur = "" }
    ' "$LIVE"
}

cmd_migrate() {
    local moved=0 id route status home entry heads h cuts kind ents
    local -A cut=()
    require_files
    need_lib migrate "its FENCE_AWK finds the code fences" "stopped before reading either file"
    assert_write_targets
    assert_write_target "$LISTING" "${QUESTIONS_LIVE:-}"
    [[ ! -e "$LISTING" || -f "$LISTING" ]] || die "refusing to write: $LISTING is not a regular file"
    # Before the first write: an entry to move that the readers below could cut
    # wrong (split_by_fence) is refused, since half of it would move and the
    # heading drop would then take the first line left behind for an empty
    # heading. Both reads into a variable first, so one that fails stops the run.
    cuts="$(split_by_fence)" || die "migrate could not read $LIVE for fenced heading lines; nothing written"
    ents="$(parse_entries "$LIVE")" || die "migrate could not read the entries of $LIVE; nothing written"
    while IFS=$'\t' read -r id h kind; do [[ -z "$id" || -n "${cut[$id]-}" ]] || cut[$id]="$h $kind"; done <<<"$cuts"
    while IFS=$'\t' read -r id route _; do
        [[ -n "$id" && -n "$(route_home "$route")" && -n "${cut[$id]-}" ]] || continue
        h="${cut[$id]%% *}"; kind="${cut[$id]#* }"
        if [[ "$kind" == o\ * ]]; then
            die "migrate will not move $id: line $h of $LIVE $(oddwhy "${kind#o }"), and the fence reader reads nothing after such a line, so where $id starts or ends cannot be told; fix that line, or move $id by hand. Nothing written"
        fi
        die "migrate would split $id: line $h of $LIVE is a heading line inside a code fence, which the entry readers take for where an entry starts or ends; move $id by hand, or take that line out of the fence. Nothing written"
    done <<<"$ents"
    entry="$(mktemp)"; MIGRATE_TMP="$entry"
    trap 'rm -f -- "$MIGRATE_TMP"' EXIT
    while IFS=$'\t' read -r id route _ status _ _; do
        home="$(route_home "$route")"
        [[ -n "$home" ]] || continue
        entry_text "$id" > "$entry"
        # Resuming an interrupted run: the copy already landed, only the removal is left.
        if [[ -f "$WATCHING" && "$(extract_entry "$WATCHING" "$id")" == "$(cat -- "$entry")" ]] \
            || [[ -f "$LISTING" && "$(extract_entry "$LISTING" "$id")" == "$(cat -- "$entry")" ]]; then :
        elif [[ "$home" == "$WATCH_HOME" ]]; then
            [[ -e "$WATCHING" ]] || cmd_init > /dev/null
            replace_with "$WATCHING" watching_with_entry "$entry" "$([[ "$status" == ANSWERED ]] && echo 1 || echo 0)"
        else
            if [[ ! -e "$LISTING" ]]; then
                ( set -o noclobber
                  printf '# Agent work moved out of questions.md\n\n%s\n%s\n\n' \
                      "Written by \`$QS_CMD migrate\`. The roadmap's owner folds each entry into" \
                      'docs/roadmap.md (it keeps its Q-ID as a reference), then deletes this file.' > "$LISTING" ) \
                    || die "could not create $LISTING"
            fi
            replace_with "$LISTING" listing_with_entry "$entry"
        fi
        replace_with "$LIVE" live_without_entry "$id"
        moved=$((moved + 1))
        echo "  → moved $id ($route) to $([[ "$home" == "$WATCH_HOME" ]] && echo "$WATCHING" || echo "$LISTING")"
    done < <(parse_entries "$LIVE")

    # Every run, not only one that moved something, so a run interrupted
    # after its last move still drops the heading when re-run.
    heads="$(live_without_empty_headings 1)"
    if [[ -n "$heads" ]]; then
        replace_with "$LIVE" live_without_empty_headings
        while IFS= read -r h; do echo "  → removed the empty heading '$h' from $LIVE"; done <<<"$heads"
    fi

    cmd_index
    echo "  ✓ migrated $moved entr$([[ $moved -eq 1 ]] && echo y || echo ies)"
    if [[ -e "$LISTING" ]]; then
        echo "  ! agent work waits in $LISTING: fold it into docs/roadmap.md, then delete it"
    fi
    # What is left outside ## Open is the owner's: check refuses it (or warns),
    # and no subcommand moves it, so a run that ends in ✓ says so.
    while IFS=$'\t' read -r id kind h; do
        [[ "$kind" == h && ! "$h" =~ ^\#\#\ Open[[:space:]]*$ ]] || continue
        echo "  ! $id is not under ## Open (it sits $([[ -n "$h" ]] && echo "under '$h'" || echo 'above every ## heading')): move it there by hand; check names it until then"
    done < <(entry_sections "$LIVE")
}

# The live file's entries, then watching.md's not closed (ANSWERED) ones: the
# dev cycle's digest lists the watches from here. Only an explicit ANSWERED
# is left out, so a malformed status (a typo, a CR, no Needs line) still
# lists, and `check` names it. A watching path that exists but is not a
# regular file (or a link to one) is refused; a link to a file is followed,
# as for the live file (the digest refuses links before it calls this).
cmd_open() {
    require_files
    if [[ ( -e "$WATCHING" || -L "$WATCHING" ) && ! -f "$WATCHING" ]]; then
        die "not a regular file: $WATCHING"
    fi
    { parse_entries "$LIVE"; parse_entries "$WATCHING" | awk -F'\t' '{ s = $4; sub(/\r$/, "", s) } s != "ANSWERED"'; } \
        | route_rank | sort -t$'\t' -k1,1 -k2,2 | cut -f2- \
        | while IFS=$'\t' read -r id route _ _ slug _; do
            # 16 fits the longest route, `you: walkthrough`; dev-cycle.sh
            # splits this output on runs of two or more spaces.
            printf '%s  %-16s  %s\n' "$id" "$route" "$slug"
        done
}

# The text above `## Index`: how to answer, and the route table, written from
# ROUTES/ROUTE_HOME so the table and `check` cannot disagree. The live file's
# table lists the owner routes and names where the others live; the watching
# file's lists the routes whose home it is.
# shellcheck disable=SC2016  # literal backticks: markdown code spans, not commands
live_preamble() {
    local i away=""
    printf '%s\n' \
        'Questions for you, raised during autonomous work.' '' \
        '**To answer:** write `Q-NNN: <your answer>` anywhere (a reply, a file, a commit).' \
        'The ID is the whole handle. Answered entries move to `questions-archive.md`.' '' \
        '**Needs** is the route: who or what discharges the entry.' '' \
        '| Route | Meaning |' '|---|---|'
    for i in "${!ROUTES[@]}"; do
        if [[ -z "${ROUTE_HOME[i]}" ]]; then
            printf '| `%s` | %s |\n' "${ROUTES[i]}" "${ROUTE_MEANING[i]}"
        else
            away="$away${away:+, }\`${ROUTES[i]}\` (${ROUTE_HOME[i]})"
        fi
    done
    printf '\nNot in this file: %s. `check` refuses them here; `migrate` moves them out.\n' "$away"
    printf '\n%s\n%s\n\n' "Maintained by \`$QS_CMD\` (\`check\` · \`index\` · \`archive\` · \`migrate\` · \`next-id\` · \`open\`)." \
        'The index below is generated: edit entries, not the table.'
}

# shellcheck disable=SC2016  # literal backticks: markdown code spans, not commands
watching_preamble() {
    local i
    printf '%s\n' \
        'Watches the agents own and close: conditions and events being waited on, moved' \
        'out of `questions.md` (decision 040). Same entry grammar; a closed watch gets' \
        'Status ANSWERED and moves under `## Closed`.' '' \
        '| Route | Meaning |' '|---|---|'
    for i in "${!ROUTES[@]}"; do
        [[ "${ROUTE_HOME[i]}" == "$WATCH_HOME" ]] && printf '| `%s` | %s |\n' "${ROUTES[i]}" "${ROUTE_MEANING[i]}"
    done
    printf '\n%s\n\n' "Maintained by \`$QS_CMD\` (\`check\` · \`index\` · \`migrate\`); the index below is generated."
}

# Create whichever of the three files is missing, with the index markers the
# other commands need, so a project that has never had a questions doc can
# start one without copying this repo's. Never touches a file that exists.
cmd_init() {
    local file title section override
    # Before mkdir -p too: a symlinked docs/ would otherwise make mkdir create
    # directories at the link's target.
    assert_write_targets
    for file in "$LIVE" "$ARCHIVE" "$WATCHING"; do
        [[ -e "$file" ]] && { echo "  = exists: $file"; continue; }
        case "$file" in
            "$LIVE")    title="Running questions"; section="Open"; override="${QUESTIONS_LIVE:-}" ;;
            "$ARCHIVE") title="Running questions — archive"; section="Answered"; override="${QUESTIONS_ARCHIVE:-}" ;;
            *)          title="Watching"; section=$'Open\n\n## Closed'; override="$WATCHING_OVERRIDE" ;;
        esac
        mkdir -p "$(dirname "$file")"
        # Re-check now the directory exists, then create with noclobber, whose
        # O_EXCL open fails rather than following anything that appeared at the
        # path in between.
        assert_write_target "$file" "$override"
        # shellcheck disable=SC2094  # the preambles read no file; only the arrays
        ( set -o noclobber
          { printf '# %s\n\n' "$title"
            [[ "$file" == "$LIVE" ]] && live_preamble
            [[ "$file" == "$WATCHING" ]] && watching_preamble
            printf '## Index\n\n%s\n%s\n\n## %s\n' "$INDEX_START" "$INDEX_END" "$section"
          } > "$file" ) \
            || die "could not create $file"
        echo "  + created: $file"
    done
}

# --- counts: the weekly digest's ask counter (skills/dev-cycle, weekly digest) ---
# The answer date is the first commit that adds an entry's heading to the
# archive (one `git log -p` pass), and that commit is the answer's sitting.
# Whether the owner took the first option is read by the dev cycle's own answer
# rule, ANSWER_AWK in lib/dev-cycle-read.sh, sourced rather than restated (repo
# S3): its "keep" is [1]; [2], [3] are other options; anything it cannot read
# (free text, withdrawn, and [4] or higher, which it does not model) is
# counted as not first and listed by ID. Entries and routes come from
# parse_entries and ROUTES. Nothing is dropped silently: an answered entry
# with no archive commit is listed as undated, and a file it cannot read, a
# \037 byte (its field separator) in an entry's heading, Needs line or
# summary, a duplicate ID, a missing slug or a Needs line with a route
# outside ROUTES, an Opened that is not a date or a Status other than OPEN or
# ANSWERED stops the count, by ID (`check` names the other problems). An
# answer date before the entry's Opened is not one of them: the entry counts,
# its wait does not, and it is named on stderr and on the "No wait" line.

# archive_dates: "ID<TAB>date<TAB>commit" per heading ever added to the
# archive: its earliest author date (in the author's own offset, the
# archiving commit's local date), the older commit on a tie (git log lists
# newest first). An entry's Opened is usually its opening commit's local date,
# but the cycle has written some from its UTC iteration stamp instead (Q-416),
# so the two can disagree by a day (cmd_counts names such an entry rather than
# counting a negative wait). A merge is diffed against its first parent: a
# heading added while resolving a conflict exists only there. Hardened with
# the lib's HARDEN.
# Exits non-zero when git cannot read the archive's history.
archive_dates() {
    local log h; local -a cfg=()
    for h in "${HARDEN[@]}"; do cfg+=(-c "$h"); done
    log="$(git -C "$(dirname -- "$ARCHIVE")" "${cfg[@]}" log --no-color --text \
        --no-ext-diff --no-textconv --diff-merges=first-parent --format='@%H %as' -U0 -p -- "./$(basename -- "$ARCHIVE")")" || return 1
    # Spelled out: mawk has no {n} interval.
    awk '
        /^@[0-9a-f]+ [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]$/ { c = substr($1, 2); d = $2; next }
        /^\+### Q-[0-9]+ / { id = $2; if (!(id in bd) || d <= bd[id]) { bd[id] = d; bc[id] = c } }
        END { for (id in bd) printf "%s\t%s\t%s\n", id, bd[id], bc[id] }
    ' <<<"$log"
}

# ask_class ROUTE SLUG: the counter's row for an owner route, else nothing.
ask_class() {
    [[ -n "$(route_home "$1")" ]] && return 0
    if [[ "$1" != "${ROUTES[0]}" ]]; then printf '%s' "${1#you: }"
    elif [[ "$2" == merge-* ]]; then printf merge
    elif [[ "$2" == stopped-* || "$2" == blocked-* ]]; then printf re-dispatch
    elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'
    else printf 'real choice'; fi
}

days_between() { echo $(( ( $(date -u -d "$2" +%s) - $(date -u -d "$1" +%s) ) / 86400 )); }

# median_max "N N ...": "median<TAB>max" of the waits, or "-<TAB>-" for none.
median_max() {
    tr ' ' '\n' <<<"$1" | awk 'NF' | sort -n | awk '
        { v[NR] = $1 }
        END {
            if (!NR) { print "-\t-"; exit }
            m = (NR % 2) ? v[(NR + 1) / 2] : (v[NR / 2] + v[NR / 2 + 1]) / 2
            printf "%s\t%s\n", m, v[NR]
        }'
}

cmd_counts() {
    local since="" until="" file id route opened status slug class date commit r i
    while (( $# )); do
        case "$1" in
            --since) since="${2:-}"; shift 2 || die "--since needs a date" ;;
            --until) until="${2:-}"; shift 2 || die "--until needs a date" ;;
            *) die "counts: unknown argument '$1' (usage: counts --since YYYY-MM-DD [--until YYYY-MM-DD])" ;;
        esac
    done
    for date in "$since" "${until:-$since}"; do
        if [[ ! "$date" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || ! date -u -d "$date" +%s >/dev/null 2>&1; then
            die "counts needs --since YYYY-MM-DD (and an optional --until YYYY-MM-DD), got '$date'"
        fi
    done
    require_files
    need_lib counts "its ANSWER_AWK reads the answers" "nothing counted"

    local -A dated=() sha=() opn=() ans=() first=() waits=() sittings=() days=()
    local undated="" unread="" other="" nowait="" history
    # Into a variable first: a die inside < <(...) would end only that subshell.
    history="$(archive_dates)" || die "cannot read the git history of $ARCHIVE; nothing counted"
    while IFS=$'\t' read -r id date commit; do
        [[ -n "$id" ]] && { dated[$id]="$date"; sha[$id]="$commit"; }
    done <<<"$history"

    local -A seen=(); local entries wait
    for file in "$LIVE" "$ARCHIVE"; do
        # Into a variable too: a failed read must stop the count, not empty it.
        if [[ ! -r "$file" ]] || ! entries="$(parse_entries "$file")"; then die "cannot read $file; nothing counted"; fi
        # A tab is IFS whitespace, so read would collapse an empty field (a
        # missing slug) and shift the summary into it; the unit separator
        # (\037) is not whitespace, so an empty field keeps its place. A \037
        # already in a parsed field would shift the fields after it unseen, so
        # any \037 in the rows stops the count, named by the entry's ID (one
        # in the summary too, though it shifts nothing). Not covered, as on
        # main: a tab inside a field still splits it, and a tab in Status
        # passes `check` too. The substitution is cheap only under the
        # LC_ALL=C set above.
        if [[ "$entries" == *$'\037'* ]]; then
            r="${entries%%$'\037'*}"; r="${r##*$'\n'}"
            die "${r%%$'\t'*}: a \\037 byte, counts' field separator, in its heading, Needs line or summary in $file; nothing counted"
        fi
        entries="${entries//$'\t'/$'\037'}"
        while IFS=$'\037' read -r id route opened status slug _; do
            [[ -n "$id" ]] || continue
            if [[ ! "$id" =~ ^Q-[0-9]+$ || ! "$route" =~ ^($VALID_ROUTES)$ || ! "$status" =~ ^(OPEN|ANSWERED)$ \
                  || ! "$opened" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || ! date -u -d "$opened" >/dev/null 2>&1; then
                die "$id: malformed Needs line (route '$route', Opened '$opened', Status '$status'); nothing counted — run: $QS_CMD check"
            fi
            [[ -n "$slug" ]] || die "$id: no slug in its heading; nothing counted — run: $QS_CMD check"
            [[ -z "${seen[$id]:-}" ]] || die "$id: duplicate id; nothing counted — run: $QS_CMD check"
            seen[$id]=1
            class="$(ask_class "$route" "$slug")"
            if [[ -n "$class" && ! "$opened" < "$since" && ( -z "$until" || ! "$opened" > "$until" ) ]]; then
                opn[$class]=$(( ${opn[$class]:-0} + 1 ))
            fi
            [[ "$status" == ANSWERED ]] || continue
            date="${dated[$id]:-}"
            if [[ "$file" == "$LIVE" || -z "$date" ]]; then undated="$undated $id"; continue; fi
            [[ "$date" < "$since" || ( -n "$until" && "$date" > "$until" ) ]] && continue
            if [[ -z "$class" ]]; then other="$other $id"; continue; fi
            ans[$class]=$(( ${ans[$class]:-0} + 1 ))
            wait="$(days_between "$opened" "$date")"
            # An Opened written as the UTC date while the author's local date
            # (which %as gives for the answer) was still the day before can sit
            # a day past the answer date (Q-416): count the entry, not its
            # wait, and name it.
            if (( wait >= 0 )); then
                waits[$class]="${waits[$class]:-} $wait"
            else
                nowait="$nowait $id"
                echo "  ⚠ questions.sh: $id: answered $date, before its Opened $opened; counted, but its wait is not" >&2
            fi
            [[ "$route" == "${ROUTES[0]}" ]] || continue
            sittings[${sha[$id]}]=1; days[$date]=1
            r="$(awk -v id="$id" "$FENCE_AWK$ANSWER_AWK" "$ARCHIVE")" || r=""
            r="${r%%$'\n'*}"  # its second line is the heading
            case "$r" in
                keep) first[$class]=$(( ${first[$class]:-0} + 1 )) ;;
                drop|done) ;;
                unrecognized) unread="$unread $id" ;;
                *) die "$(basename -- "$ARCHIVE") cannot be read for $id's answer (${r:-no entry}); nothing counted" ;;
            esac
        done <<<"$entries"
    done

    printf 'Ask counter, %s to %s (answer date: the first commit adding the entry to %s, author date)\n\n' \
        "$since" "${until:-now}" "$(basename -- "$ARCHIVE")"
    echo "| Class | Opened | Answered | First option | Median wait (days) | Max wait (days) |"
    echo "|---|---|---|---|---|---|"
    local -a classes=(merge re-dispatch 'build go' 'real choice')
    local judged=${#classes[@]}  # the judgment rows, which have a first option
    for i in "${!ROUTES[@]}"; do
        (( i > 0 )) && [[ -z "${ROUTE_HOME[i]}" ]] && classes+=("${ROUTES[i]#you: }")
    done
    for i in "${!classes[@]}"; do
        class="${classes[i]}"
        r="$(median_max "${waits[$class]:-}")"
        printf '| %s | %s | %s | %s | %s | %s |\n' "$class" "${opn[$class]:-0}" "${ans[$class]:-0}" \
            "$( (( i < judged )) && echo "${first[$class]:-0}" || echo n/a)" \
            "${r%%$'\t'*}" "${r#*$'\t'}"
    done
    printf '\nSittings: %s (distinct commits recording a judgment answer); distinct answer dates: %s\n' \
        "${#sittings[@]}" "${#days[@]}"
    printf 'Not read as an option (counted as not first option):%s\n' "${unread:- none}"
    printf 'Undated (answered, but no commit adds it to the archive):%s\n' "${undated:- none}"
    printf 'Not counted (answered in the window, not an owner route):%s\n' "${other:- none}"
    printf 'No wait (answered before its Opened; counted, but not in the median or max wait):%s\n' "${nowait:- none}"
}

case "${1:-}" in
    counts)  shift; cmd_counts "$@" ;;
    init)    cmd_init ;;
    check)   cmd_check ;;
    index)   cmd_index ;;
    archive) cmd_archive ;;
    migrate) cmd_migrate ;;
    next-id) cmd_next_id ;;
    open)    cmd_open ;;
    *)
        sed -n '/^# Usage:/,/^$/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
        exit 1
        ;;
esac
