Commit: aa43fe31

# Code Fact-Check Report

**Commit:** aa43fe31
**Replication:** k=1 (loop pass, decision 031)
**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-02-runtime-log-trigger-route, branch feat/runtime-log-trigger-route)
**Scope:** branch diff `git diff de858aa0...HEAD` (docs/working/research-2026-12-02-runtime-log-trigger-route.md, scripts/dev-cycle.sh, scripts/lib/runtime-log.sh, skills/dev-cycle/SKILL.md, test/scripts/dev-cycle-runtime-log.bats) and the three commit messages `de858aa0..aa43fe31`; claims about the log and pins writers checked against devcontainer-config/cc-sni-proxy.py and devcontainer-config/init-firewall.sh
**Checked:** 2026-12-02
**Total claims checked:** 41
**Summary:** 35 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination-pattern log read first (`docs/reviews/hallucination-patterns.md`, 7 entries). Claim 10a (a line count quoted for a file that does not have it) is the same class as the logged "specific measured value quoted from an artifact set that does not contain it" entries (first seen 2026-08-19); it is a miscount of the author's own file, not a fabricated symbol, so it is not appended to the log.

Execution logs (all under `/tmp/claude-1000/-workspace/8b62f00b-565e-4662-8848-9e2c0577e21c/scratchpad/2026-12-02-runtime-log-trigger-route/review-1/fc/`): `bats.txt` (test suites), `lint.txt` (shellcheck, hermeticity-lint, confine-tests probe), `live.txt` (stat of the real paths and a live read-only `rt_section`), `probe.txt` (override and case probes). Every process was run under `timeout` and had exited before this report was written; nothing was left running.

---

## Claim 1: "`--check-path` refuses untracked paths, so step 2 can only record \"cannot tell\" for decision 039 (cite: de858aa0 | feat/runtime-log-trigger-route | docs/working/briefs/2026-12-02-runtime-log-trigger-route.md)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:5`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what `--check-path` admits per its documented contract and that the cited brief exists; does not establish `check_path`'s implementation beyond its header contract.
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:22-25`: "`--check-path` ... "ok <path>" for each file that may be read (a tracked file, or a gitignored one under docs/working/ ...), "skip <arg or match>: <reason>" otherwise." An absolute `/run/...` or `/etc/...` path is neither. The brief exists (paraphrased — no quote available because the claim is about file existence: `ls` shows `docs/working/briefs/2026-12-02-runtime-log-trigger-route.md`, last committed in 561c813e).

**Evidence:** `scripts/dev-cycle.sh:22-25`, `docs/working/briefs/2026-12-02-runtime-log-trigger-route.md`

---

## Claim 2: "`log()` prints `%Y-%m-%dT%H:%M:%S <msg>`; the FAIL line is `FAIL sni=<name> orig_dst=<ip>:<port>: <error> (...)`. The name has passed `normalise_name` (lower-case hostname labels) and the allowlist; `orig_dst` is `inet_ntoa` of the kernel's original destination, or `unknown`. The daemon opens the log as root (`os.open(..., 0o644)`) before dropping to `ccproxy`, with `O_TRUNC`: the log restarts each firewall start."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the log line format, the FAIL message, the name's validation path, orig_dst's two forms, and the open-as-root-then-drop order with O_TRUNC; does not establish that every firewall run reaches the proxy start (a run that aborts earlier leaves the previous log in place).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/cc-sni-proxy.py:171`: `print(time.strftime("%Y-%m-%dT%H:%M:%S"), msg, flush=True)`. `:205`: `log(f"FAIL sni={sni} orig_dst={orig}: {e} (name unresolvable, or address not admitted by the ipset)")`, reached only after `:195` `if not allow.allows(sni):` returns for disallowed names and after `sni = parse_sni(hs)` (`:190`), which returns `normalise_name(...)` (`:108`); `normalise_name` lower-cases and requires every label to match `LABEL = re.compile(r"^[a-z0-9]([a-z0-9-]*[a-z0-9])?$")` (`:58`, `:69-77`). `original_dst` returns `f"{socket.inet_ntoa(ip)}:{port}"` or `"unknown"` (`:158-164`). `daemonize`: `log_fd = os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)` (`:260`) before the fork, and the child calls `os.setuid(pw.pw_uid)` later (`:303`); `init-firewall.sh:1286-1287` starts it with `--user ccproxy ... --log "$SNI_LOG"` on every run.

**Evidence:** `devcontainer-config/cc-sni-proxy.py:58`, `:69-77`, `:108`, `:158-171`, `:186-207`, `:252-311`; `devcontainer-config/init-firewall.sh:669-672`, `:1283-1290`

---

## Claim 3: "The pins' writer, `devcontainer-config/init-firewall.sh` (`compose_dnsmasq_conf`): one `host-record=<name>,<ipv4>` per address, as root."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the line form and one-line-per-address emission; does not establish the case of the names written (HOST_RE admits upper case, see Claim 13's residue).
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/init-firewall.sh:275-283`: `while read -r name ip; do ... echo "host-record=$name,$ip"; done < <(printf '%s\n' "$pins" | sort -u)`; the pins are appended one `${domain}\t${ip}` line per resolved address (`:609-614`); the file is written at `:995` and `chmod 0644` at `:996` by the root-run firewall script.

**Evidence:** `devcontainer-config/init-firewall.sh:232-284`, `:609-614`, `:995-996`

---

## Claim 4: "In this container both files are `root:root` 0644 under `root:root` 0755 directories."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:13`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the six paths' owner and mode in this container at 2026-12-03T07:03:51Z; does not establish the image's state on other hosts or later restarts.
**Legibility-target:** for-orchestrator-synthesis

