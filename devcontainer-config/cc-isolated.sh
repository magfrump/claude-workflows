#!/usr/bin/env bash
# cc-isolated — launch an isolated Claude Code session in ANY project, from a
# central host-side devcontainer config (decision 016; supersedes the per-repo
# scripts/devcontainer-session.sh from decision 015).
#
# Run from the HOST (your normal WSL terminal), never from inside a session. Each
# command is on a line of its own, its description indented below it:
#   cc-isolated
#       a session for the git repo containing $PWD
#   cc-isolated ~/code/other-project
#       a session for an explicit repo
#   cc-isolated --register ~/code/api --profile python
#       SET that project's egress profile (REPLACES any previous grant, never
#       adds to it), then re-bless
#   cc-isolated --bless
#       re-bless the installed config after YOU reviewed it
#   cc-isolated --probe-only [WS]
#       recreate WS's container from the blessed config, run the boundary
#       self-probe and the mod check, record it verified live on a pass
#   cc-isolated --list
#       registered projects, blessed config, verified?
#   cc-isolated --trust-config DIGEST [WS]
#       load WS's own Claude Code settings from the next launch, after reading
#       the first-open check a launch prints (guides/cc-isolated-usage.md)
#   cc-isolated --help
#       this text
# One workspace per run: a second workspace is bad usage, exit 2, and so, before
# `--`, is a word starting with '#' (a pasted '# note': interactive zsh passes it
# as words unless interactive_comments is set), a --profile value starting
# with '#' or '-', or a --trust-config value that is not the 64-hex digest a
# launch printed. After `--`, one word only, and only when no workspace came
# before it. Name a directory called '#x' as ./#x or -- '#x'.
# Push a session's commits with cc-push, never with host git in the checkout.
#
# EXIT STATUS (the host tools' convention, decision log #58, plus two scan codes):
#   0  success; after a session: the exit scan found nothing (or only standard
#      linked worktrees, with a note on stderr), and claude's own
#      exit status is passed through — so a 1-4 from claude itself reads like
#      one of the codes below;
#   1  an error, including a launch refused because the scan's baseline could
#      not be taken (the checkout's .git unreadable, not a git dir git accepts,
#      or the root already looking like one) — 1 at launch; at exit an
#      unreadable .git is 4, and an invalid .git or a repository at the root
#      is a finding, 3;
#   2  bad usage;
#   3  the exit scan found a change the session made to what host git reads
#      (replaces claude's status);
#   4  the exit scan could not read everything, or was interrupted (replaces it).
# A clean scan is not permission to run git in the checkout:
# guides/cc-isolated-usage.md, "Known routes it does not see".
#
# WHY THE CONFIG LIVES OUTSIDE THE REPO (decision 016, H2). Under decision 015 the
# boundary config was committed inside each repo, which meant it was bind-mounted
# read-write into the container: a session could edit the boundary it ran under, and
# only the trust manifest (checked at the next rebuild) caught it. Here the config is
# installed to ~/.config/claude-devcontainer/ and passed via `--override-config`, so
# it is in no bind mount at all. Target repos get zero new files. The manifest stays
# as defence-in-depth against HOST-side tampering (e.g. a malicious npm postinstall
# running as you), not against the agent — the agent can no longer see these files.
#
# WHY THE WORKSPACE IS AN ARGUMENT, NOT $BASH_SOURCE. The 015 launcher derived its
# workspace from its own path, so running it from another repo silently opened a
# session on the WRONG repo. Here the workspace comes from the argument or $PWD, and
# the probe asserts in-container that /workspace really is the repo you asked for.
#
# Plant the canary once on the host:  touch ~/.ssh/canary
#
# BLESSED IS NOT VERIFIED. A bless hashes the installed config; it says nothing about
# whether a container built from that config actually works. Two boundary changes
# (decision log #40, #41) shipped with "needs a live-container check before bless" in
# their commit messages and were blessed without one; the bats suites cannot see a
# kernel, so four review passes could not catch it either, and sessions had no DNS
# for six days while every root-run probe passed (#44). So the launcher now keeps a
# second file next to the manifest — verified-live.sha256 — which is written ONLY by
# a passing self-probe and mod check on a container whose image bakes the hash of the manifest
# being blessed (CC_CONFIG_HASH build arg -> /etc/cc-config-hash). A launch on an
# unverified config says so, recreates the container if it was built from another
# config so the probe exercises the new config rather than an old image (--probe-only
# always recreates), and refuses to start a session unless the baked
# firewall script reached its completion marker. See guides/devcontainer-setup.md,
# "Changing the boundary".

set -euo pipefail

config_dir() {
  echo "${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}"
}

projects_dir() {
  echo "$(config_dir)/projects"
}

manifest_path() {
  echo "$(config_dir)/manifest.sha256"
}

verified_path() {
  echo "$(config_dir)/verified-live.sha256"
}

# Identity of the blessed config: a hash over the manifest itself (which already
# hashes every enforcement file). Baked into the image as /etc/cc-config-hash and
# recorded in verified-live.sha256, so "which config is this container running" and
# "which config passed a live probe" are the same 16 hex characters as `--list` shows.
blessed_hash() {
  local m
  m="$(manifest_path)"
  [ -f "$m" ] || return 1
  sha256sum < "$m" | cut -c1-16
}

# The hash a passing self-probe and mod check recorded, or empty.
verified_hash() {
  local v
  v="$(verified_path)"
  [ -f "$v" ] && tr -d '[:space:]' < "$v" || true
}

# 0 iff the last config recorded as passing a live self-probe and mod check is the blessed one.
is_verified_live() {
  local b v
  b="$(blessed_hash)" || return 1
  v="$(verified_hash)"
  [ -n "$v" ] && [ "$v" = "$b" ]
}

# Called by finish_probe once probe_boundary and probe_mods have passed. The probe has
# by then asserted that the container's baked hash equals the blessed one, so the receipt
# names a config that a real container was built from and booted with the firewall complete.
# It writes the hash that was probed: a re-bless during the run may have changed the manifest.
record_verified_live() {
  printf '%s\n' "$CC_CONFIG_HASH" > "$(verified_path)"
}

