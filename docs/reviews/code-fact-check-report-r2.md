Commit: 201a4f87

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (branch `feat/runtime-log-trigger-route`, HEAD 201a4f87, base de858aa0)
**Scope:** full branch `git diff de858aa0...201a4f87` excluding docs/reviews (scripts/lib/runtime-log.sh, scripts/dev-cycle.sh, skills/dev-cycle/SKILL.md, test/scripts/dev-cycle-runtime-log.bats, docs/working/research-2026-12-02-runtime-log-trigger-route.md) plus the commit messages in `git log de858aa0..HEAD`; claims checked against the writers (devcontainer-config/cc-sni-proxy.py, devcontainer-config/init-firewall.sh) and decision 039. Final confirming pass, replicate 2 of 3.
**Checked:** 2026-12-02
**Total claims checked:** 35
**Summary:** 28 verified, 6 mostly accurate, 1 stale, 0 incorrect, 0 unverifiable

Hallucination log: `docs/reviews/hallucination-patterns.md` read. The nearest logged pattern is the 2026-11-26 entry ("a specific name asserted without running it"). Every symbol, option and count named in scope was grepped or run. The one name that no longer exists, `rt_read` (Claim 7), existed at 4cb6e0e1, so it is a stale rename, not a fabrication. Nothing was added to the log.

Execution environment for all `executed` claims: bash in the review container, cwd `/workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route` unless stated otherwise. Captured output is in the scratch dir `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-3/fc2/`, abbreviated `$S` below. Every process ran under `timeout` and exited; none of mine was left running. The real `/run` and `/etc` files were read read-only, by one live digest run, one `ls -ld` and probe E. No test read them.

Runs referenced below:
- **R-bats**: `timeout 900 bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`, exit 0, 2026-12-02T23:38-08:00. Output: `$S/bats-3suites.txt` (1..140, 140 `ok`, 0 `not ok`), plus `$S/bats-ts.txt`.
- **R-live**: `env -u DEV_CYCLE_RUNTIME_ROOT -u DEV_CYCLE_RUNTIME_UID timeout 300 bash scripts/dev-cycle.sh`, exit 0, 2026-12-02T23:40-08:00. Output: `$S/live-digest.txt`, plus `$S/live-digest-ts.txt`.
- **R-probes**: cwd `$S`, 2026-12-02T23:42:39-08:00. The lib was sourced into `bash -c` against a temp root at `$S/probe/rt`: one pin `dl.example.test,203.0.113.7`, one unpinned FAIL and one pinned FAIL. The cases were (A) a `cat` shim exiting 1 under `set -euo pipefail`; (B) the same `cat` shim without pipefail; (C) a `sort` shim exiting 2 under pipefail; (D) normal; (E) `DEV_CYCLE_RUNTIME_UID=1000` with no root, reading the real files. Every case exited 0. Output: `$S/probes.txt`.
- **R-counts**: `wc -l`, `git show de858aa0:scripts/dev-cycle.sh | wc -l`, `git diff --numstat de858aa0...201a4f87` and `printf 'filler %.0s' $(seq 1 12000) | wc -c`, exit 0, 2026-12-02T23:38:50-08:00. Output: `$S/counts.txt`. The per-commit `@test` counts are in `$S/test-counts.txt`.
- **R-lint**: `timeout 120 shellcheck scripts/lib/runtime-log.sh scripts/dev-cycle.sh test/scripts/dev-cycle-runtime-log.bats` (exit 0), `timeout 120 scripts/hermeticity-lint --root .` (exit 0) and `timeout 60 scripts/confine-tests.sh --probe` (exit 3), 2026-12-02T23:43:42-08:00. Output: `$S/lint.txt`.
- **R-fp**: `grep -inE 'silent zero|read as zero|missing file|runtime log|symlink|not root-owned|env override|override reachable' docs/failure-patterns.md`, exit 0. Output: `$S/fp-grep.txt`.
- **R-checkpath**: `timeout 60 bash scripts/dev-cycle.sh --check-path /run/cc-sni-proxy/proxy.log /etc/dnsmasq.d/cc-allowlist.conf`, exit 0, 2026-12-02T23:43:15-08:00. Output: `$S/checkpath.txt`.
- **R-ls**: `ls -ld /run/cc-sni-proxy /run/cc-sni-proxy/proxy.log /etc/dnsmasq.d /etc/dnsmasq.d/cc-allowlist.conf`. Output: `$S/live-ls.txt`.

---

## Claim 1: "`log()` prints `%Y-%m-%dT%H:%M:%S <msg>`; the FAIL line is `FAIL sni=<name> orig_dst=<ip>:<port>: <error> (...)`. The name has passed `normalise_name` ... `orig_dst` is `inet_ntoa` ... or `unknown`. The daemon opens the log as root ... before dropping to `ccproxy`, with `O_TRUNC`"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the proxy's log line format, name normalisation, `orig_dst` values and the root-opened, truncating log fd. Does not establish that `init-firewall.sh` reaches the proxy start on every firewall run (Claim 31 covers that).

`print(time.strftime("%Y-%m-%dT%H:%M:%S"), msg, flush=True)` (`devcontainer-config/cc-sni-proxy.py:171`). `log(f"FAIL sni={sni} orig_dst={orig}: {e} (name unresolvable, or address not admitted by the ipset)")` (`cc-sni-proxy.py:205`). `name = raw.decode("ascii").lower().rstrip(".")` (`cc-sni-proxy.py:72`). `return f"{socket.inet_ntoa(ip)}:{port}"` … `return "unknown"` (`original_dst`, which ends at `cc-sni-proxy.py:164`). `log_fd = os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)` (`cc-sni-proxy.py:260`) runs before `os.fork()` and before the child's `os.setuid(pw.pw_uid)` (`cc-sni-proxy.py:262, 303`). The child writes to the log only through `os.dup2(log_fd, 1)` (`cc-sni-proxy.py:288`).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:69-77`, `devcontainer-config/cc-sni-proxy.py:157-171`, `devcontainer-config/cc-sni-proxy.py:185-207`, `devcontainer-config/cc-sni-proxy.py:251-311`