Command: `stat -c '%n %U:%G %a %F' /run /run/cc-sni-proxy /run/cc-sni-proxy/proxy.log /etc /etc/dnsmasq.d /etc/dnsmasq.d/cc-allowlist.conf`, cwd the scratch `fc/` dir, exit 0, 2026-12-03T07:03:51Z. Output: `/run/cc-sni-proxy/proxy.log root:root 644 regular file`, `/etc/dnsmasq.d/cc-allowlist.conf root:root 644 regular file`, and all four directories `root:root 755 directory`.

**Evidence:** `live.txt` (scratch fc/ dir)

---

## Claim 5: "Test overrides of image paths elsewhere are env variables (`CC_SNI_RUN_DIR`, `CC_DNSMASQ_CONF` in `init-firewall.sh`); the digest's own test-only variable is `DEV_CYCLE_TODAY`."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the existence and purpose of the three named variables; does not establish that they are the only overrides.
**Legibility-target:** for-orchestrator-synthesis

`init-firewall.sh:624`: `DNSMASQ_CONF="${CC_DNSMASQ_CONF:-/etc/dnsmasq.d/cc-allowlist.conf}"`; `:669`: `SNI_RUN_DIR="${CC_SNI_RUN_DIR:-/run/cc-sni-proxy}"`; `scripts/dev-cycle.sh:158-159`: `# DEV_CYCLE_TODAY exists only so tests can pin the date.` / `TODAY="${DEV_CYCLE_TODAY:-$(date +%F)}"`.

**Evidence:** `devcontainer-config/init-firewall.sh:624`, `:669`; `scripts/dev-cycle.sh:158-159`

---

## Claim 6: "the two paths are constants in `scripts/lib/runtime-log.sh`; repo text decides only whether the section prints (a trigger naming the log), never what is read."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:18`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lib's read targets and the caller's gate; does not establish anything about environment input (`DEV_CYCLE_RUNTIME_ROOT`, Claim 12), which is not repo text.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/runtime-log.sh:17-18`: `RT_LOG=/run/cc-sni-proxy/proxy.log` / `RT_PINS=/etc/dnsmasq.d/cc-allowlist.conf`; `rt_section` reads only `for p in "$RT_PINS" "$RT_LOG"` (`:50`). The caller only tests the trigger text: `scripts/dev-cycle.sh:334`: `if trig < "$f" | env LC_ALL=C grep -qF -- /run/cc-sni-proxy/proxy.log; then`.

**Evidence:** `scripts/lib/runtime-log.sh:17-18`, `:42-95`; `scripts/dev-cycle.sh:333-342`

---

## Claim 7: "`GATE_CODE` already covers `scripts/lib/`, so the new lib is gate code with no change to that pattern"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:20`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the regex's match of the new path; does not establish how build-loop.sh acts on a GATE_CODE hit.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:1063`: `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/'` — `^scripts/lib/` matches `scripts/lib/runtime-log.sh`; the branch diff does not touch this file (paraphrased — no quote available because the claim covers absence of a change: `git diff --stat de858aa0...HEAD` lists five files, none of them dev-cycle-read.sh).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1063`

---

## Claim 8: "Existing digest tests are untouched: a record that does not name the log reads nothing outside the repo."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:21`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that no existing test file changed and that the section is skipped for a non-naming record; does not establish behaviour for a record that names the path in prose outside `## Revisit triggers`.
**Legibility-target:** for-orchestrator-synthesis

The diff adds only `test/scripts/dev-cycle-runtime-log.bats` (paraphrased — no quote available because the claim is about which files a diff touches: `git diff --stat` lists no other test file). The call is gated at `scripts/dev-cycle.sh:334` (quoted in Claim 6), and test 6, "a record whose trigger does not name the log gets no runtime evidence", passes (`ok` in the run below). `timeout 900 bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`, cwd the worktree, exit 0, 2026-12-03T06:59:52Z–07:02:50Z.

**Evidence:** `scripts/dev-cycle.sh:333-342`, `test/scripts/dev-cycle-runtime-log.bats:100-106`, `bats.txt` (scratch fc/ dir)

---

## Claim 9: "[4] A FAIL count line in the release paste | pruned: the owner chose against it (Q-376 line B7, \"let it read\")"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:32`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the owner's recorded answer to B7; does not establish anything about the other pruned options.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/questions-archive.md` Q-376 records B7 as "Let the cycle read that one file, or add one line to each release paste?" and the owner's answer "B7: let it read." (`:10967`, `:10994`).

**Evidence:** `docs/working/questions-archive.md:10940`, `:10967`, `:10994`

---

