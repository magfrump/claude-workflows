# cc-exit-scan.sh — cc-isolated's session-exit scan (Q-069 [3], Q-076), sourced by
# cc-isolated.sh from the directory it is installed in; not run on its own. It
# defines functions and constants only. It ships with the launcher: install.sh's
# PAYLOAD installs it; it is a host tool (decision log row 71), so the bless hashes
# it into host-tools.sha256, not the boundary manifest, and cc-isolated.sh checks it
# against that file before sourcing it.
# shellcheck shell=bash

# gitdir_valid, gitdir_head_kind, looks_like_gitdir: plain file tests, next to this
# file (readlink -f: cc-isolated on PATH is a symlink to the installed copy).
# shellcheck source=cc-gitdir.sh
source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"

# logical_workspace <start> <ws>: the checkout <ws> (physical, as git reports it)
# by the path you reached it on — <start> (or $PWD) with symlinks unresolved, up
# to the toplevel — or nothing when that route is not recoverable. Host git
# matches your includeIf "gitdir:" patterns against this form as well as the
# physical one, so the exit scan has to (the scan's _snap_cond).
logical_workspace() {
  local start="${1:-$PWD}" ws="$2" lstart pstart rel
  lstart="$(cd "$start" 2>/dev/null && pwd -L)" || return 0
  pstart="$(cd "$start" 2>/dev/null && pwd -P)" || return 0
  case "$pstart" in
    "$ws")   rel="" ;;
    "$ws"/*) rel="${pstart#"$ws"}" ;;
    *) return 0 ;;
  esac
  case "$lstart" in *"$rel") printf '%s' "${lstart%"$rel"}" ;; esac
}

# --- Exit scan: a tripwire for .git changes the container made -------------------
#
# WHY (Q-069 [3], Q-076). The container writes the checkout's .git through the bind
# mount. A plain host `git push` or `git status` then runs whatever hooks,
# core.fsmonitor, filter drivers, remote receive-pack commands or included config
# the session planted — as you, with your keys. The way to push is cc-push
# (cc-push.sh, next to this file): it fetches into a separate host-only clone and
# pushes from there, and runs no git command in the checkout (its fetch has git
# start upload-pack there, which reads refs, objects and config and runs nothing
# from them). This scan is a TRIPWIRE:
# main() snapshots what host git reads to decide what to run, before the session,
# and compares after claude exits; anything added, removed or changed is named, and
# the launcher exits 3 instead of 0. It catches the common plants. It cannot be
# complete (see LIMITS): a clean scan is not permission to run git in the checkout.
#
# WHAT IS SNAPSHOTTED. Content hashes (and modes, and symlink targets), not a list
# of dangerous keys: git grows exec-capable settings faster than any list. Recorded,
# for every git dir reached (the checkout's git dir and common dir; every git dir
# nested in one at modules/** or worktrees/*, found by its HEAD; every embedded
# `.git` in the working tree; every common dir a `commondir` file names; every
# local-path remote), by its fixed layout, never by a file name found anywhere:
#   config, config.worktree, commondir, info/attributes, the hooks dir and every
#   entry in it except *.sample, the legacy remotes/* and branches/* files, the
#   in-progress rebase-merge/, rebase-apply/ and sequencer/ state (a todo `exec`
#   line runs on `git rebase --continue`), and every symlink.
# Plus what those configs name: every core.hooksPath dir, include.path /
# includeIf.*.path target and core.attributesFile, and every remote that is a
# local path inside the checkout (remote.*.url/pushurl, remote.pushDefault,
# branch.*.remote/pushRemote naming a path, url.<base>.insteadOf bases, legacy
# remotes files; a relative path resolved in the working tree of the repo whose
# config names it), walked as a git dir: a push to it runs its hooks. A relative
# core.hooksPath in repo config, set directly or through an include, is walked in
# each working tree that uses that config, every linked worktree and `.git` entry
# in the checkout included, and in every git dir walked (receive hooks run
# there); a relative remote URL, remote name or legacy URL in repo config is
# walked as resolved in each such working tree too (_snap_entry_hooks). Every remote
# URL met, local or not (not the insteadOf bases), and your own remote URLs, is
# also rewritten by every url.<base>.insteadOf / pushInsteadOf rule whose value prefixes it (in any
# config read here, yours included; git takes only the longest, the scan walks
# them all), and the result walked the same way. And your own
# global/system config, read with its includes evaluated for each git dir
# (includeIf gitdir:/gitdir/i: matched here against the physical git dir and the
# one under the path you launched on, symlinks kept, as git matches both;
# onbranch:/hasconfig: taken as matching): a relative core.hooksPath or
# core.attributesFile there resolves in each working tree, the top level and every
# embedded repo. Only those three kinds of entry, your insteadOf rules and your
# remote URLs are followed in your own config; its entries are not recorded (the
# container cannot write it).
# Also whether git would accept the git dir at all (gitdir_valid, and HEAD's kind)
# and whether the checkout root looks like a git dir (looks_like_gitdir): when .git
# is not valid, git's discovery falls back to the root (cc-gitdir.sh). An invalid
# git dir at exit is a finding even if it was invalid at launch.
# Any change to one of these is a finding, even an inert one such as user.name. The
# key list below only labels report lines.
#
# STANDARD WORKTREES (Q-094 [1]). When every difference is a linked worktree
# added or removed in git's own layout (agent worktrees outlive sessions), the
# scan prints one `note:` and returns 0 (scan_std_worktrees has the rule). In a
# linked worktree git takes config, hooks and info/attributes from the common
# dir, never the private one (tested on git 2.39.5; the one exception,
# config.worktree under extensions.worktreeConfig, refuses the note). A relative
# core.hooksPath, core.attributesFile or local remote (a remote of "." excepted,
# but not an insteadOf base of "." or "", nor a remote any insteadOf rule
# rewrites to a relative path) in repo config (the checkout's or an embedded
# repo's), or a relative remote URL in your own config, would
# resolve in the new worktree's own tree, unscanned: those leave W records, and
# any W record refuses the note. (Your own config's relative hooksPath is walked
# in each new worktree, including one whose .git names the container path, as
# `git worktree repair` would point it here; its records refuse the note too.)
#
# FAIL CLOSED. A directory that cannot be listed, a file that cannot be read, a
# config git cannot parse, a file too large to hash (over 64 MiB, or past 1 GiB
# in all: _snap_size_ok), or an insteadOf pass too long or too large
# (_snap_key, _snap_pairs_ok, _snap_match) makes the snapshot fail: at launch the launcher refuses
# to start, at exit it returns 4. Git needs only search permission to run a hook,
# so an unlistable hooks dir must never read as "empty". A Ctrl-C during the exit
# scan also exits 4, saying the scan did not finish.
#
# THE SCAN RUNS NOTHING FROM THE REPO. The git dir is located by plain file reads
# (a `.git` file's `gitdir:` line, a `commondir`), never `git rev-parse` in the
# checkout. Config is read with `git config --file <f> --no-includes` from cwd /,
# so no repo is discovered and git follows no include (the scan reads each target
# itself). The rest is host tools reading files: find, stat, readlink, realpath,
# sha256sum, cat, tr, sort, awk, sed, grep, cut, mktemp, dirname and rm; find never follows
# symlinks (-P), and a symlink's target is hashed only when it is a regular file.
# Nothing refreshes an index, which is what starts fsmonitor and clean filters.
# (The launcher's own resolve_workspace runs `git rev-parse --show-toplevel` in the
# checkout before the baseline; that runs no hook or fsmonitor.)
#
# EVERY CONTAINER-CHOSEN STRING (names, values, error text) is reduced to printable
# ASCII, newlines included, before it reaches the terminal: paths and values in
# report lines are %q-quoted or have line breaks replaced, every error reason is
# written by _snap_fail as one line of printable ASCII, and whole messages go
# through scan_vis. The error text of read, readlink, stat and cd is dropped (the
# reason names the path itself); find's and git config's own error text is kept
# inside the reason, reduced to that one printable line.
#
# EVERY `read` RUNS UNDER LC_ALL=C: in a UTF-8 locale it swallows a NUL or newline
# after an incomplete multibyte character, hiding the next entry from the scan.
#
# LIMITS: what a clean scan does not rule out is listed once, in
# guides/cc-isolated-usage.md, "Known routes it does not see" — update it there
# when a change here opens or closes a route. The short form: no finding does not
# mean safe, and never means host git may run in the checkout.
GIT_EXIT_SCAN_KEYS_RE='^(filter\.|core\.fsmonitor|include|hook\.|core\.hookspath|core\.sshcommand|core\.askpass|core\.pager|core\.editor|core\.gitproxy|core\.attributesfile|core\.worktree|sequence\.editor|pager\.|credential|diff\.|difftool\.|merge\.|mergetool\.|interactive\.|gpg\.|alias\.|submodule\.|protocol\.|remote\.|branch\..*\.(remote|pushremote)$|url\.|uploadpack\.|receive\.|sendemail\.|ssh\.|http\.|gc\.|web\.|browser\.|man\.|instaweb\.)'

# scan_git_dirs <ws>: print the git dir, then the common dir, of <ws>, from plain
# file reads. Returns 1 when either cannot be found.
scan_git_dirs() {
  local ws="$1" g line common
  g="$ws/.git"
  if [ -f "$g" ]; then
    # A linked worktree or submodule: `.git` is a file holding `gitdir: <path>`.
    line="$(_snap_first_line "$g")" || return 1
    case "$line" in
      "gitdir: "*) g="${line#gitdir: }" ;;
      *) return 1 ;;
    esac
    case "$g" in /*) ;; *) g="$ws/$g" ;; esac
  fi
  [ -d "$g" ] || return 1
  common="$g"
  if [ -f "$g/commondir" ]; then
    line="$(_snap_first_line "$g/commondir")" || return 1
    case "$line" in /*) common="$line" ;; *) common="$g/$line" ;; esac
  fi
  # Normalise (a worktree's commondir is usually "../.."): a plain cd, no git.
  g="$(cd "$g" 2>/dev/null && pwd -P)" || return 1
  common="$(cd "$common" 2>/dev/null && pwd -P)" || return 1
  printf '%s\n%s\n' "$g" "$common"
}

# The _snap_* helpers below run inside git_exec_snapshot and share its locals
# (bash dynamic scoping): _snap (the records), _snap_seen (walked dirs and the
# URL and rewrite keys, by context: _snap_once), _snap_ws, _snap_gd,
# _snap_common, _snap_tmp, _snap_tagon and _snap_tag (tag mode and the current
# context), _snap_names/_snap_rnames/_snap_ntags (remote names), and the
# insteadOf pass's queues (_snap_urls/_snap_ubases/_snap_utags, _snap_rbases/
# _snap_rpfx, _snap_hit_t/_snap_hit_b/_snap_hit_g, _snap_rwseen (rule keys),
# _snap_k, the _snap_rwn/_snap_rwt counters), and the per-config caches (_snap_rhc/_snap_rhv/_snap_rrv,
# _snap_lgc/_snap_lgv). Each returns 1 after printing a reason on stderr when something cannot be read.
# (_snap_hash_str, _snap_file_is and _snap_unq, further down, are silent helpers
# of scan_std_worktrees, which declares the _snap_bytes _snap_file_is needs.)
# Records are tab-separated:
#   F <kind> <path %q> <attrs>     a file, dir or link host git reads
#   C <config %q> <key> <value>    one config entry (labels the report only)
#   W <kind> <config or path %q>   a path git resolves in the working tree it runs
#                                  in (read by scan_std_worktrees; never reported,
#                                  and it changes only with a C or F record)
# Tag mode (git_exec_snapshot's third argument "tags"; the dev-cycle digest's
# section 7c, scripts/lib/git-exec-state.sh, is its one user, and the launcher
# never sets it):
# every record ends with one more field, its context: "-", or the private git dir
# (%q) of the linked worktree (a dir directly under a worktrees/ dir) whose walk
# reached it. A C record also gets, before that, its entry's position in its file,
# so order and repeats can be compared. What the main context reached is never
# walked again in a worktree's (_snap_once); a worktree's context covers the
# nested walk of its private dir and the embedded-repo pass for a .git naming it,
# with the remotes they queue; every URL, name and rewrite-hit queue carries its
# entry's context (one that did not would put a worktree's records in another
# context); a rewrite rule has none, and a URL it rewrites keeps its own. A resource
# only worktree contexts reach is walked once per context. Off, the records are
# as before. One order changed in both modes: the embedded-repo pass reads a
# .git's target (tag mode needs it for the context) before it records the .git,
# so where both would fail (a .git file too large to read) the fault named is
# the target read's; the return is the same.
# Section 7c keeps these lines, filtered, in each repo's baseline file and
# compares them as text: a change to a record's text shows there as "changed"
# in every repo at the next release, and a new record type as NOT checked
# (GES_PERL in scripts/lib/git-exec-state.sh).

# _snap_add <record>: append one record, with its context in tag mode.
_snap_add() {
  if [ -n "$_snap_tagon" ]; then _snap+="$1"$'\t'"$_snap_tag"$'\n'; else _snap+="$1"$'\n'; fi
}

# _snap_once <key>: 0, marking <key> as walked in this context, when neither the
# main context nor this one walked it yet; else 1.
_snap_once() {
  [ -z "${_snap_seen["-|$1"]:-}" ] && [ -z "${_snap_seen["$_snap_tag|$1"]:-}" ] || return 1
  _snap_seen["$_snap_tag|$1"]=1
}

# _snap_fail <printf format> <args...>: the reason on stderr, every byte outside
# printable ASCII (line breaks included) shown as '?'; returns 1.
_snap_fail() {
  local m
  # shellcheck disable=SC2059  # the format is always one of ours
  m="$(printf "$@")"
  printf '%s' "$m" | LC_ALL=C tr -c '[:print:]' '?' >&2
  echo >&2
  return 1
}

# _snap_hash <file>: the first 16 hex of its sha256. Reads, never runs.
_snap_hash() {
  local h
  if [ ! -r "$1" ] || ! h="$(sha256sum < "$1" 2>/dev/null)"; then
    _snap_fail 'cannot read %s' "$1"
    return 1
  fi
  printf '%s' "${h:0:16}"
}

# _snap_size_ok <file>: refuse to hash a file above GIT_EXIT_SCAN_MAX_FILE_BYTES,
# or once GIT_EXIT_SCAN_MAX_TOTAL_BYTES have been hashed in this snapshot: a
# session can plant a huge (or sparse, apparently huge) hook to stall the scan for
# hours, and a stalled scan gets killed, which is no scan. Too large reads as
# unreadable (fail closed, exit 4): treat the checkout as unsafe. The size is
# stat's apparent size (a sparse file counts in full); -L: a link's target.
GIT_EXIT_SCAN_MAX_FILE_BYTES=$((64 * 1024 * 1024))
GIT_EXIT_SCAN_MAX_TOTAL_BYTES=$((1024 * 1024 * 1024))
_snap_size_ok() {
  local s
  s="$(stat -L -c %s -- "$1" 2>/dev/null)" || { _snap_fail 'cannot stat %s' "$1"; return 1; }
  if [ "$s" -gt "$GIT_EXIT_SCAN_MAX_FILE_BYTES" ]; then
    _snap_fail '%s is too large to hash (%s bytes, over %s): treat the checkout as unsafe' \
      "$1" "$s" "$GIT_EXIT_SCAN_MAX_FILE_BYTES"
    return 1
  fi
  _snap_bytes=$((_snap_bytes + s))
  if [ "$_snap_bytes" -gt "$GIT_EXIT_SCAN_MAX_TOTAL_BYTES" ]; then
    _snap_fail 'more than %s bytes to hash (at %s): too much to hash, treat the checkout as unsafe' \
      "$GIT_EXIT_SCAN_MAX_TOTAL_BYTES" "$1"
    return 1
  fi
}

# _snap_first_line <file>: its first line (a `.git` file's `gitdir:` line, a
# commondir), after the per-file size cap: a line-less multi-GiB file would
# otherwise be read whole into memory. Too large (or unstat-able) fails closed,
# like _snap_size_ok; not counted toward the hashing total. Read errors are
# dropped: their text would name a container-chosen path raw.
_snap_first_line() {
  local s line=""
  s="$(stat -L -c %s -- "$1" 2>/dev/null)" || { _snap_fail 'cannot stat %s' "$1"; return 1; }
  if [ "$s" -gt "$GIT_EXIT_SCAN_MAX_FILE_BYTES" ]; then
    _snap_fail '%s is too large to read (%s bytes, over %s): treat the checkout as unsafe' \
      "$1" "$s" "$GIT_EXIT_SCAN_MAX_FILE_BYTES"
    return 1
  fi
  { LC_ALL=C IFS= read -r line < "$1"; } 2>/dev/null || true
  printf '%s' "$line"
}

# _snap_file <kind> <path>: record <path> without following it. A symlink is
# recorded with its target string, plus the target's hash when that is a regular
# file; when it resolves to a directory, _snap_linkdir is set to it so the caller
# can decide whether to walk it. A missing path is recorded as missing, so
# creating it later is a change.
_snap_file() {
  local kind="$1" p="$2" attrs h t m
  _snap_linkdir=""
  # Tool errors are dropped (2>/dev/null) and replaced by _snap_fail: their text
  # would name the container-chosen path with its line breaks.
  if [ -L "$p" ]; then
    t="$(readlink -- "$p" 2>/dev/null)" || { _snap_fail 'cannot read link %s' "$p"; return 1; }
    attrs="link -> $(printf '%q' "$t")"
    if [ -f "$p" ]; then
      _snap_size_ok "$p" || return 1
      h="$(_snap_hash "$p")" || return 1
      attrs+=" file $h"
    elif [ -d "$p" ]; then
      _snap_linkdir="$(cd "$p" 2>/dev/null && pwd -P)" \
        || { _snap_fail 'cannot enter %s' "$p"; return 1; }
      attrs+=" dir"
    elif [ -e "$p" ]; then
      attrs+=" other"
    else
      attrs+=" dangling"
    fi
  elif [ -f "$p" ]; then
    _snap_size_ok "$p" || return 1
    h="$(_snap_hash "$p")" || return 1
    m="$(stat -c %a -- "$p" 2>/dev/null)" || { _snap_fail 'cannot stat %s' "$p"; return 1; }
    attrs="file $m $h"
  elif [ -d "$p" ]; then
    m="$(stat -c %a -- "$p" 2>/dev/null)" || { _snap_fail 'cannot stat %s' "$p"; return 1; }
    attrs="dir $m"
  elif [ -e "$p" ]; then
    m="$(stat -c '%F %a' -- "$p" 2>/dev/null)" || { _snap_fail 'cannot stat %s' "$p"; return 1; }
    attrs="other $m"   # fifo, socket, device
  else
    attrs="missing"
  fi
  _snap_add "F"$'\t'"$kind"$'\t'"$(printf '%q' "$p")"$'\t'"$attrs"
}

# _snap_opt <kind> <path>: _snap_file, but only for a path that exists (so one
# created later reads as "+ new").
_snap_opt() {
  _snap_linkdir=""
  if [ -e "$2" ] || [ -L "$2" ]; then _snap_file "$1" "$2"; fi
}

# _snap_find <out> <find args...>: run find into <out> (NUL-separated). A find
# that cannot list a directory fails the snapshot: unlistable is not empty.
_snap_find() {
  local out="$1"; shift
  if ! find -P "$@" -print0 > "$out" 2> "$out.err"; then
    _snap_fail 'cannot list everything under %s: %s' "$1" "$(cat "$out.err")"
    return 1
  fi
}

# _snap_path <value> <base>: a config path value as git resolves it.
_snap_path() {
  # shellcheck disable=SC2088  # matching a literal "~/" in the config value
  case "$1" in
    "~/"*) printf '%s' "$HOME/${1#"~/"}" ;;
    /*)    printf '%s' "$1" ;;
    *)     printf '%s' "$2/$1" ;;
  esac
}

# _snap_wrel <kind> <where> <value>: a W record when <value> is a relative path,
# which git resolves in the working tree it runs in: in a linked worktree added
# later, that is a tree the scan never walked (scan_std_worktrees then warns).
_snap_wrel() {
  # shellcheck disable=SC2088  # matching a literal "~/" in the value
  case "$3" in ""|/*|"~/"*) return 0 ;; esac
  _snap_add "W"$'\t'"$1"$'\t'"$(printf '%q' "$2")"
}

# _snap_inside_ws <path>: whether <path> (existing or not) resolves inside the
# checkout — the only tree the container can write.
_snap_inside_ws() {
  local r
  r="$(realpath -m -- "$1" 2>/dev/null)" || return 1
  case "$r/" in "$_snap_ws"/*) return 0 ;; esac
  return 1
}

# _snap_hooks <dir>: a hooks dir and every entry git could run from it.
_snap_hooks() {
  local d="$1" real list f
  _snap_file hooksdir "$d" || return 1
  [ -z "$_snap_linkdir" ] || d="$_snap_linkdir"
  [ -d "$d" ] || return 0   # recorded as missing: creating it is a change
  real="$(cd "$d" 2>/dev/null && pwd -P)" || { _snap_fail 'cannot enter %s' "$d"; return 1; }
  _snap_once "h:$real" || return 0
  list="$_snap_tmp/h.${#_snap_seen[@]}"
  _snap_find "$list" "$real" -mindepth 1 -maxdepth 1 ! -name '*.sample' || return 1
  while LC_ALL=C IFS= read -r -d '' f; do
    _snap_file hook "$f" || return 1
  done < "$list"
}

# _snap_worktree_of <config file>: the working tree a relative core.hooksPath in
# that config is resolved against.
_snap_worktree_of() {
  local gd v
  gd="$(cd "$(dirname -- "$1")" 2>/dev/null && pwd -P)" || gd="$(dirname -- "$1")"
  if [ "$gd" = "$_snap_gd" ] || [ "$gd" = "$_snap_common" ]; then
    printf '%s' "$_snap_ws"
  elif [ -f "$1" ] && v="$(cd / && git --no-pager config --file "$1" --no-includes --get core.worktree 2>/dev/null)"; then
    _snap_path "$v" "$gd"
  elif [ "${gd##*/}" = .git ]; then
    printf '%s' "${gd%/*}"
  else
    printf '%s' "$gd"
  fi
}