---

## Claim 2: "In this container both files are `root:root` 0644 under `root:root` 0755 directories."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the modes and owners in this container at 2026-12-02T23:40 (time-varying). Does not establish the modes in other images.

R-ls (cwd the worktree, exit 0, 2026-12-02T23:40-08:00) printed `drwxr-xr-x 2 root root … /etc/dnsmasq.d`, `-rw-r--r-- 1 root root 1797 … cc-allowlist.conf`, `drwxr-xr-x 2 root root … /run/cc-sni-proxy` and `-rw-r--r-- 1 root root 7854 … proxy.log`.

**Evidence:** `$S/live-ls.txt`, `devcontainer-config/init-firewall.sh:994-996`, `devcontainer-config/init-firewall.sh:1263-1264`

---

## Claim 3: "`GATE_CODE` already covers `scripts/lib/`, so the new lib is gate code with no change to that pattern"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:20`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the regex's coverage of `scripts/lib/runtime-log.sh`. Does not establish how every consumer of `GATE_CODE` treats a match.

`GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` (`scripts/lib/dev-cycle-read.sh:1063`). The branch diff does not touch that file (paraphrased, no quote available because the claim is about the absence of a change: `git diff --numstat` in R-counts lists no `dev-cycle-read.sh`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`, `$S/counts.txt`

---

## Claim 4: "`DEV_CYCLE_RUNTIME_ROOT` prefixes both fixed paths and `DEV_CYCLE_RUNTIME_UID` (honoured only with it) sets the owner ... the section prints a bold 'Test override' line whenever the root is set" / "every component below the root is tested with `-L`, then the opened fd is re-checked ... a component swapped for a symlink to another root-owned file after the walk is not, and only root can make that swap"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:36-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the prefixing, the UID gating, the bold banner (printed only inside `rt_section`), the `-L` walk below the root, and the stated residual. Does not establish that the root prefix's own components are checked (they are not: the walk starts below `$base`).

`own="${DEV_CYCLE_RUNTIME_UID:-0}"` is set only inside `if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]` (`scripts/lib/runtime-log.sh:49-52`), and `local own=0` is the default (`runtime-log.sh:46`). In R-probes case E, `DEV_CYCLE_RUNTIME_UID=1000` with no root read the real root-owned files (`FAIL lines: 0 of 83 lines … Pins read: 23`) and printed no Test-override line, so the UID was ignored. Case D printed `**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, …`. The walk is `[[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }` (`runtime-log.sh:32`). After the open, the fd checks are `-f` and owner only (`runtime-log.sh:38-40`), so a symlink swapped in after the walk is not seen, as the doc says.

**Evidence:** `scripts/lib/runtime-log.sh:26-52`, `$S/probes.txt`

---

## Claim 5: "a FAIL for a name with no `host-record` line prints as `no-pin` rather than as the trigger; telling a zone from an exact name needs the proxy's allowlist, a third file out of scope."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the classifier's branch and the fact that zone and exact entries are told apart only in the allowlist file. Does not establish that `no-pin` is the right reading of decision 039 for an exact name (see Claim 28b).

`else if (!(name in named)) c = "no-pin"` (`scripts/lib/runtime-log.sh:89`). Exact and zone names are distinguished only in the proxy's allowlist, `echo "$domain"` … `echo ".$zone"` > `"$SNI_ALLOWLIST"` (`devcontainer-config/init-firewall.sh:1271-1280`), a file the lib does not open.

**Evidence:** `scripts/lib/runtime-log.sh:88-91`, `devcontainer-config/init-firewall.sh:1266-1281`

---

## Claim 6: "a new lib (`scripts/lib/runtime-log.sh`, 115 lines after review round 2, by `wc -l`) ... (784 lines at the base, 801 after). Lines changed outside tests: 149 added, 3 removed"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the four counts. Does not establish the brief's "about 60-120" budget, which was not re-read.

R-counts (exit 0, 2026-12-02T23:38:50-08:00) printed `115 scripts/lib/runtime-log.sh`, `801 scripts/dev-cycle.sh`, `784` for the base, and numstat rows `20 3 scripts/dev-cycle.sh`, `115 0 scripts/lib/runtime-log.sh`, `14 0 skills/dev-cycle/SKILL.md` and `112 0 docs/working/research-…md`. 20 + 115 + 14 = 149 added and 3 removed, so the figure holds only for code plus the skill. The research doc is also outside the tests and adds 112 more. The precise wording is "149 added, 3 removed in code and the skill (the research doc and reviews excluded)".

**Evidence:** `$S/counts.txt`

---

## Claim 7: "`scripts/lib/runtime-log.sh` with `rt_read` and `rt_section`; `dev-cycle.sh` sources it after a record whose trigger names the log"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`
**Type:** Staleness / Architectural
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the plan step's function name and load point against HEAD. Does not establish anything about the plan's other steps.

At 4cb6e0e1 the lib defined `rt_read() {` and `dev-cycle.sh` ran `source "$rl"; rt_section` inside the per-record loop (`git show 4cb6e0e1:scripts/dev-cycle.sh` line 340). At HEAD, `rt_read` does not exist: `grep -rn rt_read scripts test` returns no matches, and the function is `rt_open() {` (`scripts/lib/runtime-log.sh:26`). The lib is sourced once, before the loop: `source "$rl"; rt_loaded=1` (`scripts/dev-cycle.sh:301`). The doc's own round-1 notes (line 75) record the move, but the Plan still names `rt_read` and the per-record load while line 6 reads "Task status: implemented". Fix: `rt_open`, and "sources it once at section 2".

**Evidence:** `scripts/lib/runtime-log.sh:26`, `scripts/dev-cycle.sh:298-304`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:6`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:75`

---

## Claim 8: Pre-mortem: the override "only prefixes the two fixed paths ... keeps the root-owner check unless `DEV_CYCLE_RUNTIME_UID` is also set, and it is printed in bold"; look-alikes "never count pinned (tested)"; "Any other line holding `FAIL sni=` is counted as unclassified, in bold"; "missing and symlink tested on both files; FIFO on the log; wrong owner on the pins file, read first"; "Residual: a FIFO swapped in after the `-f` check would block the open"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:49-52`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each bullet against the lib and the passing bats cases. Does not establish the residual FIFO race by execution (static reading only: `-f` at `:36` precedes the `exec` open at `:37`).

R-bats passed `ok 116 a look-alike of a pinned address, another name's pin or a bad shape is never counted pinned`, `ok 117 … a missing log or pins file reads NOT read` and `ok 118 a symlinked log or pins file, a symlinked directory above it, a FIFO or a file not owned by the owner is refused`. Case 118 uses `mkfifo "$RT/run/cc-sni-proxy/proxy.log"` and then `unset DEV_CYCLE_RUNTIME_UID`, after which it expects `cc-allowlist.conf is owned by uid $(id -u), not 0` (`test/scripts/dev-cycle-runtime-log.bats:96-103`). `rt_open "$RT_PINS"` runs before `rt_open "$RT_LOG"` (`scripts/lib/runtime-log.sh:53-55`), which is the "read first" part. A line holding `FAIL sni=` that fails `ok` reaches `else { bad++; next }` (`runtime-log.sh:87`) and is printed bold at `:99`. R-probes case E covers the UID gating.

**Evidence:** `scripts/lib/runtime-log.sh:35-37`, `scripts/lib/runtime-log.sh:53-55`, `scripts/lib/runtime-log.sh:81-99`, `test/scripts/dev-cycle-runtime-log.bats:55-104`, `$S/bats-3suites.txt`, `$S/probes.txt`

---

## Claim 9: "Failure-pattern grep: FP-034, FP-146, FP-167, FP-193" (with each ID's gloss) and "Failure-pattern skip: ... FP-034 and FP-193 already name the path-resolution shape."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:56-60`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:80`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the IDs' existence, the match between each ID and its gloss, and the stated grep returning exactly these four, both at HEAD and at de858aa0. Does not establish whether the grep's keywords were the right ones.

R-fp (exit 0) returned exactly `**FP-034** **FP-146** **FP-167** **FP-193**`, with the same set at de858aa0. The entries are `FP-034 … symptom:fixed-tmp-path-symlink-toctou cause:path-resolution`, `FP-146 … symlink-hashed-by-target-only-rewritten-content-invisible`, `FP-167 … tracked-symlink-to-absolute-host-path-is-dangling cause:path-resolution` and `FP-193 … existence-test-followed-a-symlinked-parent-directory … cause:path-resolution` (`docs/failure-patterns.md:176, 288, 309, 335`). Each gloss in the doc matches its entry.

**Evidence:** `docs/failure-patterns.md:176`, `docs/failure-patterns.md:288`, `docs/failure-patterns.md:309`, `docs/failure-patterns.md:335`, `$S/fp-grep.txt`

---

## Claim 10: "`bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`: 132 ok before review, 138 after round 1, 140 after round 2."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:64`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 140 passing at HEAD (run) and the 132 and 138 totals as `@test` counts at aa43fe31 and 17b960b7. Does not establish that all 132 and all 138 passed at those commits, which was not re-run.

R-bats printed `1..140`, with 140 `ok` and no `not ok`. Counting `^@test` across the three suites gave `aa43fe31 132`, `17b960b7 138` and `d3662b70 140` (`$S/test-counts.txt`).

**Evidence:** `$S/bats-3suites.txt`, `$S/bats-ts.txt`, `$S/test-counts.txt`

---

## Claim 11: "shellcheck on the lib, `dev-cycle.sh` and the new bats file: clean. `scripts/hermeticity-lint --root .`: clean. `scripts/confine-tests.sh --probe` exits 3: 'confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.'"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:65-66`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three commands at HEAD in this container. Does not establish confined (ground-truth) hermeticity, which cannot run here.

R-lint: shellcheck exited 0 with no output. hermeticity-lint printed `hermeticity-lint: 162 test file(s) checked, no unstubbed network spawns.` and exited 0. confine-tests printed `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` and exited 3.

**Evidence:** `$S/lint.txt`

---

## Claim 12: "Live: the digest in this container prints, under decision 039, `FAIL lines: 0 of 58 lines.` (58 at that moment; the log grows) with every class 0 (real files, root-owned)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the live section's shape and the zero classes now, true as of the live log at 2026-12-02T23:40-08:00. Does not establish the historical 58, which the log's growth makes impossible to reproduce.

R-live (exit 0) printed `#### Runtime evidence: …` and `FAIL lines: 0 of 82 lines. unpinned (…): 0; pinned (…): 0; no-pin (…): 0; address-unknown (…): 0. Pins read: 23 host-record line(s).`. It also printed `**2 line(s) in none of the proxy's … shapes**`, quoting the asyncio `Task was destroyed but it is pending!` warning lines. The doc's line does not mention that bold line, but the claim does not deny it.

**Evidence:** `$S/live-digest.txt`, `$S/live-digest-ts.txt`

---

## Claim 13: "a bats case uses an 84,000-byte section."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:72`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the filler's size. Does not count the few bytes of trigger sentence around it.

`big="$(printf 'filler %.0s' $(seq 1 12000))"` (`test/scripts/dev-cycle-runtime-log.bats:142`). R-counts printed `84000` for that expression.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:141-145`, `$S/counts.txt`

---

## Claim 14: "a bats case holds the writers' format strings (`cc-sni-proxy.py`'s FAIL f-string and timestamp, init-firewall.sh's `host-record` echo) ... `cc-sni-proxy.py` is an enforcement file"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:76`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the bats greps and the gate's enforcement regex. Does not establish that the bats case ties the ALLOW, REJECT or `orig_dst` formats (it does not, see Claim 20).

`grep -qF 'log(f"FAIL sni={sni} orig_dst={orig}: '`, `grep -qF 'time.strftime("%Y-%m-%dT%H:%M:%S"), msg'` and `grep -qF 'echo "host-record=$name,$ip"'` (`test/scripts/dev-cycle-runtime-log.bats:159-163`). `enforcement='^devcontainer-config/(Dockerfile|devcontainer\.json|init-firewall\.sh|cc-sni-proxy\.py|…'` (`hooks/live-verify-gate.sh:116`). The branch changes no file under `devcontainer-config/` (paraphrased, no quote available because the claim is about an absence: `git diff --name-only de858aa0...201a4f87 -- devcontainer-config` lists nothing).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:158-164`, `hooks/live-verify-gate.sh:116`

---

## Claim 15: Review round 2: "Section 2 now unsets `RT_LOG`/`RT_PINS` before sourcing and dispatches on `rt_loaded`"; "The summary is now captured and printed only on success"; "prints the number of host-record lines read, and a bold 'cannot tell' when FAIL lines exist and no pin was read"; `address-unknown` "gets a bold 'cannot tell' line"; the in-band `\037`: "the root writer's name and address checks cannot emit one"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:85-90`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each round-2 fix against the code and the passing bats cases 124, 126 and 127. The `\037` claim rests on static reading of `compose_dnsmasq_conf` (medium confidence for that bullet alone). Does not re-establish the round-2 caveats in Claim 24.

`unset RT_LOG RT_PINS` and the dispatch `[[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section` are at `scripts/dev-cycle.sh:298, 346`. The `if ! out="$( … )"; then RT_WHY="unread: …"; out=""; fi` block is at `scripts/lib/runtime-log.sh:62-108`. `if (fails && !pins) printf "**No host-record line was read …` and `if (cnt["address-unknown"]) printf "**%d FAIL line(s) carry no address**: decide \"cannot tell\"` are at `runtime-log.sh:97-98`. R-bats passed cases 124, 126 and 127. On `\037`: every line `compose_dnsmasq_conf` writes is either a fixed literal, `listen-address=127.0.0.1,${bind_addr}`, `server=/$d/$ns` with `$d` matched against `$HOST_RE`, or `host-record=$name,$ip` with both fields regex-checked (`devcontainer-config/init-firewall.sh:232-284`). None of these can be a bare `\037` line. That `bind_addr` and `ns` stay within that set is paraphrased: no quote is available because their values come from `CONTAINER_IP` and `compose_dns_resolvers` outside this function, and those were not read end to end.

**Evidence:** `scripts/dev-cycle.sh:294-304`, `scripts/dev-cycle.sh:343-346`, `scripts/lib/runtime-log.sh:62-110`, `devcontainer-config/init-firewall.sh:232-284`, `$S/bats-3suites.txt`

---

## Claim 16: "A record whose trigger names lib/runtime-log.sh's fixed log (decision 039's) is followed by 'Runtime evidence': its FAIL lines by class and by name and address, or a bold 'NOT read' line (one at the top of section 2 when the lib is missing); the lib's header says more."

**Location:** `scripts/dev-cycle.sh:94-97`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the section's placement and content and the lib-missing line. Does not establish the lib's own refusal reasons (Claim 19).

The dispatch is `[[ $rt_loaded -eq 0 || "$t" != *"$RT_LOG"* ]] || rt_section` after the record's quoted trigger (`scripts/dev-cycle.sh:346`). The top-of-section line is printed when `! [[ -f "$rl" && ! -L "$rl" ]] && bash -n …` fails, that is, when the lib is missing, is a symlink or does not parse: `"**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script, a symlink, or does not parse: …"` (`scripts/dev-cycle.sh:299-303`). The header names only "missing". Precise version: "when the lib is missing, a symlink, or does not parse".

**Evidence:** `scripts/dev-cycle.sh:94-97`, `scripts/dev-cycle.sh:298-304`, `scripts/dev-cycle.sh:343-346`

---

## Claim 17: "Without it, say so once, here." / "Dispatch keys on rt_loaded, never on RT_LOG alone: the caller's environment may carry an RT_LOG of its own." / "A trigger naming the lib's fixed log gets its evidence (read-only)."

**Location:** `scripts/dev-cycle.sh:295-297`, `scripts/dev-cycle.sh:345`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the single NOT-read line, the `rt_loaded` dispatch with a caller-exported `RT_LOG`, and the read-only claim. Does not establish behaviour when the lib parses but defines no `rt_section` (`bash -n` checks syntax only).

`rl=…; rt_loaded=0; unset RT_LOG RT_PINS` (`scripts/dev-cycle.sh:298`). `source "$rl"; rt_loaded=1` (`:301`). R-bats passed `ok 124 a missing lib/runtime-log.sh is reported once, never as no evidence`, which runs with `RT_LOG=/run/cc-sni-proxy/proxy.log` exported and asserts `grep -c 'Runtime evidence was NOT read'` = 1 and exit 0 (`test/scripts/dev-cycle-runtime-log.bats:147-156`). The lib opens files only with `exec {RT_FD}<…` (read) (`scripts/lib/runtime-log.sh:37`).

**Evidence:** `scripts/dev-cycle.sh:294-304`, `scripts/dev-cycle.sh:345-346`, `test/scripts/dev-cycle-runtime-log.bats:147-156`, `$S/bats-3suites.txt`

---

## Claim 18: "Sourced by dev-cycle.sh at section 2, which calls rt_section after a decision record whose `## Revisit triggers` text names RT_LOG: repo text decides only whether this runs, never what it reads. ... the SNI proxy's log (created by root, written by the proxy as ccproxy through root's fd) and the resolver's pins (written by root's init-firewall.sh)."

**Location:** `scripts/lib/runtime-log.sh:2-9`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the caller, the constant paths and both writers' identities. Does not establish who owns a pre-existing log file that `O_TRUNC` reuses (on tmpfs `/run` none exists at boot).

`RT_LOG=/run/cc-sni-proxy/proxy.log` and `RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf` (`runtime-log.sh:20-21`) are never reassigned from repo text. The caller compares only `"$t" != *"$RT_LOG"*` (`scripts/dev-cycle.sh:346`). The log is opened by root before the `setuid` and written by the ccproxy child via dup'd fds (`devcontainer-config/cc-sni-proxy.py:260, 288-289, 303`). The pins come from `compose_dnsmasq_conf … > "$DNSMASQ_CONF"` (`devcontainer-config/init-firewall.sh:995`), which runs as root. That `init-firewall.sh` runs as root is paraphrased: no quote is available because it is established by the sudo note at `init-firewall.sh:620-623` rather than by a single line.

**Evidence:** `scripts/lib/runtime-log.sh:1-21`, `scripts/dev-cycle.sh:346`, `devcontainer-config/cc-sni-proxy.py:251-311`, `devcontainer-config/init-firewall.sh:620-624`, `devcontainer-config/init-firewall.sh:994-996`

---

## Claim 19: "Each is read only when no component of its path is a symlink and the opened file is a regular file owned by root; otherwise the section prints a bold 'NOT read' line with the reason, never a zero."

**Location:** `scripts/lib/runtime-log.sh:9-12`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the walk (production: every component from `/`), the `-f` checks and the owner check on the opened fd, and the refusal printing no `FAIL lines:`. Does not establish components of a test root prefix, or a component swapped for a symlink after the walk (Claim 22).

The function is `rt_open`, quoted in full at `runtime-log.sh:26-43`: walk `:29-33`, `[[ -f "$base$1" ]]` at `:36`, fd checks `:38-40`. After a refusal, `rt_refused` prints `**Runtime evidence was NOT read** — $1 is $RT_WHY. …` (`:114`) and `rt_section` returns before the awk (`:53, :55`). R-bats case 118 asserts the refusal and `!= *"FAIL lines:"*` for each cause, and passed. R-live read the real root-owned files.

**Evidence:** `scripts/lib/runtime-log.sh:26-56`, `scripts/lib/runtime-log.sh:113-115`, `test/scripts/dev-cycle-runtime-log.bats:80-104`, `$S/bats-3suites.txt`, `$S/live-digest.txt`

---

## Claim 20: "a bats case holds the writers' format strings, and a line in none of the proxy's ALLOW, REJECT, FAIL or listening shapes is counted aloud, so a changed format never reads as zero."

**Location:** `scripts/lib/runtime-log.sh:12-15`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the narrow reading: a line whose timestamp or second field is outside {ALLOW, REJECT, listening} and that holds no `FAIL sni=` is counted and quoted in bold, and a `FAIL sni=` line in a changed shape is counted as unclassified. Does not establish two things. First, the "shape" for ALLOW, REJECT and listening is only timestamp plus keyword, so a changed failure format that reused one of those keywords would read as zero. Second, the bats case does not hold the ALLOW, REJECT or `original_dst` format strings.

`if (!/FAIL sni=/) { if (!ts || ($2 != "ALLOW" && $2 != "REJECT" && $2 != "listening")) { if (++other <= 5) O[other] = … } next }` (`runtime-log.sh:79`), and the bold line is at `:100`. R-bats passed `ok 122 lines in none of the proxy's shapes are counted aloud; ALLOW, REJECT and listening are not` (an `ERROR sni=` line and a Traceback line are counted as 2) and `ok 125 the lib's formats are the writers' own`. The bats greps cover the FAIL f-string, `listening on`, the timestamp and `host-record` (`test/scripts/dev-cycle-runtime-log.bats:159-163`). R-live shows the count working on real asyncio warnings.

**Evidence:** `scripts/lib/runtime-log.sh:75-80`, `scripts/lib/runtime-log.sh:100-101`, `test/scripts/dev-cycle-runtime-log.bats:130-139`, `test/scripts/dev-cycle-runtime-log.bats:158-164`, `$S/bats-3suites.txt`, `$S/live-digest.txt`

---

## Claim 21: "DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need; when the root is set the section says so in bold. Read-only."

**Location:** `scripts/lib/runtime-log.sh:16-18`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the UID gating, the bold banner (printed whenever `rt_section` runs with the root set) and the absence of writes. Does not establish that the root cannot be set outside tests: any caller can export it, which the research doc's pre-mortem accepts.

R-probes case E (UID without root) applied owner 0 and read the real files. Case D printed `**Test override**: …`. The lib's only file operations are read opens and fd closes, `exec {RT_FD}<"$base$1"`, `exec {RT_FD}<&-` and `exec {pfd}<&- {lfd}<&-` (`runtime-log.sh:37, 42, 109`). That there is no other write path is paraphrased: no quote is available because the claim is about an absence, checked by reading all 115 lines.

**Evidence:** `scripts/lib/runtime-log.sh:45-56`, `scripts/lib/runtime-log.sh:109`, `$S/probes.txt`

---

## Claim 22: "rt_open PATH OWNER: open the file on fd RT_FD, or set RT_WHY and return 1. The fd is re-checked after the open, so a swap to a non-regular or non-root file after the path checks is seen (the directories are root's)."

**Location:** `scripts/lib/runtime-log.sh:23-25`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the post-open `-f` and owner checks on `/dev/fd/$RT_FD` (which resolve to the opened file) and the closing of the fd on refusal. Does not establish detection of a component swapped for a symlink to another root-owned regular file after the walk; the comment does not claim this and the research doc names it as a residual. The parenthetical "(the directories are root's)" holds in the image (R-ls), not under a test root.

```bash
# scripts/lib/runtime-log.sh:37-42
  { exec {RT_FD}<"$base$1"; } 2>/dev/null || { RT_WHY="not openable"; return 1; }
  if [[ ! -f "/dev/fd/$RT_FD" ]]; then RT_WHY="not a regular file"
  elif ! u="$(stat -L -c %u -- "/dev/fd/$RT_FD" 2>/dev/null)"; then RT_WHY="of unreadable ownership"
  elif [[ "$u" != "$2" ]]; then RT_WHY="owned by uid $u, not $2"; fi
  [[ -z "$RT_WHY" ]] && return 0
  exec {RT_FD}<&-; return 1
```
(excerpt ends :42, and enclosing `rt_open()` ends at :43, read.) The owner check on the opened fd fired in bats case 118 (`owned by uid $(id -u), not 0`). A real race was not reproduced.

**Evidence:** `scripts/lib/runtime-log.sh:23-43`, `test/scripts/dev-cycle-runtime-log.bats:100-103`, `$S/live-ls.txt`

---

## Claim 23: "Checked before the open too: opening a FIFO would block the digest."

**Location:** `scripts/lib/runtime-log.sh:35`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a FIFO present at check time. Does not establish behaviour for a FIFO swapped in between `:36` and `:37` (the documented residual).

`[[ -f "$base$1" ]] || { RT_WHY="not a regular file"; return 1; }` (`runtime-log.sh:36`) precedes the open at `:37`. Bats case 118 makes `mkfifo …/proxy.log` and expects `is not a regular file.` under `timeout 60`. It passed, so the digest did not block.

**Evidence:** `scripts/lib/runtime-log.sh:35-37`, `test/scripts/dev-cycle-runtime-log.bats:96-98`, `$S/bats-3suites.txt`

---

## Claim 24: "The summary (about 40 lines) prints only if every read and awk succeeded; otherwise the refusal, never a partial zero."

**Location:** `scripts/lib/runtime-log.sh:57-59`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a read (`cat`) failure and an awk failure under the one real caller, which runs `set -euo pipefail` (`scripts/dev-cycle.sh:111`). Does not cover a caller without pipefail, or a failure in the awk's inner `sort | cut | head` pipe.

The capture is `if ! out="$( { cat <&"$pfd" && printf '\n\037\n' && cat <&"$lfd"; } | LC_ALL=C awk '…' )"; then RT_WHY="unread: a read or awk failed partway"; out=""; fi` (`runtime-log.sh:62-108`). The lib does not set pipefail itself, so a `cat` failure is caught only because the caller set it. Executed in R-probes (cwd `$S`, every case exit 0, 2026-12-02T23:42:39-08:00):
- (A) `cat` exits 1, pipefail on: the refusal `… is unread: a read or awk failed partway.` was printed. Correct.
- (B) `cat` exits 1, no pipefail: `FAIL lines: 0 of 0 lines. … Pins read: 0 host-record line(s).` was printed. That is the partial zero the comment rules out, though dev-cycle.sh never runs this way.
- (C) `sort` exits 2, pipefail on: the full summary (`FAIL lines: 2 of 2 lines … unpinned …: 1; pinned …: 1`) printed with no pair list and no refusal. The awk's `close("sort | cut -f 2- | head -n 30")` return value is not checked (`runtime-log.sh:103-104`).

"About 40 lines" is right: the awk prints at most 1 + 4 + 5 + 30 + 1 = 41 lines. Precise version: "the counts print only if every read and the awk succeeded (with the caller's pipefail); the pair list's sort is not checked".

**Evidence:** `scripts/lib/runtime-log.sh:57-110`, `scripts/dev-cycle.sh:111`, `test/scripts/dev-cycle-runtime-log.bats:173-182`, `$S/probes.txt`

---

## Claim 25: "Pairs sort by class rank, so the trigger's pairs are listed first."

**Location:** `scripts/lib/runtime-log.sh:60`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers ordering by rank 1-4 (single digits, sorted under `LC_ALL=C`) and the cut at 30. Does not establish the order within a class (lexical on "class name ip").

`rank["unpinned"] = 1; rank["address-unknown"] = 2; rank["no-pin"] = 3; rank["pinned"] = 4` and `print rank[K[1]] "\t- " k ": " by[k] | "sort | cut -f 2- | head -n 30"` (`runtime-log.sh:102-103`). R-probes case D listed `- unpinned …` before `- pinned …`. Bats case 121 (31 no-pin pairs plus 1 unpinned) passed with the unpinned pair present and `… 2 more`. Under name order, `no-pin` sorts before `unpinned` and the unpinned pair would have been cut.

**Evidence:** `scripts/lib/runtime-log.sh:102-105`, `test/scripts/dev-cycle-runtime-log.bats:122-128`, `$S/probes.txt`, `$S/bats-3suites.txt`

---

## Claim 26: The awk classifier reads the writers' real shapes: FAIL `<ts> FAIL sni=<lower-case name> orig_dst=<dotted quad>:<port>:` or `orig_dst=unknown:`, `host-record=<name>,<ipv4>` pins with names folded to lower case, and unpinned / pinned / no-pin / address-unknown classes.

**Location:** `scripts/lib/runtime-log.sh:62-93`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the field positions against `log()` and the FAIL f-string, the trailing colon after the port, the `unknown:` form, `substr($0, 13)` against the 12-byte `host-record=` prefix, and case folding. Does not establish handling of an exception text containing a newline (which would become an "other" line, counted aloud).

The FAIL test is `ok = ts && $2 == "FAIL" && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/` (`runtime-log.sh:83`), with `dst ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+:$/` and `dst == "unknown:"` at `:85-86`. These match `print(time.strftime(…), msg)` plus `f"FAIL sni={sni} orig_dst={orig}: {e} …"`, where `orig` is `ip:port` or `unknown` (`devcontainer-config/cc-sni-proxy.py:164, 171, 205`) and `sni` has passed `LABEL = re.compile(r"^[a-z0-9]([a-z0-9-]*[a-z0-9])?$")` after `.lower()` (`cc-sni-proxy.py:58, 72`). The pin parse is `nm = tolower(F[j])`, against the writer's `echo "host-record=$name,$ip"` (`init-firewall.sh:282`). R-bats passed cases 114, 115, 116 and 120 (capitals). R-probes case D classed one unpinned and one pinned FAIL as expected.

**Evidence:** `scripts/lib/runtime-log.sh:62-93`, `devcontainer-config/cc-sni-proxy.py:58`, `devcontainer-config/cc-sni-proxy.py:69-77`, `devcontainer-config/cc-sni-proxy.py:157-171`, `devcontainer-config/cc-sni-proxy.py:205`, `devcontainer-config/init-firewall.sh:274-284`, `$S/bats-3suites.txt`, `$S/probes.txt`

---

## Claim 27: "(`scripts/lib/runtime-log.sh`; those two fixed root-owned files are the only reads outside the repo, and the cycle opens neither itself)"

**Location:** `skills/dev-cycle/SKILL.md:618-622`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the narrow reading: the only data files outside the repo that the digest reads as evidence are these two, and the cycle's own path gate refuses both. Does not establish two other things. First, the digest also executes `$HOME/.claude/scripts/questions.sh` as a fallback (`scripts/dev-cycle.sh:423`). Second, it consults the git common dir for a linked worktree. Neither is a data read.

R-checkpath (exit 0) printed `skip /run/cc-sni-proxy/proxy.log: not an allowed path form` and `skip /etc/dnsmasq.d/cc-allowlist.conf: not an allowed path form`. A grep of `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh` and `scripts/lib/landings.sh` for `/etc/`, `/run/`, `/proc` and `$HOME` found only `QS="$HOME/.claude/scripts/questions.sh"` (`dev-cycle.sh:423`) and the `import_home` realpath of `$HOME` (`dev-cycle-read.sh:853`). Neither reads a data file.

**Evidence:** `scripts/dev-cycle.sh:423`, `scripts/lib/dev-cycle-read.sh:850-854`, `$S/checkpath.txt`

---

## Claim 28a: "`unpinned` above zero fires the trigger; `pinned` is residual 1 (a dead pin), not the trigger"

**Location:** `skills/dev-cycle/SKILL.md:622-623`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two classes against decision 039's trigger text and the classifier. Does not establish that the image was "built with this change", a condition the trigger also states.

Decision 039 says: "shows `FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines … A FAIL for a pinned address is residual 1 (a dead pin), not this trigger." (`docs/decisions/039-pin-resolver-to-phase-a.md:35`). The classifier sets `pinned` when `(name SUBSEP ip) in pin`, and `unpinned` when the name has pins but none at that address (`scripts/lib/runtime-log.sh:90-91`).

**Evidence:** `docs/decisions/039-pin-resolver-to-phase-a.md:35`, `scripts/lib/runtime-log.sh:88-91`

---

## Claim 28b: "`no-pin` (a zone name, or a name never pinned) is evidence only."

**Location:** `skills/dev-cycle/SKILL.md:623-624`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers zone names, which the trigger's `<exact name>` excludes, and the mechanism that leaves an exact name unpinned. Does not establish which reading of the trigger the owner intends for an exact name with zero pins.

Decision 039's literal text fires on `FAIL sni=<exact name>` "for an address that is NOT among that name's `host-record` lines". An exact allowlisted name that phase A failed to resolve gets no pin: `echo "WARNING: Failed to resolve $domain - skipping (stays blocked)"; continue` comes before `PINNED_HOSTS=…` (`devcontainer-config/init-firewall.sh:590-591, 609-614`). Any FAIL for such a name is literally for an address not among its (zero) host-record lines, yet the digest classes it `no-pin`, and step 2 calls that "evidence only". The trigger's own gloss, "That would mean the pin is not being served", supports the skill's reading, because no pin exists. The research doc (line 38) also records that the lib cannot tell a zone from an exact name. Precise version: "`no-pin` is evidence only for a zone name; for an exact name it means phase A did not pin it, so check the firewall log before calling it not fired".

**Evidence:** `docs/decisions/039-pin-resolver-to-phase-a.md:35`, `devcontainer-config/init-firewall.sh:581-591`, `devcontainer-config/init-firewall.sh:609-614`, `scripts/lib/runtime-log.sh:89`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:38`

---

## Claim 29: "Each bold line names its own verdict: FAIL lines with no address or in no known shape, or no pins read, mean 'cannot tell' for what they may hide; lines in none of the proxy's shapes (asyncio warnings, quoted) mean 'cannot tell' only if one could be a connection failure."

**Location:** `skills/dev-cycle/SKILL.md:624-627`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the four awk bold lines and the NOT-read line. Does not establish the reading of the `**Test override**` bold line, which names no verdict.

The four verdict-bearing lines are at `scripts/lib/runtime-log.sh:97-100`: `**No host-record line … decide \"cannot tell\"`, `**%d FAIL line(s) carry no address**: decide \"cannot tell\"`, `**%d FAIL line(s) in no known shape …**: decide \"cannot tell\"` and `**%d line(s) in none of the proxy's … shapes** … decide \"cannot tell\" only if one could be a connection failure`. Each matches the skill. The section also prints `**Test override**: DEV_CYCLE_RUNTIME_ROOT is set, so both paths are read under it …` (`runtime-log.sh:51`, seen in R-probes case D), a bold line with no verdict. Precise version: "each bold line except the test-override notice".

**Evidence:** `scripts/lib/runtime-log.sh:49-52`, `scripts/lib/runtime-log.sh:97-101`, `$S/probes.txt`

---

## Claim 30: "**Runtime evidence was NOT read**, with the reason (a missing, symlinked, non-regular, unopenable or non-root file, a failed read, or the lib missing), means 'cannot tell', never zero FAIL lines."

**Location:** `skills/dev-cycle/SKILL.md:627-629`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the list against every `RT_WHY` value and the lib-missing line. Does not establish wording beyond the causes.

The `RT_WHY` values are `reached through a symlink`, `missing (or a directory above it is unreadable)`, `not a regular file` (twice), `not openable`, `of unreadable ownership`, `owned by uid $u, not $2` and `unread: a read or awk failed partway` (`scripts/lib/runtime-log.sh:32-40, 107`). The lib-level line also fires for a symlinked or unparseable lib (`scripts/dev-cycle.sh:303`). The skill's list omits "of unreadable ownership" (a `stat` failure on the fd) and the awk-failure half of `:107`, and calls the lib case only "missing". Every one of these prints the NOT-read shape, so the conclusion holds. Precise version: add "unreadable ownership", "a failed read or awk" and "the lib missing, symlinked or unparseable".

**Evidence:** `scripts/lib/runtime-log.sh:26-43`, `scripts/lib/runtime-log.sh:106-115`, `scripts/dev-cycle.sh:299-304`

---

## Claim 31: "The log restarts empty each time the firewall starts, so zero covers only the time since then."

**Location:** `skills/dev-cycle/SKILL.md:629-630`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `O_TRUNC` on every `--daemon` start and `init-firewall.sh` starting the daemon on each run that reaches its SNI block. Does not establish behaviour for a firewall run that exits before that block (then the old log stays). Execution would need root and a firewall restart, which this sandbox does not allow.

`log_fd = os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)` (`devcontainer-config/cc-sni-proxy.py:260`) runs in `daemonize`. `init-firewall.sh` runs `"$SNI_PROXY_BIN" --daemon --pidfile "$SNI_PIDFILE" --user ccproxy … --log "$SNI_LOG"` unconditionally in its SNI block (`devcontainer-config/init-firewall.sh:1286-1290`), with `SNI_LOG="$SNI_RUN_DIR/proxy.log"` (`:672`).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:251-260`, `devcontainer-config/init-firewall.sh:669-672`, `devcontainer-config/init-firewall.sh:1262-1290`

---

## Claim 32: "Every case points both fixed paths under a temp dir with DEV_CYCLE_RUNTIME_ROOT: none reads the real /run or /etc."

**Location:** `test/scripts/dev-cycle-runtime-log.bats:4-5`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all 14 cases. Does not establish anything about other suites.

`setup()` exports `DEV_CYCLE_RUNTIME_ROOT="$RT"` (`:21`). No case unsets it. Case 118 unsets only `DEV_CYCLE_RUNTIME_UID` (`:101`). Case 124 runs with the lib removed, so nothing is opened. Case 127 sources the lib in a child that inherits the exported root (`:178`).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:9-37`, `test/scripts/dev-cycle-runtime-log.bats:100-103`, `test/scripts/dev-cycle-runtime-log.bats:147-182`

---

## Claim 33: Each bats test name matches what its body asserts (14 cases, `@test` lines 39-173).

**Location:** `test/scripts/dev-cycle-runtime-log.bats:39-182`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers name against assertion for every case, and that all pass. Does not establish exercise of a read failure: case 127 ("a read or awk failure partway …") shims only `awk`. R-probes case A shows a `cat` failure is also refused under pipefail.

Every name was read against its body. For example: case 116's name lists a look-alike, another name's pin and a bad shape, and the body asserts `unpinned … 1; pinned … 0` and `**2 FAIL line(s) in no known shape …**` (`:62-63`). Case 121 asserts the unpinned pair survives the 30-pair cut and `… 2 more` (`:126-127`). Case 127 asserts the refusal, no `FAIL lines:` and `AFTER` (`:180-181`). That the other 11 match is paraphrased: no quote is available because quoting all 14 bodies would duplicate the file. Each was read whole. R-bats: `ok 114` … `ok 127`, all pass.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:39-182`, `$S/bats-3suites.txt`

---

## Claim 34: Commit messages de858aa0..HEAD (d4ffb3ff, 4cb6e0e1, aa43fe31, 17b960b7, d3662b70; a8978063 and 201a4f87 carry subjects only)

**Location:** `git log de858aa0..201a4f87`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each message against the tree at its own commit. Does not establish that the earlier messages' wording still describes HEAD: 4cb6e0e1's "Not readable" and d4ffb3ff's "reads not readable" were superseded by 17b960b7's bold NOT-read shape, as that message says.

At 4cb6e0e1 the lib refused on `reached through a symlink`, `not a regular file` and `owned by uid $u, not $2`, and printed `"Not readable: $p is $RT_WHY. …"`, which matches "refused through a symlink, when not regular, or not root-owned, and then reads 'Not readable'". d4ffb3ff's six cases match its body. 17b960b7's "lib loads once at section 2", case fold, rank sort, five quoted lines, bold refusals and streamed fds are all present at 17b960b7 (`rl=` at its `dev-cycle.sh:295`, `tolower` at `:67`, `rank` at `:97`, `other <= 5` at `:76`). d3662b70's unset, `rt_loaded` dispatch, captured summary, pin count and address-unknown flag are at HEAD (Claim 15). The "in-band separator is kept" note matches research doc line 90.

**Evidence:** `scripts/lib/runtime-log.sh:1-115`, `scripts/dev-cycle.sh:294-346`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:90`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
- **Claim 7** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`): the Plan names `rt_read` (now `rt_open`) and a per-record source (now once at section 2).

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`): "149 added, 3 removed outside tests" counts code and the skill only. The research doc adds 112 more.
- **Claim 16** (`scripts/dev-cycle.sh:94-97`): the lib-level NOT-read line also fires for a symlinked or unparseable lib, not only a missing one.
- **Claim 24** (`scripts/lib/runtime-log.sh:57-59`): "never a partial zero" depends on the caller's pipefail, which the lib does not set (executed: without it a `cat` failure prints `FAIL lines: 0 of 0`). A failing `sort` silently drops the pair list.
- **Claim 28b** (`skills/dev-cycle/SKILL.md:623-624`): `no-pin` as "evidence only" also covers an exact name phase A failed to pin, which decision 039's literal text would count.
- **Claim 29** (`skills/dev-cycle/SKILL.md:624-627`): "Each bold line names its own verdict" excludes the bold Test-override line.
- **Claim 30** (`skills/dev-cycle/SKILL.md:627-629`): the NOT-read cause list omits "of unreadable ownership", the awk failure, and the lib being symlinked or unparseable.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report-r2.md in /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route (overwrite the stale file there), first line `Commit: 201a4f87`, every claim tagged with a Legibility-target and a Scope: line, ending with a Goal-Alignment Note; your final message carries the summary. Do not commit.
- Answered: yes. All eight fc-brief areas were checked: 35 claims, with 13 run, including the three suites (140 ok), the live digest and five lib probes.
- Out of scope: whether the code is good. That belongs to the security, performance, API and architecture critics, and none of these findings is code-quality feedback.
- Escalate: (1) Claim 28b goes to the orchestrator, which may route it to `you: judgment` only if it is not already settled. When the digest prints `no-pin` for an exact name (one phase A failed to pin), is that "not fired", or does decision 039's literal trigger count it? The lib cannot tell a zone from an exact name. (2) Claim 24 goes to the security-reviewer or architecture-review: the refusal depends on the caller's `pipefail`, and the `sort` stage is unchecked. This is low risk because dev-cycle.sh is the only caller and sets `set -euo pipefail`.
- Decisions I made: I verdicted the commit messages against their own commits, not HEAD. I treated the historical "58 lines" as outside the Verified scope rather than Unverifiable, because the doc itself says the log grows.