## Claim 10a: "a new lib (`scripts/lib/runtime-log.sh`, 98 lines)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the lib's line count at every branch commit that holds it; does not establish that any other count in the doc is wrong.
**Legibility-target:** for-author

`wc -l scripts/lib/runtime-log.sh` gives `95`, and `git show <c>:scripts/lib/runtime-log.sh | wc -l` gives 95 at both 4cb6e0e1 and aa43fe31 (the only commits holding the file); the commit stat reads `scripts/lib/runtime-log.sh | 95 +++`. No branch state has 98 lines. Fix: say 95 lines. Same class as the logged "specific measured value quoted from an artifact set that does not contain it" patterns.

**Evidence:** `scripts/lib/runtime-log.sh:1-95`; command `wc -l scripts/lib/runtime-log.sh; for c in d4ffb3ff 4cb6e0e1 aa43fe31; do git show "$c:scripts/lib/runtime-log.sh" | wc -l; done` (under `bash -c`), cwd the worktree, exit 0, 2026-12-03T07:07:34Z, output (95; 0/95/95) captured in `wc.txt` (scratch fc/ dir)

---

## Claim 10b: "rather than growing `dev-cycle.sh` (784 lines)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the base commit's size (the size when the choice was made); does not establish HEAD's size, which is 797.
**Legibility-target:** for-orchestrator-synthesis

`git show de858aa0:scripts/dev-cycle.sh | wc -l` → `784`; at HEAD `wc -l scripts/dev-cycle.sh` → `797`.

**Evidence:** `scripts/dev-cycle.sh:1-797`

---

## Claim 11: "`dev-cycle.sh` sources it after a record whose trigger names the log, and says \"NOT read\" if the lib is missing or does not parse."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:44`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the missing / unparsable branch; also covers (unstated) a symlinked lib; does not establish behaviour if the lib parses but `rt_section` is undefined.
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:336-337`: `if [[ ! -f "$rl" || -L "$rl" ]] || ! bash -n -- "$rl" 2>/dev/null; then` / `echo; echo "**Runtime evidence was NOT read** — lib/runtime-log.sh is missing beside this script or does not parse: decide \"cannot tell\"."`, else `source "$rl"; rt_section` (`:340`).

**Evidence:** `scripts/dev-cycle.sh:333-342`

---

## Claim 12: "any caller can export `DEV_CYCLE_RUNTIME_ROOT`. It only prefixes the two fixed paths (no free path), it keeps the root-owner check unless `DEV_CYCLE_RUNTIME_UID` is also set, and it is printed in bold in the digest"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:49`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the prefix-only use, the owner default, and the bold line when the root is set; does not establish anything about the chosen prefix directory itself (components of the prefix are not symlink-checked, only those below it).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/runtime-log.sh:23`: `local base="${DEV_CYCLE_RUNTIME_ROOT-}" ...`, used only as `"$base$p"` / `"$base$1"` (`:28-33`); `:46-48`: `if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]; then own="${DEV_CYCLE_RUNTIME_UID:-0}"; echo "**Test override**: ..."`. Test 5 (`unset DEV_CYCLE_RUNTIME_UID`, expects `owned by uid $(id -u), not 0.`) passes in `bats.txt`.

**Evidence:** `scripts/lib/runtime-log.sh:22-56`, `test/scripts/dev-cycle-runtime-log.bats:94-97`, `bats.txt`

---

## Claim 13: "a line counts only in the proxy's full shape (timestamp, `FAIL`, `sni=` hostname, `orig_dst=<dotted quad>:<port>:`), and the address compares as an exact string against that same name's pins: `203.0.113.70` against a pin of `203.0.113.7`, another name's pin, or `203.0.113.7x` never counts pinned (tested). Any other line holding `FAIL sni=` is counted as unclassified, in bold. The name in the log has passed the proxy's hostname check, so it cannot carry spaces to shift fields."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the shape test, exact address compare, the three look-alikes, the bold unclassified line, and the no-spaces property of logged names; does not establish that the NAME compare matches dnsmasq's (it is case-sensitive: a pin written `host-record=DL.Example.test,...` makes a lower-case FAIL at an unpinned address read `no-pin`, not `unpinned`, executed probe B).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/runtime-log.sh:75-80`: `ok = $1 ~ /^[0-9]{4}-...T..:..:..$/ && $2 == "FAIL" && $3 ~ /^sni=[a-z0-9][a-z0-9.-]*$/ && $4 ~ /^orig_dst=/` then `dst ~ /^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+:[0-9]+:$/` or `dst == "unknown:"`, else `bad++`; `:83`: `else if ((name SUBSEP ip) in pin) c = "pinned"`; `:90`: `if (bad) printf "**%d FAIL line(s) in no known shape were not classified**..."`. Test 3 asserts all three look-alikes and the bold line and passes. The proxy's `LABEL` regex (`cc-sni-proxy.py:58`) admits no space. Probe B (cwd `fc/probe`, exit 0, 2026-12-03T07:03:58Z) printed `- no-pin dl.example.test 198.51.100.9: 1` against pin `host-record=DL.Example.test,203.0.113.7`; `init-firewall.sh:134-135` `HOST_LABEL='[A-Za-z0-9]...'` admits upper case in pins, while the proxy lower-cases.