# Files whose integrity gates a container (re)build. All of them execute host-side
# or define the boundary. Keep this list and host_tool_files (below) in step with
# install.sh's PAYLOAD: a file that is installed but not hashed is an artefact
# nobody blessed (the SNI proxy shipped that way once; a bats test now pins
# PAYLOAD ⊆ this list ∪ host_tool_files, the two disjoint).
# claude-home/ — the baked skills/hooks payload (scripts 0555, the rest 0444 inside
# the image) — is hashed file by file via a sorted walk; that includes the
# .manifest install.sh writes, so re-running install.sh re-blesses by design. Paths are relative to config_dir. The per-project .profile
# files are included deliberately: a project's egress profile IS boundary config, so
# registering a new project re-blesses, and a profile file appearing by any other
# route is caught at the next launch.
enforcement_files() {
  local cfg
  cfg="$(config_dir)"
  echo "devcontainer.json"
  echo "Dockerfile"
  echo "init-firewall.sh"
  echo "cc-sni-proxy.py"
  echo "link-claude-home.sh"
  echo "cc-isolated.sh"
  # Sorted globs so the manifest is order-stable. An empty projects/ dir is normal
  # (no project has widened its egress yet), hence the -e guard on each match.
  local f
  (
    cd "$cfg" || return 0
    # `[ ! -e ] ||` rather than `[ -e ] &&`: under set -e + pipefail the latter's
    # false status on an empty glob killed this subshell before the walk below.
    for f in egress/*.txt; do [ ! -e "$f" ] || echo "$f"; done | LC_ALL=C sort
    for f in projects/*.profile; do [ ! -e "$f" ] || echo "$f"; done | LC_ALL=C sort
    # Regular files AND symlinks: install.sh's cp -r preserves links, the Dockerfile
    # COPYs them, so a repointed link would otherwise change the served payload
    # without changing the manifest (symlinks are hashed by their target text).
    if [ -d claude-home ]; then find claude-home \( -type f -o -type l \) | LC_ALL=C sort; fi
  )
}

compute_manifest() {
  local cfg f
  local -a files=()
  cfg="$(config_dir)"
  local -a links=() listing
  # Capture the listing FIRST so its exit status is checked: a process substitution
  # discards the producer's status by construction, which is how a failing glob
  # loop once truncated the list silently.
  local listing
  listing="$(enforcement_files)" || { echo "ERROR: enforcement_files failed" >&2; return 1; }
  while read -r f; do
    [ -n "$f" ] || continue
    # A symlink is recorded by its target text (a repoint changes the manifest)
    # AND, when it resolves to a regular file, by that file's content — a link to
    # a rewritten file must not stay byte-identical either.
    if [ -L "$cfg/$f" ]; then
      links+=("$f")
      [ -f "$cfg/$f" ] && files+=("$f")
    elif [ ! -f "$cfg/$f" ]; then
      echo "ERROR: enforcement file missing: $f" >&2
      return 1
    else
      files+=("$f")
    fi
  done <<< "$listing"
  [ "${#files[@]}" -gt 0 ] || { echo "ERROR: enforcement file list is empty" >&2; return 1; }
  # One sha256sum for all regular (or link-resolved) files — the claude-home walk
  # is ~100 files and a fork per file made every launch pay for it. Symlink
  # targets are emitted in sha256sum's own two-space format under a `link:` prefix
  # on the path, so the two kinds of line cannot collide.
  (
    cd "$cfg" && sha256sum "${files[@]}"
    for f in "${links[@]}"; do
      printf '%s  link:%s\n' "$(printf '%s' "$(readlink "$f")" | sha256sum | cut -d' ' -f1)" "$f"
    done
  ) | LC_ALL=C sort -k2
}

# Host-only tools (decision log row 71, amending row 45's scope). They run on the
# host, after or outside the container, so no live probe can exercise them and the
# image never copies them: they are not boundary config. They stay in install.sh's
# PAYLOAD and are hashed into their own file, host-tools.sha256, so a change to one
# leaves blessed_hash (the baked config identity), the verified-live receipt and the
# container alone. Each entry point checks the ones it executes (verify_host_tools,
# below and in cc-push.sh). Commits that change them carry `Host-tool-tested:`, not
# `Live-verified:` (hooks/live-verify-gate.sh).
host_tool_files() {
  echo "cc-exit-scan.sh"
  echo "cc-gitdir.sh"
  echo "cc-push.sh"
  echo "cc-verify.sh"
  echo "cc-first-open.sh"
}

host_tools_path() {
  echo "$(config_dir)/host-tools.sha256"
}

compute_host_tools_manifest() {
  local -a files
  local f
  mapfile -t files < <(host_tool_files)
  for f in "${files[@]}"; do
    [ -f "$(config_dir)/$f" ] || { echo "ERROR: host tool missing: $f" >&2; return 1; }
  done
  (cd "$(config_dir)" && sha256sum "${files[@]}")
}

# --- verify_host_tools: KEEP IN STEP with the copy in cc-push.sh (a test
# compares the two byte for byte). Host-only tools are not boundary config
# (decision log row 71): install.sh's bless hashes them into host-tools.sha256,
# beside manifest.sha256, and each entry point checks the files it is about to
# execute against that file BEFORE sourcing them. DIR is the directory to check:
# an entry point's own resolved directory (`--list` passes config_dir()). Only a
# repo checkout is left unchecked, and it must say so
# positively: install.sh beside the script (install.sh is never installed, it is
# not in PAYLOAD), no manifest of either kind, and not the config dir. Anything
# else is checked, so deleting manifests is not enough to opt an installed copy
# out. Prints the reason and returns 1 on any mismatch.
verify_host_tools() {
  local dir="$1" m f want have cfg
  shift
  m="$dir/host-tools.sha256"
  cfg="$(readlink -f -- "${CLAUDE_DEVC_CONFIG_DIR:-$HOME/.config/claude-devcontainer}" 2>/dev/null || true)"
  if [ -f "$dir/install.sh" ] && [ ! -e "$m" ] && [ ! -e "$dir/manifest.sha256" ] && [ "$dir" != "$cfg" ]; then
    return 0
  fi
  if [ ! -f "$m" ] || [ -L "$m" ]; then
    echo "no host-tool manifest at $m (re-run install.sh, or review the tools and bless this dir)"
    return 1
  fi
  # The manifest itself is the anomaly when it cannot be read or is not
  # sha256sum's own output; say so rather than call every tool changed.
  if [ ! -r "$m" ] || [ ! -s "$m" ] || grep -qvE '^[0-9a-f]{64}  [A-Za-z0-9._-]+$' "$m"; then
    echo "host-tool manifest $m is unreadable or malformed: inspect it before any bless overwrites it"
    return 1
  fi
  # Every file it is given is checked and every mismatch named. (A caller that
  # checks only some host tools does not see the others: the bless prints them.)
  local bad=0
  for f in "$@"; do
    if [ ! -f "$dir/$f" ] || [ -L "$dir/$f" ]; then
      echo "$dir/$f is missing or a symlink"
      bad=1
      continue
    fi
    want="$(awk -v f="$f" '$2 == f { n++; h = $1 } END { if (n == 1) print h }' "$m")"
    if [ -z "$want" ]; then
      echo "host-tool manifest $m has no entry, or more than one, for $f"
      bad=1
      continue
    fi
    have="$(sha256sum < "$dir/$f" | cut -d' ' -f1)"
    if [ "$want" != "$have" ]; then
      echo "$dir/$f changed since the last bless"
      bad=1
    fi
  done
  return "$bad"
}
# --- end verify_host_tools

# Both manifests are computed into temp files first and moved into place only when
# both succeed, so a bless that fails to compute either changes neither. The two
# same-directory renames can still split (one fails, or an interrupt lands between
# them): host-tools.sha256 is then new and manifest.sha256 old, so a launch refuses
# if the boundary changed too, and otherwise the host tools stand blessed although
# bless exited 1. Re-run the bless either way. What changed since the previous
# bless is printed first: the bless is the review, and a host-tool refusal that
# points here must not let a boundary change through unseen.
bless_manifest() {
  local new_m new_h
  mkdir -p "$(config_dir)"
  new_m="$(mktemp "$(config_dir)/.manifest.XXXXXX")" || return 1
  new_h="$(mktemp "$(config_dir)/.host-tools.XXXXXX")" || { rm -f "$new_m"; return 1; }
  if ! compute_manifest > "$new_m" || ! compute_host_tools_manifest > "$new_h"; then
    rm -f "$new_m" "$new_h"
    echo "ERROR: nothing blessed." >&2
    return 1
  fi
  local -a olds=("$(manifest_path)" "$(host_tools_path)") news=("$new_m" "$new_h")
  local i
  for i in 0 1; do
    if [ ! -f "${olds[$i]}" ]; then
      echo "No previous $(basename "${olds[$i]}"): every entry below is new to this bless."
      echo
    elif ! cmp -s "${olds[$i]}" "${news[$i]}"; then
      echo "Changed since the last bless ($(basename "${olds[$i]}")):"
      diff "${olds[$i]}" "${news[$i]}" | grep '^[<>]' || true
      echo
    fi
  done
  mv -f "$new_h" "$(host_tools_path)"
  mv -f "$new_m" "$(manifest_path)"
  echo "Blessed $(manifest_path) ($(wc -l < "$(manifest_path)") entries):"
  cat "$(manifest_path)"
  echo
  echo "Blessed host tools in $(host_tools_path) ($(wc -l < "$(host_tools_path)") entries; not boundary config, no probe needed):"
  cat "$(host_tools_path)"
  echo
  echo "Blessed config: $(blessed_hash)"
  if is_verified_live; then
    echo "Verified live:  yes (this exact config has passed a live self-probe and mod check before)"
  else
    echo "Verified live:  NO — a bless is a review, not a test. Nothing has run this config."
    echo "  Next: cc-isolated --probe-only <repo>"
    echo "        (recreates the container from it and probes as node)"
    echo "  Commits that change the boundary carry a 'Live-verified:' trailer naming this hash."
  fi
}

# The bless command for the dir being checked: names CLAUDE_DEVC_CONFIG_DIR when it
# is set, so a hint printed for a non-default dir does not bless the default one.
bless_cmd() {
  if [ -n "${CLAUDE_DEVC_CONFIG_DIR:-}" ]; then
    printf 'CLAUDE_DEVC_CONFIG_DIR=%q %s --bless' "$CLAUDE_DEVC_CONFIG_DIR" "$0"
  else
    printf '%s --bless' "$0"
  fi
}

# Returns 0 if the installed config matches the blessed manifest.
check_manifest() {
  local manifest expected actual
  manifest="$(manifest_path)"
  if [ ! -f "$manifest" ]; then
    echo "ERROR: no blessed manifest at $manifest" >&2
    echo "Review the files in $(config_dir) yourself, then run: $(bless_cmd)" >&2
    return 1
  fi
  expected="$(cat "$manifest")"
  actual="$(compute_manifest)"
  if [ "$expected" != "$actual" ]; then
    echo "ERROR: installed config changed since last bless — refusing to build/launch." >&2
    echo "Something host-side rewrote the boundary config. Review it by hand, then re-bless:" >&2
    echo "    diff -r $(config_dir) <your canonical devcontainer-config/>" >&2
    echo "    $(bless_cmd)" >&2
    diff <(echo "$expected") <(echo "$actual") >&2 || true
    return 1
  fi
}

# Resolve the target workspace to the git toplevel of the argument (or $PWD).
# Hard requirement H1: never guess, never fall back to some other repo.
resolve_workspace() {
  local start="${1:-$PWD}" top
  if [ ! -d "$start" ]; then
    echo "ERROR: not a directory: $start" >&2
    return 1
  fi
  if ! top="$(git -C "$start" rev-parse --show-toplevel 2>/dev/null)"; then
    echo "ERROR: $start is not inside a git repository." >&2
    echo "cc-isolated mounts a repo at /workspace; point it at one:" >&2
    echo "    cc-isolated /path/to/repo" >&2
    return 1
  fi
  echo "$top"
}

# Stable per-project identity, derived from the absolute path. Used for the
# container --id-label and the volume names, so two repos that merely share a
# basename (~/work/app and ~/side/app) can never collide (decision 016, H3).
project_id() {
  printf '%s' "$1" | sha256sum | cut -c1-12
}

# Fingerprint of the repo's CONTENT identity, computed identically on the host and
# inside the container. Deliberately excludes the path: inside, the toplevel is
# always /workspace. This is what catches a wrong or aliased mount.
ws_fingerprint() {
  local ws="$1" head remote
  head="$(git -C "$ws" rev-parse HEAD 2>/dev/null || echo 'no-head')"
  remote="$(git -C "$ws" config --get remote.origin.url 2>/dev/null || echo 'no-remote')"
  printf '%s|%s' "$head" "$remote" | sha256sum | cut -c1-16
}

# Egress profiles for a project, as a comma-separated string ("" = base only).
project_profile() {
  local pf
  pf="$(projects_dir)/$(project_id "$1").profile"
  if [ -r "$pf" ]; then
    tr -d '[:space:]' < "$pf"
  fi
}

# Suggest (never auto-apply) profiles from what's in the repo. Auto-applying would
# let a repo's contents choose its own egress, which is exactly the authority an
# untrusted workspace must not have.
suggest_profiles() {
  local ws="$1"
  local -a s=()
  # `if` blocks rather than `[ ... ] && s+=(...)`: under `set -e` an AND-list whose
  # test fails returns non-zero and would kill the script on a repo that simply
  # isn't a Python project.
  if [ -e "$ws/pyproject.toml" ] || [ -e "$ws/requirements.txt" ] || [ -e "$ws/setup.py" ]; then
    s+=("python")
  fi
  if [ -e "$ws/Cargo.toml" ]; then
    s+=("rust")
  fi
  # Lean: `lakefile.toml` is the current Lake manifest format and `lakefile.lean` the
  # older one; `lean-toolchain` catches a project that has one but no lakefile yet.
  if [ -e "$ws/lean-toolchain" ] || [ -e "$ws/lakefile.lean" ] || [ -e "$ws/lakefile.toml" ]; then
    s+=("lean")
  fi
  # Gradle/Android: the wrapper (gradlew) or any Gradle build script. Groovy and
  # Kotlin DSL variants both count.
  if [ -e "$ws/gradlew" ] || [ -e "$ws/build.gradle" ] || [ -e "$ws/build.gradle.kts" ] || \
     [ -e "$ws/settings.gradle" ] || [ -e "$ws/settings.gradle.kts" ]; then
    s+=("android")
  fi
  # .NET / Unity: a Unity project root (ProjectSettings/ProjectVersion.txt or
  # Packages/manifest.json) or any top-level solution/project file. compgen -G
  # is the glob test: it returns non-zero on no match without tripping set -e
  # inside an `if` condition.
  if [ -e "$ws/ProjectSettings/ProjectVersion.txt" ] || [ -e "$ws/Packages/manifest.json" ] || \
     compgen -G "$ws/*.sln" >/dev/null || compgen -G "$ws/*.csproj" >/dev/null; then
    s+=("dotnet")
  fi
  if [ ${#s[@]} -gt 0 ]; then
    (IFS=,; echo "${s[*]}")
  fi
}

register_project() {
  local ws="$1" profiles="$2" p pid prev avail ok rest
  local -a names=()
  pid="$(project_id "$ws")"
  # Validate before writing, so a bad name fails here and not at container start.
  # A name is EXACTLY the base name of a regular, non-symlink egress/NAME.txt: string
  # equality, so a path (../egress/python), a case variant, a glob or a blank item
  # never matches. Split by expansion: word splitting globbed, and `read` stops at a newline.
  for avail in "$(config_dir)"/egress/*.txt; do
    if [ -f "$avail" ] && [ ! -L "$avail" ]; then names+=("$(basename "$avail" .txt)"); fi
  done
  if [ -z "$profiles" ]; then
    echo "ERROR: --register needs --profile NAME[,NAME...]; refusing an empty grant. For base egress only, use --profile base." >&2
    return 1
  fi
  rest="$profiles,"
  while [ -n "$rest" ]; do
    p="${rest%%,*}"; rest="${rest#*,}"; ok=0
    for avail in "${names[@]}"; do [ "$p" != "$avail" ] || ok=1; done
    if [ "$ok" = 0 ]; then
      echo "ERROR: unknown egress profile $(printf %q "$p") (names must match exactly). Available:" >&2
      printf '    %s\n' "${names[@]}" >&2
      return 1
    fi
  done
  # --profile SETS the grant; it does not add to it. That is deliberate — a boundary
  # you can only ever widen is not a boundary, and hand-editing files under
  # projects/ would be the only way to narrow one. What is NOT acceptable is doing
  # it silently: re-registering to add `lean` to a project that already had `dotnet`
  # drops `dotnet`, and the symptom lands much later as a network outage inside the
  # container with nothing pointing back here. So read the previous grant first and
  # print the transition, not just the result.
  prev="$(project_profile "$ws")"
  mkdir -p "$(projects_dir)"
  printf '%s\n' "$profiles" > "$(projects_dir)/$pid.profile"
  echo "Registered $ws"
  echo "  project-id: $pid"
  if [ "$prev" = "$profiles" ]; then
    echo "  egress:     base${profiles:+,$profiles} (unchanged)"
  else
    echo "  egress:     base${prev:+,$prev}  ->  base${profiles:+,$profiles}"
    # Name what was dropped explicitly. "base,dotnet -> base,lean" is only legible
    # if you were already looking for the difference.
    for p in $(echo "$prev" | tr ',' ' '); do
      case ",$profiles," in
        *",$p,"*) ;;
        *) echo "  NOTE:       '$p' was granted before and is NOT in the new profile." ;;
      esac
    done
  fi
  echo
  echo "Re-blessing (the profile file is boundary config, so it joins the manifest)…"
  bless_manifest
  echo
  echo "Next launch rebuilds the image for the new profile."
}

list_projects() {
  local pd f pid b
  if b="$(blessed_hash)"; then
    if is_verified_live; then
      echo "Blessed config $b — verified live: yes"
    else
      echo "Blessed config $b — verified live: NO (run: cc-isolated --probe-only <repo>)"
    fi
  else
    echo "No blessed config (run devcontainer-config/install.sh)."
  fi
  # Each entry point's file list: the launcher refuses on the three files it
  # runs or sources (and only warns on cc-push); cc-push refuses on itself and
  # cc-gitdir.sh. Checked in config_dir(); an entry point checks its own dir,
  # which differs whenever the command run is not the copy in config_dir() (a
  # repo checkout, or CLAUDE_DEVC_CONFIG_DIR naming another dir or unset for a
  # custom install).
  local cfg_real lerr="" perr=""
  # Not a bare assignment: readlink -f fails when the dir's parent is missing,
  # and under set -e that would end --list silently.
  cfg_real="$(readlink -f -- "$(config_dir)")" || cfg_real="$(config_dir)"
  lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)" || true
  perr="$(verify_host_tools "$cfg_real" cc-push.sh cc-gitdir.sh)" || true
  if [ ! -e "$(host_tools_path)" ]; then
    echo "No blessed host tools (review them, then run: $(bless_cmd))."
  elif [ -z "$lerr" ] && [ -z "$perr" ]; then
    echo "Host tools — match the bless ($(host_tool_files | tr '\n' ' ' | sed 's/ $//'))"
  else
    echo "Host tools — CHANGED (review, then run: $(bless_cmd))"
    if [ -n "$lerr" ]; then
      printf '  launches refuse: %s\n' "${lerr//$'\n'/; }"
    else
      echo "  launches warn (cc-push changed) but run"
    fi
    # An intact cc-push refuses on this; a copy that dropped its own check would
    # not, so the line says what to do rather than predicting what cc-push does.
    if [ -n "$perr" ]; then printf '  cc-push: CHANGED — do not run it until re-blessed (an intact copy refuses): %s\n' "${perr//$'\n'/; }"; fi
  fi
  echo
  pd="$(projects_dir)"
  if [ ! -d "$pd" ] || ! compgen -G "$pd/*.profile" > /dev/null; then
    echo "No projects registered (all run with the base egress profile)."
    return 0
  fi
  printf '%-14s  %s\n' "PROJECT-ID" "EGRESS (base + …)"
  for f in "$pd"/*.profile; do
    pid="$(basename "$f" .profile)"
    printf '%-14s  %s\n' "$pid" "$(tr -d '[:space:]' < "$f")"
  done
  echo
  echo "Project-ids are sha256 prefixes of the repo's absolute path."
}

# The rebuild instruction printed by every "this container is not the one you
# blessed" error. $1 = workspace, $2.. = the devcontainer CLI args.
#
# WHY THIS IS NOT A BARE `devcontainer up` STRING. devcontainer.json reads
# CC_PROJECT_ID, CC_PROJECT_NAME, CC_CONFIG_DIR, CC_EGRESS_PROFILE and CC_CONFIG_HASH
# through `${localEnv:...}`, and main() is the only thing that sets them. A bare
# `devcontainer up --remove-existing-container` copied out of an error message and
# run from your own shell therefore resolves them all to the EMPTY string: an empty
# CC_EGRESS_PROFILE/CC_CONFIG_HASH bakes base-only egress and an empty
# /etc/cc-config-hash (a silently NARROWER boundary — nothing fails closed, nothing
# warns; measured 2026-09-15: a re-registered `lean` profile had no effect for
# exactly this reason, base's 9 names instead of base+lean's 14); an empty
# CC_PROJECT_ID mounts the SHARED `cc--claude-config` volume; an empty CC_CONFIG_DIR
# points the build at /Dockerfile.
#
# The remaining localEnv reads are not emitted on purpose: TZ has a default in
# devcontainer.json, and OPENROUTER_API_KEY / GH_TOKEN are opt-in credentials the
# user exports themselves — printing them would put secrets on the terminal.
#
# So: name the launcher first, because it is the path that cannot get this wrong, and
# if the by-hand form is used at all, emit it with EVERY launcher-set assignment
# already filled in. Values and args are shell-quoted (printf %q) so a workspace path
# with spaces or metacharacters copies out as one word, never as shell source.
rebuild_hint() {
  local ws="$1" var assigns=""
  shift
  # Two steps, not a bare relaunch: a plain launch recreates only when the baked
  # config hash differs, so a fail-closed container built from the blessed config
  # would be reused, not recovered. --probe-only always recreates, and exits
  # non-zero on a failed probe, so the `&&` never starts a session after one.
  # The explanation is on its own line, not a trailing `# ...`: interactive zsh
  # without interactivecomments would pass those words to step 2 as arguments.
  echo "    cc-isolated --probe-only $(printf '%q' "$ws") && cc-isolated $(printf '%q' "$ws")" >&2
  echo "      (the supported path: recreates the container from the blessed config, re-probes, then launches)" >&2
  echo "  or by hand — ALL of these assignments are required, devcontainer.json reads them via localEnv:" >&2
  for var in CC_PROJECT_ID CC_PROJECT_NAME CC_CONFIG_DIR CC_EGRESS_PROFILE CC_CONFIG_HASH CC_MEMORY_DIR; do
    assigns+="$var=$(printf '%q' "${!var:-}") "
  done
  echo "    ${assigns}\\" >&2
  echo "      devcontainer up --remove-existing-container$(printf ' %q' "$@")" >&2
}

# 0 iff the running container's baked config hash equals the blessed one.
container_config_matches() {
  local have
  have="$(devcontainer exec "$@" cat /etc/cc-config-hash 2>/dev/null | tr -d '[:space:]' || true)"
  [ -n "${CC_CONFIG_HASH:-}" ] && [ "$have" = "$CC_CONFIG_HASH" ]
}

# In-container boundary self-probe. Must pass before claude starts; finish_probe follows it.
probe_boundary() {
  local ws="$1" host_home="${2:-$HOME}"
  local failures=0 pid expected_fp actual_fp
  pid="$(project_id "$ws")"
  local dc=(--workspace-folder "$ws"
            --override-config "$(config_dir)/devcontainer.json"
            --id-label "cc-project=$pid")

  # H1: host home (and the planted ~/.ssh/canary) must be invisible inside.
  # host_home is passed as a positional arg (expands to $1 in the CONTAINER), not
  # interpolated into the shell string — so a home path containing shell
  # metacharacters can never become shell source (VULN-02 / decision 018).
  # shellcheck disable=SC2016  # single-quoted on purpose: $1 expands in the CONTAINER
  if ! devcontainer exec "${dc[@]}" \
      bash -c '! test -e "$1/.ssh/canary" && ! test -d "$1"' _ "$host_home"; then
    echo "PROBE FAIL (H1): host home or ~/.ssh/canary is visible inside the container" >&2
    failures=$((failures + 1))
  fi

  # Egress: default-deny firewall must be live (example.com unreachable).
  if ! devcontainer exec "${dc[@]}" \
      bash -c "! curl --connect-timeout 5 -s https://example.com >/dev/null 2>&1"; then
    echo "PROBE FAIL (egress): container reached https://example.com — firewall not enforcing" >&2
    failures=$((failures + 1))
  fi

  # Workspace identity: /workspace must be a git toplevel AND be the repo we meant.
  # This is what catches an --id-label alias silently attaching us to another
  # project's container (decision 016 stress test, Failure-driven).
  expected_fp="$(ws_fingerprint "$ws")"
  # shellcheck disable=SC2016  # single-quoted on purpose: this expands in the CONTAINER, not here
  actual_fp="$(devcontainer exec "${dc[@]}" bash -c '
      set -e
      [ "$(git -C /workspace rev-parse --show-toplevel 2>/dev/null)" = "/workspace" ] || exit 1
      head=$(git -C /workspace rev-parse HEAD 2>/dev/null || echo no-head)
      remote=$(git -C /workspace config --get remote.origin.url 2>/dev/null || echo no-remote)
      printf "%s|%s" "$head" "$remote" | sha256sum | cut -c1-16
  ' 2>/dev/null | tr -d '\r\n' || true)"
  if [ "$actual_fp" != "$expected_fp" ]; then
    echo "PROBE FAIL (workspace): /workspace is not the repo you asked for." >&2
    echo "  expected fingerprint $expected_fp (from $ws)" >&2
    echo "  container reports    ${actual_fp:-<none>}" >&2
    failures=$((failures + 1))
  fi
  if [ "$expected_fp" = "$(printf 'no-head|no-remote' | sha256sum | cut -c1-16)" ]; then
    echo "WARNING: $ws has no commits and no remote — the workspace-identity check is weak." >&2
  fi

  # H6: this project's ~/.claude volume must not be shared with another project.
  # First run stamps the volume; later runs assert the stamp matches.
  # The expected id is the HOST's $pid, passed as a positional arg ($1 in the
  # CONTAINER) the way H1/provenance pass theirs. It used to be the container's own
  # $CC_PROJECT_ID, which made the check self-referential: an empty or wrong
  # containerEnv stamped/compared "" = "" (or wrong = wrong) and passed (audit
  # 2026-09-18, D2). The container's CC_PROJECT_ID must also equal it, since the
  # volume name is derived from the same localEnv value.
  # shellcheck disable=SC2016  # single-quoted on purpose: $1 expands in the CONTAINER
  if ! devcontainer exec "${dc[@]}" bash -c '
      m=/home/node/.claude/.cc-project-id
      [ -n "$1" ] && [ "${CC_PROJECT_ID:-}" = "$1" ] || exit 1
      if [ -f "$m" ]; then
        [ "$(cat "$m")" = "$1" ]
      else
        printf "%s" "$1" > "$m"
      fi
  ' _ "$pid"; then
    echo "PROBE FAIL (H6): /home/node/.claude belongs to a DIFFERENT project (or the" >&2
    echo "  container's CC_PROJECT_ID is not '$pid') — this container may be sharing a" >&2
    echo "  credential/memory volume across projects." >&2
    failures=$((failures + 1))
  fi

  # Image provenance: the container must have been built from the CENTRAL Dockerfile.
  # Only it creates /usr/local/share/cc-egress/ and bakes /etc/cc-egress-profile. If
  # the CLI ever resolves the build against the target repo again (the bug that made
  # a repo's own .devcontainer/Dockerfile get built instead — silently baking that
  # repo's agent-writable init-firewall.sh), these are absent or the profile is wrong,
  # and we refuse rather than hand the agent a boundary it wrote itself.
  local want_profile="${CC_EGRESS_PROFILE:-}"
  # want_profile is passed as a positional arg (expands to $1 in the CONTAINER),
  # not interpolated into the shell string (VULN-02 / decision 018).
  # shellcheck disable=SC2016  # single-quoted on purpose: $1 expands in the CONTAINER
  if ! devcontainer exec "${dc[@]}" bash -c '
      test -r /usr/local/share/cc-egress/base.txt &&
      test -r /etc/cc-egress-profile &&
      [ "$(tr -d "[:space:]" < /etc/cc-egress-profile)" = "$1" ]' _ "$want_profile"; then
    echo "PROBE FAIL (image provenance): this container was NOT built from the central" >&2
    echo "  Dockerfile at $(config_dir) (missing /usr/local/share/cc-egress, or its baked" >&2
    echo "  egress profile is not '${want_profile:-<base only>}'). Refusing: the boundary in this image is" >&2
    echo "  not the one you blessed. Recreate it with:" >&2
    rebuild_hint "$ws" "${dc[@]}"
    failures=$((failures + 1))
  fi

  # Config identity: the image must have been built from the config that is blessed
  # NOW. `devcontainer up` reuses an existing container and never rebuilds, so after
  # a re-bless the running container is silently the OLD boundary until someone
  # passes --remove-existing-container; main() does that when this check fails.
  local want_hash="${CC_CONFIG_HASH:-}" have_hash
  have_hash="$(devcontainer exec "${dc[@]}" cat /etc/cc-config-hash 2>/dev/null | tr -d '[:space:]' || true)"
  if [ -z "$want_hash" ] || [ "$have_hash" != "$want_hash" ]; then
    echo "PROBE FAIL (config identity): this container was built from config '${have_hash:-<none>}'," >&2
    echo "  but the blessed config is '${want_hash:-<none>}'. The boundary it runs is not the one" >&2
    echo "  you blessed. Recreate it with:" >&2
    rebuild_hint "$ws" "${dc[@]}"
    failures=$((failures + 1))
  fi

  # Firewall completion: the baked init-firewall.sh must have reached its sentinel on
  # its LAST run. It fails closed, and a closed container passes every egress check
  # above while `node` has no DNS and no HTTPS — the 2026-09-09 outage looked exactly
  # like a healthy boundary from here. The marker is root-only and removed before
  # every flush, so it vouches for the current ruleset, not an earlier one.
  if ! devcontainer exec "${dc[@]}" test -f /run/cc-firewall/complete; then
    echo "PROBE FAIL (firewall): init-firewall.sh did not complete on this container." >&2
    echo "  It fails CLOSED, so egress looks denied — but node has no network either." >&2
    echo "  Read its output (devcontainer up / postStartCommand log), or re-run it inside:" >&2
    echo "    sudo /usr/local/bin/init-firewall.sh" >&2
    failures=$((failures + 1))
  fi

  if [ "$failures" -gt 0 ]; then
    echo "Boundary self-probe FAILED ($failures) — not starting Claude Code." >&2
    return 1
  fi
}

# Does the Claude Code about to run refuse mods? It may have updated itself since the image
# build checked. Not part of probe_boundary, whose failure makes main re-run init-firewall.sh.
# $1 = workspace, $2.. = the devcontainer CLI args. Judged by exit status, never by text.
probe_mods() {
  local ws="$1" out rc=0 why="could not tell whether mods are refused"
  shift
  echo "Checking that Claude Code refuses mods (this can take about 65 seconds, or your CC_MOD_CHECK_TIMEOUT plus 5) …"
  out="$(devcontainer exec "$@" /opt/claude-workflows/scripts/cc-mod-check.sh 2>&1)" || rc=$?
  if [ "$rc" -eq 0 ]; then printf '%s\n' "$out" | scan_vis; return 0; fi
  case "$rc" in
    3) why="a mod loaded" ;;
    126|127) why="the check script is missing or cannot run: run devcontainer-config/install.sh first" ;;
  esac
  printf 'PROBE FAIL (mods): %s (cc-mod-check.sh exit %s)\n%s\n' "$why" "$rc" "$out" | scan_vis >&2
  echo "  If a 'way forward' line is shown above, do that first. If the refusal stays, recreate the container" >&2
  echo "  (this ends any session running in it), which goes back to the image's own Claude Code:" >&2
  rebuild_hint "$ws" "$@"
  echo "  If it updates itself and is refused again, stop the updates: in the claude-workflows repo add" >&2
  echo "    \"DISABLE_AUTOUPDATER\": \"1\"  to containerEnv in devcontainer-config/devcontainer.json," >&2
  echo "  commit, and run devcontainer-config/install.sh (guides/devcontainer-setup.md, \"When the mod check fails\")." >&2
  echo "Mod check FAILED — not starting Claude Code." >&2
  return 1
}

# After a passing probe_boundary, on a launch and on --probe-only. Same arguments as probe_mods.
finish_probe() {
  probe_mods "$@" || return 1
  if ! record_verified_live; then
    echo "ERROR: could not write $(verified_path) — not starting Claude Code. Make it writable, then rerun." >&2
    return 1
  fi
  echo "Boundary self-probe and mod check passed (canary invisible · egress default-deny · workspace identity · volume not shared · image from central Dockerfile · config $CC_CONFIG_HASH · firewall complete · mods refused)."
  echo "Recorded config $CC_CONFIG_HASH as verified live in $(verified_path)."
}

# The session-exit scan (git_exec_snapshot, git_exit_scan, scan_interrupted,
# logical_workspace and their helpers) lives in cc-exit-scan.sh, next to this
# file. readlink -f: the command on PATH is a symlink to the installed copy.
# It, the cc-gitdir.sh it sources and the first-open check (cc-first-open.sh) are
# host tools, checked against host-tools.sha256 first: sourcing runs a file's top
# level. When the check fails neither is loaded, and main refuses every action but --bless and --list
# (--help and usage errors are answered first; neither touches the scan).
CC_ISOLATED_DIR="$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")"
HOST_TOOLS_ERR=""
if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then
  # shellcheck source=cc-exit-scan.sh
  source "$CC_ISOLATED_DIR/cc-exit-scan.sh"
  # shellcheck source=cc-first-open.sh
  source "$CC_ISOLATED_DIR/cc-first-open.sh"
else
  HOST_TOOLS_ERR="${HOST_TOOLS_ERR:-host-tool check failed}"
fi

# usage: the header comment block, from line 2 to the first line that is not a
# comment (cc-push's approach), so it cannot end mid-sentence when the block grows.
usage() {
  awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "${BASH_SOURCE[0]}"
}

# One workspace per run. A pasted copyable line with a trailing '# note' reaches
# the launcher as extra words: interactive zsh treats '#' as a comment only under
# `setopt interactive_comments`, which is off by default. The parser used to keep
# the LAST positional, so the note's last word became the workspace. Now a second
# workspace, a word starting with '#', a --profile value starting with '#' or
# '-', or a --trust-config value that is not a 64-hex digest is a usage error
# raised while parsing, before main's first refusal (the host-tool check) or
# any action. Values are printed with %q: they are untrusted text going to a
# terminal. $1: the message; the remaining arguments: hint lines.
arg_usage_error() {
  printf 'ERROR: %s\n' "$1" >&2
  shift
  [ $# -eq 0 ] || printf '  %s\n' "$@" >&2
  usage >&2
  exit 2
}

pasted_note_error() {  # $1: the word starting with '#'; $2: what it was read as
  arg_usage_error "$(printf '%q is not %s; it looks like a pasted comment.' "$1" "$2")" \
    "Interactive zsh passes a trailing '# ...' note as arguments unless" \
    "'setopt interactive_comments' is on. Rerun without the note."
}

two_workspaces() {
  arg_usage_error "$(printf 'two workspaces given: %q and %q. cc-isolated takes one.' "$1" "$2")" \
    "A pasted line with a trailing note, or a path with an unquoted space, does this."
}

# --- Auto memory: private per-project repo, reviewed by the human (2026-12) ----
# Claude Code's auto memory is pointed (managed autoMemoryDirectory) at
# /claude-memory, a bind mount of $(memory_root PID)/tree on the host. The git
# directory for it is $(memory_root PID)/git: host-only, outside every mount, so
# a session can write memory files but never the repository's config, hooks,
# objects or index. Every session's changes are shown to the human (of a tree it
# cannot vouch for, only the reason) and kept (committed as shown) or discarded
# (moved aside) before the next session loads them; with no terminal at launch they
# are discarded. Text written after that is caught only at the next review.
#
# Hostile shapes a session can leave in the tree, and why each is handled here:
#   - a .gitignore hiding a file from review: changes are staged with add -f;
#   - a .gitattributes marking files binary or naming a driver: --text, --no-textconv,
#     --no-ext-diff, no global/system config; or making git store other text than the
#     file holds (ident, eol, an encoding): the store's info/attributes outranks it;
#   - terminal escape codes that hide lines: the diff goes through cat -v;
#   - a symlink (to a file the review never shows), an embedded .git (a gitlink hides
#     its content), a FIFO, device or unlistable folder, a path git cannot open, more
#     than git compares in seconds, or a .gitattributes too slow to match: discarded, never kept.
memory_root() {
  printf '%s/%s\n' "${CC_MEMORY_ROOT:-${XDG_STATE_HOME:-$HOME/.local/state}/claude-devcontainer/memory}" "$1"
}

# Git on ROOT/git with ROOT/tree as the work tree (a later --work-tree in ARGS wins), without the caller's GIT_
# variables, which could run code or change what is shown. git add gets 30 seconds: one short line in a
# .gitattributes can keep it busy for hours. It runs from ROOT/git, since `git diff` reads
# .gitattributes below its current folder. Its index is this launcher's own: a second one cannot reset it midway.
mgit() {
  local r=$1 most=0; [ "$2" != add ] || most=30; shift   # 0: no limit, so a paused terminal cannot end a diff
  # shellcheck disable=SC2046 # one word for each exported GIT_ variable, as in -uGIT_DIR
  env -u PAGER $(compgen -P -u -e GIT_) \
    GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null GIT_CONFIG_NOSYSTEM=1 \
    GIT_ATTR_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0 GIT_OPTIONAL_LOCKS=0 GIT_INDEX_FILE="$r/git/index.$$" \
    timeout --foreground "$most" git -C "$r/git" --git-dir="$r/git" --work-tree="$r/tree" \
      -c core.hooksPath=/dev/null -c core.fsmonitor=false -c core.attributesFile=/dev/null \
      -c core.excludesFile=/dev/null -c commit.gpgSign=false -c core.pager=cat \
      -c user.name=cc-isolated -c user.email=cc-isolated@localhost "$@"
}

# memory_prepare PID: make or refresh ROOT/git and ROOT/tree, and export CC_MEMORY_DIR for devcontainer.json's mount.
memory_prepare() {
  local r; r="$(memory_root "$1")"
  ( umask 077; mkdir -p "$r" ) || return 1
  if [ -L "$r/git" ] || [ -L "$r/tree" ]; then
    echo "ERROR: $r/git or $r/tree is a symlink; refusing to use the memory store." >&2; return 1
  fi
  if [ ! -d "$r/git" ]; then
    mkdir -p "$r/tree" "$r/git" || return 1
    mgit "$r" init -q --template= >/dev/null || { rmdir "$r/git" 2>/dev/null; return 1; }   # so the next launch tries again
    mgit "$r" commit -q --allow-empty -m "memory store created" || return 1
  fi
  mkdir -p "$r/tree" "$r/git/info" && echo '* -ident -text -eol -working-tree-encoding -filter' > "$r/git/info/attributes.$$" && mv -f "$r/git/info/attributes.$$" "$r/git/info/attributes" || return 1
  find "$r/git" -maxdepth 1 -name 'index*' -mmin +60 -delete 2>/dev/null || :   # mostly from ended launchers; a review or discard makes its own again
  CC_MEMORY_DIR="$r/tree"; export CC_MEMORY_DIR
}

# Move ROOT/tree's contents aside and refill it from HEAD. A running container has the folder itself
# mounted, so the folder stays, and git works beside it: a link or FIFO put in there could lead git outside or hang it.
memory_discard() {
  local r=$1 dest; dest="$r/discarded/$(date -u +%Y%m%dT%H%M%SZ).$$"
  chmod u+rwx "$r/tree" && find "$r/tree" -mindepth 1 -maxdepth 1 -type d ! -perm -u=rwx -exec chmod u+rwx {} + 2>/dev/null || :   # moving a folder needs write access to it
  mkdir -p "$dest" "$dest.new" && find "$r/tree" -mindepth 1 -maxdepth 1 -exec mv -t "$dest" -- {} + && mgit "$r" read-tree HEAD &&
    mgit "$r" --work-tree="$dest.new" checkout-index -a && find "$dest.new" -mindepth 1 -maxdepth 1 -exec mv -f -t "$r/tree" -- {} + &&
    rmdir "$dest.new" || { rm -rf -- "$dest.new"; echo "memory: the discard did not finish; anything it moved is in $dest" >&2; return 1; }
  echo "memory: changes discarded; the old tree is kept at $dest"
}

# memory_review PID MODE. MODE start: no terminal means discard. MODE exit: no
# terminal means leave the changes for the next launch's review. Non-zero: not finished.
# main calls it with `||`, which turns errexit off in here, so a failed step must return.
memory_review() {
  local pid=$1 mode=$2 r ans odd total tree max=200000 limit=500000 most=5000 d=(diff --text --no-textconv --no-ext-diff HEAD)
  r="$(memory_root "$pid")"
  [ -d "$r/git" ] && [ -d "$r/tree" ] || return 0
  # Shape first: git shows no new FIFO or device, and waits forever on a FIFO named .gitattributes beside a file it stages.
  odd="$(find "$r/tree" -mindepth 1 \( -iname .git -o \( ! -type f ! -type d \) \) -print -quit 2>/dev/null)" || odd=${odd:-$r/tree}
  [ -z "$odd" ] || { echo "memory: the tree holds a symlink, special file, .git or unlistable folder ($(printf %q "${odd#"$r"/}")), which review cannot vouch for."; memory_discard "$r"; return; }
  find "$r/tree" -mindepth 1 \( -type d -printf '0\n' -o -printf '%s\n' \) | awk -v limit="$limit" -v most="$most" '{ s += $1 } END { exit (s > limit || NR > most) }' || { echo "memory: the tree is over $limit bytes or $most files and folders, too big to review, or its size could not be read."; memory_discard "$r"; return; }   # git reads files whole, sparse ones too
  mgit "$r" read-tree HEAD || return 1   # a fresh index: with the last one, git add can skip a file whose size and times look the same
  odd=$(mgit "$r" add -f -A -- . 2>&1) && [ -z "$odd" ] && tree=$(mgit "$r" write-tree) || { echo "memory: could not stage the tree; discarding it." >&2; memory_discard "$r"; return; }   # git only warns about a path too long to open
  if mgit "$r" diff --quiet HEAD "$tree" --; then return 0; fi
  echo "== Claude's auto memory for this project changed since it was last reviewed:"
  mgit "$r" diff --stat --text HEAD "$tree" -- | cat -v || return 1
  total=$(mgit "$r" "${d[@]}" "$tree" -- | cat -v | wc -c) || return 1
  mgit "$r" "${d[@]}" "$tree" -- | cat -v | { head -c "$max" && cat >/dev/null; } || return 1   # cat: an unread pipe ends in 141
  echo
  [ "$total" -le "$max" ] || echo "memory: this change is too long to show in full: the last $((total - max)) of its $total bytes are not shown above. The files are in $r/tree; read them in an editor, not with cat."
  if [ -n "${CC_MEMORY_ANSWER:-}" ]; then ans=$CC_MEMORY_ANSWER
  elif [ -t 0 ] && [ -t 1 ]; then
    printf 'Keep these memories? [k]eep / [d]iscard (default discard; discarded trees are kept aside): '
    IFS= read -r ans || ans=d
  elif [ "$mode" = exit ]; then
    echo "memory: no terminal; leaving the changes for review at the next launch."; return 0
  else
    ans=d
  fi
  case "$ans" in
    k|K|keep)
      if tree=$(mgit "$r" commit-tree -p HEAD -m "memory: kept after review ($mode, $(date -u +%Y-%m-%dT%H:%MZ))" "$tree") && mgit "$r" update-ref HEAD "$tree"; then
        echo "memory: kept."
      else
        echo "memory: commit failed; discarding instead." >&2; memory_discard "$r"
      fi ;;
    *) memory_discard "$r" ;;
  esac
}

main() {
  local ws_arg="" ws_given=0 profiles="" action="launch" fo_digest="" trc=0

  while [ $# -gt 0 ]; do
    case "$1" in
      --bless)      action="bless"; shift ;;
      --probe-only) action="probe"; shift ;;
      --register)   action="register"; shift ;;
      --list)       action="list"; shift ;;
      --trust-config) [ $# -ge 2 ] || arg_usage_error "--trust-config needs the digest a launch printed."
                    # Checked here, as --profile's value is: a note's later words must never act as flags.
                    case "$2" in \#*) pasted_note_error "$2" "a digest" ;; esac
                    [[ "$2" =~ ^[0-9a-f]{64}$ ]] || arg_usage_error "$(printf -- '--trust-config needs the 64-hex digest a launch printed, not %q.' "$2")"
                    action="trust"; fo_digest="$2"; shift 2 ;;
      --profile)
        # A bare trailing --profile used to die silently in `shift 2` under set -e.
        if [ $# -lt 2 ]; then
          echo "ERROR: --profile needs a value, e.g. --profile python (comma-separate several)." >&2
          usage >&2
          exit 2
        fi
        # A '#' value is a pasted note whose later words would be read as flags
        # (`--profile '#' --bless` ran a bless); a '-' value is a flag swallowed.
        case "$2" in
          \#*) pasted_note_error "$2" "an egress profile" ;;
          -*)  arg_usage_error "$(printf -- '--profile needs a value, not the flag %q.' "$2")" ;;
        esac
        profiles="$2"; shift 2 ;;
      --help|-h)    usage; exit 0 ;;
      --)           shift; break ;;
      -*)           echo "ERROR: unknown flag: $1" >&2; usage >&2; exit 2 ;;
      # Checked at the first word of a note, so the note's later words are never
      # parsed as flags (`cc-isolated  # --bless` ran a bless). A '#' taken as
      # --profile's value is refused above. A directory named so: ./#x or -- '#x'.
      \#*)          pasted_note_error "$1" "a workspace" ;;
      *)
        [ "$ws_given" = 0 ] || two_workspaces "$ws_arg" "$1"
        ws_arg="$1"; ws_given=1; shift ;;
    esac
  done
  # After `--`: at most one word, and only when no workspace came before it
  # (cc-push's rule). Everything after `--` used to be dropped, so `-- WS` opened
  # $PWD (or the workspace named before `--`) instead of WS.
  if [ $# -gt 0 ]; then
    [ "$ws_given" = 0 ] || two_workspaces "$ws_arg" "$1"
    [ $# -eq 1 ] || two_workspaces "$1" "$2"
    ws_arg="$1"
  fi

  if [ -n "$HOST_TOOLS_ERR" ] && [ "$action" != "bless" ] && [ "$action" != "list" ]; then
    echo "ERROR: host-tool check failed — refusing to launch, probe, register or acknowledge:" >&2
    while IFS= read -r line; do printf '  %s\n' "$line"; done <<< "$HOST_TOOLS_ERR" >&2
    # Never let this refusal hide a boundary change: run the boundary check too, and
    # show its diff, before pointing at a bless that would accept both.
    local line boundary_note="The boundary config is unchanged: the re-bless changes no boundary state, so it causes no rebuild (a config not yet verified live is still probed at its next launch, as before)."
    if ! CLAUDE_DEVC_CONFIG_DIR="$CC_ISOLATED_DIR" check_manifest; then
      boundary_note="The BOUNDARY config changed too (above). Review that diff as well: the re-bless accepts both, and the next launch then rebuilds and probes."
    fi
    local push_err
    # Only a cc-push.sh-specific reason: a manifest-level one is already above.
    if ! push_err="$(verify_host_tools "$CC_ISOLATED_DIR" cc-push.sh)" && [[ "$push_err" == *cc-push.sh* ]]; then
      printf '  also changed — do not run cc-push until re-blessed: %s\n' "${push_err//$'\n'/; }" >&2
    fi
    echo "  Review the host tools in $CC_ISOLATED_DIR, then re-bless (it prints what changed):" >&2
    printf '    %s\n' "$(CLAUDE_DEVC_CONFIG_DIR="$CC_ISOLATED_DIR" bless_cmd)" >&2
    echo "  $boundary_note" >&2
    exit 1
  fi
  # cc-push is not executed by the launcher, so a change to it never blocks a launch,
  # but the launcher still says so: cc-push's self-check cannot catch a tampered
  # cc-push that skips it.
  local push_err
  if [ "$action" != "bless" ] && [ "$action" != "list" ] \
     && ! push_err="$(verify_host_tools "$CC_ISOLATED_DIR" cc-push.sh)"; then
    echo "WARNING: $push_err — do not run cc-push until you have reviewed it and re-blessed." >&2
  fi

  if ! command -v devcontainer >/dev/null 2>&1 && [ "$action" != "bless" ] && [ "$action" != "list" ]; then
    echo "ERROR: devcontainer CLI not found. Install on the HOST with:" >&2
    echo "    npm install -g @devcontainers/cli" >&2
    exit 1
  fi

  case "$action" in
    bless) bless_manifest; exit 0 ;;
    list)  list_projects;  exit 0 ;;
  esac

  local ws pid
  ws="$(resolve_workspace "$ws_arg")"
  pid="$(project_id "$ws")"

  if [ "$action" = "register" ]; then
    register_project "$ws" "$profiles"
    exit 0
  fi
  if [ "$action" = "trust" ]; then fo_trust "$ws" "$pid" "$fo_digest" || trc=$?; exit "$trc"; fi

  # Egress profile is read from HOST-side registration only — never from the repo.
  local eff_profile suggestion
  eff_profile="$(project_profile "$ws")"
  if [ -z "$eff_profile" ]; then
    suggestion="$(suggest_profiles "$ws")"
    if [ -n "$suggestion" ]; then
      echo "NOTE: $ws is unregistered — running with the base egress profile only."
      echo "      Its contents suggest: --profile $suggestion"
      echo "      To grant that: cc-isolated --register $(printf %q "$ws") --profile $suggestion"
    fi
  fi

  CC_PROJECT_ID="$pid"
  CC_PROJECT_NAME="$(basename "$ws")"
  CC_EGRESS_PROFILE="$eff_profile"
  # devcontainer.json anchors build.dockerfile/build.context to this. It MUST be
  # absolute: under --override-config the CLI resolves relative build paths against
  # the *target repo's* .devcontainer/, not against the config dir (see the comment
  # in devcontainer.json). Unset, the build context would silently become the repo.
  CC_CONFIG_DIR="$(config_dir)"
  export CC_PROJECT_ID CC_PROJECT_NAME CC_EGRESS_PROFILE CC_CONFIG_DIR
  # Auto memory's host store; devcontainer.json bind-mounts CC_MEMORY_DIR.
  memory_prepare "$pid" || { echo "ERROR: could not prepare the auto-memory store for $ws" >&2; return 1; }

  if [ ! -f "$HOME/.ssh/canary" ]; then
    echo "WARNING: no ~/.ssh/canary on the host — the H1 probe is weaker without it." >&2
    echo "Plant it once with: touch ~/.ssh/canary" >&2
  fi

  check_manifest

  # Baked into the image (devcontainer.json build arg) and compared by the probe.
  CC_CONFIG_HASH="$(blessed_hash)"
  export CC_CONFIG_HASH

  local dc=(--workspace-folder "$ws"
            --override-config "$(config_dir)/devcontainer.json"
            --id-label "cc-project=$pid")

  # The first-open check (cc-first-open.sh): before `devcontainer up` and the baseline.
  if [ "$action" = "launch" ]; then fo_launch "$ws" "$pid" || true; fi  # errexit off, as for fo_trust; FO_CLAUDE stays narrowed
  # Baseline for the exit scan, taken before the container is (re)started. A repo
  # whose .git cannot be read here could not be scanned at exit either, so refuse.
  # The reason can name files an earlier session chose, so it goes through scan_vis.
  local git_before="" snap_err lws
  lws="$(logical_workspace "$ws_arg" "$ws")"
  if [ "$action" = "launch" ]; then
    snap_err="$(mktemp)"
    # A .git git would not accept, or a root that looks like a git dir, is refused
    # rather than recorded: as the baseline it would hide a plant already there
    # (an earlier session's emptied HEAD, a repository at the root) from the scan.
    if ! launch_gitdir_ok "$ws" 2>"$snap_err"; then
      {
        echo "ERROR: refusing to launch on $ws: $(cat "$snap_err")."
        echo "  The session-exit scan compares against the checkout as it is at launch, so"
        echo "  this state would become its baseline and go unreported. Restore .git"
        echo "  (compare with a fresh clone) or remove what is at the checkout root, then"
        echo "  rerun. Do not run host git in the checkout meanwhile."
      } | scan_vis >&2
      rm -f "$snap_err"
      exit 1
    fi
    if ! git_before="$(git_exec_snapshot "$ws" "$lws" 2>"$snap_err")"; then
      {
        echo "ERROR: could not snapshot $ws/.git for the session-exit scan: $(cat "$snap_err")"
        echo "  cc-isolated checks at exit that the session changed nothing host git reads to"
        echo "  decide what to run; without a complete baseline it cannot. Fix the checkout"
        echo "  (an unreadable or unlistable path above), then rerun."
      } | scan_vis >&2
      rm -f "$snap_err"
      exit 1
    fi
    rm -f "$snap_err"
  fi

  if ! is_verified_live; then
    echo "NOTE: blessed config $CC_CONFIG_HASH has NOT been verified in a live container."
    echo "      This run is that verification: the container is recreated if it was built"
    echo "      from another config, and the self-probe (including the node-run firewall"
    echo "      probes) and the mod check must pass before anything starts. A pass records the hash in"
    echo "      $(verified_path)."
  fi

  echo "Project: $ws  (id $pid, egress base${eff_profile:+,$eff_profile}, config $CC_CONFIG_HASH)"
  if [ "$action" = "probe" ]; then
    # --probe-only is the verification command, so it always recreates: probing a
    # container left over from an earlier config would verify the wrong boundary.
    devcontainer up --remove-existing-container "${dc[@]}"
    probe_boundary "$ws"
    finish_probe "$ws" "${dc[@]}"
    exit 0
  fi

  devcontainer up "${dc[@]}"

  # `devcontainer up` never rebuilds an existing container. If the config was
  # re-blessed since this one was built, it is running the previous boundary;
  # recreate it (the ~/.claude volume and the repo are unaffected).
  if ! container_config_matches "${dc[@]}"; then
    echo "Blessed config changed since this container was built — rebuilding it."
    devcontainer up --remove-existing-container "${dc[@]}"
  fi

  # `devcontainer up` on an already-running container skips postStartCommand, so a
  # failed earlier start can leave the firewall unenforced. Re-assert the baked
  # (image-side, not agent-editable) script once, then re-probe.
  if ! probe_boundary "$ws"; then
    echo "Re-asserting firewall via baked init-firewall.sh, then re-probing …"
    # Check the status. init-firewall.sh fails CLOSED (its EXIT trap forces DROP
    # policies on any incomplete run), so a container whose very first run died on a
    # transient outage carries DROP with no accept rules — and cannot bootstrap
    # again, because the script's own GitHub/DNS reads are then blocked. That state
    # is safe but terminal, and it is invisible here unless the status is read: every
    # probe_boundary check PASSES against a fully-DROP container (the canary is still
    # hidden, egress is still denied), so the probe alone cannot distinguish "locked
    # down correctly" from "bricked closed". Say so, and name the way out.
    if ! devcontainer exec "${dc[@]}" sudo /usr/local/bin/init-firewall.sh; then
      echo "ERROR: init-firewall.sh failed. It fails closed, so this container may now" >&2
      echo "  have DROP policies with no accept rules and be unable to rebuild them." >&2
      echo "  Recreate it (the ~/.claude volume and your repo are not affected):" >&2
      rebuild_hint "$ws" "${dc[@]}"
      return 1
    fi
    probe_boundary "$ws"
  fi
  finish_probe "$ws" "${dc[@]}"

  # Not `exec`: the launcher has to outlive claude to run the exit scan. The INT
  # trap keeps a Ctrl-C that ends the session from also killing the launcher
  # before the scan (a trapped signal, unlike an ignored one, is reset to its
  # default in the child, so claude still gets its own Ctrl-C).
  # Review what the last session left in auto memory before this one loads it.
  memory_review "$pid" start || { printf 'ERROR: the memory review did not finish; not starting Claude Code.\n  To start with an empty memory, move %s (discarded copies included) aside,\n  then recreate the container, which still has it mounted:\n    cc-isolated --probe-only %q && cc-isolated %q\n' "$(memory_root "$pid")" "$ws" "$ws" >&2; exit 1; }
  local rc=0
  trap ':' INT
  devcontainer exec "${dc[@]}" claude ${FO_CLAUDE[@]+"${FO_CLAUDE[@]}"} || rc=$?
  # A Ctrl-C during the scan (it can take a while on a large or hostile checkout)
  # ends it; an unfinished scan is no scan, so say so and exit 4, never 0.
  memory_review "$pid" exit || echo "memory: the review did not finish; the next launch reviews what is then in the folder." >&2 || :
  trap scan_interrupted INT
  local scan=0
  git_exit_scan "$ws" "$git_before" "$lws" || scan=$?
  trap - INT
  case "$scan" in
    0) exit "$rc" ;;
    1) exit 3 ;;   # the session planted something: never a clean exit
    *) exit 4 ;;   # the scan could not read .git
  esac
}

# Main-execution guard: allow sourcing for tests without running the launcher.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
