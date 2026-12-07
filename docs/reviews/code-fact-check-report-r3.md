Commit: 201a4f87

# Code Fact-Check Report

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route)
**Scope:** whole branch `feat/runtime-log-trigger-route`, `git diff de858aa0...201a4f87` excluding `docs/reviews/` (scripts/lib/runtime-log.sh, scripts/dev-cycle.sh, skills/dev-cycle/SKILL.md step 2, test/scripts/dev-cycle-runtime-log.bats, docs/working/research-2026-12-02-runtime-log-trigger-route.md), the commit messages `de858aa0..201a4f87`, and the writers they describe (devcontainer-config/cc-sni-proxy.py, devcontainer-config/init-firewall.sh)
**Checked:** 2026-12-02
**Total claims checked:** 42
**Summary:** 31 verified, 10 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable (sub-claims 32a/32b and 33a/33b counted separately)

Replicate r3 of the final confirming pass. Every execution ran with cwd under the scratch dir `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/fc3/` (written `$X/` below) or in the worktree for read-only suites, and the captured output is there; no file in the worktree was written except this report. The real `/run/cc-sni-proxy/proxy.log` and `/etc/dnsmasq.d/cc-allowlist.conf` were read read-only, once, through the lib itself (Claim 17). One proxy daemon was started on 127.0.0.1:38443 for the end-to-end check (Claim 2) and stopped by PID (3408932, confirmed gone). Before checking, I read `docs/reviews/hallucination-patterns.md`: its count-claim entries (lines 26-30) bear on the research doc's counts (Claims 7, 13); every count was recomputed and none matches a logged pattern. `rt_read` (Claim 8) is a rename, not a fabrication, so nothing is appended to the log.

Executions (all exit 0 unless stated; timestamps UTC):
- E1 `timeout 300 bats test/scripts/dev-cycle-runtime-log.bats` (cwd worktree, 2026-12-03T07:38:03Z): 14/14 ok. `$X/bats.out`, `$X/bats.ts`.
- E2 `timeout 580 bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats` (cwd worktree, 07:39:46Z): `1..140`, 140 ok. `$X/suites.out`, `$X/suites.ts`.
- E3 `shellcheck scripts/lib/runtime-log.sh scripts/dev-cycle.sh test/scripts/dev-cycle-runtime-log.bats; scripts/hermeticity-lint --root .` (cwd worktree, 07:42:51Z): both exit 0. `$X/lint.out`.
- E4 `timeout 60 scripts/confine-tests.sh --probe` (cwd worktree, 07:39:42Z): exit 3. `$X/confine.out`.
- E5 real files: `env -u DEV_CYCLE_RUNTIME_ROOT -u DEV_CYCLE_RUNTIME_UID bash -c 'set -euo pipefail; source "$1"; rt_section' _ scripts/lib/runtime-log.sh` (cwd `$X`, 07:38:15Z). `$X/real.out`.
- E6 synthetic 40-line log under `DEV_CYCLE_RUNTIME_ROOT=$X/rt1` (33 no-pin pairs, an unpinned, a pinned, an address-unknown, an underscore name, a multi-line FAIL) through the same `rt_section` call (cwd `$X`, 07:38:2xZ). `$X/order.out`.
- E7 PATH shim `cat` exiting 1, under `set -euo pipefail` and under `set -eu`; PATH shim `sort` exiting 3 (cwd `$X`, 07:38:59Z). `$X/catfail.out`.
- E8 end to end: `python3 -I devcontainer-config/cc-sni-proxy.py --daemon --pidfile $X/proxy/pid --listen 127.0.0.1:38443 --allowlist $X/proxy/allow --log $X/proxy/run/cc-sni-proxy/proxy.log --upstream-port 1`, then TLS ClientHellos for `localhost` (allowlisted) and `notallowed.test` (`$X/hello.py`), then the daemon started again, then the first log classified by `rt_section` with pins `host-record=localhost,127.0.0.9` (cwd `$X`, 07:44:02Z). `$X/e2e.ts`, `$X/e2e-log1.txt`, `$X/e2e-log2.txt`, `$X/e2e-classify.out`.
- E9 `timeout 60 scripts/dev-cycle.sh --check-path /run/cc-sni-proxy/proxy.log` (cwd worktree, 07:44Z). `$X/checkpath.out`.
- E10 `DEV_CYCLE_RUNTIME_ROOT=$X/rootlink` (a symlink to `$X/rt1`) through `rt_section` (cwd `$X`, 07:45:47Z). `$X/rootlink.out`.

---

## Claim 1: "`--check-path` refuses untracked paths, so step 2 can only record \"cannot tell\" for decision 039"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:5`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--check-path` refusing the log's absolute path (E9); does not establish the broader "refuses untracked paths", which the script's own usage text contradicts for gitignored files under docs/working/.
**Legibility-target:** for-author

E9 printed `skip /run/cc-sni-proxy/proxy.log: not an allowed path form`, so the conclusion for decision 039 holds. The mechanism as worded is too broad: the usage text says it prints "ok" for "a tracked file, or a gitignored one under docs/working/" (`scripts/dev-cycle.sh:23-24`), and the same research doc says so at line 11 ("allows tracked files and ignored files under `docs/working/` only"). Precise version: "refuses any path that is not tracked (or a gitignored file under docs/working/)".

**Evidence:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:5`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:11`, `scripts/dev-cycle.sh:22-25`, `$X/checkpath.out`

---

## Claim 2: "`log()` prints `%Y-%m-%dT%H:%M:%S <msg>`; the FAIL line is `FAIL sni=<name> orig_dst=<ip>:<port>: <error> (...)`. ... `orig_dst` is `inet_ntoa` of the kernel's original destination, or `unknown`. The daemon opens the log as root (`os.open(..., 0o644)`) before dropping to `ccproxy`, with `O_TRUNC`: the log restarts each firewall start."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the timestamp and FAIL formats, the `unknown` fallback, the open-before-setuid order and the truncation on every daemon start; does not establish that the FAIL line's `orig_dst` is the address the proxy dialled (it is the client's original destination; see Claim 32b).
**Legibility-target:** for-orchestrator-synthesis

```python
# devcontainer-config/cc-sni-proxy.py:171
    print(time.strftime("%Y-%m-%dT%H:%M:%S"), msg, flush=True)
# devcontainer-config/cc-sni-proxy.py:205
            log(f"FAIL sni={sni} orig_dst={orig}: {e} (name unresolvable, or address not admitted by the ipset)")
# devcontainer-config/cc-sni-proxy.py:260
    log_fd = os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)
```

`original_dst` returns `f"{socket.inet_ntoa(ip)}:{port}"` or `"unknown"` (`devcontainer-config/cc-sni-proxy.py:160-164`). The open at :260 precedes the fork and the child's `os.setuid(pw.pw_uid)` (`:303`); `init-firewall.sh` runs as root via `sudo` (`devcontainer-config/devcontainer.json:141`) and starts the daemon with `--user ccproxy ... --log "$SNI_LOG"` on every run (`devcontainer-config/init-firewall.sh:1286-1287`). E8 produced `2026-12-02T23:44:02 FAIL sni=localhost orig_dst=127.0.0.1:38443: [Errno 111] Connect call failed ('127.0.0.1', 1) (name unresolvable, ...)`, and after a second daemon start the log held only the new `listening` line (`$X/e2e-log2.txt`).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:160-171`, `devcontainer-config/cc-sni-proxy.py:185-207`, `devcontainer-config/cc-sni-proxy.py:253-311`, `devcontainer-config/init-firewall.sh:1263-1290`, `$X/e2e-log1.txt`, `$X/e2e-log2.txt`