**Evidence:** `scripts/lib/runtime-log.sh:57-94`, `test/scripts/dev-cycle-runtime-log.bats:55-65`, `devcontainer-config/cc-sni-proxy.py:58`, `devcontainer-config/init-firewall.sh:134-135`, `bats.txt`, `probe.txt`

---

## Claim 14: "a missing, symlinked, non-regular or non-root file prints \"Not readable ... cannot tell\", and no `FAIL lines:` count at all (tested for both files)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:51`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the behaviour (both files go through the same `rt_read` and early return) and which cases the tests exercise; does not establish behaviour for the untested combinations beyond the shared code path.
**Legibility-target:** for-author

The behaviour holds for both files: `scripts/lib/runtime-log.sh:50-54` runs `rt_read` on each and `return 0` after `Not readable` before the awk. But "tested for both files" holds only for the missing case (`test/...bats:70-76`). The symlink and FIFO cases are tested on the log only (`:81-92`), and the non-owner case reaches only the pins file, which is read first (`:97`: `Not readable: /etc/dnsmasq.d/cc-allowlist.conf is owned by uid $(id -u), not 0.`); the FIFO sub-case (`:92`) does not assert the absence of `FAIL lines:`. Precise version: "tested for both files when missing; symlink and FIFO on the log, non-owner on the pins file".

**Evidence:** `scripts/lib/runtime-log.sh:50-56`, `test/scripts/dev-cycle-runtime-log.bats:67-98`, `bats.txt`

---

## Claim 15: "Residual: a FIFO swapped in after the `-f` check would block the open; only root can write those directories in the image."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:52`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the unguarded window between `:32` and `:33` and the directories' modes in this container; does not establish the modes in other builds of the image.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/runtime-log.sh:32-33`: `[[ -f "$base$1" ]] || ...` then `{ exec {fd}<"$base$1"; }` — a plain blocking open with no timeout. `stat` showed `/run/cc-sni-proxy root:root 755 directory` and `/etc/dnsmasq.d root:root 755 directory` (Claim 4).

**Evidence:** `scripts/lib/runtime-log.sh:30-33`, `live.txt`

---

## Claim 16: "FP-034 (fixed tmp path symlink TOCTOU) and FP-193 (an existence test followed a symlinked parent) ... FP-146, FP-167 (symlink hashed by target; tracked symlink to an absolute host path)"

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:57-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each ID exists with the described symptom; does not establish that the lib's fix fully answers FP-034 (see Claim 31).
**Legibility-target:** for-orchestrator-synthesis

`docs/failure-patterns.md:176`: `FP-034 ... symptom:fixed-tmp-path-symlink-toctou`; `:288`: `FP-146 ... symptom:symlink-hashed-by-target-only-rewritten-content-invisible`; `:309`: `FP-167 ... symptom:tracked-symlink-to-absolute-host-path-is-dangling`; `:335`: `FP-193 ... symptom:existence-test-followed-a-symlinked-parent-directory...`.

**Evidence:** `docs/failure-patterns.md:176`, `:288`, `:309`, `:335`

---

## Claim 17: "`bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`: 132 ok."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an unconfined bats run at aa43fe31 in this container; does not establish a confined run (Claim 19).
**Legibility-target:** for-orchestrator-synthesis

`timeout 900 bats test/scripts/dev-cycle.bats test/scripts/dev-cycle-runtime-log.bats test/scripts/dev-cycle-landings.bats`, cwd the worktree, exit 0, 2026-12-03T06:59:52Z: 132 `ok` lines, no `not ok`, last line `ok 132 rubric_lines warms the answers index once; ...`.

**Evidence:** `bats.txt`

---

## Claim 18: "shellcheck on the lib, `dev-cycle.sh` and the new bats file: clean. `scripts/hermeticity-lint --root .`: clean."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two tools at aa43fe31 in this container; does not establish shellcheck's version parity with any CI.
**Legibility-target:** for-orchestrator-synthesis

`timeout 120 shellcheck scripts/lib/runtime-log.sh scripts/dev-cycle.sh test/scripts/dev-cycle-runtime-log.bats` → exit 0, no output; `timeout 120 scripts/hermeticity-lint --root .` → `162 test file(s) checked, no unstubbed network spawns.`, exit 0; cwd the worktree, 2026-12-03T07:02:54Z.

**Evidence:** `lint.txt`

---

## Claim 19: "`scripts/confine-tests.sh --probe` exits 3: \"confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.\""

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:66`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this container; does not establish the result on a host with bwrap or user namespaces.
**Legibility-target:** for-orchestrator-synthesis

`timeout 60 scripts/confine-tests.sh --probe`, cwd the worktree, 2026-12-03T07:02:54Z: printed `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, `probe exit=3`.

**Evidence:** `lint.txt`

---

## Claim 20: "Live: the digest in this container prints, under decision 039, `FAIL lines: 0 of 58 lines.` with every class 0 (real files, root-owned)."

**Location:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers zero FAIL lines and every class zero from the real root-owned files; does not establish the exact 58 (the log grows; it held 59 lines at 07:03:51Z), and the live check called `rt_section` directly rather than the full digest (the digest path is covered by the bats cases).
**Legibility-target:** for-orchestrator-synthesis