# _snap_remote <url> [<working tree>]: a remote that is a local path inside the
# checkout is a git dir whose hooks and receive-pack a host push runs. Git's rule
# (transport.c, url_is_local_not_ssh): "scheme://" is a URL, and a ':' before any
# '/' is host:path over ssh; anything else, including sub/a:b, is a local path,
# relative to the working tree of the repo whose config names it (git runs there):
# an embedded repo's ./x.git is <embedded repo>/x.git, not <checkout>/x.git. The
# working tree defaults to the checkout's. For <p> git tries <p>/.git, <p>,
# <p>.git/.git and <p>.git (enter_repo), so both <p> and <p>.git are walked. A
# local path outside the checkout is not writable by the container.
_snap_remote() {
  local p="$1" base="${2:-$_snap_ws}" c
  case "$p" in
    "") return 0 ;;
    file://localhost/*) p="${p#file://localhost}" ;;
    file://*) p="${p#file://}" ;;
    *://*) return 0 ;;
  esac
  if [[ "$p" == *:* ]] && [[ "${p%%:*}" != */* ]]; then return 0; fi
  # "." is the repository git runs in (a local-tracking branch's remote): in a
  # linked worktree, the same common dir and hooks. Not a W record.
  [ "$p" = . ] || _snap_wrel remote "$p" "$p"
  case "$p" in /*) ;; *) p="$base/$p" ;; esac
  for c in "$p" "$p.git"; do
    _snap_inside_ws "$c" || continue
    _snap_file remote "$c" || return 1
    [ -z "$_snap_linkdir" ] || c="$_snap_linkdir"
    if [ -e "$c/.git" ] || [ -L "$c/.git" ]; then
      _snap_dotgit "$c/.git" || return 1
    elif [ -e "$c/HEAD" ]; then
      _snap_gitdir "$c" || return 1
    fi
  done
}

# Caps on the insteadOf pass, against a session planting many or huge URLs and
# rules to stall the scan: bytes in a URL, its working tree, a rule base or value
# (_snap_key); pairs compared (_snap_pairs_ok); rewritten URLs to walk, counted per
# match, each up to a git-dir walk (_snap_match). Over any of them the snapshot fails (fail closed).
GIT_EXIT_SCAN_MAX_REWRITE_BYTES=4096
GIT_EXIT_SCAN_MAX_REWRITE_PAIRS=100000
GIT_EXIT_SCAN_MAX_REWRITE_TARGETS=2000

# _snap_key <a> <b> [check]: _snap_k, a key for the pair prefixed by <a>'s length
# in bytes (LC_ALL=C; characters collide), so no byte can join two pairs. With
# <check>, fail when <a> or <b> is over GIT_EXIT_SCAN_MAX_REWRITE_BYTES.
_snap_key() {
  local LC_ALL=C
  _snap_k="${#1}:$1$2"
  [ -n "${3:-}" ] || return 0
  [ "${#1}" -gt "$GIT_EXIT_SCAN_MAX_REWRITE_BYTES" ] || [ "${#2}" -gt "$GIT_EXIT_SCAN_MAX_REWRITE_BYTES" ] || return 0
  _snap_fail 'a remote URL, its working tree or an insteadOf rule over %s bytes (%s and %s): too long to compare, treat the checkout as unsafe' \
    "$GIT_EXIT_SCAN_MAX_REWRITE_BYTES" "${#1}" "${#2}"
}

# _snap_url <url> <working tree>: a remote URL git may push to. Walked now
# (_snap_remote) and queued for the insteadOf rules (_snap_match), once each.
_snap_url() {
  _snap_key "$1" "$2" check || return 1
  _snap_once "u:$_snap_k" || return 0
  _snap_urls+=("$1"); _snap_ubases+=("$2"); _snap_utags+=("$_snap_tag")
  _snap_remote "$1" "$2"
}

# _snap_rule <base> <value>: queue url.<base>.insteadOf (or pushInsteadOf) =
# <value>: git rewrites a URL starting with <value> to <base> + the rest.
_snap_rule() {
  _snap_key "$1" "$2" check || return 1
  [ -z "${_snap_rwseen["r:$_snap_k"]:-}" ] || return 0
  _snap_rwseen["r:$_snap_k"]=1
  _snap_rbases+=("$1"); _snap_rpfx+=("$2")
}

# _snap_pairs_ok <n>: charge <n> more comparisons to the pair cap.
_snap_pairs_ok() {
  _snap_rwn=$((_snap_rwn + $1))
  [ "$_snap_rwn" -gt "$GIT_EXIT_SCAN_MAX_REWRITE_PAIRS" ] || return 0
  _snap_fail 'more than %s remote URL and insteadOf rule pairs to compare (%s URLs, %s rules so far): too many, treat the checkout as unsafe' \
    "$GIT_EXIT_SCAN_MAX_REWRITE_PAIRS" "${#_snap_urls[@]}" "${#_snap_rbases[@]}"
}

# _snap_match <url index> <rule index> <count> <step>: for <count> pairs
# starting at those indexes (one of them stepping by <step>: 0 or 1), add the
# rewritten URL of each pair where the rule's value is a prefix of the URL to
# _snap_hit_t, with the URL's working tree in _snap_hit_b. git's alias_url
# compares bytes (case-sensitive; an empty value matches every URL), so the match
# and the cut run under LC_ALL=C: in a UTF-8 locale ${#p} counts characters, and
# a value ending mid-character would cut the URL in the wrong place.
_snap_match() {
  local LC_ALL=C ui="$1" ri="$2" n="$3" k u p
  for ((k = 0; k < n; k++)); do
    u="${_snap_urls[ui]}"; p="${_snap_rpfx[ri]}"
    if [[ "$u" == "$p"* ]]; then
      if [ $((_snap_rwt + ${#_snap_hit_t[@]})) -ge "$GIT_EXIT_SCAN_MAX_REWRITE_TARGETS" ]; then
        _snap_fail 'more than %s URLs rewritten by insteadOf rules to walk (%s URLs, %s rules so far): too many, treat the checkout as unsafe' \
          "$GIT_EXIT_SCAN_MAX_REWRITE_TARGETS" "${#_snap_urls[@]}" "${#_snap_rbases[@]}"
        return 1
      fi
      _snap_hit_t+=("${_snap_rbases[ri]}${u:${#p}}"); _snap_hit_b+=("${_snap_ubases[ui]}"); _snap_hit_g+=("${_snap_utags[ui]}")
    fi
    if [ "$4" = 0 ]; then ri=$((ri + 1)); else ui=$((ui + 1)); fi
  done
}

# _snap_walk_hits: walk each rewritten URL _snap_match found, like any remote,
# once; never queued as a URL (git rewrites once), and walking adds no hits.
_snap_walk_hits() {
  local h _snap_tag="$_snap_tag"
  for ((h = 0; h < ${#_snap_hit_t[@]}; h++)); do
    _snap_rwt=$((_snap_rwt + 1))
    _snap_key "${_snap_hit_t[h]}" "${_snap_hit_b[h]}"
    _snap_tag="${_snap_hit_g[h]}"
    _snap_once "t:$_snap_k" || continue
    _snap_remote "${_snap_hit_t[h]}" "${_snap_hit_b[h]}" || return 1
  done
}

# _snap_config <file>: every entry (as C records), and what the entries point at.
_snap_config() {
  local f="$1" base="${2:-}" real out rec key val t name n=0
  # The working tree its relative paths resolve in; an include target inherits
  # the including repo's.
  [ -n "$base" ] || base="$(_snap_worktree_of "$f")"
  real="$(realpath -m -- "$f" 2>/dev/null)" || real="$f"
  _snap_once "c:$real" || return 0
  out="$_snap_tmp/c.${#_snap_seen[@]}"
  if ! (cd / && git --no-pager config --file "$f" --no-includes --null --list) > "$out" 2> "$out.err"; then
    _snap_fail 'could not read config %s: %s' "$f" "$(cat "$out.err")"
    return 1
  fi
  while LC_ALL=C IFS= read -r -d '' rec; do
    key="${rec%%$'\n'*}"
    val=""
    [[ "$rec" != *$'\n'* ]] || val="${rec#*$'\n'}"
    t="${val//$'\n'/?}"
    rec="C"$'\t'"$(printf '%q' "$f")"$'\t'"${key//$'\t'/?} ${t//$'\t'/?}"
    n=$((n + 1)); [ -z "$_snap_tagon" ] || rec+=$'\t'"$n"   # the entry's position (tag mode)
    _snap_add "$rec"
    case "$key" in
      core.hookspath)
        _snap_wrel "$key" "$f" "$val"
        [ -z "$val" ] || _snap_hooks "$(_snap_path "$val" "$base")" || return 1 ;;
      include.path|includeif.*.path)
        [ -n "$val" ] || continue
        t="$(_snap_path "$val" "$(dirname -- "$f")")"
        _snap_file include "$t" || return 1
        if [ -f "$t" ]; then _snap_config "$t" "$base" || return 1; fi ;;
      core.attributesfile)
        _snap_wrel "$key" "$f" "$val"
        [ -z "$val" ] || _snap_file attributes "$(_snap_path "$val" "$base")" || return 1 ;;
      remote.pushdefault|branch.*.remote|branch.*.pushremote)
        # A remote name, or a URL/path when no remote has that name: decided once
        # every config is read (git_exec_snapshot), in this config's working tree.
        _snap_names+=("$val"); _snap_ntags+=("$_snap_tag")
        _snap_nbases+=("$base") ;;
      remote.*.*)
        name="${key#remote.}"; name="${name%.*}"
        [ -z "$name" ] || _snap_rnames["$name"]=1
        case "$key" in
          remote.*.url|remote.*.pushurl) _snap_url "$val" "$base" || return 1 ;;
        esac ;;
      url.*.insteadof|url.*.pushinsteadof)
        # url.<base>.insteadOf rewrites matching URLs to <base>: the base alone
        # here, every URL it rewrites in git_exec_snapshot (_snap_match).
        t="${key#url.}"; t="${t%.*}"
        case "$t" in ""|.) _snap_wrel "$key" "$f" ./ ;; esac   # a base "" or "." starts a relative path
        _snap_rule "$t" "$val" || return 1
        _snap_remote "$t" "$base" || return 1 ;;
    esac
  done < "$out"
}

# _snap_glob_re <pattern>: git's wildmatch (WM_PATHNAME) as an anchored ERE.
# Returns 1 for a pattern with a bracket expression: the caller then treats the
# condition as matching rather than guess.
_snap_glob_re() {
  local pat="$1" re="" c i n=${#1}
  [[ "$pat" != *'['* ]] || return 1
  for ((i = 0; i < n; i++)); do
    c="${pat:i:1}"
    case "$c" in
      '*')
        if [ "${pat:i+1:1}" = '*' ]; then
          if [ "${pat:i+2:1}" = / ]; then re+='(.*/)?'; i=$((i + 2)); else re+='.*'; i=$((i + 1)); fi
        else
          re+='[^/]*'
        fi ;;
      '?') re+='[^/]' ;;
      [a-zA-Z0-9/_~-]) re+="$c" ;;
      '^') re+='\^' ;;
      *) re+="[$c]" ;;
    esac
  done
  printf '^%s$' "$re"
}