---

## Claim 3: "`compose_dnsmasq_conf`: one `host-record=<name>,<ipv4>` per address, as root. In this container both files are `root:root` 0644 under `root:root` 0755 directories."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:13`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the host-record writer and the observed modes at 2026-12-03T07:38Z; does not establish the modes on other images.
**Legibility-target:** for-orchestrator-synthesis

```bash
# devcontainer-config/init-firewall.sh:276-283
  while read -r name ip; do
    [ -n "$name" ] || continue
    if [[ ! "$name" =~ $HOST_RE ]] || [[ ! "$ip" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
      echo "WARNING: malformed pin '$name $ip', omitted (the name forwards unpinned)" >&2
      continue
    fi
    echo "host-record=$name,$ip"
  done < <(printf '%s\n' "$pins" | sort -u)
```

(excerpt ends :283; enclosing `compose_dnsmasq_conf` continues to :284 — read.) The output goes to `$DNSMASQ_CONF` and is `chmod 0644` (`:995-996`). `ls -ld` showed `/etc/dnsmasq.d` and `/run/cc-sni-proxy` as `drwxr-xr-x root root`, `cc-allowlist.conf` and `proxy.log` as `-rw-r--r-- root root` (paraphrased — no quote available because this is `ls` output, not a file).

**Evidence:** `devcontainer-config/init-firewall.sh:232-284`, `devcontainer-config/init-firewall.sh:993-996`

---

## Claim 4: "Test overrides of image paths elsewhere are env variables (`CC_SNI_RUN_DIR`, `CC_DNSMASQ_CONF` in `init-firewall.sh`); the digest's own test-only variable is `DEV_CYCLE_TODAY`." / "`GATE_CODE` already covers `scripts/lib/`" / "Existing digest tests are untouched"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:14`, `:20`, `:21`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three names, the GATE_CODE pattern and the diff's file list; does not establish that GATE_CODE's consumers treat the new lib as gate code at merge time beyond the regex match.
**Legibility-target:** for-orchestrator-synthesis

`DNSMASQ_CONF="${CC_DNSMASQ_CONF:-/etc/dnsmasq.d/cc-allowlist.conf}"` (`devcontainer-config/init-firewall.sh:624`); `SNI_RUN_DIR="${CC_SNI_RUN_DIR:-/run/cc-sni-proxy}"` (`:669`); `# DEV_CYCLE_TODAY exists only so tests can pin the date.` (`scripts/dev-cycle.sh:158`); `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` (`scripts/lib/dev-cycle-read.sh:1063`). `git diff --stat de858aa0...201a4f87` lists no `test/scripts/dev-cycle.bats` (paraphrased — no quote available because the claim is about the absence of a path in diff output).

**Evidence:** `devcontainer-config/init-firewall.sh:624`, `devcontainer-config/init-firewall.sh:669`, `scripts/dev-cycle.sh:158`, `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 5: "Symlinks: every component below the root is tested with `-L`, then the opened fd is re-checked (regular, owner), so a swap to a non-regular or non-root file after the path checks is seen; a component swapped for a symlink to another root-owned file after the walk is not, and only root can make that swap"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the walk over the fixed path's components, the fd re-check and the stated residual; does not establish anything about the components of `DEV_CYCLE_RUNTIME_ROOT` itself, which are not walked (E10: a symlinked root is read, announced by the bold Test override line).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/runtime-log.sh:29-33
  while [[ -n "$rest" ]]; do
    c="${rest%%/*}"; if [[ "$rest" == */* ]]; then rest="${rest#*/}"; else rest=""; fi
    p+="/$c"
    [[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }
  done
# scripts/lib/runtime-log.sh:37-40
  { exec {RT_FD}<"$base$1"; } 2>/dev/null || { RT_WHY="not openable"; return 1; }
  if [[ ! -f "/dev/fd/$RT_FD" ]]; then RT_WHY="not a regular file"
  elif ! u="$(stat -L -c %u -- "/dev/fd/$RT_FD" 2>/dev/null)"; then RT_WHY="of unreadable ownership"
  elif [[ "$u" != "$2" ]]; then RT_WHY="owned by uid $u, not $2"; fi
```

"below the root" is exact: the walk starts from `rest="${1#/}"` (`:27`), the fixed path, under `$base`. E1 case 5 refused a symlinked pins file, a symlinked log and a symlinked parent directory, and reported "owned by uid 1000, not 0" from the fd's `stat` (`test/scripts/dev-cycle-runtime-log.bats:80-104`). E10 shows the root prefix is not walked.

**Evidence:** `scripts/lib/runtime-log.sh:26-43`, `test/scripts/dev-cycle-runtime-log.bats:80-104`, `$X/bats.out`, `$X/rootlink.out`

---

## Claim 6: "Zone and unpinned exact names: a FAIL for a name with no `host-record` line prints as `no-pin` rather than as the trigger; telling a zone from an exact name needs the proxy's allowlist, a third file out of scope."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's no-pin branch; does not establish that this reading matches decision 039's literal trigger text for an exact name that has no pin (see Claim 33b).
**Legibility-target:** for-orchestrator-synthesis

`else if (!(name in named)) c = "no-pin"` (`scripts/lib/runtime-log.sh:89`); E6 classed 33 names absent from the pins as `no-pin` (`$X/order.out`). The pins file carries no zone/exact distinction: zones appear only as `server=/<zone>/` lines (`devcontainer-config/init-firewall.sh:250-272`), and the exact/zone split lives in `$SNI_ALLOWLIST` (`:1277-1283`).

**Evidence:** `scripts/lib/runtime-log.sh:88-91`, `devcontainer-config/init-firewall.sh:250-283`, `$X/order.out`

---

## Claim 7: "a new lib (`scripts/lib/runtime-log.sh`, 115 lines after review round 2, by `wc -l`) rather than growing `dev-cycle.sh` (784 lines at the base, 801 after). Lines changed outside tests: 149 added, 3 removed"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four line counts; does not establish the "outside tests" qualifier, which the 149 does not match.
**Legibility-target:** for-author

`wc -l`: lib 115, `dev-cycle.sh` 784 at `de858aa0` and 801 at HEAD. `git diff --numstat` gives `20 3 scripts/dev-cycle.sh`, `115 0 scripts/lib/runtime-log.sh`, `14 0 skills/dev-cycle/SKILL.md`: 149 added, 3 removed. Those are the code and skill lines only; "outside tests" would also include this research doc (`112 0`) and the review files (paraphrased — no quote available because the figures are command output, reproduced in this paragraph). Precise version: "lines changed in code and the skill".

