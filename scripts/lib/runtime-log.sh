#!/usr/bin/env bash
# The digest's runtime evidence for decision 039's revisit trigger (brief
# docs/working/briefs/2026-12-02-runtime-log-trigger-route.md; design in
# docs/working/research-2026-12-02-runtime-log-trigger-route.md). Sourced by
# dev-cycle.sh at section 2, which calls rt_section after a decision record
# whose `## Revisit triggers` text names RT_LOG: repo text decides only whether
# this runs, never what it reads. The two paths are fixed here: the SNI proxy's
# log (created by root, written by the proxy as ccproxy through root's fd) and
# the resolver's pins (written by root's init-firewall.sh). Each is read only
# when no component of its path is a symlink and the opened file is a regular
# file owned by root; otherwise the section prints a bold "NOT read" line with
# the reason, never a zero. The formats are the writers' (cc-sni-proxy.py's
# FAIL line, compose_dnsmasq_conf's host-record line); a bats case holds the
# writers' format strings, and a line in none of the proxy's ALLOW, REJECT,
# FAIL or listening shapes is counted aloud, so a changed format never reads as zero.
# DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp
# dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need;
# when the root is set the section says so in bold. Read-only.

RT_LOG=/run/cc-sni-proxy/proxy.log
RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf

# rt_open PATH OWNER: open the file on fd RT_FD, or set RT_WHY and return 1.
# The fd is re-checked after the open, so a swap to a non-root or (once
# open) non-regular file after the path checks is seen; a FIFO swapped in
# between the -f check and the open would block it. The directories are
# root's, so only root can make either swap.
rt_open() {
  local base="${DEV_CYCLE_RUNTIME_ROOT-}" p="" c rest="${1#/}" u
  RT_WHY=""
  while [[ -n "$rest" ]]; do
    c="${rest%%/*}"; if [[ "$rest" == */* ]]; then rest="${rest#*/}"; else rest=""; fi
    p+="/$c"
    [[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }
  done
  [[ -e "$base$1" ]] || { RT_WHY="missing (or a directory above it is unreadable)"; return 1; }
  # Checked before the open too: opening a FIFO would block the digest.
  [[ -f "$base$1" ]] || { RT_WHY="not a regular file"; return 1; }
  { exec {RT_FD}<"$base$1"; } 2>/dev/null || { RT_WHY="not openable"; return 1; }
  if [[ ! -f "/dev/fd/$RT_FD" ]]; then RT_WHY="not a regular file"
  elif ! u="$(stat -L -c %u -- "/dev/fd/$RT_FD" 2>/dev/null)"; then RT_WHY="of unreadable ownership"
  elif [[ "$u" != "$2" ]]; then RT_WHY="owned by uid $u, not $2"; fi
  [[ -z "$RT_WHY" ]] && return 0
  exec {RT_FD}<&-; return 1
}

rt_section() {
  # pipefail for this function only (local -): a failed read must fail the
  # capture below whatever options the caller set.
  local - own=0 pfd lfd
  set -o pipefail
  echo
  echo "#### Runtime evidence: \`$RT_LOG\` against \`$RT_PINS\`"
  if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]; then
    own="${DEV_CYCLE_RUNTIME_UID:-0}"
    echo "**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it (owner uid $own), not the image's files."
  fi
  if ! rt_open "$RT_PINS" "$own"; then rt_refused "$RT_PINS"; return 0; fi
  pfd="$RT_FD"
  if ! rt_open "$RT_LOG" "$own"; then exec {pfd}<&-; rt_refused "$RT_LOG"; return 0; fi
  lfd="$RT_FD"
  # One stream, read straight from the checked fds: the pins, a lone US
  # (\037) line, then the log. The summary (about 40 lines) prints only if
  # every read and awk succeeded; otherwise the refusal, never a partial zero.
  # Pairs sort by class rank, so the trigger's pairs are listed first.
  local out
  if ! out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '
    !inlog && $0 == "\037" { inlog = 1; next }
    !inlog {
      if ($0 !~ /^host-record=/) next
      pins++
      m = split(substr($0, 13), F, ","); k = 0
      for (j = 1; j <= m; j++) if (F[j] ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$/) A[++k] = F[j]
      for (j = 1; j <= m; j++) if (F[j] ~ /[A-Za-z]/ && F[j] !~ /:/) {
        nm = tolower(F[j]); named[nm] = 1
        for (a = 1; a <= k; a++) pin[nm SUBSEP A[a]] = 1
      }
      next
    }
    !NF { next }
    { lines++ }
    {
      ts = $1 ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]$/
      if (!/FAIL sni=/) { if (!ts || ($2 != "ALLOW" && $2 != "REJECT" && $2 != "listening")) { if (++other <= 5) O[other] = substr($0, 1, 200) } next }
    }
    {
      fails++
      ok = ts && $2 == "FAIL" && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/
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
      printf "FAIL lines: %d of %d lines. unpinned (an address not among the name'"'"'s host-record lines: the trigger): %d; pinned (residual 1, a dead pin, not the trigger): %d; no-pin (the name has no host-record line: a zone name, or one not pinned): %d; address-unknown (the proxy logged no address): %d. Pins read: %d host-record line(s).\n", \
        fails, lines, cnt["unpinned"], cnt["pinned"], cnt["no-pin"], cnt["address-unknown"], pins
      if (fails && !pins) printf "**No host-record line was read from the pins file**: every name reads no-pin, so decide \"cannot tell\" (a changed pins format, or nothing pinned).\n"
      if (cnt["address-unknown"]) printf "**%d FAIL line(s) carry no address**: decide \"cannot tell\" for them (a pinned name'"'"'s failure could hide there).\n", cnt["address-unknown"]
      if (bad) printf "**%d FAIL line(s) in no known shape were not classified**: decide \"cannot tell\" for what they may hide.\n", bad
      if (other) printf "**%d line(s) in none of the proxy'"'"'s ALLOW, REJECT, FAIL or listening shapes** (asyncio warnings, or a changed format): decide \"cannot tell\" only if one could be a connection failure. The first ones, cut at 200 bytes:\n", other
      for (i = 1; i <= other && i <= 5; i++) print "  > " O[i]
      # The first 30 pairs by class rank, then name and address, picked here
      # rather than by a sort child whose failure would go unseen.
      rank["unpinned"] = 1; rank["address-unknown"] = 2; rank["no-pin"] = 3; rank["pinned"] = 4
      for (k in by) { nk++; split(k, K, " "); rk[k] = rank[K[1]] }
      for (r = 1; r <= 4 && shown < 30; r++) while (shown < 30) {
        best = ""
        for (k in by) if (rk[k] == r && !(k in done) && (best == "" || k < best)) best = k
        if (best == "") break
        done[best] = 1; shown++; print "- " best ": " by[best]
      }
      if (nk > 30) printf "\342\200\246 %d more name and address pairs not listed (unpinned are listed first).\n", nk - 30
    }' )"; then
    RT_WHY="unread: a read or awk failed partway"; out=""
  fi
  exec {pfd}<&- {lfd}<&-
  if [[ -n "$RT_WHY" ]]; then rt_refused "$RT_LOG (or $RT_PINS)"; else printf '%s\n' "$out"; fi
}

rt_refused() {
  echo "**Runtime evidence was NOT read** — $1 is $RT_WHY. Decide this trigger \"cannot tell\": an unread file is not zero FAIL lines."
}