# _snap_logical <path>: <path> (physical, inside the checkout) as seen from the
# logical checkout path _snap_lws — the path you launched on, symlinks kept —
# or nothing when there is none or it is the physical path.
_snap_logical() {
  [ -n "${_snap_lws:-}" ] && [ "$_snap_lws" != "$_snap_ws" ] || return 0
  case "$1" in
    "$_snap_ws") printf '%s' "$_snap_lws" ;;
    "$_snap_ws"/*) printf '%s' "$_snap_lws${1#"$_snap_ws"}" ;;
  esac
}

# _snap_cond <condition> <including file> <git dir> <logical git dir>: 0 when an
# includeIf condition applies to the repo whose git dir is given (config.c,
# include_by_gitdir). Git matches the pattern against the git dir as an absolute
# path WITHOUT resolving symlinks (from $PWD, so a checkout reached through a
# symlinked directory keeps that route) and then against its realpath; both are
# tried here, the first as the logical checkout path (_snap_lws) gives it.
# onbranch:, hasconfig: and anything unknown count as matching: walking a target
# git might not include costs nothing.
_snap_cond() {
  local cond="$1" from="$2" gd="$3" lgd="$4" pat icase="" re
  local lg1 lg2
  lg1="$(_snap_logical "$gd")"; lg2="$(_snap_logical "$lgd")"
  case "$cond" in
    gitdir:*)   pat="${cond#gitdir:}" ;;
    gitdir/i:*) pat="${cond#gitdir/i:}"; icase=1 ;;
    *) return 0 ;;
  esac
  # shellcheck disable=SC2088  # matching a literal "~/" in the pattern
  case "$pat" in
    "~/"*) pat="$HOME/${pat#"~/"}" ;;
    ./*)   pat="$(dirname -- "$from")/${pat#./}" ;;
    /*)    ;;
    *)     pat="**/$pat" ;;
  esac
  case "$pat" in */) pat+='**' ;; esac
  re="$(_snap_glob_re "$pat")" || return 0
  if [ -n "$icase" ]; then re="${re,,}"; gd="${gd,,}"; lgd="${lgd,,}"; lg1="${lg1,,}"; lg2="${lg2,,}"; fi
  [[ "$gd" =~ $re ]] || [[ "$lgd" =~ $re ]] \
    || { [ -n "$lg1" ] && [[ "$lg1" =~ $re ]]; } || { [ -n "$lg2" ] && [[ "$lg2" =~ $re ]]; }
}

