Commit: 201a4f87

# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route`)
**Scope:** whole branch `feat/runtime-log-trigger-route`, `git diff de858aa0...201a4f87` excluding `docs/reviews/`: `docs/working/research-2026-12-02-runtime-log-trigger-route.md`, `scripts/dev-cycle.sh`, `scripts/lib/runtime-log.sh`, `skills/dev-cycle/SKILL.md`, `test/scripts/dev-cycle-runtime-log.bats`, plus the commit messages `de858aa0..201a4f87`. Claims were checked against their callers and the two writers (`devcontainer-config/cc-sni-proxy.py`, `devcontainer-config/init-firewall.sh`) and decision 039.
**Checked:** 2026-12-02 (probes ran 2026-12-03T07:38Z–07:42Z UTC)
**Total claims checked:** 46
**Summary:** 37 verified, 7 mostly accurate, 1 stale, 0 incorrect, 1 unverifiable

Probe directory: `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/fc1/` (written `$S` below). Captured outputs are in `$S/logs/`; probe scripts are `$S/probe1.sh` and `$S/probe2.sh`, each creating and entering its own `mktemp -d` dir under `$S` and aborting otherwise. All commands ran with cwd `/workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route` unless stated. The real `/run` and `/etc` files were only read (`stat`, `grep -c`, `head`, and one read-only `rt_section` call). No process I started is still running (checked with `ps`; the bats processes visible at the end belong to another session). Tooling: GNU bash 5.2.15, awk is mawk (`/usr/bin/awk -> /usr/bin/mawk`). `docs/reviews/hallucination-patterns.md` was read (7 patterns); the nearest one is the test-count family ("All 85 tests … pass" claimed but the suites hold 97), which Claim 13 was checked against by running the suites: no claim matches a logged pattern.

---

## Claim 1: "`--check-path` refuses untracked paths" / "`check_path` allows tracked files and ignored files under `docs/working/` only"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:5`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `check_path` lists as `ok` (tracked files and ignored files under `docs/working/`); does not establish anything about `--check-write` or `--check-fix`, which have their own rules.
**Legibility-target:** for-orchestrator-synthesis

The header documents the rule and the matcher restricts ignored files to `docs/working/`:

```bash
# scripts/dev-cycle.sh:22-25
#   --check-path  instead of a digest, apply the dev-cycle skill's rule for paths
#             taken from repo text: "ok <path>" for each file that may be read (a
#             tracked file, or a gitignored one under docs/working/; at most 50
```

```bash
# scripts/dev-cycle.sh:172-175
  if [[ "$fixed" == docs/working/* || docs/working/ == "$fixed"* ]]; then
    GIT_LITERAL_PATHSPECS=0 git ls-files -z --others --ignored --exclude-standard -- "$1" \
      | { env LC_ALL=C grep -z '^docs/working/' || true; } | exact "$2"
```

`check_path` (`scripts/dev-cycle.sh:177-195`, read whole) prints `skip $a: no tracked file (or ignored file under docs/working/) matches` when nothing matches, so `/run/cc-sni-proxy/proxy.log` cannot be `ok`.

**Evidence:** `scripts/dev-cycle.sh:22-25`, `scripts/dev-cycle.sh:165-195`

---

## Claim 2: "`log()` prints `%Y-%m-%dT%H:%M:%S <msg>`; the FAIL line is `FAIL sni=<name> orig_dst=<ip>:<port>: <error> (...)`. The name has passed `normalise_name` … `orig_dst` is `inet_ntoa` of the kernel's original destination, or `unknown`. The daemon opens the log as root (`os.open(..., 0o644)`) before dropping to `ccproxy`, with `O_TRUNC`: the log restarts each firewall start."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the proxy's log format, the FAIL f-string, the name normalisation, `original_dst`, and the root-side open with `O_TRUNC` in `daemonize`; does not establish the other `REJECT` shapes' content or that every firewall start reaches `daemonize` on every code path (the call at `init-firewall.sh:1286` is unconditional in the main flow I read).
**Legibility-target:** for-orchestrator-synthesis

```python
# devcontainer-config/cc-sni-proxy.py:167-171
def log(msg):
    ...
    print(time.strftime("%Y-%m-%dT%H:%M:%S"), msg, flush=True)
```

```python
# devcontainer-config/cc-sni-proxy.py:204-206
        except (OSError, asyncio.TimeoutError) as e:
            log(f"FAIL sni={sni} orig_dst={orig}: {e} (name unresolvable, or address not admitted by the ipset)")
            return
```

```python
# devcontainer-config/cc-sni-proxy.py:159-164
def original_dst(sock):
    try:
        port, ip = struct.unpack("!2xH4s8x", sock.getsockopt(socket.SOL_IP, SO_ORIGINAL_DST, 16))
        return f"{socket.inet_ntoa(ip)}:{port}"
    except (OSError, struct.error, AttributeError):
        return "unknown"
```

`normalise_name` lower-cases and checks each label against `LABEL = re.compile(r"^[a-z0-9]([a-z0-9-]*[a-z0-9])?$")` (`cc-sni-proxy.py:57`, `:69-77`). In `daemonize` the open happens before the fork and the `setuid`:

```python
# devcontainer-config/cc-sni-proxy.py:260
    log_fd = os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)
```

