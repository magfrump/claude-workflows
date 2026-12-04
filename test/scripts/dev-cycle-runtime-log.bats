#!/usr/bin/env bats
# @category fast
# Decision 039's runtime evidence in dev-cycle.sh's section 2
# (scripts/lib/runtime-log.sh). Every case points both fixed paths under a temp
# dir with DEV_CYCLE_RUNTIME_ROOT: none reads the real /run or /etc.

bats_require_minimum_version 1.5.0

setup() {
    REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/../.." && pwd)"
    DC="$REPO_ROOT/scripts/dev-cycle.sh"
    # shellcheck disable=SC2046  # word splitting is wanted: one name per line
    unset $(git rev-parse --local-env-vars)
    export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
    export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.invalid
    export GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.invalid
    export HOME="$BATS_TEST_TMPDIR/home"; unset CLAUDE_CONFIG_DIR
    mkdir -p "$HOME"
    RT="$BATS_TEST_TMPDIR/rt"
    DEV_CYCLE_RUNTIME_UID="$(id -u)"
    export DEV_CYCLE_RUNTIME_ROOT="$RT" DEV_CYCLE_RUNTIME_UID
    mkdir -p "$RT/run/cc-sni-proxy" "$RT/etc/dnsmasq.d"
    printf 'server=1.1.1.1\nhost-record=dl.example.test,203.0.113.7\nhost-record=dl.example.test,203.0.113.8\n' \
        > "$RT/etc/dnsmasq.d/cc-allowlist.conf"
    : > "$RT/run/cc-sni-proxy/proxy.log"
    R="$BATS_TEST_TMPDIR/repo"
    mkdir -p "$R/docs/decisions"
    cd "$R" || return 1
    git init -q -b main
    # shellcheck disable=SC2016  # the backticks are the record's markdown
    printf '# 039\n\n## Revisit triggers\n\nRevisit if `/run/cc-sni-proxy/proxy.log` shows `FAIL sni=<exact name>` for an unpinned address.\n\n## Other\n' \
        > docs/decisions/039-pin.md
    git add -A && git commit -q -m initial
}

log() { printf '%s\n' "$@" >> "$RT/run/cc-sni-proxy/proxy.log"; }
sec() { run --separate-stderr timeout 60 bash "$DC"; [ "$status" -eq 0 ]; sed -n '/## 2. Revisit/,/## 3/p' <<< "$output"; }

@test "a FAIL for an unpinned address is reported as the trigger" {
    log "2026-12-01T10:00:00 ALLOW sni=dl.example.test -> 203.0.113.7:443 orig_dst=203.0.113.7:443" \
        "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=198.51.100.9:443: [Errno 101] Network is unreachable (name unresolvable, or address not admitted by the ipset)"
    out="$(sec)"
    [[ "$out" == *"Test override"* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"FAIL lines: 1 of 2 lines. unpinned ("*"): 1; pinned ("*"): 0;"* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"- unpinned dl.example.test 198.51.100.9: 1"* ]] || { echo "$out"; return 1; }
}

@test "a FAIL for a pinned address is residual 1, not the trigger" {
    log "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=203.0.113.8:443: timed out (x)"
    out="$(sec)"
    [[ "$out" == *"unpinned ("*"): 0; pinned ("*"): 1;"* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"- pinned dl.example.test 203.0.113.8: 1"* ]] || { echo "$out"; return 1; }
}

@test "a look-alike of a pinned address, another name's pin or a bad shape is never counted pinned" {
    log "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=203.0.113.70:443: x" \
        "2026-12-01T10:00:02 FAIL sni=other.example.test orig_dst=203.0.113.7:443: x" \
        "2026-12-01T10:00:03 FAIL sni=dl.example.test orig_dst=203.0.113.7x:443: x" \
        "junk FAIL sni=dl.example.test orig_dst=203.0.113.7:443: x" \
        "2026-12-01T10:00:04 FAIL sni=dl.example.test orig_dst=unknown: x"
    out="$(sec)"
    [[ "$out" == *"unpinned ("*"): 1; pinned ("*"): 0; no-pin ("*"): 1; address-unknown ("*"): 1."* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"**2 FAIL line(s) in no known shape were not classified**"* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"**1 FAIL line(s) carry no address**"* && "$out" == *"Pins read: 2 host-record line(s)."* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"- unpinned dl.example.test 203.0.113.70: 1"* && "$out" == *"- no-pin other.example.test 203.0.113.7: 1"* ]] || { echo "$out"; return 1; }
}