# _snap_host_config <git dir> <logical git dir> <working tree> [<file> <depth>]:
# your own global and system config (read from /, so no repo is discovered), with
# its includes followed here and includeIf conditions evaluated for this git dir,
# as git would for a command run in <working tree>. A relative core.hooksPath or
# core.attributesFile there resolves inside the checkout; walk those. Entries are
# not recorded (the container cannot write these files, and they are yours to
# change mid-session), except in an include target that is inside the checkout.
# Rewrite rules and remote URLs are queued for the insteadOf pass.
_snap_host_config() {
  local gd="$1" lgd="$2" wt="$3" file="${4:-}" depth="${5:-0}" out origin rec key val t cond
  local -a src=()
  [ "$depth" -le 10 ] || return 0   # git's own include depth limit
  [ -z "$file" ] || src=(--file "$file")
  out="$_snap_tmp/host.$depth.${#_snap_seen[@]}.$RANDOM"
  if ! (cd / && git --no-pager config "${src[@]}" --no-includes --show-origin --null --list) > "$out" 2> "$out.err"; then
    _snap_fail 'could not read your git config%s: %s' "${file:+ $file}" "$(cat "$out.err")"
    return 1
  fi
  while LC_ALL=C IFS= read -r -d '' origin && LC_ALL=C IFS= read -r -d '' rec; do
    key="${rec%%$'\n'*}"
    val=""
    [[ "$rec" != *$'\n'* ]] || val="${rec#*$'\n'}"
    # Your rewrite rules apply to repo URLs, and any rule to your remotes' URLs.
    case "$key" in
      url.*.insteadof|url.*.pushinsteadof) t="${key#url.}"; _snap_rule "${t%.*}" "$val" || return 1 ;;
      remote.*.url|remote.*.pushurl) _snap_url "$val" "$wt" || return 1 ;;
    esac
    [ -n "$val" ] || continue
    origin="${origin#file:}"
    case "$key" in
      core.hookspath)
        # In the working tree, and in the git dir, where receive hooks run (A16).
        for t in "$wt" "$gd"; do
          t="$(_snap_path "$val" "$t")"
          if _snap_inside_ws "$t"; then _snap_hooks "$t" || return 1; fi
        done ;;
      core.attributesfile)
        t="$(_snap_path "$val" "$wt")"
        if _snap_inside_ws "$t"; then _snap_file attributes "$t" || return 1; fi ;;
      include.path|includeif.*.path)
        if [ "$key" != include.path ]; then
          cond="${key#includeif.}"; cond="${cond%.path}"
          _snap_cond "$cond" "$origin" "$gd" "$lgd" || continue
        fi
        t="$(_snap_path "$val" "$(dirname -- "$origin")")"
        if _snap_inside_ws "$t"; then
          _snap_file include "$t" || return 1
          if [ -f "$t" ]; then _snap_config "$t" "$wt" || return 1; fi
        fi
        if [ -f "$t" ]; then _snap_host_config "$gd" "$lgd" "$wt" "$t" $((depth + 1)) || return 1; fi ;;
    esac
  done < "$out"
}

# _snap_relurl <value>: 0 when a remote URL or name is a relative local path
# (_snap_remote's rule, minus file:// URLs: git 2.39 reads file://../x as the
# absolute /x), which git resolves in the working tree it runs in. "." (the
# repository git runs in) is not: its hooks are walked as its git dir's.
_snap_relurl() {
  case "$1" in ""|.|/*|*://*) return 1 ;; esac
  [[ "$1" != *:* ]] || [[ "${1%%:*}" == */* ]]
}

# _snap_cfg_hooks <config file>: sets _snap_rhs and _snap_rhn, where in _snap_rhv
# the core.hooksPath values of <config> and every file it includes start, and how
# many there are; and _snap_rrs and _snap_rrn, the same in _snap_rrv for its
# relative remote values (remote.*.url/pushurl as "u<value>"; remote.pushDefault
# and branch.*.remote/pushRemote, names that may be paths, as "n<value>").
# Each config's sets are read once per snapshot and cached by its
# real path in _snap_rhc, so N worktrees sharing one config cost one read, not N.
# Every value and every include is kept: includeIf conditions are not evaluated,
# all values are kept though git takes the last, and there is no depth cap (git
# dies past 10, so deeper is only an over-walk); a depth cap beside the seen set
# could drop a file first met deep in a chain git does not take. Records
# nothing: _snap_entry_hooks walks the values.
_snap_cfg_hooks() {
  local real
  real="$(realpath -m -- "$1" 2>/dev/null)" || real="$1"
  if [ -z "${_snap_rhc["$real"]:-}" ]; then
    local -A _snap_rhseen=() _snap_rhval=()
    _snap_rhs=${#_snap_rhv[@]}; _snap_rrs=${#_snap_rrv[@]}
    _snap_cfg_hooks_file "$1" "$real" || return 1
    _snap_rhc["$real"]="$_snap_rhs $((${#_snap_rhv[@]} - _snap_rhs)) $_snap_rrs $((${#_snap_rrv[@]} - _snap_rrs))"
  fi
  LC_ALL=C read -r _snap_rhs _snap_rhn _snap_rrs _snap_rrn <<< "${_snap_rhc["$real"]}"
}

# _snap_cfg_hooks_file <file> <its real path>: one file of _snap_cfg_hooks.
_snap_cfg_hooks_file() {
  local f="$1" real="$2" out rec key val t
  [ -f "$f" ] || return 0
  [ -z "${_snap_rhseen["$real"]:-}" ] || return 0
  _snap_rhseen["$real"]=1
  out="$_snap_tmp/t.${#_snap_rhc[@]}.${#_snap_rhseen[@]}"
  if ! (cd / && git --no-pager config --file "$f" --no-includes --null --list) > "$out" 2> "$out.err"; then
    _snap_fail 'could not read config %s: %s' "$f" "$(cat "$out.err")"
    return 1
  fi
  while LC_ALL=C IFS= read -r -d '' rec; do
    key="${rec%%$'\n'*}"
    val=""
    [[ "$rec" != *$'\n'* ]] || val="${rec#*$'\n'}"
    [ -n "$val" ] || continue
    case "$key" in
      core.hookspath)
        # Once per value (a lookup, not a scan: thousands of values stay linear).
        [ -z "${_snap_rhval["h$val"]:-}" ] || continue
        _snap_rhval["h$val"]=1
        _snap_rhv+=("$val") ;;
      remote.pushdefault|branch.*.remote|branch.*.pushremote|remote.*.url|remote.*.pushurl)
        # Only relative ones: an absolute remote is the same in every working
        # tree, walked once by _snap_config (queued per tree, it would multiply
        # the insteadOf pairs by the number of worktrees).
        _snap_relurl "$val" || continue
        case "$key" in remote.pushdefault|branch.*) t="n$val" ;; *) t="u$val" ;; esac
        [ -z "${_snap_rhval["$t"]:-}" ] || continue
        _snap_rhval["$t"]=1
        _snap_rrv+=("$t") ;;
      include.path|includeif.*.path)
        t="$(_snap_path "$val" "$(dirname -- "$f")")"
        [ -f "$t" ] || continue
        _snap_cfg_hooks_file "$t" "$(realpath -m -- "$t" 2>/dev/null || printf '%s' "$t")" || return 1 ;;
    esac
  done < "$out"
}

