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
    [[ "$out" == *"unpinned ("*"): 1; pinned ("*"): 0; no-pin ("*"): 1; address-unknown: 1."* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"**2 FAIL line(s) in no known shape were not classified**"* ]] || { echo "$out"; return 1; }
    [[ "$out" == *"- unpinned dl.example.test 203.0.113.70: 1"* && "$out" == *"- no-pin other.example.test 203.0.113.7: 1"* ]] || { echo "$out"; return 1; }
}

@test "a readable empty log reads zero; a missing log or pins file reads not readable, never zero" {
    out="$(sec)"
    [[ "$out" == *"FAIL lines: 0 of 0 lines."* ]] || { echo "$out"; return 1; }
    rm "$RT/run/cc-sni-proxy/proxy.log"
    out="$(sec)"
    [[ "$out" == *"Not readable: /run/cc-sni-proxy/proxy.log is missing."*"cannot tell"* ]] || { echo "$out"; return 1; }
    [[ "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    : > "$RT/run/cc-sni-proxy/proxy.log"; rm "$RT/etc/dnsmasq.d/cc-allowlist.conf"
    out="$(sec)"
    [[ "$out" == *"Not readable: /etc/dnsmasq.d/cc-allowlist.conf is missing."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
}

@test "a symlinked log, a symlinked directory above it, a FIFO or a file not owned by the owner is refused" {
    log "2026-12-01T10:00:01 FAIL sni=dl.example.test orig_dst=198.51.100.9:443: x"
    mv "$RT/run/cc-sni-proxy/proxy.log" "$BATS_TEST_TMPDIR/real.log"
    ln -s "$BATS_TEST_TMPDIR/real.log" "$RT/run/cc-sni-proxy/proxy.log"
    out="$(sec)"
    [[ "$out" == *"Not readable: /run/cc-sni-proxy/proxy.log is reached through a symlink (/run/cc-sni-proxy/proxy.log)."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    mv "$RT/run/cc-sni-proxy" "$BATS_TEST_TMPDIR/realdir"; rm "$BATS_TEST_TMPDIR/realdir/proxy.log"
    mv "$BATS_TEST_TMPDIR/real.log" "$BATS_TEST_TMPDIR/realdir/proxy.log"
    ln -s "$BATS_TEST_TMPDIR/realdir" "$RT/run/cc-sni-proxy"
    out="$(sec)"
    [[ "$out" == *"is reached through a symlink (/run/cc-sni-proxy)."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
    rm "$RT/run/cc-sni-proxy"; mkdir "$RT/run/cc-sni-proxy"; mkfifo "$RT/run/cc-sni-proxy/proxy.log"
    out="$(sec)"
    [[ "$out" == *"Not readable: /run/cc-sni-proxy/proxy.log is not a regular file."* ]] || { echo "$out"; return 1; }
    rm "$RT/run/cc-sni-proxy/proxy.log"; mv "$BATS_TEST_TMPDIR/realdir/proxy.log" "$RT/run/cc-sni-proxy/"
    # The owner defaults to root even under the test root: the test user's file is refused.
    unset DEV_CYCLE_RUNTIME_UID
    out="$(sec)"
    [[ "$out" == *"Not readable: /etc/dnsmasq.d/cc-allowlist.conf is owned by uid $(id -u), not 0."* && "$out" != *"FAIL lines:"* ]] || { echo "$out"; return 1; }
}

@test "a record whose trigger does not name the log gets no runtime evidence; the paths are fixed" {
    printf '# 039\n\n## Revisit triggers\n\nRevisit if widgets appear.\n' > docs/decisions/039-pin.md
    out="$(sec)"
    [[ "$out" != *"Runtime evidence"* ]] || { echo "$out"; return 1; }
    grep -qx 'RT_LOG=/run/cc-sni-proxy/proxy.log' "$REPO_ROOT/scripts/lib/runtime-log.sh"
    grep -qx 'RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf' "$REPO_ROOT/scripts/lib/runtime-log.sh"
}