**Evidence:** `scripts/lib/runtime-log.sh:1-115`, `scripts/dev-cycle.sh:1-801`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`

---

## Claim 8: "2. `scripts/lib/runtime-log.sh` with `rt_read` and `rt_section`; `dev-cycle.sh` sources it after a record whose trigger names the log, and says \"NOT read\" if the lib is missing or does not parse."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the plan step's function name and load point against HEAD; does not establish anything about the plan's other steps, which match.
**Legibility-target:** for-author

`rt_read` existed at `4cb6e0e1` (`git show 4cb6e0e1:scripts/lib/runtime-log.sh` line 22, `rt_read() {`) and has no match at HEAD outside `docs/reviews/` (unrelated `import_readers` hits only); the function is now `rt_open() {` (`scripts/lib/runtime-log.sh:26`). The lib is now sourced once at section 2's top, before any record, not after a matching record:

```bash
# scripts/dev-cycle.sh:298-301
rl="$SCRIPT_DIR/lib/runtime-log.sh"; rt_loaded=0; unset RT_LOG RT_PINS
if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then
  # shellcheck source=lib/runtime-log.sh
  source "$rl"; rt_loaded=1
```

(excerpt ends :301; the if/else continues to :304 — read.) The doc's own Review round 1 (line 75) records the move. Also the missing-lib message now covers "a symlink" too (`:303`).

**Evidence:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:75`, `scripts/lib/runtime-log.sh:26`, `scripts/dev-cycle.sh:298-304`

---

## Claim 9: "A path override reachable outside tests ... only prefixes the two fixed paths (no free path), it keeps the root-owner check unless `DEV_CYCLE_RUNTIME_UID` is also set, and it is printed in bold in the digest" (also line 36: "the section prints a bold \"Test override\" line whenever the root is set")

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:49`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers prefix-only use, the owner default and the bold line; does not establish behaviour when `DEV_CYCLE_RUNTIME_ROOT` is set but empty (then it is ignored: `[[ -n ... ]]`, real paths, no bold line, consistent with the claim).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/runtime-log.sh:49-52
  if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]; then
    own="${DEV_CYCLE_RUNTIME_UID:-0}"
    echo "**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it (owner uid $own), not the image's files."
  fi
```

`own` starts at 0 (`:46`), so `DEV_CYCLE_RUNTIME_UID` is read only inside this branch; the root is used only as `$base` before `$1` (`:27`, `:34-37`). E1 case 5's last step unsets the UID under the root and gets "owned by uid 1000, not 0".

**Evidence:** `scripts/lib/runtime-log.sh:27`, `scripts/lib/runtime-log.sh:45-56`, `test/scripts/dev-cycle-runtime-log.bats:100-103`, `$X/bats.out`

---

## Claim 10: "a line counts only in the proxy's full shape (timestamp, `FAIL`, `sni=` hostname, `orig_dst=<dotted quad>:<port>:`), and the address compares as an exact string against that same name's pins ... Any other line holding `FAIL sni=` is counted as unclassified, in bold. The name in the log has passed the proxy's hostname check, so it cannot carry spaces to shift fields."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shape test, the exact (name, address) key and the unclassified count; does not establish which address `orig_dst` is relative to the one the proxy dialled (Claim 32b).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/runtime-log.sh:83-87
      ok = ts && $2 == "FAIL" && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/
      name = substr($3, 5); dst = substr($4, 10)
      if (ok && dst ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+:$/) { sub(/:.*/, "", dst); ip = dst }
      else if (ok && dst == "unknown:") ip = "unknown"
      else { bad++; next }
```

(excerpt ends :87; the enclosing awk rule continues to :93 and is read: classification by `(name SUBSEP ip) in pin`.) `LABEL = re.compile(r"^[a-z0-9]([a-z0-9-]*[a-z0-9])?$")` (`devcontainer-config/cc-sni-proxy.py:58`) admits no space. E1 case 3 and E6 (an `a_b.example.test` name and a continuation line holding `FAIL sni=` both counted in the bold "2 FAIL line(s) in no known shape") confirm.

**Evidence:** `scripts/lib/runtime-log.sh:77-93`, `devcontainer-config/cc-sni-proxy.py:58-77`, `test/scripts/dev-cycle-runtime-log.bats:55-66`, `$X/order.out`

---

## Claim 11: "a missing, symlinked, non-regular or non-root file prints \"**Runtime evidence was NOT read** ... cannot tell\", and no `FAIL lines:` count at all (missing and symlink tested on both files; FIFO on the log; wrong owner on the pins file, read first). A readable empty log reads zero" / "Residual: a FIFO swapped in after the `-f` check would block the open; only root can write those directories"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:51-52`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed refusal and test; does not establish the FIFO case on the pins file or the wrong-owner case on the log (untested, same code path).
**Legibility-target:** for-orchestrator-synthesis

`if ! rt_open "$RT_PINS" "$own"; then rt_refused "$RT_PINS"; return 0; fi` precedes the log's open (`scripts/lib/runtime-log.sh:53-55`), so the pins file is read first. E1 cases 4 and 5 assert each listed case and `!= *"FAIL lines:"*` (`test/scripts/dev-cycle-runtime-log.bats:68-104`). The FIFO residual matches `[[ -f "$base$1" ]] || ...` at `:36` preceding the open at `:37`.

**Evidence:** `scripts/lib/runtime-log.sh:34-37`, `scripts/lib/runtime-log.sh:53-56`, `scripts/lib/runtime-log.sh:113-115`, `test/scripts/dev-cycle-runtime-log.bats:68-104`, `$X/bats.out`

---

## Claim 12: "Failure-pattern grep: FP-034, FP-146, FP-167, FP-193" and the descriptions "FP-034 (fixed tmp path symlink TOCTOU) and FP-193 (an existence test followed a symlinked parent)", "FP-146, FP-167 (symlink hashed by target; tracked symlink to an absolute host path)", with the grep command on line 60

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:56-58`, `:60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the IDs' existence, their descriptions and the grep's result set; does not establish the line-58 conclusion "no symlink is followed at all here" (see Claim 13).
**Legibility-target:** for-orchestrator-synthesis

Running the line-60 grep and extracting IDs yields exactly `FP-034 FP-146 FP-167 FP-193`. `docs/failure-patterns.md`: `**FP-034** 2026-07-21 symptom:fixed-tmp-path-symlink-toctou` (`:176`), `**FP-146** ... symptom:symlink-hashed-by-target-only-rewritten-content-invisible` (`:288`), `**FP-167** ... symptom:tracked-symlink-to-absolute-host-path-is-dangling` (`:309`), `**FP-193** ... symptom:existence-test-followed-a-symlinked-parent-directory...` (`:335`).

**Evidence:** `docs/failure-patterns.md:176`, `docs/failure-patterns.md:288`, `docs/failure-patterns.md:309`, `docs/failure-patterns.md:335`

---

## Claim 13: "FP-146, FP-167 (...): no symlink is followed at all here."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:58`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the path walk's refusal of any symlinked component that exists at walk time; does not establish the absolute "at all", which the same doc's line 37 and the test-root prefix qualify.
**Legibility-target:** for-author

The walk refuses every symlinked component of the fixed path (`scripts/lib/runtime-log.sh:32`). Two qualifiers the sentence omits: a component swapped for a symlink after the walk is followed by the open at `:37` (the doc's own line 37 says so), and the components of `DEV_CYCLE_RUNTIME_ROOT` are followed (E10). The fd re-check reads `/dev/fd/$RT_FD`, itself a link to the opened file, by design. Precise version: "no symlink present at check time is followed below the root."

**Evidence:** `scripts/lib/runtime-log.sh:27-38`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:37`, `$X/rootlink.out`

---

## Claim 14: "`bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`: 132 ok before review, 138 after round 1, 140 after round 2." / "shellcheck ... clean. `scripts/hermeticity-lint --root .`: clean." / "`scripts/confine-tests.sh --probe` exits 3: \"confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.\""

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:64-66`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 140 ok at HEAD, the test counts at the earlier commits, shellcheck, the lint and the probe; does not establish that 132 and 138 were passing runs (counted from `@test` lines at `aa43fe31` and `17b960b7`, not re-run).
**Legibility-target:** for-orchestrator-synthesis

E2: `1..140`, 140 `ok`, exit 0. `@test` counts across the three files: 132 at `aa43fe31`, 138 at `17b960b7`, 140 at `d3662b70`. E3: shellcheck exit 0; lint printed `hermeticity-lint: 162 test file(s) checked, no unstubbed network spawns.` E4: exit 3, first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` (paraphrased — no quote available beyond the lines quoted because the rest is command output captured in the logs).

**Evidence:** `$X/suites.out`, `$X/suites.ts`, `$X/lint.out`, `$X/confine.out`, `$X/confine.ts`

---

## Claim 15: "The trigger test was `trig | grep -q` under `pipefail`: grep's early exit could kill `trig` with SIGPIPE past about 4 KB and drop the section with no line at all. Now the trigger text is captured once and matched in bash; a bats case uses an 84,000-byte section."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:72`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the old code's shape, the new capture and the test's size; does not re-establish the SIGPIPE miss rate (prior rubric row A1 records it as executed; not re-run here).
**Legibility-target:** for-orchestrator-synthesis

At `4cb6e0e1`: `if trig < "$f" | env LC_ALL=C grep -qF -- /run/cc-sni-proxy/proxy.log; then` (`git show 4cb6e0e1:scripts/dev-cycle.sh` line 334), with `set -euo pipefail` at the top. Now `t="$(trig < "$f")"` and `[[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section` (`scripts/dev-cycle.sh:343-346`). The test's section is `printf 'filler %.0s' $(seq 1 12000)`, 7 × 12,000 = 84,000 bytes (`test/scripts/dev-cycle-runtime-log.bats:142`).

**Evidence:** `scripts/dev-cycle.sh:111`, `scripts/dev-cycle.sh:343-346`, `test/scripts/dev-cycle-runtime-log.bats:141-145`

---

## Claim 16: "a bats case holds the writers' format strings (`cc-sni-proxy.py`'s FAIL f-string and timestamp, init-firewall.sh's `host-record` echo) ... (the real log holds asyncio warnings, so the count is honest noise, not zero). ... `cc-sni-proxy.py` is an enforcement file (a live-verified trailer ...)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:76`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bats case's four greps, the real log's non-proxy lines and the enforcement pattern; does not establish that the ALLOW and REJECT shapes are held by any test (they are not; their drift would surface as the bold other-lines count).
**Legibility-target:** for-orchestrator-synthesis

`grep -qF 'log(f"FAIL sni={sni} orig_dst={orig}: '`, `'log(f"listening on '`, `'time.strftime("%Y-%m-%dT%H:%M:%S"), msg'`, `'echo "host-record=$name,$ip"'` (`test/scripts/dev-cycle-runtime-log.bats:159-163`); E1 case 12 ok. E5 on the real log printed `**2 line(s) in none of the proxy's ALLOW, REJECT, FAIL or listening shapes**` quoting `Task was destroyed but it is pending!`. `hooks/live-verify-gate.sh:116` lists `cc-sni-proxy\.py` in `enforcement=`.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:158-164`, `hooks/live-verify-gate.sh:116`, `$X/real.out`, `$X/bats.out`

---

## Claim 17: "Live: the digest in this container prints, under decision 039, `FAIL lines: 0 of 58 lines.` (58 at that moment; the log grows) with every class 0 (real files, root-owned)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib reading the real root-owned files with every class 0, true as of the live log at 2026-12-03T07:38:15Z (81 lines then); does not reproduce the historical 58, a time-varying count.
**Legibility-target:** for-orchestrator-synthesis

E5 printed `FAIL lines: 0 of 81 lines. unpinned (...): 0; pinned (...): 0; no-pin (...): 0; address-unknown (...): 0. Pins read: 23 host-record line(s).` — the same shape, every class 0, read with owner 0 and no override.

**Evidence:** `$X/real.out`

---

## Claim 18: "Failure-pattern skip: the review-round fix(...) commit repairs this branch's own unmerged code (a pipe exit status and a case fold caught in review), not a shipped failure"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that `17b960b7` fixes code first added on this branch (`4cb6e0e1`); does not establish whether `d3662b70` (round 2) also warranted a skip line (none is written for it).
**Legibility-target:** for-orchestrator-synthesis

`17b960b7`'s message: "(grep -q under pipefail could drop the section silently past ~4 KB) ... Pin names fold to lower case"; both defects are in `4cb6e0e1`'s new code (`git show 4cb6e0e1:scripts/dev-cycle.sh` line 334; the pre-fold `nm` assignment in that commit's lib), neither on `de858aa0` (paraphrased — no quote available because the claim spans two commits' diffs).

**Evidence:** `scripts/lib/runtime-log.sh:69-70`, `scripts/dev-cycle.sh:343-346`

---

## Claim 19: "With the lib missing and an `RT_LOG` in the caller's environment, the digest called an undefined `rt_section` and died. Section 2 now unsets `RT_LOG`/`RT_PINS` before sourcing and dispatches on `rt_loaded` ..." / "A read or awk failure partway printed a zero summary before the digest died. The summary is now captured and printed only on success; otherwise the bold refusal (a bats case with a failing `awk` shim)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:85-86`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old dispatch, the new one and the captured-output path in the digest (which runs under `pipefail`); does not establish the lib's behaviour for a caller without `pipefail` (Claim 29).
**Legibility-target:** for-orchestrator-synthesis

At `17b960b7`: `[[ -z "${RT_LOG-}" || "$t" != *"$RT_LOG"* ]] || rt_section` (that commit's `scripts/dev-cycle.sh` line 343), reached even when the lib was not sourced. Now `unset RT_LOG RT_PINS` and `[[ $rt_loaded -eq 0 || ... ]]` (`scripts/dev-cycle.sh:298`, `:346`). E1 cases 11 and 14 pass; E7 shows a failing `cat` also prints the refusal under `set -euo pipefail`.

**Evidence:** `scripts/dev-cycle.sh:298-304`, `scripts/dev-cycle.sh:346`, `scripts/lib/runtime-log.sh:61-110`, `test/scripts/dev-cycle-runtime-log.bats:147-156`, `test/scripts/dev-cycle-runtime-log.bats:173-182`, `$X/catfail.out`

---

## Claim 20: "Pins-format drift ... The summary prints the number of host-record lines read, and a bold \"cannot tell\" when FAIL lines exist and no pin was read." / "`address-unknown` ... now gets a bold \"cannot tell\" line" / "Wording: refusal reasons read as English after \"is\" ...; the cut list uses the digest's \"…\"; the stale test name is fixed; step 2 lists every refusal cause."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:87-89`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pins count, the two bold lines, the wording, the ellipsis and the renamed test; does not hold for "step 2 lists every refusal cause", which omits the lib's "of unreadable ownership" (Claim 36).
**Legibility-target:** for-author

`if (fails && !pins) printf "**No host-record line was read from the pins file**: ...` and `if (cnt["address-unknown"]) printf "**%d FAIL line(s) carry no address**: decide \"cannot tell\" ...` (`scripts/lib/runtime-log.sh:97-98`); `printf "\342\200\246 %d more ..."` (`:105`, UTF-8 for "…"). The test name changed from "reads not readable" to "reads NOT read" (diff of `@test` lines between `17b960b7` and HEAD). The skill's list (`skills/dev-cycle/SKILL.md:628-629`) has no counterpart for `RT_WHY="of unreadable ownership"` (`scripts/lib/runtime-log.sh:39`).

**Evidence:** `scripts/lib/runtime-log.sh:39`, `scripts/lib/runtime-log.sh:94-105`, `skills/dev-cycle/SKILL.md:627-629`, `test/scripts/dev-cycle-runtime-log.bats:68`, `$X/order.out`

---

## Claim 21: "Not changed: the in-band `\037` separator ...: a pins line equal to it would turn the rest into loud \"other\" lines, and the root writer's name and address checks cannot emit one."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the awk's handling of an early separator and the host-record writer's checks; does not establish that `server=` lines (whose `$ns` comes from `compose_dns_resolvers`) can never be a lone US byte (not traced).
**Legibility-target:** for-orchestrator-synthesis

`!inlog && $0 == "\037" { inlog = 1; next }` (`scripts/lib/runtime-log.sh:63`) flips once; later pins lines, and the real separator, then fail the timestamp test and go to `other` (`:79`), printed in bold (`:100`). The host-record writer requires `$HOST_RE` and a dotted quad (`devcontainer-config/init-firewall.sh:278`).

**Evidence:** `scripts/lib/runtime-log.sh:62-79`, `scripts/lib/runtime-log.sh:100`, `devcontainer-config/init-firewall.sh:276-283`

---

## Claim 22: "A record whose trigger names lib/runtime-log.sh's fixed log (decision 039's) is followed by \"Runtime evidence\": its FAIL lines by class and by name and address, or a bold \"NOT read\" line (one at the top of section 2 when the lib is missing); the lib's header says more."

**Location:** `scripts/dev-cycle.sh:93-97`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the dispatch and the two output forms; does not cover the lib being a symlink or unparseable, which also produce the top-of-section line.
**Legibility-target:** for-author

`if [[ -f "$rl" && ! -L "$rl" ]] && bash -n -- "$rl" 2>/dev/null; then` ... `else echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script, a symlink, or does not parse: ..."` (`scripts/dev-cycle.sh:299-303`). The header names only "missing". E1 cases 1 and 11 confirm both forms. Precise version: "when the lib is missing, a symlink, or does not parse".

**Evidence:** `scripts/dev-cycle.sh:93-97`, `scripts/dev-cycle.sh:298-304`, `scripts/dev-cycle.sh:346`, `$X/bats.out`

---

## Claim 23: "Without it, say so once, here." / "Dispatch keys on rt_loaded, never on RT_LOG alone: the caller's environment may carry an RT_LOG of its own." / "A trigger naming the lib's fixed log gets its evidence (read-only)."

**Location:** `scripts/dev-cycle.sh:294-297`, `scripts/dev-cycle.sh:345`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers single printing, the dispatch key and that only the `## Revisit triggers` text is matched; does not establish the evidence when two records name the log (each gets its own `rt_section`, by reading).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/dev-cycle.sh:343-346
  t="$(trig < "$f")"
  [[ -z "$t" ]] || printf '%s\n' "$t" | sed 's/^/> /'
  # A trigger naming the lib's fixed log gets its evidence (read-only).
  [[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section
```

(excerpt ends :346; the enclosing `for` loop closes at :347 — read.) The missing-lib echo sits outside the loop (`:303`). E1 case 11 exports `RT_LOG` with the lib removed, exits 0 and counts exactly one NOT-read line (`test/scripts/dev-cycle-runtime-log.bats:151-155`); case 6 confirms a non-naming trigger gets nothing.

**Evidence:** `scripts/dev-cycle.sh:294-304`, `scripts/dev-cycle.sh:327-347`, `test/scripts/dev-cycle-runtime-log.bats:106-112`, `test/scripts/dev-cycle-runtime-log.bats:147-156`, `$X/bats.out`

---

## Claim 24: "Sourced by dev-cycle.sh at section 2, which calls rt_section after a decision record whose `## Revisit triggers` text names RT_LOG: repo text decides only whether this runs, never what it reads. The two paths are fixed here: the SNI proxy's log (created by root, written by the proxy as ccproxy through root's fd) and the resolver's pins (written by root's init-firewall.sh)."

**Location:** `scripts/lib/runtime-log.sh:2-9`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the only caller, the constants and the writers' identities; does not establish who wrote the files on a given running container beyond the observed root ownership.
**Legibility-target:** for-orchestrator-synthesis

`RT_LOG=/run/cc-sni-proxy/proxy.log` / `RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf` (`:20-21`); `rt_section` takes no argument and reads only those (`:53-55`). `git grep -n 'runtime-log.sh'` finds the source only in `scripts/dev-cycle.sh` (and the bats file) (paraphrased — no quote available because the claim is about the absence of other callers). Writers: Claim 2 (open as root at `cc-sni-proxy.py:260`, then `os.dup2(log_fd, 1)` and `os.setuid` in the child, `:287-303`) and Claim 3.

**Evidence:** `scripts/lib/runtime-log.sh:20-21`, `scripts/lib/runtime-log.sh:45-56`, `scripts/dev-cycle.sh:298-346`, `devcontainer-config/cc-sni-proxy.py:253-311`, `devcontainer-config/init-firewall.sh:995`

---

## Claim 25: "Each is read only when no component of its path is a symlink and the opened file is a regular file owned by root; otherwise the section prints a bold \"NOT read\" line with the reason, never a zero."

**Location:** `scripts/lib/runtime-log.sh:9-12`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the production path (no override) and every refusal returning before any count; does not cover the override root's own components (Claim 5) or a post-walk symlink swap (root-only, Claim 5).
**Legibility-target:** for-orchestrator-synthesis

`if ! rt_open "$RT_PINS" "$own"; then rt_refused "$RT_PINS"; return 0; fi` and the same for the log (`:53-55`) return before the awk; `rt_refused` prints `**Runtime evidence was NOT read** — $1 is $RT_WHY. ... an unread file is not zero FAIL lines.` (`:114`). E1 cases 4, 5 assert `!= *"FAIL lines:"*` on every refusal.

**Evidence:** `scripts/lib/runtime-log.sh:26-56`, `scripts/lib/runtime-log.sh:113-115`, `test/scripts/dev-cycle-runtime-log.bats:68-104`, `$X/bats.out`

---

## Claim 26: "The formats are the writers' (cc-sni-proxy.py's FAIL line, compose_dnsmasq_conf's host-record line); a bats case holds the writers' format strings, and a line in none of the proxy's ALLOW, REJECT, FAIL or listening shapes is counted aloud, so a changed format never reads as zero."

**Location:** `scripts/lib/runtime-log.sh:12-15`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FAIL and host-record formats against the writers, the bats case (FAIL, listening, timestamp, host-record), and the other-shape count for a renamed token or a moved timestamp; does not establish that ALLOW/REJECT strings are pinned by a test (they are matched only on `$2`, so their drift is loud, not silent), nor anything about a pins-format change when there are no FAIL lines (then "Pins read: 0" prints, not bold, beside a true zero).
**Legibility-target:** for-orchestrator-synthesis

The awk's other-shape rule: `if (!/FAIL sni=/) { if (!ts || ($2 != "ALLOW" && $2 != "REJECT" && $2 != "listening")) { if (++other <= 5) O[other] = substr($0, 1, 200) } next }` (`:79`). Every proxy `log(...)` call is one of `REJECT orig_dst=` / `REJECT sni=` / `FAIL sni=` / `ALLOW sni=` / `listening on` (`devcontainer-config/cc-sni-proxy.py:193`, `:196`, `:205`, `:207`, `:221`). E8 fed the real writer's three line kinds through the lib: `FAIL lines: 1 of 3 lines`, no other-shape line (`$X/e2e-classify.out`). E1 case 9 counts `ERROR` and a traceback line as other.

**Evidence:** `scripts/lib/runtime-log.sh:75-80`, `devcontainer-config/cc-sni-proxy.py:167-221`, `test/scripts/dev-cycle-runtime-log.bats:130-139`, `test/scripts/dev-cycle-runtime-log.bats:158-164`, `$X/e2e-classify.out`

---

## Claim 27: "DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need; when the root is set the section says so in bold. Read-only."

**Location:** `scripts/lib/runtime-log.sh:16-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the UID gate, the bold line and the absence of writes in the lib; "exists only so tests can" is intent, not checked.
**Legibility-target:** for-orchestrator-synthesis

See Claim 9's quote (`:49-52`). The lib's only redirections are `exec {RT_FD}<`, `<&-` closes and stdout prints (`:37`, `:42`, `:62`, `:109`); the awk's only pipe is to `sort | cut -f 2- | head -n 30` (`:103`). E6/E8/E10 all show the bold Test override line.

**Evidence:** `scripts/lib/runtime-log.sh:37-42`, `scripts/lib/runtime-log.sh:45-52`, `scripts/lib/runtime-log.sh:103-110`, `$X/order.out`

---

## Claim 28: "rt_open PATH OWNER: open the file on fd RT_FD, or set RT_WHY and return 1. The fd is re-checked after the open, so a swap to a non-regular or non-root file after the path checks is seen (the directories are root's)." / "Checked before the open too: opening a FIFO would block the digest."

**Location:** `scripts/lib/runtime-log.sh:23-25`, `:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fd-based re-check (type and owner of the opened file), fd closure on failure, and the FIFO pre-check; does not establish that a swap to a different root-owned regular file is caught (it is not, and the doc says only root can make it).
**Legibility-target:** for-orchestrator-synthesis

See Claim 5's quote (`:37-40`); on any `RT_WHY` the fd is closed: `exec {RT_FD}<&-; return 1` (`:42`). `-f` and `stat -L` operate on `/dev/fd/$RT_FD`, the opened file. The pre-check `[[ -f "$base$1" ]] || { RT_WHY="not a regular file"; return 1; }` (`:36`) runs before `:37`; E1 case 5's FIFO step completes under `timeout 60` with "is not a regular file". `/run/cc-sni-proxy` and `/etc/dnsmasq.d` are `root root 0755` here (Claim 3).

**Evidence:** `scripts/lib/runtime-log.sh:23-43`, `test/scripts/dev-cycle-runtime-log.bats:96-98`, `$X/bats.out`

---

## Claim 29: "One stream, read straight from the checked fds: the pins, a lone US (\037) line, then the log. The summary (about 40 lines) prints only if every read and awk succeeded; otherwise the refusal, never a partial zero."

**Location:** `scripts/lib/runtime-log.sh:57-59`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the digest's run (under `dev-cycle.sh`'s `set -euo pipefail`), where a failed `cat` or awk prints the refusal; does not hold for a caller without `pipefail` (a failed read then prints a zero summary), and does not cover `sort`/`cut`/`head` inside the awk, whose failure silently drops the pair list.
**Legibility-target:** for-author

```bash
# scripts/lib/runtime-log.sh:62
  if ! out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '
# scripts/lib/runtime-log.sh:106-110
    }' )"; then
    RT_WHY="unread: a read or awk failed partway"; out=""
  fi
  exec {pfd}<&- {lfd}<&-
  if [[ -n "$RT_WHY" ]]; then rt_refused "$RT_LOG (or $RT_PINS)"; else printf '%s\n' "$out"; fi
```

The pipeline's status reflects `cat` only under `pipefail`, which the lib does not set; its caller does (`scripts/dev-cycle.sh:111`). E7: a `cat` shim exiting 1 printed the refusal under `set -euo pipefail`, but under `set -eu` printed `FAIL lines: 0 of 0 lines. ... Pins read: 0` — a partial zero. A `sort` shim exiting 3 printed the full summary, no pair lines, and `… 6 more name and address pairs not listed (unpinned are listed first).` with exit 0. The "about 40 lines" figure: at most 2 bold + header + 5 quoted + 30 pairs + 1 count line (paraphrased — no quote available because the bound is summed from `:95-105`). Precise version: "...prints only if every read and awk succeeded (the caller runs under pipefail)".

**Evidence:** `scripts/lib/runtime-log.sh:57-111`, `scripts/dev-cycle.sh:111`, `test/scripts/dev-cycle-runtime-log.bats:173-182`, `$X/catfail.out`

---

## Claim 30: "Pairs sort by class rank, so the trigger's pairs are listed first."

**Location:** `scripts/lib/runtime-log.sh:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the ordering and the 30-pair cut when `sort` succeeds; does not cover a failing `sort` (Claim 29).
**Legibility-target:** for-orchestrator-synthesis

```awk
# scripts/lib/runtime-log.sh:102-105
      rank["unpinned"] = 1; rank["address-unknown"] = 2; rank["no-pin"] = 3; rank["pinned"] = 4
      for (k in by) { nk++; split(k, K, " "); print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30" }
      close("sort | cut -f 2- | head -n 30")
      if (nk > 30) printf "\342\200\246 %d more name and address pairs not listed (unpinned are listed first).\n", nk - 30
```

E6 (36 pairs, mawk): `- unpinned dl.example.test 198.51.100.1: 2` first, then `address-unknown`, then 28 `no-pin`, with the pinned pair cut and `… 6 more`; the pair lines print after the summary lines.

**Evidence:** `scripts/lib/runtime-log.sh:94-106`, `$X/order.out`

---

## Claim 31: "(asyncio warnings, or a changed format): decide \"cannot tell\" only if one could be a connection failure"

**Location:** `scripts/lib/runtime-log.sh:100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the real log's other-shape lines are asyncio messages; does not establish that every possible other-shape line is benign (the instruction leaves that to the reader).
**Legibility-target:** for-orchestrator-synthesis

E5 quoted `Task was destroyed but it is pending!` and `task: <Task pending name='Task-97' coro=<handle() done, defined at /usr/local/bin/cc-sni-proxy.py:185> ...` — the daemon's stderr goes to the same fd (`os.dup2(log_fd, 2)`, `devcontainer-config/cc-sni-proxy.py:288`).

**Evidence:** `scripts/lib/runtime-log.sh:100-101`, `devcontainer-config/cc-sni-proxy.py:286-288`, `$X/real.out`

---

## Claim 32a: "unpinned (an address not among the name's host-record lines: the trigger) ... pinned (residual 1, a dead pin, not the trigger)" — against decision 039's trigger text

**Location:** `scripts/lib/runtime-log.sh:95`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the mapping of the log's (name, address) pair to decision 039's literal trigger and residual 1; does not establish what the address is (Claim 32b).
**Legibility-target:** for-orchestrator-synthesis

Decision 039: "shows `FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines ... A FAIL for a pinned address is residual 1 (a dead pin), not this trigger." (`docs/decisions/039-pin-resolver-to-phase-a.md:35`); residual 1 is "A pinned address that its operator takes out of service stays dead" (`:28`). The lib keys `pin[nm SUBSEP A[a]]` for every name/address on a host-record line (`scripts/lib/runtime-log.sh:67-71`). E8: the real proxy's FAIL for `localhost` at `127.0.0.1` against the pin `127.0.0.9` classed `unpinned`.

**Evidence:** `docs/decisions/039-pin-resolver-to-phase-a.md:28`, `docs/decisions/039-pin-resolver-to-phase-a.md:35`, `scripts/lib/runtime-log.sh:64-93`, `$X/e2e-classify.out`

---

## Claim 32b: implied by the same label and by SKILL.md's "FAIL lines by name and address": the address classified is the one the trigger is about

**Location:** `scripts/lib/runtime-log.sh:84-85`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that the classified address is the log's `orig_dst` (the client's original destination), which is the only address the FAIL line names, so the lib follows decision 039's text; does not establish that `orig_dst` equals the address the proxy dialled, which it need not (the proxy dials its own `getaddrinfo` answer), so an `unpinned` FAIL can also come from a client that dialled a stale or hard-coded address for a pinned name.
**Legibility-target:** for-orchestrator-synthesis

`dst = substr($4, 10)` takes `orig_dst=` (`scripts/lib/runtime-log.sh:84`). The proxy dials `ip = infos[0][4][0]` from `getaddrinfo(sni, ...)` (`devcontainer-config/cc-sni-proxy.py:199-203`) but logs `orig_dst={orig}` (`:205`). E8 shows the two differ: `orig_dst=127.0.0.1:38443` while the failed connect was to `('127.0.0.1', 1)`. Because both the client and the proxy resolve through the same pinned dnsmasq in the image, they normally coincide (paraphrased — no quote available because this is an inference across the NAT and resolver setup in init-firewall.sh). Not a defect against the decision's wording; flagged for the orchestrator as the reading's residue.

**Evidence:** `scripts/lib/runtime-log.sh:84-85`, `devcontainer-config/cc-sni-proxy.py:185-207`, `$X/e2e-log1.txt`

---

## Claim 33a: "those two fixed root-owned files are the only reads outside the repo, and the cycle opens neither itself"

**Location:** `skills/dev-cycle/SKILL.md:621-622`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the runtime-evidence route's data reads (the two constants, plus `-L`/`-e`/`-f` path tests on their components); does not cover code the digest loads from outside the repo when run as the installed copy (the lib itself, `$HOME/.claude/scripts/questions.sh` at `scripts/dev-cycle.sh:423`), which are scripts, not evidence reads.
**Legibility-target:** for-orchestrator-synthesis

`RT_LOG`/`RT_PINS` are the only paths `rt_open` opens (`scripts/lib/runtime-log.sh:20-21`, `:53-55`); `grep -n '\$HOME\|"/etc\|/proc\|/run\|/tmp\|mktemp' scripts/dev-cycle.sh` finds only the lib comments, the questions.sh fallback (`:423`) and a `mktemp` (`:453`) (paraphrased — no quote available because the claim concerns the absence of other outside-repo reads across the script).

**Evidence:** `scripts/lib/runtime-log.sh:20-56`, `scripts/dev-cycle.sh:423`, `scripts/dev-cycle.sh:453`

---

## Claim 33b: "`unpinned` above zero fires the trigger; `pinned` is residual 1 (a dead pin), not the trigger; `no-pin` (a zone name, or a name never pinned) is evidence only."

**Location:** `skills/dev-cycle/SKILL.md:622-624`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers unpinned and pinned (Verified, Claim 32a); the `no-pin` part is an interpretation that does not establish agreement with decision 039's literal text for an exact name with no host-record line.
**Legibility-target:** for-author

Decision 039's trigger is "`FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines" (`docs/decisions/039-pin-resolver-to-phase-a.md:35`). For an exact name that phase A failed to resolve (`echo "WARNING: Failed to resolve $domain - skipping (stays blocked)"`, `devcontainer-config/init-firewall.sh:589`) or whose pin was malformed (`:279`), every address is vacuously not among its (zero) host-record lines, so a FAIL for it matches the trigger's words, though not its stated meaning ("That would mean the pin is not being served", `:35`). The research doc records the choice (line 38). Precise version: "`no-pin` is evidence only: the trigger's 'pin not served' cannot apply to a name with no pin".

**Evidence:** `docs/decisions/039-pin-resolver-to-phase-a.md:35`, `devcontainer-config/init-firewall.sh:579-590`, `devcontainer-config/init-firewall.sh:276-283`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:38`

---

## Claim 34: "Each bold line names its own verdict: FAIL lines with no address or in no known shape, or no pins read, mean \"cannot tell\" for what they may hide; lines in none of the proxy's shapes (asyncio warnings, quoted) mean \"cannot tell\" only if one could be a connection failure."

**Location:** `skills/dev-cycle/SKILL.md:624-627`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four cannot-tell bold lines and the NOT-read line, each naming its verdict; does not hold for the bold `**Test override**` line, which names none (test-only).
**Legibility-target:** for-author

`:97`, `:98`, `:99` each end in `decide "cannot tell"`; `:100` says `decide "cannot tell" only if one could be a connection failure`; `:114` says `Decide this trigger "cannot tell"`. `:51` prints `**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, ...` with no verdict (all in `scripts/lib/runtime-log.sh`). E6 shows each line.

**Evidence:** `scripts/lib/runtime-log.sh:51`, `scripts/lib/runtime-log.sh:95-101`, `scripts/lib/runtime-log.sh:114`, `$X/order.out`

---

## Claim 35: "**Runtime evidence was NOT read**, with the reason (a missing, symlinked, non-regular, unopenable or non-root file, a failed read, or the lib missing), means \"cannot tell\", never zero FAIL lines."

**Location:** `skills/dev-cycle/SKILL.md:627-629`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the listed causes against `RT_WHY` and the lib-missing line; does not list `RT_WHY="of unreadable ownership"` (a failed `stat`), the lib being a symlink or unparseable, or an awk failure (folded into "a failed read" by the message text).
**Legibility-target:** for-author

`RT_WHY` values: `reached through a symlink`, `missing (or a directory above it is unreadable)`, `not a regular file` (twice), `not openable`, `of unreadable ownership`, `owned by uid $u, not $2` (`scripts/lib/runtime-log.sh:32-40`) and `unread: a read or awk failed partway` (`:107`); the digest's own line names "missing beside this script, a symlink, or does not parse" (`scripts/dev-cycle.sh:303`). Precise version adds "unreadable ownership" and "the lib missing, a symlink or unparseable".

**Evidence:** `scripts/lib/runtime-log.sh:32-40`, `scripts/lib/runtime-log.sh:107`, `scripts/dev-cycle.sh:303`

---

## Claim 36: "The log restarts empty each time the firewall starts, so zero covers only the time since then."

**Location:** `skills/dev-cycle/SKILL.md:629-630`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers truncation on every daemon start and init-firewall.sh starting the daemon on every run; does not establish that nothing else starts the proxy (only init-firewall.sh's call was found), and "empty" means empty of earlier lines (the new `listening` line is written at once).
**Legibility-target:** for-orchestrator-synthesis

`os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)` (`devcontainer-config/cc-sni-proxy.py:260`); `init-firewall.sh` runs `"$SNI_PROXY_BIN" --daemon ... --log "$SNI_LOG"` unconditionally (`devcontainer-config/init-firewall.sh:1286-1287`). E8's second start left only `2026-12-02T23:44:03 listening on 127.0.0.1:38443; 1 exact names, 0 zones`.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:253-260`, `devcontainer-config/init-firewall.sh:1286-1290`, `$X/e2e-log2.txt`

---

## Claim 37: "Every case points both fixed paths under a temp dir with DEV_CYCLE_RUNTIME_ROOT: none reads the real /run or /etc."

**Location:** `test/scripts/dev-cycle-runtime-log.bats:4-5`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every case's environment (exported in `setup()`, never unset) and case 11's lib-less run; does not establish anything about other suites.
**Legibility-target:** for-orchestrator-synthesis

`export DEV_CYCLE_RUNTIME_ROOT="$RT" DEV_CYCLE_RUNTIME_UID` (`:21`); only `DEV_CYCLE_RUNTIME_UID` is ever unset (`:101`); case 14 inherits the export through `env PATH=... bash -c` (`:178`); case 11 runs without the lib, so `rt_section` never runs (`:148-151`).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:9-37`, `test/scripts/dev-cycle-runtime-log.bats:101`, `test/scripts/dev-cycle-runtime-log.bats:147-156`, `test/scripts/dev-cycle-runtime-log.bats:178`

---

## Claim 38: the 14 `@test` names against what each asserts

**Location:** `test/scripts/dev-cycle-runtime-log.bats:39-182`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 14 names (12 match their assertions); does not hold for two names that claim more than they test.
**Legibility-target:** for-author

Matching: cases 1-11 and 13 (e.g. case 8 "the unpinned ones are listed first": the unpinned pair would sort after all `no-pin` pairs without the rank, so its presence among 30 of 32 tests the ranking). Over-claiming: case 14 "a read or awk failure partway" shims only `awk` (`printf '#!/bin/sh\nexit 2\n' > "$BATS_TEST_TMPDIR/shim/awk"`, `:175`); the read-failure branch is untested (E7 shows it works under pipefail). Case 12 "the lib's formats are the writers' own" greps the writers for fixed literals (`:159-163`) and never reads the lib, so it detects writer drift, not lib drift. E1: 14/14 ok.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:122-128`, `test/scripts/dev-cycle-runtime-log.bats:158-164`, `test/scripts/dev-cycle-runtime-log.bats:173-182`, `$X/bats.out`, `$X/catfail.out`

---

## Claim 39: commit messages `d4ffb3ff`, `4cb6e0e1`, `aa43fe31`, `17b960b7`

**Location:** `git log de858aa0..201a4f87` (d4ffb3ff, 4cb6e0e1, aa43fe31, 17b960b7)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each message against its own commit's tree; does not establish that the earlier messages' wording ("Not readable") still describes HEAD (it does not; later commits changed it, as they record).
**Legibility-target:** for-orchestrator-synthesis

d4ffb3ff's cases ("an unpinned FAIL is reported, a pinned one is residual 1, look-alikes never count pinned, a missing file reads not readable, and a symlink, FIFO or non-owner file is refused") match its six `@test` names. 4cb6e0e1's "reads \"Not readable\", never zero" matches that commit's lib line 52 (`echo "Not readable: $p is $RT_WHY. ..."`). aa43fe31: "divergent design Path A, digest subsection; pre-mortem of bypass families" matches research lines 23-35 and 47-52. 17b960b7: every listed change is present at that commit, including "the first five quoted" (`if (++other <= 5)`) and the unedited proxy docstring (the diff has no `devcontainer-config/` path) (paraphrased — no quote available because the claims span the commits' trees).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:39-112`, `scripts/lib/runtime-log.sh:79`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:23-52`

---

## Claim 40: commit `d3662b70` — "Section 2 unsets RT_LOG/RT_PINS before sourcing the lib and dispatches on rt_loaded ... The summary prints only when every read and awk succeeded, else the bold refusal. It counts the pins read (bold cannot-tell when FAILs meet zero pins) and flags address-less FAIL lines. Wording and counts fixed." (and the docs(reviews) commits a8978063, 201a4f87)

**Location:** `git log de858aa0..201a4f87` (d3662b70, a8978063, 201a4f87)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each change as it behaves in the digest (which runs under pipefail); does not establish the read-failure guarantee for a caller of the lib without pipefail (Claim 29).
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:298`, `:346` (dispatch); `scripts/lib/runtime-log.sh:62-110` (captured summary); `:96-98` (pins count and bold lines). E1 cases 11, 13, 14 and E7 (pipefail) confirm. a8978063 and 201a4f87 touch only `docs/reviews/` (paraphrased — no quote available because the claim is about the commits' file lists).

**Evidence:** `scripts/dev-cycle.sh:298-346`, `scripts/lib/runtime-log.sh:94-110`, `$X/bats.out`, `$X/catfail.out`

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
- **Claim 8** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`): plan step 2 names `rt_read` (now `rt_open`) and loading the lib after a matching record (now once at section 2's top).

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:5`): "refuses untracked paths" — gitignored files under docs/working/ are allowed (as line 11 says).
- **Claim 7** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`): 149/3 counts code and SKILL.md only, not all lines "outside tests".
- **Claim 13** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:58`): "no symlink is followed at all" — a post-walk swap (root-only) and the test root prefix are followed.
- **Claim 20** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:89`): "step 2 lists every refusal cause" omits "of unreadable ownership".
- **Claim 22** (`scripts/dev-cycle.sh:96-97`): the top-of-section line also covers a symlinked or unparseable lib.
- **Claim 29** (`scripts/lib/runtime-log.sh:57-59`): the read-failure guarantee relies on the caller's `pipefail` (dev-cycle.sh:111); without it a failed `cat` prints a zero summary (executed). A failing `sort` drops the pair list silently.
- **Claim 33b** (`skills/dev-cycle/SKILL.md:622-624`): `no-pin` as evidence only is an interpretation; the decision's literal text also matches an exact name that has no pin.
- **Claim 34** (`skills/dev-cycle/SKILL.md:624`): "Each bold line names its own verdict" — the bold Test override line names none.
- **Claim 35** (`skills/dev-cycle/SKILL.md:627-629`): the NOT-read cause list omits "of unreadable ownership" and the symlinked/unparseable lib.
- **Claim 38** (`test/scripts/dev-cycle-runtime-log.bats:158`, `:173`): case 14 tests only an awk failure, not a read failure; case 12 checks the writers, not the lib.

### Unverifiable
(none)

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-r3.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (overwrite the stale file there), first line `Commit: 201a4f87`, every claim tagged with a Legibility-target and a Scope: line, ending with a Goal-Alignment Note; your final message carries the summary. Do not commit.
- Answered: yes. All 8 brief groups were checked against callers, writers and tests; 30 of 42 claims were checked by running something (the suites, the lib on the real files, shims, and an end-to-end run of the real proxy).
- Out of scope: code-quality judgments; whether `no-pin` *should* fire the trigger (that is the owner's reading of decision 039); host-side confinement (confine-tests exits 3 here).
- Escalate: Claim 29: the lib's never-a-partial-zero guarantee depends on the caller's `pipefail`, which the lib neither sets nor states. It holds in the only caller, so this is a for-author wording or hardening item, not a live fail-open. Claim 32b, for the security and API critics: `unpinned` is keyed on the client's `orig_dst`, not on the address the proxy dialled. That matches decision 039's wording, but a client dialling a stale address for a pinned name also reads as the trigger. Claim 8: a stale plan step.
- Decisions I made: I read "outside tests" (Claim 7) literally. I read "Each bold line" (Claim 34) to include the Test override line. I verdicted the commit messages against their own commit's tree, not HEAD.