# _snap_legacy_body <remotes|branches> <body>: append the URLs of one legacy
# remote file to _snap_lgv: "URL: <url>" lines of remotes/<name>, the
# "<url>#<branch>" first line of branches/<name>.
_snap_legacy_body() {
  local line
  while LC_ALL=C IFS= read -r line || [ -n "$line" ]; do
    if [ "$1" = branches ]; then _snap_lgv+=("${line%%#*}"); return 0; fi
    case "$line" in URL:*) line="${line#URL:}"; _snap_lgv+=("${line#"${line%%[![:space:]]*}"}") ;; esac
  done <<< "$2"
}

# _snap_legacy <git dir>: sets _snap_lgs and _snap_lgn, where in _snap_lgv the
# relative legacy remote URLs of <git dir> start, and how many; read once per
# snapshot, cached by real path in _snap_lgc. Records nothing (_snap_gitdir
# records the files wherever it walks the git dir).
_snap_legacy() {
  local real d list f body i k s
  real="$(cd "$1" 2>/dev/null && pwd -P)" || { _snap_fail 'cannot enter %s' "$1"; return 1; }
  if [ -z "${_snap_lgc["$real"]:-}" ]; then
    s=${#_snap_lgv[@]}
    for d in remotes branches; do
      [ -d "$real/$d" ] || continue
      list="$_snap_tmp/lg.${#_snap_lgc[@]}.$d"
      _snap_find "$list" "$real/$d" -mindepth 1 ! -type d || return 1
      while LC_ALL=C IFS= read -r -d '' f; do
        [ -f "$f" ] || continue
        body="$(cat -- "$f" 2>/dev/null)" || { _snap_fail 'cannot read %s' "$f"; return 1; }
        _snap_legacy_body "$d" "$body"
      done < "$list"
    done
    # Keep the relative ones, at the end of the array.
    k=${#_snap_lgv[@]}
    for ((i = s; i < k; i++)); do
      if _snap_relurl "${_snap_lgv[i]}"; then _snap_lgv+=("${_snap_lgv[i]}"); fi
    done
    _snap_lgc["$real"]="$k $((${#_snap_lgv[@]} - k))"
  fi
  _snap_lgs="${_snap_lgc["$real"]% *}"; _snap_lgn="${_snap_lgc["$real"]#* }"
}

# _snap_entry_hooks <git dir> <working tree>: the core.hooksPath values of the
# configs git reads for that git dir, walked as git resolves them for a command
# run in <working tree> (a relative one: <working tree>/<value>). _snap_config
# walks a repo's values in one working tree per repo; a linked worktree (an
# agent worktree under .claude/worktrees/, say) shares that config but runs
# hooks from its own tree (Q-168 rubric R6). The configs are its common dir's
# config (a linked worktree's private dir has none of its own) and its
# config.worktree (git reads that only under extensions.worktreeConfig; reading
# it always is an over-walk). The common dir comes from cc-gitdir.sh's
# gitdir_common, git's reading of the file; one it cannot read safely fails the
# snapshot. The configs read here are recorded wherever _snap_config reaches
# them; where it does not (a container-form .git's git dir, a commondir outside
# the checkout), a value changed in the session names a hooks dir the launch
# snapshot did not walk, which is a finding. A core.worktree elsewhere is not
# followed (guide, "Known routes it does not see").
#
# With a third argument (_snap_gitdir passes the git dir as <working tree>):
# hooks only. Git runs receive hooks in the git dir it pushes to, a linked
# worktree's private one included, so a relative value is walked there too
# (Q-168 rubric A16: `git push .`, or a push into the checkout).
#
# Without it, the relative remotes of those configs (URLs, names that may be
# paths) and of the common dir's legacy remotes/ and branches/ files are
# queued as remotes of <working tree>, where git resolves them for a push run
# there (rubric A14: `../up.git` from an agent worktree lands in the checkout;
# R3: an embedded repo made with --separate-git-dir, whose config _snap_config
# resolves in the git dir). Each walk recurses, so the ranges are copied first.
_snap_entry_hooks() {
  local g="$1" wt="$2" c cfg k h m s n v
  c="$(gitdir_common "$g")" || { _snap_fail 'cannot read the commondir file in %s' "$g"; return 1; }
  for cfg in "$c/config" "$g/config.worktree"; do
    _snap_cfg_hooks "$cfg" || return 1
    h=$_snap_rhs m=$_snap_rhn s=$_snap_rrs n=$_snap_rrn
    for ((k = h; k < h + m; k++)); do
      _snap_hooks "$(_snap_path "${_snap_rhv[k]}" "$wt")" || return 1
    done
    [ -z "${3:-}" ] || continue
    for ((k = s; k < s + n; k++)); do
      v="${_snap_rrv[k]}"
      case "$v" in
        u*) _snap_url "${v#u}" "$wt" || return 1 ;;
        *) _snap_names+=("${v#n}"); _snap_nbases+=("$wt"); _snap_ntags+=("$_snap_tag") ;;   # resolved in git_exec_snapshot
      esac
    done
  done
  [ -z "${3:-}" ] || return 0
  _snap_legacy "$c" || return 1
  s=$_snap_lgs n=$_snap_lgn
  for ((k = s; k < s + n; k++)); do
    _snap_url "${_snap_lgv[k]}" "$wt" || return 1
  done
}