`timeout 30 env -u DEV_CYCLE_RUNTIME_ROOT -u DEV_CYCLE_RUNTIME_UID bash -c 'source "$1"; rt_section' _ scripts/lib/runtime-log.sh` (read-only), cwd `fc/`, exit 0, 2026-12-03T07:03:51Z: `FAIL lines: 0 of 59 lines. unpinned (...): 0; pinned (...): 0; no-pin (...): 0; address-unknown: 0.` True as of the live log at that time.

**Evidence:** `live.txt`

---

## Claim 21: "A record whose trigger names /run/cc-sni-proxy/proxy.log (decision 039) is followed by \"Runtime evidence\": that log's FAIL lines by name and address, each unpinned, pinned, no-pin or address-unknown against /etc/dnsmasq.d/cc-allowlist.conf, or \"Not readable\" with the reason (lib/runtime-log.sh)."

**Location:** `scripts/dev-cycle.sh:94-97`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the outputs `rt_section` prints; does not establish the trigger-text grep under very large trigger sections (a `grep -q` early exit under `pipefail` could fail the pipeline if `trig` output exceeded the pipe buffer — not exercised).
**Legibility-target:** for-author

The four classes and "Not readable" match `scripts/lib/runtime-log.sh:52` and `:81-88`. The header omits two outputs the code has: the bold unclassified count (`:90`: `**%d FAIL line(s) in no known shape were not classified**`) and the caller's own third outcome when the lib is missing or does not parse (`scripts/dev-cycle.sh:337`: `**Runtime evidence was NOT read** — ...`). Precise version: add "lines in no known shape counted as unclassified, or 'Runtime evidence was NOT read' if the lib is missing or does not parse".

**Evidence:** `scripts/dev-cycle.sh:93-97`, `:333-342`; `scripts/lib/runtime-log.sh:42-95`

---

## Claim 22: "A trigger naming the proxy log gets lib/runtime-log.sh's evidence (fixed paths, read-only)."

**Location:** `scripts/dev-cycle.sh:333`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the gate, the fixed paths and that the lib writes nothing; does not establish the lib-missing branch (Claim 11).
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:334` (quoted in Claim 6) gates the call; paths are constants (`runtime-log.sh:17-18`); the lib's only redirections are `exec {fd}<"$base$1"` (read), `2>/dev/null`, and awk's `print ... | "sort | head -n 30"` to stdout (`:33`, `:91`).

**Evidence:** `scripts/dev-cycle.sh:333-342`, `scripts/lib/runtime-log.sh:17-18`, `:33`, `:91`

---

## Claim 23: "Sourced by dev-cycle.sh, which calls rt_section after a decision record whose `## Revisit triggers` text names RT_LOG: repo text decides only whether this runs, never what it reads."

**Location:** `scripts/lib/runtime-log.sh:4-7`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the only caller and the gate on trigger text; does not establish that the caller tests `RT_LOG` itself — it greps its own literal copy (`dev-cycle.sh:334`) before sourcing, so the two strings must be kept equal by hand.
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:334` greps `trig < "$f"` (the `## Revisit triggers` section, `:296`) for the literal `/run/cc-sni-proxy/proxy.log`, equal to `RT_LOG` at `runtime-log.sh:17`. `rg rt_section` finds no other caller (paraphrased — no quote available because the claim covers absence of other callers: the only hits are the definition and `dev-cycle.sh:340`).

**Evidence:** `scripts/dev-cycle.sh:296`, `:333-342`; `scripts/lib/runtime-log.sh:17`, `:42`

---

## Claim 24: "the SNI proxy's log and the resolver's pins, both written by root in the image."

**Location:** `scripts/lib/runtime-log.sh:7-8`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers who creates and who writes each file; does not establish ownership of a pre-existing log (O_TRUNC keeps the existing owner).
**Legibility-target:** for-author

The pins file is written by the root firewall script (Claim 3). The log is created and opened by root (`cc-sni-proxy.py:260`: `os.open(args.log, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)`), but its lines are written by the daemon after `os.setuid(pw.pw_uid)` (`:303`) to `ccproxy`, through the root-opened fd (`:288-289` `os.dup2(log_fd, 1)`). Precise version: "both root-owned: the pins written by root, the log created by root and written by the proxy's ccproxy uid through a root-opened fd".

**Evidence:** `devcontainer-config/cc-sni-proxy.py:252-311`, `devcontainer-config/init-firewall.sh:995-996`

---

## Claim 25: "Each is read only when no component of its path is a symlink and the opened file is a regular file owned by root; otherwise it reads \"not readable\" with the reason, never a zero."