@test "a readable empty log reads zero; a missing log or pins file reads NOT read, never zero" {
    out="$(sec)"
    [[ "$out" == *"FAIL lines: 0 of 0 lines."* ]] || { echo "$out"; return 1; }
    rm "$RT/run/cc-sni-proxy/proxy.log"
    out="$(sec)"
    [[ "$out" == *"**Runtime evidence was NOT read** — /run/cc-sni-proxy/proxy.log is missing (or a directory above it is unreadable)."*"cannot tell"* ]] || { echo "$out"; return 1; }
    [[ "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    : > "$RT/run/cc-sni-proxy/proxy.log"; rm "$RT/etc/dnsmasq.d/cc-allowlist.conf"
    out="$(sec)"
    [[ "$out" == *"**Runtime evidence was NOT read** — /etc/dnsmasq.d/cc-allowlist.conf is missing (or a directory above it is unreadable)."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
}

@test "a symlinked log or pins file, a symlinked directory above it, a FIFO or a file not owned by the owner is refused" {
    mv "$RT/etc/dnsmasq.d/cc-allowlist.conf" "$BATS_TEST_TMPDIR/pins"
    ln -s "$BATS_TEST_TMPDIR/pins" "$RT/etc/dnsmasq.d/cc-allowlist.conf"
    out="$(sec)"
    [[ "$out" == *"cc-allowlist.conf is reached through a symlink (/etc/dnsmasq.d/cc-allowlist.conf)."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    rm "$RT/etc/dnsmasq.d/cc-allowlist.conf"; mv "$BATS_TEST_TMPDIR/pins" "$RT/etc/dnsmasq.d/cc-allowlist.conf"
    log "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=198.51.100.9:443: x"
    mv "$RT/run/cc-sni-proxy/proxy.log" "$BATS_TEST_TMPDIR/real.log"
    ln -s "$BATS_TEST_TMPDIR/real.log" "$RT/run/cc-sni-proxy/proxy.log"
    out="$(sec)"
    [[ "$out" == *"**Runtime evidence was NOT read** — /run/cc-sni-proxy/proxy.log is reached through a symlink (/run/cc-sni-proxy/proxy.log)."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    mv "$RT/run/cc-sni-proxy" "$BATS_TEST_TMPDIR/realdir"; rm "$BATS_TEST_TMPDIR/realdir/proxy.log"
    mv "$BATS_TEST_TMPDIR/real.log" "$BATS_TEST_TMPDIR/realdir/proxy.log"
    ln -s "$BATS_TEST_TMPDIR/realdir" "$RT/run/cc-sni-proxy"
    out="$(sec)"
    [[ "$out" == *"is reached through a symlink (/run/cc-sni-proxy)."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    rm "$RT/run/cc-sni-proxy"; mkdir "$RT/run/cc-sni-proxy"; mkfifo "$RT/run/cc-sni-proxy/proxy.log"
    out="$(sec)"
    [[ "$out" == *"**Runtime evidence was NOT read** — /run/cc-sni-proxy/proxy.log is not a regular file."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    rm "$RT/run/cc-sni-proxy/proxy.log"; mv "$BATS_TEST_TMPDIR/realdir/proxy.log" "$RT/run/cc-sni-proxy/"
    # The owner defaults to root even under the test root: the test user's file is refused.
    unset DEV_CYCLE_RUNTIME_UID
    out="$(sec)"
    [[ "$out" == *"**Runtime evidence was NOT read** — /etc/dnsmasq.d/cc-allowlist.conf is owned by uid $(id -u), not 0."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
}

@test "a record whose trigger does not name the log gets no runtime evidence; the paths are fixed" {
    printf '# 039\n\n## Revisit triggers\n\nRevisit if widgets appear.\n' > docs/decisions/039-pin.md
    out="$(sec)"
    [[ "$out" != *"Runtime evidence"* ]] || { echo "$out"; return 1; }
    grep -qx 'RT_LOG=/run/cc-sni-proxy/proxy.log' "$REPO_ROOT/scripts/lib/runtime-log.sh"
    grep -qx 'RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf' "$REPO_ROOT/scripts/lib/runtime-log.sh"
}

@test "a pin name in capitals still matches the proxy's lower-cased name" {
    printf 'host-record=DL.Example.TEST,203.0.113.7\nhost-record=UP.EXAMPLE.TEST,192.0.2.1\n' > "$RT/etc/dnsmasq.d/cc-allowlist.conf"
    log "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=198.51.100.9:443: x" \
        "2026-12-01T10:00:02 FAIL sni=up.example.test orig_dst=192.0.2.1:443: x"
    out="$(sec)"
    [[ "$out" == *"unpinned ("*"): 1; pinned ("*"): 1; no-pin ("*"): 0;"* ]] || { echo "$out"; return 1; }
}

@test "past 30 pairs the unpinned ones are listed first, and the count names the rest" {
    for i in $(seq 1 31); do log "2026-12-01T10:00:01 FAIL sni=n$i.example.test orig_dst=192.0.2.$i:443: x"; done
    log "2026-12-01T10:00:02 FAIL sni=dl.example.test orig_dst=198.51.100.9:443: x"
    out="$(sec)"
    [[ "$out" == *"- unpinned dl.example.test 198.51.100.9: 1"* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"… 2 more name and address pairs not listed"* ]] || { echo "$out"; return 1; }
}

@test "lines in none of the proxy's shapes are counted aloud; ALLOW, REJECT and listening are not" {
    log "2026-12-01T09:00:00 listening on 172.17.0.3:3443; 10 exact names, 3 zones" \
        "2026-12-01T10:00:00 ALLOW sni=dl.example.test -> 203.0.113.7:443 orig_dst=203.0.113.7:443" \
        "2026-12-01T10:00:00 REJECT sni=x.invalid orig_dst=192.0.2.9:443: not in allowlist" \
        "2026-12-01T10:00:01 ERROR sni=dl.example.test orig_dst=198.51.100.9:443: x" \
        "Traceback (most recent call last):"
    out="$(sec)"
    [[ "$out" == *"FAIL lines: 0 of 5 lines."* && "$out" == *"**2 line(s) in none of the proxy's ALLOW, REJECT, FAIL or listening shapes**"* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"  > Traceback (most recent call last):"* ]] || { echo "$out"; return 1; }
}

@test "a trigger section past the pipe buffer still gets its evidence" {
    big="$(printf 'filler %.0s' $(seq 1 12000))"
    printf '# 039\n\n## Revisit triggers\n\nRevisit if /run/cc-sni-proxy/proxy.log shows it.\n%s\n' "$big" > docs/decisions/039-pin.md
    for i in 1 2 3; do out="$(sec)"; [[ "$out" == *"FAIL lines: 0 of 0 lines."* ]] || { echo "run $i"; return 1; }; done
}

@test "a missing lib/runtime-log.sh is reported once, never as no evidence" {
    cp -R "$REPO_ROOT/scripts" "$BATS_TEST_TMPDIR/scripts"
    rm "$BATS_TEST_TMPDIR/scripts/lib/runtime-log.sh"
    # An RT_LOG in the caller's environment must not stand in for the lib.
    RT_LOG=/run/cc-sni-proxy/proxy.log run --separate-stderr timeout 60 bash "$BATS_TEST_TMPDIR/scripts/dev-cycle.sh"
    [ "$status" -eq 0 ] || { echo "${stderr-}"; return 1; }
    [[ "$output" == *"**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script"* ]] || { echo "$output"; return 1; }
    [ "$(grep -c 'Runtime evidence was NOT read' <<< "$output")" -eq 1 ]
    [[ "$output" != *"#### Runtime evidence"* ]]
}

@test "the writers still emit the formats the lib parses (cc-sni-proxy.py, init-firewall.sh)" {
    grep -qF 'log(f"FAIL sni={sni} orig_dst={orig}: ' "$REPO_ROOT/devcontainer-config/cc-sni-proxy.py"
    grep -qF 'log(f"listening on ' "$REPO_ROOT/devcontainer-config/cc-sni-proxy.py"
    grep -qF 'time.strftime("%Y-%m-%dT%H:%M:%S"), msg' "$REPO_ROOT/devcontainer-config/cc-sni-proxy.py"
    # shellcheck disable=SC2016  # the writer's literal text, not an expansion
    grep -qF 'echo "host-record=$name,$ip"' "$REPO_ROOT/devcontainer-config/init-firewall.sh"
}

@test "a pins file with no host-record line and some FAIL lines reads cannot tell" {
    printf 'server=1.1.1.1\naddress=/dl.example.test/203.0.113.7\n' > "$RT/etc/dnsmasq.d/cc-allowlist.conf"
    log "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=198.51.100.9:443: x"
    out="$(sec)"
    [[ "$out" == *"Pins read: 0 host-record line(s)."*"**No host-record line was read from the pins file**"* ]] || { echo "$out"; return 1; }
}

@test "a read or awk failure partway prints the refusal, never a partial zero, whatever the caller's options" {
    log "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=198.51.100.9:443: x"
    for tool in awk cat; do
        rm -rf "$BATS_TEST_TMPDIR/shim"; mkdir -p "$BATS_TEST_TMPDIR/shim"
        printf '#!/bin/sh\nexit 2\n' > "$BATS_TEST_TMPDIR/shim/$tool"; chmod +x "$BATS_TEST_TMPDIR/shim/$tool"
        # No pipefail in the caller: the lib sets its own (local -).
        # shellcheck disable=SC2016  # $1 expands in the child shell
        run --separate-stderr timeout 30 env PATH="$BATS_TEST_TMPDIR/shim:$PATH" bash -c 'set -eu; source "$1"; rt_section; echo AFTER; shopt -qo pipefail || echo NOPIPEFAIL' _ "$REPO_ROOT/scripts/lib/runtime-log.sh"
        [ "$status" -eq 0 ] || { echo "$tool: ${stderr-}"; return 1; }
        [[ "$output" == *"**Runtime evidence was NOT read** — /run/cc-sni-proxy/proxy.log (or /etc/dnsmasq.d/cc-allowlist.conf) is unread: a read or awk failed partway."* ]] || { echo "$tool: $output"; return 1; }
        [[ "$output" != *"FAIL lines:"* && "$output" == *AFTER*NOPIPEFAIL* ]] || { echo "$tool: $output"; return 1; }
    done
}