# _snap_dotgit_target <path of a .git entry>: the git dir it names (a dir, a
# `gitdir:` file, or a link), or nothing.
_snap_dotgit_target() {
  local p="$1" line g
  if [ -d "$p" ]; then
    g="$p"
  elif [ -f "$p" ]; then
    line="$(_snap_first_line "$p")" || return 1
    case "$line" in "gitdir: "*) g="${line#gitdir: }" ;; *) return 0 ;; esac
    case "$g" in /*) ;; *) g="${p%/*}/$g" ;; esac
  else
    return 0
  fi
  [ -d "$g" ] || return 0
  (cd "$g" 2>/dev/null && pwd -P) || true
}

# _snap_container_target <path of a .git file>: for "gitdir: <container ws>/
# <rel>" (git in the container wrote it; GIT_EXIT_SCAN_CONTAINER_WS) naming
# nothing here, the host twin <ws>/<rel> if it is a dir, else nothing. Host git
# stops at such a file, but `git worktree repair` rewrites it to that twin.
_snap_container_target() {
  local line g
  [ -f "$1" ] && [ ! -L "$1" ] || return 0
  line="$(_snap_first_line "$1")" || return 1
  case "$line" in "gitdir: $GIT_EXIT_SCAN_CONTAINER_WS"/?*) ;; *) return 0 ;; esac
  g="$_snap_ws/${line#"gitdir: $GIT_EXIT_SCAN_CONTAINER_WS"/}"
  [ -d "$g" ] || return 0
  (cd "$g" 2>/dev/null && pwd -P) || true
}

# _snap_nested <dir>: the git dirs under <dir> (a modules/ or worktrees/ dir, or a
# linked dir in the checkout): each directory holding HEAD next to objects/ or a
# commondir file (looks_like_gitdir), at any depth (submodule names contain
# slashes). With a second argument (a worktrees/ dir) in tag mode, each git dir
# is walked in the context of the linked worktree it sits in: <real>/<first part>.
_snap_nested() {
  local d="$1" real list f g _snap_tag="$_snap_tag"
  [ -d "$d" ] && [ ! -L "$d" ] || return 0   # a link is walked by the link loop
  real="$(cd "$d" 2>/dev/null && pwd -P)" || { _snap_fail 'cannot enter %s' "$d"; return 1; }
  _snap_once "n:$real" || return 0
  list="$_snap_tmp/n.${#_snap_seen[@]}"
  _snap_find "$list" "$real" -mindepth 2 -name HEAD || return 1
  while LC_ALL=C IFS= read -r -d '' f; do
    g="${f%/*}"
    if [ -n "${2:-}" ] && [ -n "$_snap_tagon" ]; then f="${g#"$real"/}"; _snap_tag="$(printf '%q' "$real/${f%%/*}")"; fi
    if looks_like_gitdir "$g"; then _snap_gitdir "$g" || return 1; fi
  done < "$list"
}

# _snap_gitdir <dir>: everything exec-relevant in one git dir, by its fixed layout
# (never by a name found anywhere under it: a branch named `config` or `hooks`, or
# a checkout under a directory named hooks, is not a git file), then the common
# dir its commondir names and the git dirs nested in it.
_snap_gitdir() {
  local real list f line c name d body s e k
  real="$(cd "$1" 2>/dev/null && pwd -P)" || { _snap_fail 'cannot enter %s' "$1"; return 1; }
  _snap_once "g:$real" || return 0
  for f in config config.worktree; do
    _snap_opt config "$real/$f" || return 1
    if [ -f "$real/$f" ]; then _snap_config "$real/$f" || return 1; fi
  done
  _snap_opt attributes "$real/info/attributes" || return 1
  _snap_hooks "$real/hooks" || return 1
  # Receive hooks under a relative core.hooksPath run from this git dir (A16).
  _snap_entry_hooks "$real" "$real" hooks-only || return 1
  _snap_opt commondir-file "$real/commondir" || return 1
  if [ -f "$real/commondir" ]; then
    # A nested worktree's common dir can be a bare repo in the checkout not named
    # .git; walk it (the checkout's own common dir is walked by the caller).
    line="$(_snap_first_line "$real/commondir")" || return 1
    case "$line" in /*) c="$line" ;; *) c="$real/$line" ;; esac
    if [ -n "$line" ] && [ -d "$c" ] && _snap_inside_ws "$c"; then _snap_gitdir "$c" || return 1; fi
  fi
  # Legacy remotes: remotes/<name> ("URL: <url>" lines), branches/<name> ("<url>#<branch>"),
  # a relative path resolved in this git dir's working tree, as git would.
  for d in remotes branches; do
    [ -d "$real/$d" ] || continue
    list="$_snap_tmp/r.${#_snap_seen[@]}.$d"
    _snap_find "$list" "$real/$d" -mindepth 1 ! -type d || return 1
    while LC_ALL=C IFS= read -r -d '' f; do
      _snap_file legacy-remote "$f" || return 1
      name="${f#"$real/$d/"}"
      _snap_rnames["$name"]=1
      [ -f "$f" ] || continue
      # Read in one go (the hash above proved it readable); a read error's text
      # would name the container-chosen path raw.
      body="$(cat -- "$f" 2>/dev/null)" || { _snap_fail 'cannot read %s' "$f"; return 1; }
      s=${#_snap_lgv[@]}
      _snap_legacy_body "$d" "$body"
      e=${#_snap_lgv[@]}
      for ((k = s; k < e; k++)); do
        _snap_url "${_snap_lgv[k]}" "$(_snap_worktree_of "$real/config")" || return 1
      done
    done < "$list"
  done
  # An interrupted rebase, cherry-pick or revert: its todo list runs on --continue.
  for d in rebase-merge rebase-apply sequencer; do
    [ -d "$real/$d" ] || continue
    list="$_snap_tmp/s.${#_snap_seen[@]}.$d"
    _snap_find "$list" "$real/$d" ! -type d || return 1
    while LC_ALL=C IFS= read -r -d '' f; do
      _snap_file sequencer "$f" || return 1
    done < "$list"
  done
  # Every symlink (git follows them); a linked dir inside the checkout is searched
  # for git dirs too. Hooks were recorded above.
  list="$_snap_tmp/l.${#_snap_seen[@]}"
  _snap_find "$list" "$real" -type l || return 1
  while LC_ALL=C IFS= read -r -d '' f; do
    [ "${f%/*}" != "$real/hooks" ] || continue
    _snap_file link "$f" || return 1
    if [ -n "$_snap_linkdir" ] && _snap_inside_ws "$_snap_linkdir"; then
      c="$_snap_linkdir"
      if [ -e "$c/HEAD" ]; then _snap_gitdir "$c" || return 1; fi
      _snap_nested "$c" || return 1
    fi
  done < "$list"
  _snap_nested "$real/modules" || return 1
  _snap_nested "$real/worktrees" tag
}

# _snap_dotgit <path>: a `.git` entry — a git dir, a `gitdir:` file, or a link.
_snap_dotgit() {
  local p="$1" g
  _snap_file dotgit "$p" || return 1
  g="$(_snap_dotgit_target "$p")" || return 1
  [ -z "$g" ] || _snap_gitdir "$g"
}

# _snap_extra [config|attributes <file>]...: git_exec_snapshot's extra files.
_snap_extra() {
  while [ "$#" -ge 2 ]; do
    case "$1" in
      config) _snap_opt config "$2" || return 1
        if [ -f "$2" ]; then _snap_config "$2" "$_snap_ws" || return 1; fi ;;
      attributes) _snap_opt attributes "$2" || return 1 ;;
      *) _snap_fail 'unknown extra file kind %s' "$1"; return 1 ;;
    esac
    shift 2
  done
  [ "$#" -eq 0 ] || { _snap_fail 'an extra file kind without a file'; return 1; }
}

# git_exec_snapshot <ws> [<logical ws>] [tags [config|attributes <file>]...]:
# the records above for <ws>, sorted
# (LC_ALL=C) so two snapshots compare line by line. <logical ws> is the same
# checkout by the path you reach it on, symlinks unresolved (logical_workspace);
# your includeIf gitdir: conditions are matched against it too. Lines are raw
# (values may hold control bytes the container chose); show them only through
# scan_vis. Returns 1, with a reason on stderr, when any part cannot be read. Every
# reason goes through _snap_fail, so none can hold a line break. "tags" turns on
# tag mode (see the record list above); each kind and file after it is recorded
# in the main context like the checkout's own (a config walked with its
# includes, an attributes file), when it exists: the digest's global config.
git_exec_snapshot() {
  local ws="$1" _snap_lws="${2:-}" dirs _snap="" _snap_gd _snap_common _snap_ws _snap_tmp _snap_linkdir="" rc=0 list f g i
  local _snap_tagon="" _snap_tag=- _snap_q
  [ "${3:-}" != tags ] || _snap_tagon=1
  [ "$#" -le 2 ] || [ -n "$_snap_tagon" ] || { _snap_fail 'unknown snapshot mode %s' "$3"; return 1; }
  local _snap_bytes=0 _snap_rwn=0 _snap_rwt=0 _snap_k u r
  local -A _snap_seen=() _snap_rnames=() _snap_rwseen=()
  local -a _snap_names=() _snap_nbases=() _snap_urls=() _snap_ubases=() _snap_rbases=() _snap_rpfx=()
  local -a _snap_hit_t=() _snap_hit_b=() _snap_hit_g=() _snap_utags=() _snap_ntags=()
  local -A _snap_rhc=() _snap_lgc=(); local -a _snap_rhv=() _snap_rrv=() _snap_lgv=()
  local _snap_rhs=0 _snap_rhn=0 _snap_rrs=0 _snap_rrn=0 _snap_lgs=0 _snap_lgn=0
  if ! dirs="$(scan_git_dirs "$ws")"; then
    _snap_fail 'cannot locate the git directory of %s from its .git entry' "$ws"
    return 1
  fi
  _snap_gd="${dirs%%$'\n'*}"
  _snap_common="${dirs#*$'\n'}"
  _snap_ws="$(cd "$ws" 2>/dev/null && pwd -P)" || { _snap_fail 'cannot enter %s' "$ws"; return 1; }
  if [ ! -f "$_snap_common/config" ]; then
    # The common dir is whatever `commondir` names: the container's choice.
    _snap_fail 'no git config at %s/config' "$_snap_common"
    return 1
  fi
  # The resolved dirs are records too: repointing `.git` or `commondir` shows up.
  _snap_add "F"$'\t'"gitdir"$'\t'"$(printf '%q' "$ws/.git")"$'\t'"$(printf '%q' "$_snap_gd")"
  _snap_add "F"$'\t'"commondir"$'\t'"$(printf '%q' "$ws/.git")"$'\t'"$(printf '%q' "$_snap_common")"
  # Would git accept the git dir? If not, git's discovery goes on to the checkout
  # root, which a session can make look like a bare repository (cc-gitdir.sh). The
  # HEAD record is its KIND (symref, detached, symlink, invalid), never the ref it
  # names: a branch switch is not a finding. git_exit_scan also reports an invalid
  # git dir at exit when it was invalid at launch too.
  if gitdir_valid "$_snap_gd"; then i=valid; else i=invalid; fi
  _snap_add "F"$'\t'"gitdir-valid"$'\t'"$(printf '%q' "$ws/.git")"$'\t'"$i HEAD=$(gitdir_head_kind "$_snap_gd")"
  if looks_like_gitdir "$_snap_ws"; then i="looks like a git dir"; else i="not a git dir"; fi
  _snap_add "F"$'\t'"root-repo"$'\t'"$(printf '%q' "$_snap_ws")"$'\t'"$i"
  _snap_tmp="$(mktemp -d)"
  {
    _snap_dotgit "$ws/.git" &&
    _snap_gitdir "$_snap_gd" &&
    _snap_gitdir "$_snap_common" &&
    _snap_host_config "$_snap_gd" "$_snap_ws/.git" "$_snap_ws" &&
    _snap_extra "${@:4}" &&
    # Embedded repos anywhere in the working tree, each with your host config as
    # it applies there.
    list="$_snap_tmp/worktree" &&
    _snap_find "$list" "$_snap_ws" -mindepth 2 -name .git
  } || rc=1
  if [ "$rc" -eq 0 ]; then
    while LC_ALL=C IFS= read -r -d '' f; do
      [ "$f" != "$_snap_ws/.git" ] || continue
      g="$(_snap_dotgit_target "$f")" || { rc=1; break; }
      # A container-form .git: walk your config as it will apply after a repair.
      [ -n "$g" ] || g="$(_snap_container_target "$f")" || { rc=1; break; }
      # Tag mode: a .git naming a linked worktree's private dir is in its context.
      _snap_tag=-; _snap_q="${g%/*}"
      if [ -n "$_snap_tagon" ] && [ -n "$g" ] && [ "${_snap_q##*/}" = worktrees ]; then _snap_tag="$(printf '%q' "$g")"; fi
      _snap_dotgit "$f" || { rc=1; break; }
      [ -z "$g" ] || _snap_host_config "$g" "$f" "${f%/*}" || { rc=1; break; }
      # The repo's own relative hooksPath and remotes, as they apply in this
      # working tree.
      [ -z "$g" ] || _snap_entry_hooks "$g" "${f%/*}" || { rc=1; break; }
    done < "$list"
    _snap_tag=-
  fi
  # Remote names that no remote defines are URLs or paths to git (remote.c), and
  # every URL meets every insteadOf rule (_snap_match). Walking one can reach
  # configs that name more, hence the growing indexes: a new URL meets the rules
  # already seen, a new rule meets the URLs already seen, so each pair meets once.
  i=0 u=0 r=0
  while [ "$rc" -eq 0 ]; do
    if [ "$i" -lt "${#_snap_names[@]}" ]; then
      f="${_snap_names[$i]}"
      g="${_snap_nbases[$i]}"
      _snap_tag="${_snap_ntags[$i]}"
      i=$((i + 1))
      [ -z "$f" ] || [ -n "${_snap_rnames["$f"]:-}" ] || _snap_url "$f" "$g" || rc=1
    elif [ "$u" -lt "${#_snap_urls[@]}" ]; then
      # URL u against rules 0..r-1.
      _snap_pairs_ok "$r" || { rc=1; break; }
      _snap_hit_t=() _snap_hit_b=() _snap_hit_g=()
      _snap_match "$u" 0 "$r" 0 && _snap_walk_hits || rc=1
      u=$((u + 1))
    elif [ "$r" -lt "${#_snap_rbases[@]}" ]; then
      # Rule r against URLs 0..u-1.
      _snap_pairs_ok "$u" || { rc=1; break; }
      _snap_hit_t=() _snap_hit_b=() _snap_hit_g=()
      _snap_match 0 "$r" "$u" 1 && _snap_walk_hits || rc=1
      r=$((r + 1))
    else
      break
    fi
  done
  rm -rf "$_snap_tmp"
  [ "$rc" -eq 0 ] || return 1
  printf '%s' "$_snap" | LC_ALL=C sort -u
}