**Location:** `scripts/lib/runtime-log.sh:8-11`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers components from `/` down (production) or below the test root, the fd's regular-file and owner checks, and that a refusal prints no count; does not establish detection of a component swapped to a symlink after the walk (Claim 31).
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/runtime-log.sh:25-29`: walks every component with `[[ ! -L "$base$p" ]] || { RT_WHY="reached through a symlink ($p)"; return 1; }`; `:34-36`: `[[ ! -f "/dev/fd/$fd" ]]` → `not a regular file`, `stat -L -c %u -- "/dev/fd/$fd"`, `[[ "$u" != "$2" ]]` → `owned by uid $u, not $2`; `:51-53`: on failure `echo "Not readable: $p is $RT_WHY. ..."` then `return 0` before the awk. Tests 4 and 5 pass (`bats.txt`).

**Evidence:** `scripts/lib/runtime-log.sh:22-56`, `test/scripts/dev-cycle-runtime-log.bats:67-98`, `bats.txt`

---

## Claim 26: "Only FAIL lines in the proxy's own shape are counted, by name and address; any other line holding \"FAIL sni=\" is counted as unclassified."

**Location:** `scripts/lib/runtime-log.sh:11-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the classification split; does not establish the name-case residue named in Claim 13.
**Legibility-target:** for-orchestrator-synthesis

Quoted in Claim 13 (`runtime-log.sh:72-80`, `:90`); test 3 passes.

**Evidence:** `scripts/lib/runtime-log.sh:71-94`, `bats.txt`

---

## Claim 27: "DEV_CYCLE_RUNTIME_ROOT exists only so tests can put both paths under a temp dir, and DEV_CYCLE_RUNTIME_UID (honoured only with it) the owner they need"

**Location:** `scripts/lib/runtime-log.sh:13-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that UID alone has no effect on the owner check; does not establish anything about the purpose claim beyond the test file using it.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/runtime-log.sh:43`, `:46-47`: `local own=0 ...` / `own="${DEV_CYCLE_RUNTIME_UID:-0}"` only inside `if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]`. Probe A (`env -u DEV_CYCLE_RUNTIME_ROOT DEV_CYCLE_RUNTIME_UID=1000 ... rt_section`, cwd `fc/probe`, exit 0, 2026-12-03T07:03:58Z) read the root-owned real files successfully, so the owner stayed 0.

**Evidence:** `scripts/lib/runtime-log.sh:42-49`, `probe.txt`

---

## Claim 28: "when either is set the section says so in bold."

**Location:** `scripts/lib/runtime-log.sh:15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the UID-only case; does not establish anything beyond the bold line's presence.
**Legibility-target:** for-author

The bold line prints only under `if [[ -n "${DEV_CYCLE_RUNTIME_ROOT-}" ]]` (`runtime-log.sh:46-48`). Probe A (UID set, ROOT unset) printed no `**Test override**` line (`probe.txt`). Not Incorrect because UID alone changes nothing (Claim 27), so the digest still announces every override in effect. Precise version: "when DEV_CYCLE_RUNTIME_ROOT is set the section says so in bold (DEV_CYCLE_RUNTIME_UID alone is ignored)".

**Evidence:** `scripts/lib/runtime-log.sh:46-49`, `probe.txt`

---

## Claim 29: "Read-only."

**Location:** `scripts/lib/runtime-log.sh:15`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the lib's file operations; does not establish the caller's own writes (dev-cycle.sh's temp files, its header line 105).
**Legibility-target:** for-orchestrator-synthesis

Its only file operations are the read open `exec {fd}<"$base$1"` (`:33`), `stat` (`:35`), `cat <&"$fd"` (`:37`), and the close `exec {fd}<&-` (`:38`); awk's output goes to stdout via `sort | head` (`:91`).

**Evidence:** `scripts/lib/runtime-log.sh:22-95`

---

## Claim 30: "rt_read PATH OWNER: set RT_TEXT to the file's text, or RT_WHY and return 1."

**Location:** `scripts/lib/runtime-log.sh:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every return path of `rt_read`; does not establish that RT_TEXT keeps trailing newlines (`$(cat ...)` strips them, harmless here).
**Legibility-target:** for-orchestrator-synthesis

Each failure sets `RT_WHY` and returns 1 (`:28`, `:30`, `:32`, `:33`); the fd branch sets `RT_WHY` or `RT_TEXT="$(cat <&"$fd")"` (`:34-37`), and `[[ -z "$RT_WHY" ]]` (`:39`) is the return status.

**Evidence:** `scripts/lib/runtime-log.sh:22-40`

---

## Claim 31: "The fd is checked after the open, so a swap after the path checks is seen."

**Location:** `scripts/lib/runtime-log.sh:21`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the fd recheck detects; does not establish exploitability (the directories are root-owned 0755, Claim 4).
**Legibility-target:** for-author

The fd is checked for regular file and owner (`:34-36`, quoted in Claim 25), so a swap to a FIFO, device or non-root file after the walk is seen. A swap of a component to a symlink pointing at another root-owned regular file passes both checks: no component is re-walked after `exec {fd}<"$base$1"` (`:33`), and the fd carries no path identity check (paraphrased — no quote available because the claim covers absence of code: `rt_read` has no post-open path or inode compare). Precise version: "a swap to a non-regular or non-root file after the path checks is seen". The research doc says the same at `:37` ("so a swap after the path checks is seen (FP-193 below)") and `:57` ("the opened fd is re-checked after the open") and carries the same qualifier gap.

**Evidence:** `scripts/lib/runtime-log.sh:25-39`, `docs/working/research-2026-12-02-runtime-log-trigger-route.md:37`, `:57`

---

## Claim 32: "Checked before the open too: opening a FIFO would block the digest."

