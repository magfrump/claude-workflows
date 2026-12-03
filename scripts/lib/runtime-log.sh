#!/usr/bin/env bash
# The digest's runtime evidence for decision 039's revisit trigger (brief
# docs/working/briefs/2026-12-02-runtime-log-trigger-route.md; design in
# docs/working/research-2026-12-02-runtime-log-trigger-route.md). Sourced by
# dev-cycle.sh, which calls rt_section after a decision record whose
# `## Revisit triggers` text names RT_LOG: repo text decides only whether this
# runs, never what it reads. The two paths are fixed here: the SNI proxy's log
# and the resolver's pins, both written by root in the image. Each is read only
# when no component of its path is a symlink and the opened file is a regular
# file owned by root; otherwise it reads "not readable" with the reason, never
# a zero. Only FAIL lines in the proxy's own shape are counted, by name and
# address; any other line holding "FAIL sni=" is counted as unclassified.
# DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp
# dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need;
# when either is set the section says so in bold. Read-only.

RT_LOG=/run/cc-sni-proxy/proxy.log
RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf

# rt_read PATH OWNER: set RT_TEXT to the file's text, or RT_WHY and return 1.
# The fd is checked after the open, so a swap after the path checks is seen.
rt_read() {
  local base="${DEV_CYCLE_RUNTIME_ROOT-}" p="" c rest="${1#/}" fd u
  RT_WHY=""; RT_TEXT=""
  while [[ -n "$rest" ]]; do
    c="${rest%%/*}"; if [[ "$rest" == */* ]]; then rest="${rest#*/}"; else rest=""; fi
    p+="/$c"
    [[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }
  done
  [[ -e "$base$1" ]] || { RT_WHY="missing"; return 1; }
  # Checked before the open too: opening a FIFO would block the digest.
  [[ -f "$base$1" ]] || { RT_WHY="not a regular file"; return 1; }
  { exec {fd}<"$base$1"; } 2>/dev/null || { RT_WHY="cannot be opened"; return 1; }
  if [[ ! -f "/dev/fd/$fd" ]]; then RT_WHY="not a regular file"
  elif ! u="$(stat -L -c %u -- "/dev/fd/$fd" 2>/dev/null)"; then RT_WHY="its owner cannot be read"
  elif [[ "$u" != "$2" ]]; then RT_WHY="owned by uid $u, not $2"
  elif ! RT_TEXT="$(cat <&"$fd")"; then RT_WHY="read failed"; fi
  exec {fd}<&-
  [[ -z "$RT_WHY" ]]
}

rt_section() {
  local own=0 pins log p
  echo
  echo "#### Runtime evidence: \`$RT_LOG\` against \`$RT_PINS\`"
  if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]; then
    own="${DEV_CYCLE_RUNTIME_UID:-0}"
    echo "**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it (owner uid $own), not the image's files."
  fi
  for p in "$RT_PINS" "$RT_LOG"; do
    if ! rt_read "$p" "$own"; then
      echo "Not readable: $p is $RT_WHY. Decide this trigger \"cannot tell\": an unread file is not zero FAIL lines."
      return 0
    fi
    if [[ "$p" == "$RT_PINS" ]]; then pins="$RT_TEXT"; else log="$RT_TEXT"; fi
  done
  RT_PINS_TXT="$pins" LC_ALL=C awk '
    BEGIN {
      n = split(ENVIRON["RT_PINS_TXT"], L, "\n")
      for (i = 1; i <= n; i++) {
        if (L[i] !~ /^host-record=/) continue
        m = split(substr(L[i], 13), F, ",")
        k = 0
        for (j = 1; j <= m; j++) if (F[j] ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) A[++k] = F[j]
        for (j = 1; j <= m; j++) if (F[j] ~ /[a-z]/ && F[j] !~ /:/) {
          named[F[j]] = 1
          for (a = 1; a <= k; a++) pin[F[j] SUBSEP A[a]] = 1
        }
      }
    }
    NF { lines++ }
    !/FAIL sni=/ { next }
    {
      fails++
      ok = $1 ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]$/ && $2 == "FAIL" \
        && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/
      name = substr($3, 5); dst = substr($4, 10)
      if (ok && dst ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+:$/) { sub(/:.*/, "", dst); ip = dst }
      else if (ok && dst == "unknown:") ip = "unknown"
      else { bad++; next }
      if (ip == "unknown") c = "address-unknown"
      else if (!(name in named)) c = "no-pin"
      else if ((name SUBSEP ip) in pin) c = "pinned"
      else c = "unpinned"
      cnt[c]++; by[c " " name " " ip]++
    }
    END {
      printf "FAIL lines: %d of %d lines. unpinned (an address not among the name'"'"'s host-record lines: the trigger): %d; pinned (residual 1, a dead pin, not the trigger): %d; no-pin (the name has no host-record line: a zone name, or one not pinned): %d; address-unknown: %d.\n", \
        fails, lines, cnt["unpinned"], cnt["pinned"], cnt["no-pin"], cnt["address-unknown"]
      if (bad) printf "**%d FAIL line(s) in no known shape were not classified**: decide \"cannot tell\" for what they may hide.\n", bad
      for (k in by) { nk++; print "- " k ": " by[k] | "sort | head -n 30" }
      close("sort | head -n 30")
      if (nk > 30) printf "... %d more name and address pairs not listed.\n", nk - 30
    }' <<< "$log"
}