# launch_gitdir_ok <ws>: 0 when the checkout's git dir is one git accepts
# (gitdir_valid) and the checkout root does not look like a git dir
# (looks_like_gitdir). Otherwise one reason on stderr (_snap_fail) and 1: the
# launcher refuses rather than take that state as the baseline, where a plant
# already there (an earlier session's emptied HEAD, a repository at the root)
# would never be reported.
launch_gitdir_ok() {
  local ws="$1" dirs g
  if ! dirs="$(scan_git_dirs "$ws")"; then
    _snap_fail 'cannot locate the git directory of %s from its .git entry' "$ws"
    return 1
  fi
  g="${dirs%%$'\n'*}"
  if ! gitdir_valid "$g"; then
    _snap_fail '%s is not a valid git directory (its HEAD, objects/ or refs/ is missing or broken), so host git would look for a repository elsewhere, such as the checkout root' "$g"
    return 1
  fi
  if looks_like_gitdir "$ws"; then
    _snap_fail '%s itself looks like a git directory (a HEAD next to objects/, or a commondir file), which host git can read as a repository' "$ws"
    return 1
  fi
}

# scan_vis: make control bytes visible as '?' so a container-chosen hook name or
# config value cannot rewrite the terminal around the warning. Newlines pass, so
# only whole messages go through here; every container-chosen string in them has
# already lost its line breaks (%q, _snap_fail, or the C-record replacement).
scan_vis() {
  LC_ALL=C tr -c '[:print:]\n' '?'
}

# scan_diff <before> <after>: the report lines for everything that differs. Files
# first (+ new, - gone, ~ changed); under a changed config file, its added and
# removed entries, with keys the label list knows marked "<- can run a program".
scan_diff() {
  SCAN_KEYS_RE="$GIT_EXIT_SCAN_KEYS_RE" LC_ALL=C awk -F'\t' '
    function note(key) { return (tolower(key) ~ ENVIRON["SCAN_KEYS_RE"]) ? "   <- can run a program" : "" }
    FNR == NR { if ($1 == "F") b[$2 FS $3] = $4; else if ($1 == "C") bc[$0] = 1; next }
    { if ($1 == "F") a[$2 FS $3] = $4; else if ($1 == "C") ac[$0] = 1 }
    END {
      for (k in a) {
        split(k, p, FS)
        if (!(k in b))        { print p[2] "\t0\t    + " p[1] " " p[2] "  " a[k] }
        else if (a[k] != b[k]) { print p[2] "\t0\t    ~ " p[1] " " p[2] "  " a[k] }
      }
      for (k in b) if (!(k in a)) { split(k, p, FS); print p[2] "\t0\t    - " p[1] " " p[2] "  " b[k] }
      # Entries sort under the line of the config file they sit in (same path).
      for (e in ac) if (!(e in bc)) { split(e, p, FS); print p[2] "\t1\t        + " p[3] note(substr(p[3], 1, index(p[3] " ", " ") - 1)) }
      for (e in bc) if (!(e in ac)) { split(e, p, FS); print p[2] "\t2\t        - " p[3] }
    }' <(printf '%s\n' "$1") <(printf '%s\n' "$2") \
    | LC_ALL=C sort -t $'\t' -k1,1 -k2,2n -k3 | cut -f3-
}

# Where the container sees the checkout (devcontainer.json's workspaceMount
# target). Git in the container writes absolute paths under it into a new
# worktree's `.git` file and back-pointer.
GIT_EXIT_SCAN_CONTAINER_WS=/workspace

# _snap_hash_str <string>: _snap_hash of exactly those bytes.
_snap_hash_str() {
  local h
  h="$(printf '%s' "$1" | sha256sum)"
  printf '%s' "${h:0:16}"
}