**Location:** `scripts/lib/runtime-log.sh:31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a FIFO present before the walk; does not establish the post-check swap window (Claim 15).
**Legibility-target:** for-orchestrator-synthesis

`:32`: `[[ -f "$base$1" ]] || { RT_WHY="not a regular file"; return 1; }` precedes the open at `:33`. Test 5's FIFO sub-case finishes under `timeout 60` with `Not readable: /run/cc-sni-proxy/proxy.log is not a regular file.` (passes in `bats.txt`).

**Evidence:** `scripts/lib/runtime-log.sh:30-33`, `test/scripts/dev-cycle-runtime-log.bats:90-92`, `bats.txt`

---

## Claim 33: "(`scripts/lib/runtime-log.sh`; those two fixed root-owned files are the only reads outside the repo, and the cycle opens neither itself)"

**Location:** `skills/dev-cycle/SKILL.md:618-622`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers data reads by the runtime-evidence route and that the cycle's own reader (`--check-path`) refuses both paths; does not establish that the digest as a whole touches nothing outside the repo (an installed copy runs its own scripts and libs from `~/.claude/scripts`, and `dev-cycle.sh:419` falls back to `$HOME/.claude/scripts/questions.sh`).
**Legibility-target:** for-orchestrator-synthesis

The route reads only `RT_PINS` and `RT_LOG` (Claim 6); `--check-path` admits only tracked files or ignored ones under `docs/working/` (Claim 1). `scripts/dev-cycle.sh:419`: `[[ -f "$QS" ]] || QS="$HOME/.claude/scripts/questions.sh"` is code the digest runs, not data it reads for the cycle.

**Evidence:** `skills/dev-cycle/SKILL.md:618-622`, `scripts/lib/runtime-log.sh:17-18`, `scripts/dev-cycle.sh:22-25`, `:419`

---

## Claim 34: "`unpinned` above zero fires the trigger; `pinned` is residual 1 (a dead pin), not the trigger; `no-pin` and unclassified lines are the cycle's to weigh."

**Location:** `skills/dev-cycle/SKILL.md:622-624`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the mapping of classes to decision 039's wording; does not establish that `no-pin` holds only zone or unpinned names (an exact name pinned with upper case reads `no-pin`, Claim 13's residue).
**Legibility-target:** for-orchestrator-synthesis

Decision 039 (`docs/decisions/039-pin-resolver-to-phase-a.md`, `## Revisit triggers`): "shows `FAIL sni=<exact name>` for an address that is NOT among that name's `host-record` lines ... A FAIL for a pinned address is residual 1 (a dead pin), not this trigger." The lib's classes (`runtime-log.sh:81-84`, quoted in Claim 13) produce exactly these meanings.

**Evidence:** `skills/dev-cycle/SKILL.md:618-626`, `docs/decisions/039-pin-resolver-to-phase-a.md`, `scripts/lib/runtime-log.sh:81-88`

---

## Claim 35: "**Not readable** (a missing file, a symlink, a file that is not regular or not root's) means \"cannot tell\", never zero FAIL lines."

**Location:** `skills/dev-cycle/SKILL.md:624-625`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed reasons and the no-count rule; the code has three more reasons (`cannot be opened`, `its owner cannot be read`, `read failed`) with the same outcome, so the list is illustrative.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/runtime-log.sh:52`: `echo "Not readable: $p is $RT_WHY. Decide this trigger \"cannot tell\": an unread file is not zero FAIL lines."` then `return 0`; tests 4-5 assert `!= *"FAIL lines:"*` after refusals.

**Evidence:** `scripts/lib/runtime-log.sh:28-37`, `:50-54`, `bats.txt`

---

## Claim 36: "The log restarts empty each time the firewall starts, so zero covers only the time since then."

**Location:** `skills/dev-cycle/SKILL.md:625-626`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers a firewall run that reaches the proxy start; does not establish the log's state after a run that aborts before `init-firewall.sh:1286` (it then keeps the prior contents).
**Legibility-target:** for-orchestrator-synthesis

`cc-sni-proxy.py:260` opens with `O_TRUNC` in `daemonize`, and `init-firewall.sh:1286-1287` runs `"$SNI_PROXY_BIN" --daemon ... --log "$SNI_LOG"` on each run (both quoted in Claim 2).

**Evidence:** `devcontainer-config/cc-sni-proxy.py:252-260`, `devcontainer-config/init-firewall.sh:1283-1290`

---

## Claim 37: "Every case points both fixed paths under a temp dir with DEV_CYCLE_RUNTIME_ROOT: none reads the real /run or /etc."

**Location:** `test/scripts/dev-cycle-runtime-log.bats:4-5`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every test in the file; does not establish anything about other suites.
**Legibility-target:** for-orchestrator-synthesis

`setup()` exports it for every case: `:19-21` `RT="$BATS_TEST_TMPDIR/rt"` / `export DEV_CYCLE_RUNTIME_ROOT="$RT" DEV_CYCLE_RUNTIME_UID`; no case unsets the root (test 5 unsets only the UID, `:95`).

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:9-34`, `:95`

---

## Claim 38: Test names vs assertions (six `@test` names, e.g. "a symlinked log, a symlinked directory above it, a FIFO or a file not owned by the owner is refused")