and the child drops privileges later with `os.setuid(pw.pw_uid)` (`cc-sni-proxy.py:303`), called by `init-firewall.sh:1286` with `--user ccproxy` (excerpt ends :1286; the enclosing `if` continues to :1290 — read).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:57`, `:69-77`, `:159-171`, `:185-213`, `:252-311`; `devcontainer-config/init-firewall.sh:1263-1290`

---

## Claim 3: "`compose_dnsmasq_conf`: one `host-record=<name>,<ipv4>` per address, as root. In this container both files are `root:root` 0644 under `root:root` 0755 directories."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:13`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the writer's line shape and the live ownership and modes of both files and their directories in this container at 2026-12-03T07:40:42Z; does not establish ownership on other hosts or images.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/init-firewall.sh:276-283
  while read -r name ip; do
    [ -n "$name" ] || continue
    if [[ ! "$name" =~ $HOST_RE ]] || [[ ! "$ip" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
      ...
    fi
    echo "host-record=$name,$ip"
  done < <(printf '%s\n' "$pins" | sort -u)
```

Command: `stat -c '%A %U:%G %n' / /run /run/cc-sni-proxy /run/cc-sni-proxy/proxy.log /etc /etc/dnsmasq.d /etc/dnsmasq.d/cc-allowlist.conf`, cwd the worktree, exit 0, 2026-12-03T07:40:42Z. Output: every directory `drwxr-xr-x root:root`, both files `-rw-r--r-- root:root`.

**Evidence:** `devcontainer-config/init-firewall.sh:232-284`, `devcontainer-config/init-firewall.sh:994-995`; `$S/logs/live.txt`

---

## Claim 4: "the two paths are constants in `scripts/lib/runtime-log.sh`; repo text decides only whether the section prints (a trigger naming the log), never what is read."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:18`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lib's constants and the only dispatch site; does not establish that the environment (not repo text) cannot redirect the reads: `DEV_CYCLE_RUNTIME_ROOT` can prefix them (Claim 27).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/runtime-log.sh:20-21
RT_LOG=/run/cc-sni-proxy/proxy.log
RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf
```

```bash
# scripts/dev-cycle.sh:343-346
  t="$(trig < "$f")"
  [[ -z "$t" ]] || printf '%s\n' "$t" | sed 's/^/> /'
  # A trigger naming the lib's fixed log gets its evidence (read-only).
  [[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section
```

`rt_section` takes no arguments and reads only `$RT_LOG`/`$RT_PINS` (`runtime-log.sh:45-111`, read whole). `dev-cycle.sh:298` unsets both before sourcing, so the lib's assignment is the value used.

**Evidence:** `scripts/lib/runtime-log.sh:20-21`, `:45-111`; `scripts/dev-cycle.sh:298-305`, `:343-346`

---

## Claim 5: "`GATE_CODE` already covers `scripts/lib/`, so the new lib is gate code with no change to that pattern"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:20`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the `GATE_CODE` regex; does not establish every consumer of `GATE_CODE`.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:1063
GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'
```

`dev-cycle-read.sh` is not in the branch diff, so the pattern is unchanged.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `:1095`

---

## Claim 6: "Existing digest tests are untouched: a record that does not name the log reads nothing outside the repo."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `test/scripts/dev-cycle.bats` is not in the diff and that dispatch needs the trigger text to contain `RT_LOG`; does not establish what other existing tests' fixtures contain.
**Legibility-target:** for-orchestrator-synthesis

The only test file in `git diff --stat de858aa0...201a4f87` is `test/scripts/dev-cycle-runtime-log.bats` (paraphrased — no quote available because the claim covers absence of a file from the diff stat). The dispatch condition is `"$t" != *"$RT_LOG"* ]] || rt_section` (`scripts/dev-cycle.sh:346`), and test 6 asserts no section for a non-naming trigger:

```bash
# test/scripts/dev-cycle-runtime-log.bats:107-109
    printf '# 039\n\n## Revisit triggers\n\nRevisit if widgets appear.\n' > docs/decisions/039-pin.md
    out="$(sec)"
    [[ "$out" != *"Runtime evidence"* ]] || { echo "$out"; return 1; }
```

**Evidence:** `scripts/dev-cycle.sh:346`; `test/scripts/dev-cycle-runtime-log.bats:106-112`

---

## Claim 7: "every component below the root is tested with `-L`, then the opened fd is re-checked (regular, owner), so a swap to a non-regular or non-root file after the path checks is seen; a component swapped for a symlink to another root-owned file after the walk is not, and only root can make that swap"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:37`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk, the post-open re-check (a directory swapped in reads "not a regular file" through `/dev/fd`), and the residual named; does not establish the FIFO case, which blocks at the open instead of being seen (stated separately in the doc at :52; see Claim 28 for the lib comment).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/runtime-log.sh:29-33
  while [[ -n "$rest" ]]; do
    c="${rest%%/*}"; if [[ "$rest" == */* ]]; then rest="${rest#*/}"; else rest=""; fi
    p+="/$c"
    [[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }
  done
```

```bash
# scripts/lib/runtime-log.sh:37-40
  { exec {RT_FD}<"$base$1"; } 2>/dev/null || { RT_WHY="not openable"; return 1; }
  if [[ ! -f "/dev/fd/$RT_FD" ]]; then RT_WHY="not a regular file"
  elif ! u="$(stat -L -c %u -- "/dev/fd/$RT_FD" 2>/dev/null)"; then RT_WHY="of unreadable ownership"
  elif [[ "$u" != "$2" ]]; then RT_WHY="owned by uid $u, not $2"; fi
```

Executed: `$S/probe1.sh` case H opened a directory in place of the log on an fd and tested `[[ -f /dev/fd/$fd ]]`: output `fd-f: not regular` (bash's `test` resolves `/dev/fd/N` through `/proc/self/fd/N` on Linux, so it sees the opened file). Command `timeout 120 bash probe1.sh "$S" "$W"`, cwd `$S`, exit 0, 2026-12-03 (timestamp in `$S/logs/probe1.ts`). The parent directories are `root:root 0755` live (Claim 3), so only root can swap a component.

**Evidence:** `scripts/lib/runtime-log.sh:26-43`; `$S/logs/probe1.txt`, `$S/logs/live.txt`

---

## Claim 8: "`scripts/lib/runtime-log.sh`, 115 lines after review round 2, by `wc -l` … `dev-cycle.sh` (784 lines at the base, 801 after). Lines changed outside tests: 149 added, 3 removed"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts over code files (lib, `dev-cycle.sh`, `SKILL.md`); does not count `docs/` (the research doc itself and reviews), which "outside tests" could be read to include.
**Legibility-target:** for-orchestrator-synthesis

Commands (cwd the worktree, exit 0, 2026-12-03T07:40Z): `git show de858aa0:scripts/dev-cycle.sh | wc -l` → `784`; `wc -l < scripts/dev-cycle.sh` → `801`; `git diff --numstat de858aa0...201a4f87 -- . ':!docs' ':!test'` →

```
20	3	scripts/dev-cycle.sh
115	0	scripts/lib/runtime-log.sh
14	0	skills/dev-cycle/SKILL.md
```

20 + 115 + 14 = 149 added, 3 removed.

**Evidence:** `scripts/lib/runtime-log.sh:1-115`; output reproduced inline above (the commands' output was captured in the session transcript only, not in a log file: `$S/logs/live.txt` carries the timestamp of the same call)

---

## Claim 9: "`scripts/lib/runtime-log.sh` with `rt_read` and `rt_section`; `dev-cycle.sh` sources it after a record whose trigger names the log"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`
**Type:** Staleness / Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the symbol name and the sourcing point; does not establish whether a Plan section is meant to be updated after review (the doc's Review rounds record both changes).
**Legibility-target:** for-author

`rt_read` no longer exists: `grep -rn rt_read scripts skills test` returns nothing, and the lib's opener is `rt_open` (`scripts/lib/runtime-log.sh:23`: `# rt_open PATH OWNER: open the file on fd RT_FD, or set RT_WHY and return 1.`). It existed at 4cb6e0e1 (`git show 4cb6e0e1:scripts/lib/runtime-log.sh` line 22: `rt_read() {`). The lib is now sourced once at the top of section 2, not after a record:

```bash
# scripts/dev-cycle.sh:298-301
rl="$SCRIPT_DIR/lib/runtime-log.sh"; rt_loaded=0; unset RT_LOG RT_PINS
if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then
  # shellcheck source=lib/runtime-log.sh
  source "$rl"; rt_loaded=1
```

Precise version: "`rt_open` and `rt_section`; `dev-cycle.sh` sources it once at section 2 and calls `rt_section` after a record whose trigger names the log."

**Evidence:** `scripts/lib/runtime-log.sh:23-43`; `scripts/dev-cycle.sh:298-304`

---

## Claim 10: Pre-mortem: the override "only prefixes the two fixed paths (no free path), it keeps the root-owner check unless `DEV_CYCLE_RUNTIME_UID` is also set, and it is printed in bold"; a crafted line "counts only in the proxy's full shape … `203.0.113.70` …, another name's pin, or `203.0.113.7x` never counts pinned (tested). Any other line holding `FAIL sni=` is counted as unclassified, in bold. The name in the log has passed the proxy's hostname check, so it cannot carry spaces"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:49-50`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the override's reach, the shape test and the exact-string address match; does not establish behaviour for a hostile same-uid caller (out of scope by S1, as the doc says).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/runtime-log.sh:49-52
  if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]; then
    own="${DEV_CYCLE_RUNTIME_UID:-0}"
    echo "**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it (owner uid $own), not the image's files."
  fi
```

```awk
# scripts/lib/runtime-log.sh:83-90
      ok = ts && $2 == "FAIL" && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/
      name = substr($3, 5); dst = substr($4, 10)
      if (ok && dst ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+:$/) { sub(/:.*/, "", dst); ip = dst }
      else if (ok && dst == "unknown:") ip = "unknown"
      else { bad++; next }
      ...
      else if ((name SUBSEP ip) in pin) c = "pinned"
```

Test 3 (`dev-cycle-runtime-log.bats:55-66`) passed in `$S/logs/bats-runtime-log.txt` (`timeout 600 bats test/scripts/dev-cycle-runtime-log.bats`, exit 0, 2026-12-03T07:38:13Z, 14/14 ok).

**Evidence:** `scripts/lib/runtime-log.sh:45-111`; `test/scripts/dev-cycle-runtime-log.bats:55-66`; `$S/logs/bats-runtime-log.txt`

---

## Claim 11: "a missing, symlinked, non-regular or non-root file prints '**Runtime evidence was NOT read** … cannot tell', and no `FAIL lines:` count at all (missing and symlink tested on both files; FIFO on the log; wrong owner on the pins file, read first)" and "Residual: a FIFO swapped in after the `-f` check would block the open; only root can write those directories in the image."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:51-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal output and the test coverage list; "only root can write those directories" is verified for this container (Claim 3), not for other images.
**Legibility-target:** for-orchestrator-synthesis

Tests 4 and 5 (`dev-cycle-runtime-log.bats:68-104`) cover: missing log and missing pins (`:71-77`), symlinked pins (`:81-84`), symlinked log (`:87-90`), symlinked directory (`:91-95`), FIFO log (`:96-98`), and wrong owner on the pins file (`:101-103`, `owned by uid $(id -u), not 0`). The pins file is opened first (`runtime-log.sh:53`: `if ! rt_open "$RT_PINS" "$own"; then rt_refused "$RT_PINS"; return 0; fi`). All passed (`$S/logs/bats-runtime-log.txt`).

**Evidence:** `scripts/lib/runtime-log.sh:53-56`; `test/scripts/dev-cycle-runtime-log.bats:68-104`; `$S/logs/bats-runtime-log.txt`, `$S/logs/live.txt`

---

## Claim 12: "Failure-pattern grep: FP-034, FP-146, FP-167, FP-193" with "FP-034 (fixed tmp path symlink TOCTOU) and FP-193 (an existence test followed a symlinked parent) … FP-146, FP-167 (symlink hashed by target; tracked symlink to an absolute host path)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:56-60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the doc's own grep returns exactly these four IDs (at HEAD and at de858aa0) and that each description matches its entry; does not establish conformance with the RPI workflow's layout rule (three or more matches call for a "Prior failures" sub-section, `workflows/research-plan-implement.md:141`, which this doc does not have — a process note, not a wrong fact).
**Legibility-target:** for-orchestrator-synthesis

Command: the doc's line 60 grep piped to `grep -oE 'FP-[0-9]+' | sort -u` → `FP-034 FP-146 FP-167 FP-193` (same at `de858aa0`). Entries:

```
# docs/failure-patterns.md:176
- **FP-034** 2026-07-21 symptom:fixed-tmp-path-symlink-toctou cause:path-resolution ...
# docs/failure-patterns.md:288
- **FP-146** 2026-09-03 symptom:symlink-hashed-by-target-only-rewritten-content-invisible ...
# docs/failure-patterns.md:309
- **FP-167** 2026-09-17 symptom:tracked-symlink-to-absolute-host-path-is-dangling ...
# docs/failure-patterns.md:335
- **FP-193** 2026-11-25 symptom:existence-test-followed-a-symlinked-parent-directory-...
```

**Evidence:** `docs/failure-patterns.md:176`, `:288`, `:309`, `:335`; command output reproduced inline (session transcript)

---

## Claim 13: "`bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`: 132 ok before review, 138 after round 1, 140 after round 2"; "shellcheck … clean. `scripts/hermeticity-lint --root .`: clean."; "`scripts/confine-tests.sh --probe` exits 3: 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.'"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:64-66`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the HEAD run (140/140 ok), the `@test` counts at 4cb6e0e1 (132), 17b960b7 (138) and d3662b70 (140), and today's lint/shellcheck/confine results; does not establish that the 132 and 138 runs themselves passed (counted statically from those commits, not re-run).
**Legibility-target:** for-orchestrator-synthesis

- `timeout 900 bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`, cwd the worktree, started 2026-12-03T07:40:41Z, exit 0: `1..140`, 140 `ok`, 0 `not ok`.
- `@test` counts over the three files per commit (`git show <c>:<file> | grep -c '^@test'`): de858aa0 126, 4cb6e0e1 132, 17b960b7 138, d3662b70 140, 201a4f87 140.
- `shellcheck scripts/lib/runtime-log.sh scripts/dev-cycle.sh test/scripts/dev-cycle-runtime-log.bats` exit 0; `scripts/hermeticity-lint --root .` exit 0 ("162 test file(s) checked, no unstubbed network spawns"); `scripts/confine-tests.sh --probe` exit 3 with `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (2026-12-03T07:41:39Z).

Matches logged pattern family "All 85 tests … pass claimed but the suites hold 97" only in kind; here the count is right.

**Evidence:** `$S/logs/bats-three.txt`, `$S/logs/lint.txt`

---

## Claim 14: "Live: the digest in this container prints, under decision 039, `FAIL lines: 0 of 58 lines.` (58 at that moment; the log grows) with every class 0 (real files, root-owned)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:67`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers today's live run (`0 of 82`, every class 0, 23 pins read, real root-owned files); does not establish the historical 58, since the log truncates at each firewall start and has grown since.
**Legibility-target:** for-orchestrator-synthesis

`env -u DEV_CYCLE_RUNTIME_ROOT -u DEV_CYCLE_RUNTIME_UID bash -c 'set -euo pipefail; source "$1"; rt_section' _ scripts/lib/runtime-log.sh`, cwd the worktree, exit 0, 2026-12-03T07:40:42Z, printed `FAIL lines: 0 of 82 lines. unpinned (…): 0; pinned (…): 0; no-pin (…): 0; address-unknown (…): 0. Pins read: 23 host-record line(s).` plus a bold count of 2 lines in none of the proxy's shapes (`Task was destroyed but it is pending!` and its `task: <Task pending …>` line). The shape of the claim holds; the number 58 is a past snapshot that cannot be re-observed.

**Evidence:** `$S/logs/live.txt`

---

## Claim 15: "The trigger test was `trig | grep -q` under `pipefail`: grep's early exit could kill `trig` with SIGPIPE past about 4 KB and drop the section with no line at all. Now the trigger text is captured once and matched in bash; a bats case uses an 84,000-byte section."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:72`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old pipeline's failure (reproduced) and the new capture-then-match code; does not establish an exact threshold (the failure is racy past ~4 KB).
**Legibility-target:** for-orchestrator-synthesis

Old code (`git show 4cb6e0e1 -- scripts/dev-cycle.sh`): `if trig < "$f" | env LC_ALL=C grep -qF -- /run/cc-sni-proxy/proxy.log; then`. `$S/probe2.sh` ran that pipeline 20 times per size under `set -o pipefail` (cwd `$S`, exit 0, timestamp `$S/logs/probe2.ts`): section bytes 2178 → 0/20 false, 3578 → 0/20, 4278 → 1/20, 14078 → 1/20, 84078 → 12/20. New code: `t="$(trig < "$f")"` then `"$t" != *"$RT_LOG"*` (`scripts/dev-cycle.sh:343-346`). The bats filler is `printf 'filler %.0s' $(seq 1 12000)` (`dev-cycle-runtime-log.bats:142`): 7 × 12,000 = 84,000 bytes.

**Evidence:** `scripts/dev-cycle.sh:343-346`; `test/scripts/dev-cycle-runtime-log.bats:141-145`; `$S/logs/probe2.txt`

---

## Claim 16: Review round 1 bullets: "Pin names fold to lower case"; "The pair listing sorts by class rank, `unpinned` first"; "The log path is matched through the lib's `RT_LOG`; the lib loads once at section 2, and a missing lib prints one bold 'NOT read' line there"; "a bats case holds the writers' format strings"; "A refusal now prints the digest's bold … shape"; "The log and pins stream straight from the checked fds into one awk (no copy in bash memory, no environment-size limit)"; "The proxy's CONTRACT docstring is not edited"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:73-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each listed change at HEAD; does not re-establish what pass 1 found (only that the fixes are present).
**Legibility-target:** for-orchestrator-synthesis

Quoted: `nm = tolower(F[j]); named[nm] = 1` (`runtime-log.sh:70`); `rank["unpinned"] = 1; rank["address-unknown"] = 2; rank["no-pin"] = 3; rank["pinned"] = 4` (`runtime-log.sh:102`); `if ! out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '` (`runtime-log.sh:62`); `echo "**Runtime evidence was NOT read** — $1 is $RT_WHY. …"` (`runtime-log.sh:114`). `cc-sni-proxy.py` is absent from the branch diff stat (paraphrased — no quote available because the claim covers absence of a file from the diff).

**Evidence:** `scripts/lib/runtime-log.sh:62-114`; `scripts/dev-cycle.sh:298-304`; `test/scripts/dev-cycle-runtime-log.bats:158-164`

---

## Claim 17: "Failure-pattern skip: the review-round fix(...) commit repairs this branch's own unmerged code (a pipe exit status and a case fold caught in review), not a shipped failure"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:80`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and content of the branch's fix(...) commits; does not establish how the build-loop gate counts skip lines (it may accept one line for both).
**Legibility-target:** for-author

The branch has two fix(...) commits, `17b960b7 fix(dev-cycle): runtime evidence review round 1` and `d3662b70 fix(dev-cycle): runtime evidence review round 2` (from `git log de858aa0..HEAD`). The line names one commit and only round 1's repairs; round 2 (an unset-function call, a partial-zero summary) also repairs unmerged branch code, so the reason holds, but precise version: "the two review-round fix(...) commits repair this branch's own unmerged code …".

**Evidence:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:80`, `:82-90`; `git log de858aa0..201a4f87`

---

## Claim 18a: Review round 2: "Section 2 now unsets `RT_LOG`/`RT_PINS` before sourcing and dispatches on `rt_loaded`; the lib-missing bats case exports `RT_LOG` and counts the NOT-read line once"; "The summary is now captured and printed only on success … (a bats case with a failing `awk` shim)"; "The summary prints the number of host-record lines read, and a bold 'cannot tell' when FAIL lines exist and no pin was read"; "`address-unknown` … now gets a bold 'cannot tell' line"; refusal reasons "not openable", "of unreadable ownership"; "the cut list uses the digest's '…'"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:85-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed mechanism at HEAD and its test; does not cover "step 2 lists every refusal cause" (Claim 18b).
**Legibility-target:** for-orchestrator-synthesis

`unset RT_LOG RT_PINS` and `rt_loaded` (`dev-cycle.sh:298-301`); `RT_LOG=/run/cc-sni-proxy/proxy.log run --separate-stderr timeout 60 bash …` and `[ "$(grep -c 'Runtime evidence was NOT read' <<< "$output")" -eq 1 ]` (`dev-cycle-runtime-log.bats:151-154`); `if (fails && !pins) printf "**No host-record line was read from the pins file**…` (`runtime-log.sh:97`); `if (cnt["address-unknown"]) printf "**%d FAIL line(s) carry no address**…` (`runtime-log.sh:98`); `printf "\342\200\246 %d more name and address pairs not listed…` (`runtime-log.sh:105`, the UTF-8 bytes of "…"). Tests 11, 13, 14 passed (`$S/logs/bats-runtime-log.txt`); probe1 case D printed `… is not openable.` for a mode-000 log.

**Evidence:** `scripts/dev-cycle.sh:298-304`; `scripts/lib/runtime-log.sh:37-40`, `:95-105`; `test/scripts/dev-cycle-runtime-log.bats:147-182`; `$S/logs/bats-runtime-log.txt`, `$S/logs/probe1.txt`

---

## Claim 18b: "step 2 lists every refusal cause"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:89`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 2's cause list against every `RT_WHY` value and the lib-missing line; does not judge whether the omitted causes need listing.
**Legibility-target:** for-author

Same finding as Claim 37: step 2's list omits the lib's `RT_WHY="of unreadable ownership"` (`runtime-log.sh:39`) and the lib-load line's "a symlink, or does not parse" (`dev-cycle.sh:303`). Precise version: "step 2 lists the refusal causes" or add the two.

**Evidence:** `scripts/lib/runtime-log.sh:32-40`, `:107`; `scripts/dev-cycle.sh:303`; `skills/dev-cycle/SKILL.md:628-629`

---

## Claim 19: "A record whose trigger names lib/runtime-log.sh's fixed log (decision 039's) is followed by 'Runtime evidence': its FAIL lines by class and by name and address, or a bold 'NOT read' line (one at the top of section 2 when the lib is missing); the lib's header says more."

**Location:** `scripts/dev-cycle.sh:94-97`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the dispatch and both refusal placements; does not establish anything beyond the lib-load condition's three branches.
**Legibility-target:** for-author

The top-of-section line prints when the lib is missing, a symlink, or fails `bash -n`, not only when missing:

```bash
# scripts/dev-cycle.sh:299-304
if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then
  # shellcheck source=lib/runtime-log.sh
  source "$rl"; rt_loaded=1
else
  echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script, a symlink, or does not parse: decide any trigger naming a runtime log \"cannot tell\"."; echo
fi
```

Precise version: "(one at the top of section 2 when the lib is missing, a symlink, or does not parse)". Low impact: the printed line itself names all three.

**Evidence:** `scripts/dev-cycle.sh:93-97`, `:298-304`

---

## Claim 20: "lib/runtime-log.sh, beside the reader lib … Without it, say so once, here. Dispatch keys on rt_loaded, never on RT_LOG alone: the caller's environment may carry an RT_LOG of its own."

**Location:** `scripts/dev-cycle.sh:294-297`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the once-only refusal and the `rt_loaded` guard with a caller-set `RT_LOG`; does not establish behaviour when the lib parses but fails at source time (it has no top-level commands besides two assignments and function definitions, `runtime-log.sh:20-115`).
**Legibility-target:** for-orchestrator-synthesis

The guard `[[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section` (`dev-cycle.sh:346`) short-circuits before `$RT_LOG` is expanded when the lib did not load, which matters under `set -euo pipefail` (`dev-cycle.sh:111`). Test 11 (`dev-cycle-runtime-log.bats:147-156`) runs a copy with the lib removed and `RT_LOG` exported: exit 0, one NOT-read line, no `#### Runtime evidence` (passed, `$S/logs/bats-runtime-log.txt`).

**Evidence:** `scripts/dev-cycle.sh:111`, `:294-304`, `:346`; `test/scripts/dev-cycle-runtime-log.bats:147-156`; `$S/logs/bats-runtime-log.txt`

---

## Claim 21: "A trigger naming the lib's fixed log gets its evidence (read-only)."

**Location:** `scripts/dev-cycle.sh:345`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match on the captured trigger text and that `rt_section` only opens files for reading; does not establish that a trigger quoting the path in another form (e.g. with a trailing slash or different case) gets evidence (it does not: the match is a literal substring).
**Legibility-target:** for-orchestrator-synthesis

`[[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section` (`dev-cycle.sh:346`); the only opens in the lib are `exec {RT_FD}<"$base$1"` (`runtime-log.sh:37`).

**Evidence:** `scripts/dev-cycle.sh:343-346`; `scripts/lib/runtime-log.sh:37`

---

## Claim 22: "Sourced by dev-cycle.sh at section 2, which calls rt_section after a decision record whose `## Revisit triggers` text names RT_LOG: repo text decides only whether this runs, never what it reads."

**Location:** `scripts/lib/runtime-log.sh:4-7`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the sole caller (`grep -rn 'runtime-log.sh\|rt_section' scripts` finds only `dev-cycle.sh` and the lib) and the `trig` extraction of `## Revisit triggers`; does not establish dispatch for decision-log rows (only records reach `rt_section`).
**Legibility-target:** for-orchestrator-synthesis

`trig() { awk '/^## Revisit triggers/ { on = 1; next } on && /^## / { exit } on && NF { print }'; }` (`dev-cycle.sh:307`) feeds `t`, matched at `dev-cycle.sh:346` (quoted in Claim 4). The paths are the lib's constants (Claim 4).

**Evidence:** `scripts/dev-cycle.sh:298-307`, `:343-346`

---

## Claim 23: "the SNI proxy's log (created by root, written by the proxy as ccproxy through root's fd) and the resolver's pins (written by root's init-firewall.sh)"

**Location:** `scripts/lib/runtime-log.sh:7-9`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the image's start path (`init-firewall.sh` runs as root, opens via `daemonize` before `setuid`); does not establish ownership of a log that pre-existed with another owner (`O_CREAT` keeps an existing file's owner; the lib then refuses it as non-root, so this fails closed).
**Legibility-target:** for-orchestrator-synthesis

`log_fd = os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)` (`cc-sni-proxy.py:260`) precedes the fork; the child `os.dup2(log_fd, 1)` / `os.dup2(log_fd, 2)` (`:287-288`) and then `os.setuid(pw.pw_uid)` (`:303`), with `--user ccproxy` passed at `init-firewall.sh:1286`. The pins: `compose_dnsmasq_conf "$dns_resolvers" "$ALLOWED_DOMAINS" "$CONTAINER_IP" "$PINNED_HOSTS" > "$DNSMASQ_CONF"` (`init-firewall.sh:995`); the script's sudo/root context is stated at `init-firewall.sh:620-623` ("this script runs via sudo").

**Evidence:** `devcontainer-config/cc-sni-proxy.py:252-311`; `devcontainer-config/init-firewall.sh:620-624`, `:994-995`, `:1263-1290`

---

## Claim 24: "Each is read only when no component of its path is a symlink and the opened file is a regular file owned by root; otherwise the section prints a bold 'NOT read' line with the reason, never a zero."

**Location:** `scripts/lib/runtime-log.sh:9-12`
**Type:** Invariant / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every `rt_open` failure branch and both call sites; "owned by root" holds unless the test override sets another owner (Claim 27); a FIFO swapped in after the `-f` check blocks rather than refuses (Claim 28).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/runtime-log.sh:53-55
  if ! rt_open "$RT_PINS" "$own"; then rt_refused "$RT_PINS"; return 0; fi
  pfd="$RT_FD"
  if ! rt_open "$RT_LOG" "$own"; then exec {pfd}<&-; rt_refused "$RT_LOG"; return 0; fi
```

Both return before the awk, so no `FAIL lines:` count is printed. Tests 4–5 assert `"$out" != *"FAIL lines:"*` for each refusal (passed); probe1 case D (unopenable) printed the refusal and no count.

**Evidence:** `scripts/lib/runtime-log.sh:26-56`, `:113-115`; `test/scripts/dev-cycle-runtime-log.bats:68-104`; `$S/logs/bats-runtime-log.txt`, `$S/logs/probe1.txt`

---

## Claim 25: "The formats are the writers' (cc-sni-proxy.py's FAIL line, compose_dnsmasq_conf's host-record line); a bats case holds the writers' format strings"

**Location:** `scripts/lib/runtime-log.sh:12-14`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four strings test 12 pins (FAIL f-string prefix, `listening on` prefix, the strftime call, the `host-record` echo); does not pin the ALLOW or REJECT f-strings or `original_dst`'s return shape, so a change there is caught only by the loud "none of the shapes" count, not by this test.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/dev-cycle-runtime-log.bats:159-163
    grep -qF 'log(f"FAIL sni={sni} orig_dst={orig}: ' "$REPO_ROOT/devcontainer-config/cc-sni-proxy.py"
    grep -qF 'log(f"listening on ' "$REPO_ROOT/devcontainer-config/cc-sni-proxy.py"
    grep -qF 'time.strftime("%Y-%m-%dT%H:%M:%S"), msg' "$REPO_ROOT/devcontainer-config/cc-sni-proxy.py"
    ...
    grep -qF 'echo "host-record=$name,$ip"' "$REPO_ROOT/devcontainer-config/init-firewall.sh"
```

Each string occurs in the writer (`cc-sni-proxy.py:205`, `:221`, `:171`; `init-firewall.sh:282`); test 12 passed.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:158-164`; `devcontainer-config/cc-sni-proxy.py:171`, `:205`, `:221`; `devcontainer-config/init-firewall.sh:282`; `$S/logs/bats-runtime-log.txt`

---

## Claim 26: "a line in none of the proxy's ALLOW, REJECT, FAIL or listening shapes is counted aloud, so a changed format never reads as zero."

**Location:** `scripts/lib/runtime-log.sh:14-15`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers format changes to the timestamp, to the FAIL keyword or field order, and non-proxy lines (all land in the bold "other" or "not classified" counts); does not establish the case of a FAIL relabelled as `ALLOW`, `REJECT` or `listening` (the non-FAIL shapes are checked by timestamp plus `$2` only), and blank lines are skipped uncounted.
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/runtime-log.sh:75-80
    !NF { next }
    { lines++ }
    {
      ts = $1 ~ /^[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]$/
      if (!/FAIL sni=/) { if (!ts || ($2 != "ALLOW" && $2 != "REJECT" && $2 != "listening")) { if (++other <= 5) O[other] = substr($0, 1, 200) } next }
    }
```

Any line containing `FAIL sni=` goes to the FAIL block, where a line out of shape is `bad++` and printed in bold (`:87`, `:99`). Test 9 (ERROR line and a traceback → `**2 line(s) in none …**`) passed; the live log's two asyncio lines were counted aloud (Claim 14).

**Evidence:** `scripts/lib/runtime-log.sh:75-101`; `test/scripts/dev-cycle-runtime-log.bats:130-139`; `$S/logs/bats-runtime-log.txt`, `$S/logs/live.txt`

---

## Claim 27: "DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need; when the root is set the section says so in bold. Read-only."

**Location:** `scripts/lib/runtime-log.sh:16-18`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the owner selection (`own` stays 0 unless the root is non-empty), the bold line, and that the lib opens files only for reading; "set" means non-empty (an empty root reads the real paths with owner 0 and no bold line, which is consistent); does not establish that only tests set it (any caller can, as the research doc's pre-mortem says).
**Legibility-target:** for-orchestrator-synthesis

`local own=0 …` then `own="${DEV_CYCLE_RUNTIME_UID:-0}"` only inside `if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]` (`runtime-log.sh:46-52`, quoted in Claim 10). Probe1 case G (root set to empty) printed the real-path header, no override line, and a refusal with no owner change. The lib's only file operations are `exec {RT_FD}<…` (read) and closes (`runtime-log.sh:37`, `:42`, `:55`, `:109`); awk writes only to its stdout and a `sort | cut | head` pipe (`:103`). Test 5's last step (UID unset) shows the root alone keeps owner 0.

**Evidence:** `scripts/lib/runtime-log.sh:37-55`, `:103-110`; `test/scripts/dev-cycle-runtime-log.bats:100-103`; `$S/logs/probe1.txt`

---

## Claim 28: "The fd is re-checked after the open, so a swap to a non-regular or non-root file after the path checks is seen (the directories are root's)."

**Location:** `scripts/lib/runtime-log.sh:23-25`
**Type:** Error-handling / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers swaps to a directory, device or non-root regular file (seen by the `/dev/fd` re-check); does not hold for a FIFO swapped in between `-f` (`:36`) and the open (`:37`): the open blocks and nothing is seen; also does not cover a component swapped to a symlink to another root-owned file (the research doc's named residual).
**Legibility-target:** for-author

Probe1 case H confirms a directory opened on the fd reads `not regular`. But the open itself is a blocking `exec {RT_FD}<"$base$1"` (`runtime-log.sh:37`), and the comment two lines later says so for the pre-check: `# Checked before the open too: opening a FIFO would block the digest.` (`:35`). A FIFO swapped in after `:36` therefore hangs the digest rather than being "seen" (paraphrased — no quote available because this is the known open(2) behaviour for a FIFO with no writer, not executed as a race here). The research doc names this residual (`research…md:52`), and only root can make the swap in the image (Claim 3), so impact is nil under S1. Precise version: "…so a swap to a non-root file or to a non-regular file other than a FIFO after the path checks is seen (a FIFO would block the open; the directories are root's)."

**Evidence:** `scripts/lib/runtime-log.sh:23-43`; `docs/working/research-2026-12-02-runtime-log-trigger-route.md:52`; `$S/logs/probe1.txt`

---

## Claim 29: "Checked before the open too: opening a FIFO would block the digest."

**Location:** `scripts/lib/runtime-log.sh:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a FIFO present at check time (refused as "not a regular file" before the open); does not cover a FIFO swapped in after the check (Claim 28).
**Legibility-target:** for-orchestrator-synthesis

`[[ -f "$base$1" ]] || { RT_WHY="not a regular file"; return 1; }` (`runtime-log.sh:36`) precedes the open at `:37`. Test 5's FIFO step (`dev-cycle-runtime-log.bats:96-98`) asserts `… proxy.log is not a regular file.` and ran under `timeout 60` without hanging (passed).

**Evidence:** `scripts/lib/runtime-log.sh:34-37`; `test/scripts/dev-cycle-runtime-log.bats:96-98`; `$S/logs/bats-runtime-log.txt`

---

## Claim 30: "One stream, read straight from the checked fds: the pins, a lone US (\037) line, then the log. The summary (about 40 lines) prints only if every read and awk succeeded; otherwise the refusal, never a partial zero."

**Location:** `scripts/lib/runtime-log.sh:57-59`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers read (`cat`) and awk failures under the caller's `pipefail` (dev-cycle.sh sets it at :111); does not establish the behaviour when sourced by a caller without `pipefail` (then a failed pins read prints `FAIL lines: 0 of 0 lines`, a partial zero — probe1 case C), nor a failure of the `sort | cut | head` pipe inside awk (awk still exits 0 and the pair list is dropped without notice — probe1 case E).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/runtime-log.sh:61-62 (excerpt ends :62; the awk program continues to :106 and the if to :108 — read)
  local out
  if ! out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '
```

```bash
# scripts/lib/runtime-log.sh:106-110
    }' )"; then
    RT_WHY="unread: a read or awk failed partway"; out=""
  fi
  exec {pfd}<&- {lfd}<&-
  if [[ -n "$RT_WHY" ]]; then rt_refused "$RT_LOG (or $RT_PINS)"; else printf '%s\n' "$out"; fi
```

Executed (`$S/probe1.sh`, cwd `$S`, exit 0): case B, a `cat` shim exiting 1 under `set -euo pipefail`, printed `**Runtime evidence was NOT read** — … is unread: a read or awk failed partway.` and no count; case C, the same without `pipefail`, printed `FAIL lines: 0 of 0 lines. … Pins read: 0 host-record line(s).`; case E, a `sort` shim exiting 3, printed the full summary and bold lines but no pair list. The only caller runs under `set -euo pipefail` (`dev-cycle.sh:111`), which `$(…)` inherits, so the claim holds where it is used. The leading `\n` keeps US on its own line when the pins file lacks a final newline (case F classified correctly). "About 40 lines": 1 summary + at most 4 bold lines + 5 quotes + 30 pairs + 1 "more" line = 41.

**Evidence:** `scripts/lib/runtime-log.sh:57-111`; `scripts/dev-cycle.sh:111`; `test/scripts/dev-cycle-runtime-log.bats:173-182`; `$S/logs/probe1.txt`

---

## Claim 31: "Pairs sort by class rank, so the trigger's pairs are listed first."

**Location:** `scripts/lib/runtime-log.sh:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ordering of the pair list (ranks 1–4, single-digit, sorted by `sort` under the inherited `LC_ALL=C`) and that mawk flushes the summary before the pipe's output; does not establish ordering within a class (lexical on the "class name ip" text).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/runtime-log.sh:102-104
      rank["unpinned"] = 1; rank["address-unknown"] = 2; rank["no-pin"] = 3; rank["pinned"] = 4
      for (k in by) { nk++; split(k, K, " "); print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30" }
      close("sort | cut -f 2- | head -n 30")
```

Probe1 case A printed, after the summary and bold lines: `- unpinned … 198.51.100.9: 1`, `- address-unknown …: 1`, `- pinned …: 1`. Test 8 (31 no-pin pairs plus one unpinned) shows the unpinned pair within the 30 listed; without the rank it would sort after every `- no-pin` line and be cut (passed).

**Evidence:** `scripts/lib/runtime-log.sh:102-105`; `test/scripts/dev-cycle-runtime-log.bats:122-128`; `$S/logs/probe1.txt`, `$S/logs/bats-runtime-log.txt`

---

## Claim 32: The classifier (pins parsing, case folding, FAIL shape, address match) reads the writers' real lines

**Location:** `scripts/lib/runtime-log.sh:63-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the proxy's FAIL, ALLOW, both REJECT, listening lines and stderr noise, and `compose_dnsmasq_conf`'s `host-record=<name>,<ipv4>` with capitals folded; does not establish that the FAIL line's `orig_dst` is the address the proxy itself connected to — the proxy resolves the name again and the FAIL line does not log that address (`cc-sni-proxy.py:198-205`), so a client that reached the proxy with a cached or hard-coded address reads as `unpinned` even if the proxy's own lookup returned the pin.
**Legibility-target:** for-orchestrator-synthesis

The FAIL text `f"FAIL sni={sni} orig_dst={orig}: {e} …"` (`cc-sni-proxy.py:205`) puts `orig_dst=<ip>:<port>:` (trailing colon) in `$4`, which `dst ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+:$/` and `dst == "unknown:"` match (`runtime-log.sh:85-86`); an empty `{e}` (a bare `TimeoutError`) does not shift fields. `sni` is lower-case by `normalise_name` and matches `/^sni=[a-z0-9][a-z0-9.-]*$/` under `LC_ALL=C`. Pins: `nm = tolower(F[j])` (`:70`) folds the capitals `HOST_LABEL='[A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?'` admits (`init-firewall.sh:134`). The non-SNI REJECT shape `log(f"REJECT orig_dst={orig}: {e}")` (`cc-sni-proxy.py:193`) has `$2 == "REJECT"`. Live run (Claim 14) over 82 real lines: 23 pins read, 0 FAIL, only 2 asyncio lines counted as other. Tests 1–3, 7 passed.

**Evidence:** `scripts/lib/runtime-log.sh:63-93`; `devcontainer-config/cc-sni-proxy.py:69-77`, `:185-213`, `:221`; `devcontainer-config/init-firewall.sh:134-135`, `:276-283`; `$S/logs/live.txt`, `$S/logs/bats-runtime-log.txt`

---

## Claim 33: The summary's class glosses — "unpinned (an address not among the name's host-record lines: the trigger)", "pinned (residual 1, a dead pin, not the trigger)", "no-pin (the name has no host-record line: a zone name, or one not pinned)", "address-unknown (the proxy logged no address)" — and the bold lines' texts

**Location:** `scripts/lib/runtime-log.sh:95-100`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each gloss against the classifier and decision 039's trigger text; does not settle whether a no-pin exact name meets the trigger (Claim 35).
**Legibility-target:** for-orchestrator-synthesis

Decision 039: "Revisit if `/run/cc-sni-proxy/proxy.log` … shows `FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines … A FAIL for a pinned address is residual 1 (a dead pin), not this trigger." (`docs/decisions/039-pin-resolver-to-phase-a.md:35`). Classifier: `if (ip == "unknown") c = "address-unknown"` / `else if (!(name in named)) c = "no-pin"` / `else if ((name SUBSEP ip) in pin) c = "pinned"` / `else c = "unpinned"` (`runtime-log.sh:88-91`), and `orig_dst` is `unknown` only when `getsockopt` failed (`cc-sni-proxy.py:163-164`).

**Evidence:** `scripts/lib/runtime-log.sh:88-101`; `docs/decisions/039-pin-resolver-to-phase-a.md:35`; `devcontainer-config/cc-sni-proxy.py:159-164`

---

## Claim 34: "(`scripts/lib/runtime-log.sh`; those two fixed root-owned files are the only reads outside the repo, and the cycle opens neither itself)"

**Location:** `skills/dev-cycle/SKILL.md:621-622`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers data reads made for decision evidence (the lib reads only those two; `--check-path` refuses both, so the cycle cannot open them through the reader); does not count code the digest loads from outside the repo when installed (its own libs beside `SCRIPT_DIR`, and `questions.sh` from `$HOME/.claude/scripts`, `dev-cycle.sh:423`).
**Legibility-target:** for-orchestrator-synthesis

The lib opens only `$base$RT_PINS` and `$base$RT_LOG` (`runtime-log.sh:37`, `:53-55`). The digest's other non-repo path is `[[ -f "$QS" ]] || QS="$HOME/.claude/scripts/questions.sh"` (`dev-cycle.sh:423`), a tool it runs, not evidence it reads.

**Evidence:** `scripts/lib/runtime-log.sh:37`, `:53-55`; `scripts/dev-cycle.sh:177-195`, `:423`

---

## Claim 35: "`unpinned` above zero fires the trigger; `pinned` is residual 1 (a dead pin), not the trigger; `no-pin` (a zone name, or a name never pinned) is evidence only."

**Location:** `skills/dev-cycle/SKILL.md:622-624`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers `unpinned` and `pinned` against decision 039 (both match its text) and `no-pin` for zone names; does not cover an exact allowlisted name that has no `host-record` line (phase A did not resolve it, or `compose_dnsmasq_conf` dropped its pin as malformed), which decision 039's literal text — "`FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines" — also matches.
**Legibility-target:** for-author

Decision 039 at `docs/decisions/039-pin-resolver-to-phase-a.md:35` quoted in Claim 33. A name with no pin is possible for an exact name: `echo "WARNING: malformed pin '$name $ip', omitted (the name forwards unpinned)" >&2` (`init-firewall.sh:279`). The lib's gloss already says "a zone name, or one not pinned" and the research doc explains why zones cannot be told apart without the allowlist (`research…md:38`). The decision's own gloss "That would mean the pin is not being served" argues no-pin is not the trigger, so this is a missing qualifier, not a wrong rule. Precise version: "`no-pin` (a zone name, or an exact name never pinned) is evidence only; an exact name here meets the trigger's wording but has no pin to serve: say which in the verdict."

**Evidence:** `skills/dev-cycle/SKILL.md:622-624`; `docs/decisions/039-pin-resolver-to-phase-a.md:35`; `devcontainer-config/init-firewall.sh:276-283`; `scripts/lib/runtime-log.sh:89`

---

## Claim 36: "Each bold line names its own verdict: FAIL lines with no address or in no known shape, or no pins read, mean 'cannot tell' for what they may hide; lines in none of the proxy's shapes (asyncio warnings, quoted) mean 'cannot tell' only if one could be a connection failure."

**Location:** `skills/dev-cycle/SKILL.md:624-627`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the four evidence bold lines and the NOT-read line (each names "cannot tell" and its condition); does not cover the test-only `**Test override**` bold line, which names no verdict (it never prints without `DEV_CYCLE_RUNTIME_ROOT`).
**Legibility-target:** for-orchestrator-synthesis

`runtime-log.sh:97` (`…decide \"cannot tell\" (a changed pins format, or nothing pinned)`), `:98` (`decide \"cannot tell\" for them`), `:99` (`decide \"cannot tell\" for what they may hide`), `:100` (`decide \"cannot tell\" only if one could be a connection failure`), `:114` (`Decide this trigger \"cannot tell\"`). Live, the asyncio lines are quoted under the bold count (Claim 14).

**Evidence:** `scripts/lib/runtime-log.sh:51`, `:97-101`, `:114`

---

## Claim 37: "**Runtime evidence was NOT read**, with the reason (a missing, symlinked, non-regular, unopenable or non-root file, a failed read, or the lib missing), means 'cannot tell', never zero FAIL lines."

**Location:** `skills/dev-cycle/SKILL.md:627-629`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the list against every `RT_WHY` value and the lib-load refusal; the "cannot tell, never zero" half is Verified (Claim 24); does not judge whether the omissions matter in practice.
**Legibility-target:** for-author

`RT_WHY` values: `"reached through a symlink ($p)"` (`runtime-log.sh:32`), `"missing (or a directory above it is unreadable)"` (`:34`), `"not a regular file"` (`:36`, `:38`), `"not openable"` (`:37`), `"of unreadable ownership"` (`:39`), `"owned by uid $u, not $2"` (`:40`), `"unread: a read or awk failed partway"` (`:107`). The list omits "of unreadable ownership" and names "a failed read" where the reason also covers an awk failure; the lib-load line also fires for "a symlink, or does not parse" (`dev-cycle.sh:303`), listed only as "the lib missing". Precise version: "(a missing, symlinked, non-regular, unopenable, non-root or unstattable file, a failed read or awk, or the lib missing, symlinked or unparseable)".

**Evidence:** `scripts/lib/runtime-log.sh:32-40`, `:107`; `scripts/dev-cycle.sh:303`

---

## Claim 38: "The log restarts empty each time the firewall starts, so zero covers only the time since then."

**Location:** `skills/dev-cycle/SKILL.md:629-630`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers truncation at each `init-firewall.sh` run that reaches the proxy start; "empty" means no prior lines (the new instance writes its `listening` line at once); does not establish how often the firewall restarts.
**Legibility-target:** for-orchestrator-synthesis

`os.O_WRONLY | os.O_CREAT | os.O_TRUNC` (`cc-sni-proxy.py:260`) in `daemonize`, invoked by `init-firewall.sh:1286` with `--log "$SNI_LOG"` where `SNI_LOG="$SNI_RUN_DIR/proxy.log"` (`init-firewall.sh:672`). The live log's first line is `2026-12-02T22:12:56 listening on 172.17.0.3:3443; 10 exact names, 3 zones` (`$S/logs/live.txt`).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:252-260`, `:321`; `devcontainer-config/init-firewall.sh:669-672`, `:1286-1287`; `$S/logs/live.txt`

---

## Claim 39: "Every case points both fixed paths under a temp dir with DEV_CYCLE_RUNTIME_ROOT: none reads the real /run or /etc."

**Location:** `test/scripts/dev-cycle-runtime-log.bats:4-5`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every case (setup exports the root; tests 11 and 14 inherit it; test 5 unsets only the UID); does not establish what `dev-cycle.sh`'s other sections read.
**Legibility-target:** for-orchestrator-synthesis

```bash
# test/scripts/dev-cycle-runtime-log.bats:19-21
    RT="$BATS_TEST_TMPDIR/rt"
    DEV_CYCLE_RUNTIME_UID="$(id -u)"
    export DEV_CYCLE_RUNTIME_ROOT="$RT" DEV_CYCLE_RUNTIME_UID
```

No test unsets `DEV_CYCLE_RUNTIME_ROOT` (`grep -n 'unset' test/scripts/dev-cycle-runtime-log.bats` shows `:13`, `:17`, `:101` only, none naming it — paraphrased — no quote available because the claim covers absence across the file).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:9-34`, `:101`, `:151`, `:178`

---

## Claim 40a: The bats test names (tests 1–13) say what each asserts

**Location:** `test/scripts/dev-cycle-runtime-log.bats:39-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers tests 1–13, each name against its assertions; test 8's "listed first" is shown by presence within the 30 listed (which needs the rank), not by position; test 14 is Claim 40b.
**Legibility-target:** for-orchestrator-synthesis

Read whole (`:1-182`). E.g. test 9's name "lines in none of the proxy's shapes are counted aloud; ALLOW, REJECT and listening are not" matches `[[ "$out" == *"FAIL lines: 0 of 5 lines."* && "$out" == *"**2 line(s) in none of the proxy's ALLOW, REJECT, FAIL or listening shapes**"* ]]` (`:137`) for five lines of which three are those shapes. All 14 passed (`timeout 600 bats test/scripts/dev-cycle-runtime-log.bats`, cwd the worktree, exit 0, 2026-12-03T07:38:13Z).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:39-171`; `$S/logs/bats-runtime-log.txt`, `$S/logs/bats.ts`

---

## Claim 40b: "a read or awk failure partway prints the refusal, never a partial zero"

**Location:** `test/scripts/dev-cycle-runtime-log.bats:173`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the awk failure the test injects; the read failure the name also claims is not exercised by the test (only by this report's probe1 case B, which passed under `pipefail`).
**Legibility-target:** for-author

The test shims only `awk`: `printf '#!/bin/sh\nexit 2\n' > "$BATS_TEST_TMPDIR/shim/awk"` (`:175`), and runs the lib under its own `set -euo pipefail` (`:178`). The "read" half holds in practice (probe1 case B), but the test name claims coverage it does not have. Precise version: name it "an awk failure partway …", or add a `cat` shim case.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:173-182`; `$S/logs/probe1.txt`

---

## Claim 41: Commit d4ffb3ff: "Hermetic cases: an unpinned FAIL is reported, a pinned one is residual 1, look-alikes never count pinned, a missing file reads not readable, and a symlink, FIFO or non-owner file is refused. Paths go under a temp dir. … test-only override DEV_CYCLE_RUNTIME_ROOT/_UID mirrors DEV_CYCLE_TODAY."

**Location:** `git log d4ffb3ff`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the six tests at that commit; does not establish the tests passed at that commit (not re-run).
**Legibility-target:** for-orchestrator-synthesis

`git show d4ffb3ff:test/scripts/dev-cycle-runtime-log.bats | grep '@test'` lists the six matching cases, including "a readable empty log reads zero; a missing log or pins file reads not readable, never zero" and "a symlinked log, a symlinked directory above it, a FIFO or a file not owned by the owner is refused". `DEV_CYCLE_TODAY` is the digest's test-only variable: `# DEV_CYCLE_TODAY exists only so tests can pin the date.` (`scripts/dev-cycle.sh:158`).

**Evidence:** `scripts/dev-cycle.sh:158-159`; `git show d4ffb3ff`

---

## Claim 42: Commit 4cb6e0e1: "A decision record whose trigger names /run/cc-sni-proxy/proxy.log is followed in section 2 by its FAIL lines by name and address, classed against the host-record pins … Both paths are fixed in the lib; each is refused through a symlink, when not regular, or not root-owned, and then reads 'Not readable', never zero."

**Location:** `git log 4cb6e0e1`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the message against the code at 4cb6e0e1 (where the refusal text was `Not readable: $p is $RT_WHY…`); at HEAD that text is now the bold "Runtime evidence was NOT read" shape, which the later commits record.
**Legibility-target:** for-orchestrator-synthesis

`git show 4cb6e0e1:scripts/lib/runtime-log.sh` line 52: `echo "Not readable: $p is $RT_WHY. Decide this trigger \"cannot tell\": an unread file is not zero FAIL lines."`; its `dev-cycle.sh` hunk adds the trigger-gated `source "$rl"; rt_section`.

**Evidence:** `git show 4cb6e0e1 -- scripts/dev-cycle.sh scripts/lib/runtime-log.sh`

---

## Claim 43: Commit 17b960b7: "The trigger text is captured once and matched against the lib's RT_LOG (grep -q under pipefail could drop the section silently past ~4 KB); the lib loads once at section 2. Pin names fold to lower case; pairs sort unpinned first; lines in none of the proxy's shapes are counted and the first five quoted; refusals use the bold NOT-read shape; both files stream from the checked fds into one awk. A bats case ties the writers' formats."

**Location:** `git log 17b960b7`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change (present at HEAD) and the ~4 KB failure (reproduced, Claim 15); does not re-check the commit's intermediate state separately from HEAD.
**Legibility-target:** for-orchestrator-synthesis

See Claims 15, 16, 25, 26, 31. "First five quoted": `if (++other <= 5) O[other] = substr($0, 1, 200)` (`runtime-log.sh:79`).

**Evidence:** `scripts/lib/runtime-log.sh:62-105`; `scripts/dev-cycle.sh:298-304`, `:343-346`; `$S/logs/probe2.txt`

---

## Claim 44: Commit d3662b70: "Section 2 unsets RT_LOG/RT_PINS before sourcing the lib and dispatches on rt_loaded, so a caller's RT_LOG cannot call a missing rt_section. The summary prints only when every read and awk succeeded, else the bold refusal. It counts the pins read (bold cannot-tell when FAILs meet zero pins) and flags address-less FAIL lines."

**Location:** `git log d3662b70`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each mechanism under the digest's `pipefail` (Claim 30's residue applies: the read-failure half depends on the caller's `pipefail`, and a failing `sort` inside awk drops the pair list silently); "Wording and counts fixed" is too vague to check.
**Legibility-target:** for-orchestrator-synthesis

See Claims 18a, 20, 30. Probe1 case B (read failure) and test 14 (awk failure) both printed the refusal.

**Evidence:** `scripts/dev-cycle.sh:298-304`, `:346`; `scripts/lib/runtime-log.sh:95-110`; `$S/logs/probe1.txt`, `$S/logs/bats-runtime-log.txt`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- **Claim 9** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`): Plan names `rt_read` (now `rt_open`) and says the lib is sourced after a record (now once at section 2).

### Mostly Accurate
- **Claim 17** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:80`): "the review-round fix(...) commit" — there are two (17b960b7, d3662b70); say both.
- **Claim 18b** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:89`): "step 2 lists every refusal cause" — it omits "of unreadable ownership" and the lib's symlink/parse causes.
- **Claim 19** (`scripts/dev-cycle.sh:96`): the top-of-section line fires when the lib is missing, a symlink, or does not parse, not only missing.
- **Claim 28** (`scripts/lib/runtime-log.sh:24-25`): a FIFO swapped in after the `-f` check blocks the open; it is not "seen" by the fd re-check.
- **Claim 35** (`skills/dev-cycle/SKILL.md:622-624`): `no-pin` also holds exact names with no pin line, which the decision's wording covers; say how to decide those.
- **Claim 37** (`skills/dev-cycle/SKILL.md:627-629`): the NOT-read cause list omits "of unreadable ownership", an awk failure, and the lib's symlink/parse causes.
- **Claim 40b** (`test/scripts/dev-cycle-runtime-log.bats:173`): the test name claims a read failure it does not inject (only `awk`).

### Unverifiable
- **Claim 14** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:67`): "0 of 58 lines" is a past snapshot of a log that truncates each firewall start; today's live run shows 0 of 82 with every class 0.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-r1.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (overwrite the stale file there), first line `Commit: 201a4f87`, every claim tagged with a Legibility-target and a Scope: line, ending with a Goal-Alignment Note; your final message carries the summary. Do not commit.
- Answered: yes. All eight brief groups were checked, most by execution: the 14-case suite and the three-suite 140-test run, shellcheck/lint/confine, a live read-only `rt_section` over the real files, the pre-fix `grep -q` SIGPIPE reproduction, and failure-injection probes (cat, sort, unopenable, directory swap). No Incorrect verdicts; seven wording-level Mostly accurate, one Stale plan line.
- Out of scope: the `docs/reviews/` files in the diff (excluded by the brief); the pre-existing "output line over 4096 bytes is cut" text in `dev-cycle.sh` (unchanged by this branch); whether decision 039's trigger should be judged on the proxy's resolved address rather than `orig_dst` (a design question for the decision, not a doc-vs-code mismatch).
- Escalate: two residues for a critic, neither a doc error at the current call site. (1) The lib's "never a partial zero" depends on the caller's `pipefail`: sourced without it, a failed pins read prints `FAIL lines: 0 of 0` (probe1 case C); the lib could `set -o pipefail` locally or check `PIPESTATUS`. (2) A failure of the `sort | cut | head` pipe inside awk drops the pair list with no notice while the counts still print (probe1 case E). Also for the decision's owner: the FAIL line logs only the client's `orig_dst`, not the address the proxy connected to, so `unpinned` means "the client was not at a pinned address" (Claim 32's Scope).
- Decisions I made: I verdicted Claim 28 Mostly accurate rather than Incorrect because the FIFO-after-check race needs root in the image and the residual is documented in the research doc; I verdicted Claim 35 Mostly accurate rather than Incorrect because decision 039's own gloss ("the pin is not being served") supports treating no-pin as evidence only; I counted "outside tests" in Claim 8 as code files only, which is the reading that yields the doc's 149/3.