# _snap_unq <%q string>: prints the string printf %q quoted, for its backslash
# form only ($'…' and '…' forms return 1; only those can end in a newline, which
# $(…) would drop). The result is checked by quoting it again, so a wrong decode
# declines instead of passing.
_snap_unq() {
  local q="$1" s="" c i
  case "$q" in \$\'*|\'*|"") return 1 ;; esac
  for ((i = 0; i < ${#q}; i++)); do
    c="${q:i:1}"
    if [ "$c" = '\' ]; then i=$((i + 1)); c="${q:i:1}"; fi
    s+="$c"
  done
  [ "$(printf '%q' "$s")" = "$q" ] || return 1
  printf '%s' "$s"
}

# _snap_file_is <path> <hash>: <path> is a regular file, not a link, within the
# size cap, whose bytes hash to <hash>.
_snap_file_is() {
  local h
  [ -f "$1" ] && [ ! -L "$1" ] || return 1
  _snap_size_ok "$1" 2>/dev/null || return 1
  h="$(_snap_hash "$1" 2>/dev/null)" || return 1
  [ "$h" = "$2" ]
}

# scan_std_worktrees <ws> <before> <after>: 0 and one `note:` line when every
# difference is a linked worktree of the checkout's own common dir added or
# removed in git's standard layout; else 1, silent (the caller warns). Anything
# it cannot read or match declines; nothing passes on error. P = <common>/
# worktrees/<n>, <n> of [A-Za-z0-9._-]. Only dotgit, commondir-file and hooksdir
# records differ, and the exit snapshot has no W record. Removed <n>: gone
# `hooksdir P/hooks missing` and `commondir-file P/commondir` of exactly
# "../..\n", P gone on disk, one gone `dotgit` record that held exactly
# "gitdir: P\n" (either form), and at that record's path no .git and a
# directory (the old working tree) gone or not a git dir (looks_like_gitdir).
# Added <n>:
# new `hooksdir P/hooks missing` and `commondir-file P/commondir` of exactly
# "../..\n"; on disk P and worktrees/ are real dirs, P has no hooks, config,
# config.worktree or symlink, P/gitdir is exactly "<ws or container ws>/<rel>/
# .git\n", and a new `dotgit <ws>/<rel>/.git` is a regular file of exactly
# "gitdir: P\n" or its container form (which, if it exists here, must be P),
# at snapshot time and now. It also declines <n> of . or .., a back-pointer
# over 4097 bytes, a <rel> with ., .. or empty parts, a working tree inside the
# common dir, and the container form when the common dir is outside the
# checkout. Added paths are compared as the %q strings the records hold,
# recomputed; a removal decodes only its dotgit path (_snap_unq).
# GES_PERL in scripts/lib/git-exec-state.sh holds its own copy of the standard
# layout (it drops these worktrees from section 7c's records): change both.
scan_std_worktrees() {
  local ws="$1" before="$2" after="$3" dirs common wsp ccommon="" cws="$GIT_EXIT_SCAN_CONTAINER_WS"
  # _snap_bytes: _snap_size_ok's running total (unset under set -u otherwise).
  local diff line rec q attrs n p hk dk k wtrel wt g h ok std re pre lnk why _snap_bytes=0
  local -a added=() removed=()
  local -A left=() used=() dot=()
  # Pattern matches, not `printf | grep -q`: under the launcher's pipefail an
  # early match SIGPIPEs printf, and the pipeline reads as "no match".
  [[ $'\n'"$after" != *$'\n'W$'\t'* ]] || return 1
  dirs="$(scan_git_dirs "$ws" 2>/dev/null)" || return 1
  common="${dirs#*$'\n'}"
  wsp="$(cd "$ws" 2>/dev/null && pwd -P)" || return 1
  # The same common dir the exit snapshot recorded (plain file reads, no git).
  line="F"$'\t'"commondir"$'\t'"$(printf '%q' "$ws/.git")"$'\t'"$(printf '%q' "$common")"
  [[ $'\n'"$after"$'\n' == *$'\n'"$line"$'\n'* ]] || return 1
  case "$common" in
    "$wsp") ccommon="$cws" ;;
    "$wsp"/*) ccommon="$cws${common#"$wsp"}" ;;
  esac
  # The record-level difference: +<added line>, -<removed line>.
  diff="$(LC_ALL=C awk 'FNR == NR { b[$0] = 1; next } { a[$0] = 1 }
    END { for (k in a) if (!(k in b)) print "+" k; for (k in b) if (!(k in a)) print "-" k }' \
    <(printf '%s\n' "$before") <(printf '%s\n' "$after"))" || return 1
  while LC_ALL=C IFS= read -r line; do
    [ -n "$line" ] || continue
    case "$line" in
      [+-]F$'\t'dotgit$'\t'*) left["$line"]=1; dot["${line%$'\t'*}"]="$line" ;;
      [+-]F$'\t'commondir-file$'\t'*|[+-]F$'\t'hooksdir$'\t'*) left["$line"]=1 ;;
      *) return 1 ;;
    esac
  done <<< "$diff"
  [ "${#left[@]}" -gt 0 ] || return 1
  std="$(_snap_hash_str $'../..\n')"
  pre="$(printf '%q' "$common/worktrees/")"
  for rec in "${!left[@]}"; do
    case "$rec" in [+-]F$'\t'commondir-file$'\t'*) ;; *) continue ;; esac
    line="${rec#?F$'\t'commondir-file$'\t'}"
    q="${line%%$'\t'*}"; attrs="${line#*$'\t'}"
    case "$q" in "$pre"*/commondir) ;; *) return 1 ;; esac
    n="${q#"$pre"}"; n="${n%/commondir}"
    [[ "$n" =~ ^[A-Za-z0-9._-]+$ ]] && [ "$n" != . ] && [ "$n" != .. ] || return 1
    p="$common/worktrees/$n"
    [ "$q" = "$(printf '%q' "$p/commondir")" ] || return 1
    re="^file [0-7]+ $std\$"
    [[ "$attrs" =~ $re ]] || return 1
    hk="${rec:0:1}F"$'\t'"hooksdir"$'\t'"$(printf '%q' "$p/hooks")"$'\t'"missing"
    [ -n "${left[$hk]:-}" ] || return 1
    used["$rec"]=1; used["$hk"]=1
    if [ "${rec:0:1}" = - ]; then
      [ ! -e "$p" ] && [ ! -L "$p" ] || return 1
      # Its own `.git` file gone too: a removed dotgit record that held exactly
      # "gitdir: P\n" (either form). Another worktree's .git never pairs.
      ok="" h="$(_snap_hash_str "gitdir: $p"$'\n')" g=""
      [ -z "$ccommon" ] || g="$(_snap_hash_str "gitdir: $ccommon/worktrees/$n"$'\n')"
      re="^file [0-7]+ ($h${g:+|$g})\$"
      for dk in "${!dot[@]}"; do
        if [ "${dk:0:1}" != - ] || [ -n "${used[${dot[$dk]}]:-}" ]; then continue; fi
        if [[ "${dot[$dk]##*$'\t'}" =~ $re ]]; then ok="${dot[$dk]}"; break; fi
      done
      [ -n "$ok" ] || return 1
      # The old working tree, if still there, must not look like a git dir, nor
      # hold a .git (one behind a symlinked parent makes no record): a
      # repository left in its place is not "removed".
      q="${ok%$'\t'*}"; q="${q#?F$'\t'dotgit$'\t'}"
      wt="$(_snap_unq "$q")" || return 1
      case "$wt" in */.git) ;; *) return 1 ;; esac
      [ ! -e "$wt" ] && [ ! -L "$wt" ] || return 1
      wt="${wt%/.git}"
      ! looks_like_gitdir "$wt" || return 1
      used["$ok"]=1; removed+=("$n")
      continue
    fi
    # Added: the private dir as git made it, on disk now.
    [ -d "$common/worktrees" ] && [ ! -L "$common/worktrees" ] && [ -d "$p" ] && [ ! -L "$p" ] || return 1
    _snap_file_is "$p/commondir" "$std" || return 1
    for k in hooks config config.worktree; do [ ! -e "$p/$k" ] && [ ! -L "$p/$k" ] || return 1; done
    lnk="$(find -P "$p" -type l -print -quit 2>/dev/null)" && [ -z "$lnk" ] || return 1
    # The back-pointer names the working tree, inside the checkout.
    # Regular file first: a FIFO there would block the read.
    [ -f "$p/gitdir" ] && [ ! -L "$p/gitdir" ] || return 1
    [ "$(stat -c %s -- "$p/gitdir" 2>/dev/null || echo 99999)" -le 4097 ] || return 1   # PATH_MAX + \n
    line="$(_snap_first_line "$p/gitdir" 2>/dev/null)" || return 1
    _snap_file_is "$p/gitdir" "$(_snap_hash_str "$line"$'\n')" || return 1
    case "$line" in
      "$wsp"/?*/.git) wtrel="${line#"$wsp"/}" ;;
      "$cws"/?*/.git) [ -n "$ccommon" ] || return 1; wtrel="${line#"$cws"/}" ;;
      *) return 1 ;;
    esac
    wtrel="${wtrel%/.git}"
    case "/$wtrel/" in */../*|*/./*|*//*) return 1 ;; esac
    wt="$wsp/$wtrel"
    case "$wt/" in "$common"/*) return 1 ;; esac
    # Its `.git` file: a new record, and the bytes git writes, then and now.
    dk="${dot["+F"$'\t'"dotgit"$'\t'"$(printf '%q' "$wt/.git")"]:-}"
    [ -n "$dk" ] || return 1
    attrs="${dk##*$'\t'}"
    ok=""
    for g in "$p" ${ccommon:+"$ccommon/worktrees/$n"}; do
      h="$(_snap_hash_str "gitdir: $g"$'\n')"
      re="^file [0-7]+ $h\$"
      if [[ "$attrs" =~ $re ]] && _snap_file_is "$wt/.git" "$h"; then ok="$g"; break; fi
    done
    [ -n "$ok" ] || return 1
    # The container form names a host path too: if it exists, it must be P.
    if [ "$ok" != "$p" ] && { [ -e "$ok" ] || [ -L "$ok" ]; }; then
      [ "$(cd "$ok" 2>/dev/null && pwd -P)" = "$p" ] || return 1
    fi
    used["$dk"]=1
    added+=("$n")
  done
  # Every record accounted for by one of the worktrees above.
  for rec in "${!left[@]}"; do [ -n "${used[$rec]:-}" ] || return 1; done
  # Names are [A-Za-z0-9._-] only (checked above); the caller still scan_vis-es.
  line=""
  [ "${#added[@]}" -eq 0 ] || line="added: $(printf '%s\n' "${added[@]}" | LC_ALL=C sort | tr '\n' ' ')"
  [ "${#removed[@]}" -eq 0 ] || line="${line:+${line% }; }removed: $(printf '%s\n' "${removed[@]}" | LC_ALL=C sort | tr '\n' ' ')"
  why="They take config and hooks from the checkout's own .git"
  if [ "${#removed[@]}" -gt 0 ]; then
    [ "${#added[@]}" -eq 0 ] && why="Removed ones' git dir and .git file are gone" ||
      why="Removed ones' git dir and .git file are gone, and added ones take config and hooks from the checkout's own .git"
  fi
  echo "note: exit scan: only linked worktrees in git's standard layout changed (${line% }). $why, so this is not a finding."
}

# git_exit_scan <ws> <launch snapshot> [<logical ws>]: 0 when nothing the tripwire
# records changed, or only standard linked worktrees did (one `note:` line on
# stderr: scan_std_worktrees); 1 (warning on stderr, naming each item) when
# anything else did; 2 when the exit state could not be read, or the snapshots
# differ but nothing renders. 0 is not "safe": see LIMITS above.
# <logical ws> must be what the launch snapshot was taken with.
git_exit_scan() {
  local ws="$1" before="$2" lws="${3:-}" after changes errf reason
  errf="$(mktemp)"
  if ! after="$(git_exec_snapshot "$ws" "$lws" 2>"$errf")"; then
    reason="$(cat "$errf")"
    rm -f "$errf"
    {
      echo "WARNING: the exit scan could not read everything it checks in $ws (its git"
      echo "  dirs, its working tree and what their config names):"
      printf '%s\n' "$reason" | sed 's/^/    /'
      echo "  Git may still be able to run what the scan could not list (a hook needs only"
      echo "  search permission). Treat the checkout as untrusted: do not run git in it on"
      echo "  the host. Push with cc-push, which fetches into a separate host-only clone"
      echo "  and pushes from there:  cc-push $ws"
      echo "  (guides/cc-isolated-usage.md, \"Pushing: cc-push\")."
    } | scan_vis >&2
    return 2
  fi
  rm -f "$errf"
  # A git dir git would not accept is a finding even when it was so at launch:
  # host git would go looking for a repository elsewhere (the checkout root).
  local invalid=""
  # A pattern match, not `printf | grep -q` (pipefail: see scan_std_worktrees).
  local re=$'(^|\n)F\tgitdir-valid\t[^\t\n]*\tinvalid'
  if [[ "$after" =~ $re ]]; then
    invalid="    ! $(printf '%q' "$ws/.git") is not a valid git directory now: host git would look for a repository elsewhere (the checkout root)"
  fi
  [ "$before" != "$after" ] || [ -n "$invalid" ] || return 0
  # Only linked worktrees added or removed in git's standard layout (STANDARD
  # WORKTREES above): a note, not a finding.
  local note
  if [ -z "$invalid" ] && note="$(scan_std_worktrees "$ws" "$before" "$after" 2>/dev/null)"; then
    printf '%s\n' "$note" | scan_vis >&2
    return 0
  fi
  changes="$(scan_diff "$before" "$after")"
  if [ -n "$invalid" ]; then changes="${changes:+$changes$'\n'}$invalid"; fi
  # The snapshots differ but nothing rendered (e.g. a file changed while the
  # scan read it): that is not a clean result, so fail closed.
  if [ -z "$changes" ]; then
    echo "  the two snapshots differ but the difference could not be shown; treat the checkout as unsafe" >&2
    return 2
  fi
  {
    echo
    echo "WARNING: this session changed what HOST git reads in $ws to decide which"
    echo "  programs to run (hooks, config, attributes, submodule and nested git dirs,"
    echo "  local remotes, rebase todo lists). Any of these can make git run a program"
    echo "  as you, with your keys. Since launch (+ new, - removed, ~ changed):"
    printf '%s\n' "$changes"
    echo "  Do not run git in this checkout on the host (not even \`git status\`). Push"
    echo "  with cc-push, which fetches into a separate host-only clone and pushes from"
    echo "  there, running nothing from this checkout:  cc-push $ws"
    echo "  To use the checkout with host git again, first check each item and undo what"
    echo "  you did not make:"
    echo "    a config entry  ->  git config --file <file> --unset-all <key>"
    echo "    a hook or file  ->  rm <path> (or restore it)"
    echo "    gitdir/commondir -> .git (or its commondir) was repointed; restore it"
    echo "    gitdir-valid    -> .git's HEAD, objects/ or refs/ is missing or broken; restore it"
    echo "    root-repo       -> a HEAD+objects/ or commondir at the checkout root; remove it"
    echo "  \`git -c core.hooksPath=/dev/null -c core.fsmonitor=false push\` is NOT a safe"
    echo "  alternative: it still runs remote.*.receivepack, a repointed remote's hooks,"
    echo "  credential helpers and core.sshCommand, from included config files too."
    echo "  See guides/cc-isolated-usage.md, \"Pushing: cc-push\"."
  } | scan_vis >&2
  return 1
}

# scan_interrupted: the INT trap while the exit scan runs.
scan_interrupted() {
  {
    echo
    echo "WARNING: the exit scan was interrupted, so it checked nothing. Treat the"
    echo "  checkout as untrusted: do not run git in it on the host. Push with cc-push"
    echo "  (guides/cc-isolated-usage.md, \"Pushing: cc-push\")."
  } >&2
  exit 4
}