**Location:** `test/scripts/dev-cycle-runtime-log.bats:39-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each name's promise is asserted; does not establish more than the names promise (e.g., the FIFO sub-case asserts the refusal message but not the absence of `FAIL lines:`; the non-owner file is the pins file, not the log).
**Legibility-target:** for-orchestrator-synthesis

Each test asserts its named outcome: unpinned 1 (`:44-45`), pinned 1 / unpinned 0 (`:51-52`), pinned 0 for the three look-alikes plus the bold unclassified line (`:62-64`), `FAIL lines: 0 of 0 lines.` then `is missing.` for each file (`:69-76`), the symlink, parent symlink, FIFO and owner messages (`:84-97`), and no `Runtime evidence` plus the two constant lines (`:103-105`). All six pass in `bats.txt`.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:39-106`, `bats.txt`

---

## Claim 39: Commit messages 4cb6e0e1 and d4ffb3ff ("Both paths are fixed in the lib; each is refused through a symlink, when not regular, or not root-owned, and then reads \"Not readable\", never zero." / "Hermetic cases: an unpinned FAIL is reported, a pinned one is residual 1, look-alikes never count pinned, a missing file reads not readable, and a symlink, FIFO or non-owner file is refused. Paths go under a temp dir." / "test-only override DEV_CYCLE_RUNTIME_ROOT/_UID mirrors DEV_CYCLE_TODAY")

**Location:** `commit:4cb6e0e1`, `commit:d4ffb3ff`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commits' summaries against the code and tests; the detail-level gaps are in Claims 14 and 28.
**Legibility-target:** for-orchestrator-synthesis

Same evidence as Claims 25, 37 and 38; `DEV_CYCLE_TODAY` is the analogous test-only variable (`scripts/dev-cycle.sh:158`, Claim 5).

**Evidence:** `scripts/lib/runtime-log.sh:22-56`, `test/scripts/dev-cycle-runtime-log.bats:1-106`, `scripts/dev-cycle.sh:158-159`, `bats.txt`

---

## Claim 40: "divergent design Path A, digest subsection; pre-mortem of bypass families."

**Location:** `commit:aa43fe31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the presence of those sections in the research doc; does not judge their content beyond Claims 12-15.
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-02-runtime-log-trigger-route.md:23` `## Divergent design: the route's shape`, `:35` `Path A: [1] dominates.`, `:47` `## Pre-mortem: bypass families`.

**Evidence:** `docs/working/research-2026-12-02-runtime-log-trigger-route.md:23-52`

---

## Claims Requiring Attention

### Incorrect
- **Claim 10a** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:39`): the lib is 95 lines at every branch commit, not 98.

### Stale
- none

### Mostly Accurate
- **Claim 14** (`docs/working/research-2026-12-02-runtime-log-trigger-route.md:51`): "tested for both files" holds only for the missing case; symlink and FIFO are tested on the log, non-owner on the pins file.
- **Claim 21** (`scripts/dev-cycle.sh:94-97`): the header omits the bold unclassified count and the "Runtime evidence was NOT read" outcome.
- **Claim 24** (`scripts/lib/runtime-log.sh:7-8`): the log is created by root but written by the ccproxy uid through a root-opened fd.
- **Claim 28** (`scripts/lib/runtime-log.sh:15`): the bold line prints only when DEV_CYCLE_RUNTIME_ROOT is set; UID alone prints nothing (and does nothing).
- **Claim 31** (`scripts/lib/runtime-log.sh:21`; same wording at research doc `:37`, `:57`): the fd recheck catches a swap to a non-regular or non-root file, not a component swapped to a symlink to another root-owned regular file.

### Unverifiable
- none

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved to docs/reviews/code-fact-check-report.md in that worktree, with first lines `Commit: aa43fe31` and `**Commit:** aa43fe31` and `**Replication:** k=1 (loop pass, decision 031)` in the header, every claim tagged with a Legibility-target, and a Goal-Alignment Note at the end. Do not commit it; return your summary in your final message.
- Answered: yes — all seven claim groups in the brief checked; 41 claims, 1 Incorrect, 5 Mostly accurate.
- Out of scope: whether the name-case mismatch (Claim 13 residue: an upper-case `host-record` name makes an unpinned FAIL read `no-pin`) and the `grep -q` + `pipefail` early-exit edge (Claim 21 scope) need code changes is a correctness question for the code-review critics, not a comment-accuracy one.
- Escalate: (1) `scripts/lib/runtime-log.sh:65-67`/`:82` compares names case-sensitively while init-firewall's HOST_RE admits upper case and the proxy lower-cases — executed probe B shows a would-be trigger reading `no-pin`; route to the correctness/security critic. (2) `scripts/dev-cycle.sh:334` greps a literal copy of `RT_LOG`; the two must stay equal by hand (orchestrator).
- Decisions I made: overwrote the tracked `docs/reviews/code-fact-check-report.md` (from commit 81056794, another branch's run), as the brief names that path; graded Claim 28 Mostly accurate rather than Incorrect because UID-only is inert, so no override in effect goes unannounced; graded Claim 20 Verified on the zero counts though the line total (58) has since grown to 59.
