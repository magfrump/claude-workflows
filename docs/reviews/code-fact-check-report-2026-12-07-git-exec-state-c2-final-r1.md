# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2`, branch `feat/git-exec-state-c2`)
**Commit:** c0c5e0af
**Replication:** k=3, run r1
**Scope:** branch diff `git diff e9e38cce..HEAD` (HEAD c0c5e0af): code, tests, skill and docs outside `docs/reviews/`, plus the messages of commits a7bc088a, a0585514 and c0c5e0af. The enclosing `devcontainer-config/cc-exit-scan.sh` functions (`git_exec_snapshot`, `_snap_config`, `_snap_file`, `_snap_opt`, `_snap_hooks`, `_snap_remote`, `_snap_gitdir`, `_snap_entry_hooks`, `_snap_cfg_hooks`, `scan_diff`, `scan_vis`) and `scripts/lib/dev-cycle-read.sh` (`git_harden`, `check_answer`, `OPTION_AWK`) were read as context.
**Checked:** 2026-12-07
**Total claims checked:** 23
**Summary:** 15 verified, 6 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` was read (10 entries). No claim here matches one, and no new fabrication was found, so the log is unchanged.

Execution provenance: every executed command ran with cwd `/workspace/.worktrees/wt-2026-12-07-git-exec-state-c2` or the scratch dir `/tmp/tmp.vyuElcJHiL/2026-12-07-git-exec-state-c2/fr1/` (called `$S` below), between 2026-12-08T01:26:44Z and 01:28:41Z UTC (the container clock; 2026-12-07 local). The captured output is in `$S`:
- E1: `timeout 600 bats test/scripts/git-exec-state.bats` → exit 0, 8/8 ok (`$S/bats-ges.txt`).
- E2: `timeout 600 bats -f 'install.sh assembles the payload when every source is present|install.sh stages committed content only' test/cc-isolated-functions.bats` → exit 0, 2/2 ok (`$S/bats-install.txt`).
- E3: `timeout 600 bats -f "image-lag paths are GATE_CODE|Keep its shape|SKILL.md step 0" test/scripts/build-loop-orchestrator.bats` → exit 0, 3/3 ok (`$S/bats-orch.txt`).
- E4: `timeout 600 bats test/scripts/dev-cycle.bats -f section` → exit 0, 21/21 ok (`$S/bats-dc.txt`).
- E5: `TMPDIR=$S timeout 300 $S/probe1.sh $S` (cwd `$S`) → exit 0 (`$S/probe1.sh`, output `$S/probe1-out.txt`). It has four parts. A: baseline mode against an image copy whose scan has `_snap_bytes` renamed. B/B2: an existing repo at a path that an insteadOf rule with a relative base makes from a URL holding userinfo, with the digest and then the baseline file grepped. C: an answer of `[2]`. D: an unreadable hooks dir under a path part holding an `@`.
- E6: `TMPDIR=$S timeout 300 $S/probe2.sh $S` (cwd `$S`) → exit 0 (`$S/probe2.sh`, output `$S/probe2-out.txt`). It sets a global relative `core.hooksPath = h`, sets main's absolute `core.hooksPath` to `.worktrees/in/h`, accepts the baseline, then plants a hook there.
After the runs, `ps` showed no probe or `dev-cycle.sh` process left, and `$S` held only the probes' own `p1.*`/`p2.*` dirs, with no stray `tmp.*` dir.

---

## Claim 1: "scripts/lib/git-exec-state.sh sources the exit scan from ../../devcontainer-config/, as in the repo."

**Location:** `devcontainer-config/install.sh:510`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers two things: the staged layout (`claude-home/devcontainer-config/cc-exit-scan.sh` and `cc-gitdir.sh`, holding committed content) and the lib's lookup path. It does not establish the released image's owner or modes, which only the research doc's host `stat` step can show.

The staging lines are `mkdir "$stage/claude-home/devcontainer-config" || exit 1` and `extract_commit "$STAGED_COMMIT" "$stage/claude-home/devcontainer-config" devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh` (`devcontainer-config/install.sh:511-512`). `extract_commit` moves each item by basename: `mv "$dir/.extract/$item" "$dir/$(basename "$item")"` (`devcontainer-config/install.sh:296`). So the files land at `claude-home/devcontainer-config/<name>`. The lib finds the scan two levels up by physical path: `GES_SCAN="$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." ... && pwd -P)" && GES_SCAN="$GES_SCAN/devcontainer-config/cc-exit-scan.sh"` (`scripts/lib/git-exec-state.sh:11`). In E2, both staging tests passed. One of them asserts that the staged content is `stub cc-exit-scan.sh` and `stub cc-gitdir.sh`, and the other that an uncommitted edit to the scan is not staged.

**Evidence:** `devcontainer-config/install.sh:268-298`, `devcontainer-config/install.sh:509-513`, `scripts/lib/git-exec-state.sh:11`, `test/cc-isolated-functions.bats:902`, `test/cc-isolated-functions.bats:910-921`, `$S/bats-install.txt`

---

## Claim 2: "File paths stay readable … except a path part holding an `@` … so that part is hashed, and a NOT checked reason has such parts replaced by `(hidden)`."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:46`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** This covers F-record paths in the digest output and the reason line. It does not establish that every path in a record is hashed: a C record's config-file field keeps its `@` part in the baseline file, and a reason's `@` part that contains a space is only partly hidden.

The hashing applies to F records only: `$f[2] =~ s{[^/]*\@[^/]*}{hn($&)}ge;` sits inside `if ($f[0] eq "F" && @f == 4) { ... }` (`scripts/lib/git-exec-state.sh:60-63`). The C branch rewrites only `$f[2]`, which holds the key and value, and leaves `$f[1]` alone: `elsif ($f[0] eq "C" && @f == 3) { my ($k, $v) = split / /, $f[2], 2; ... $f[2] = "$k " . hn($v); }` (`scripts/lib/git-exec-state.sh:64-66`). The scan writes a C record's second field as the config file's path: `_snap+="C"$'\t'"$(printf '%q' "$f")"$'\t'...` (`devcontainer-config/cc-exit-scan.sh:495`). In E5 B, the digest showed `x/#62ac05a3e5b0a50f/r` and no `SECRET9`. In E5 B2, the written baseline `.git/cw-git-exec-state` held `C	…/repo/x/u:SECRET9@h/r/.git/config	core.bare #…` and three more lines like it. The digest never shows the field, because `scan_diff` prints a C entry's `p[3]` only (`devcontainer-config/cc-exit-scan.sh:1090-1091`). The reason line is filtered by `sed -E 's#[^/ ]*@[^/ ]*#(hidden)#g'` (`scripts/lib/git-exec-state.sh:76`). In E5 D it printed `…/repo/e/(hidden)/.git/hooks`. A part like `u:p w@h` would keep `u:p` (paraphrased — no quote available because this follows from the regex excluding a space and was not run). The precise version: "path parts with an `@` in F records are hashed; a C record's config path is not, and it reaches the baseline file, though not the output."

**Evidence:** `scripts/lib/git-exec-state.sh:60-66`, `scripts/lib/git-exec-state.sh:76`, `devcontainer-config/cc-exit-scan.sh:495`, `devcontainer-config/cc-exit-scan.sh:1076-1096`, `$S/probe1-out.txt` (parts B, B2, D)

---

## Claim 3a: "the hooks under its working tree's relative `core.hooksPath` (`<worktree>/<value>`, for each relative value in a C record), go too"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:51`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the drop rule as the doc words it: any C record's relative value, from any config. It does not establish that the value is one that applies in that worktree (see Claim 3b).

`@rel` collects every C record whose key is `core.hookspath` and whose value does not start with `/` or `~`, with `./` stripped: `grep { $_->[0] eq "C" && @$_ == 3 && $_->[2] =~ m{\Acore\.hookspath [^/~]} } @r` (`scripts/lib/git-exec-state.sh:43`). A hooksdir or hook record is dropped only when it lies under `<standard worktree>/<rel>/`: `next if $f[1] =~ /\A(hooksdir|hook)\z/ && grep { my $w = $_; grep { index("$f[2]/", "$w$_/") == 0 } @rel } @wt;` (`scripts/lib/git-exec-state.sh:61`). `@wt` gets an entry only for a candidate that passes the layout test (`scripts/lib/git-exec-state.sh:55-58`). In E1, test 3 (the `./.githooks/` value with new worktrees reads unchanged) and test 2's cases 76 and 77 passed.

**Evidence:** `scripts/lib/git-exec-state.sh:43-61`, `test/scripts/git-exec-state.bats:76-77`, `test/scripts/git-exec-state.bats:86-96`, `$S/bats-ges.txt`

---

## Claim 3b: "Pass 1 found the first rule … also hid hooks main's config runs from there (an absolute hooksPath into a loop worktree, a bare remote in one); both are now changes (tested)."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:51`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** This covers the two tested cases, where no relative `core.hooksPath` appears in any recorded config. It does not hold when some recorded config has a relative `core.hooksPath` naming the same subpath: the hook main runs is then dropped.

Test 2's cases `in/h/pre-commit` (absolute hooksPath) and `in/u.git/hooks` (bare remote) pass (E1). In E6, the global `~/.gitconfig` had `core.hooksPath = h`, which `ges_global` records as a C record, and main's local config had an absolute `core.hooksPath` of `$PWD/.worktrees/in/h`. Git in the main checkout runs that local value. After the baseline, a planted `.worktrees/in/h/pre-commit` printed `unchanged: every record outside the data-only keys matches the baseline.` In the control, with the global entry removed, the same hook showed as `+ hook …/.worktrees/in/h/pre-commit`. The cause is the rule in Claim 3a: line 61 matches against the relative values from every config, not just the one that applies in the worktree. The precise version: "both are now changes unless a relative core.hooksPath in any recorded config names the same subpath."

**Evidence:** `scripts/lib/git-exec-state.sh:43`, `scripts/lib/git-exec-state.sh:61`, `scripts/lib/git-exec-state.sh:21-31`, `test/scripts/git-exec-state.bats:76-77`, `$S/probe2-out.txt`

---

## Claim 4: "a renamed one kills `ges_run`'s subshell under `set -u`, and `ges_run` turns any non-zero exit into a NOT checked line (in baseline mode, `refuse baseline: the state was NOT checked: ...`), tested with a renamed local. Every temp dir lands under `ges_run`'s, so a death leaves none."

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:52`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers a `set -u` death in either mode, the exit code 0, and temp dirs. It does not establish two things: what happens to the lines section mode printed before a death (they stay, and the NOT checked line follows them), and the baseline's own temp file `$b.XXXXXX` in the common git dir, which is a file outside `ges_run`'s dir, removed on a failed write.

The code is `( export TMPDIR="$d"; "$1" "$2" "$d" ) || rc=$?; rm -rf -- "$d"` and then `[[ "$rc" -eq 0 ]] || echo "$w the check stopped before it finished (exit $rc)"`, with `w="refuse baseline: the state was NOT checked:"` for `ges_baseline` (`scripts/lib/git-exec-state.sh:157-159`). The only `mktemp -d` calls reached are `ges_global`'s and `git_exec_snapshot`'s bare `mktemp -d` (`scripts/lib/git-exec-state.sh:25`, `devcontainer-config/cc-exit-scan.sh:986`), which honour `TMPDIR`. Section mode passed in E1 (test 6, `NOT checked** — the check stopped before it finished`). Baseline mode in E5 A printed `refuse baseline: the state was NOT checked: the check stopped before it finished (exit 1)` and `exit=0`. Afterwards `$S`, which was the probe's `TMPDIR`, held no stray temp dir.

**Evidence:** `scripts/lib/git-exec-state.sh:21-32`, `scripts/lib/git-exec-state.sh:152-159`, `devcontainer-config/cc-exit-scan.sh:986`, `test/scripts/git-exec-state.bats:151-153`, `$S/bats-ges.txt`, `$S/probe1-out.txt` (part A)

---

## Claim 5: Residuals: "an answer in prose is accepted … while `[2]`/`drop` refuses"; "a removed `branch.*` entry counts as data"; "the scan has no time limit"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the answer mapping, the branch.* split rule, and the absence of any timeout in `ges_run` and the scan. It does not establish how `[3]`/`done` should be treated: it is accepted like `keep`, and the doc does not mention it.

The case statement accepts `"keep $1"|"done $1"|"unrecognized $1"` and refuses `"drop $1"` (`scripts/lib/git-exec-state.sh:136-137`). `[2]` maps to drop (`scripts/lib/dev-cycle-read.sh:1172`: `if (substr(s, 1, 3) == "[2]") return "drop"`). In E5 C, an answer of `[2]` printed `refuse baseline: Q-001 is answered drop, which does not accept the state`. In E1, the answer `seen` was accepted. A removed `branch.` entry goes to `bd`: `($1 == "C" && $3 ~ /^branch\./ && !($0 in c))` (`scripts/lib/git-exec-state.sh:90`). Neither `ges_run` nor `ges_snapshot` wraps the scan in `timeout` (paraphrased — no quote available because the claim is an absence; `scripts/lib/git-exec-state.sh` contains no `timeout`).

**Evidence:** `scripts/lib/git-exec-state.sh:85-91`, `scripts/lib/git-exec-state.sh:133-140`, `scripts/lib/dev-cycle-read.sh:1155-1185`, `$S/probe1-out.txt` (part C)

---

## Claim 6: "the full digest took 6 to 14 s on this checkout (warm cache, three measurements; the snapshot alone took 42 s cold, once, unreproduced) … about 85% of the walk is `external/`"

**Location:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** This covers nothing beyond noting the claim. It does not establish the timings or the 85% share.

These are measured figures for the main checkout. I did not repeat them, to avoid walking the shared `/workspace` tree (paraphrased — no quote available because no measurement was run). To verify, time `scripts/dev-cycle.sh` on a warm and a cold cache, and count the files under `external/` against the whole walk.

**Evidence:** `docs/working/research-2026-12-07-git-exec-state-c2.md:76`

---

## Claim 7: "--git-exec-baseline … One line, exit 0: "baseline written: HASH", "changed again: ..." or "refuse baseline: WHY"."

**Location:** `scripts/dev-cycle.sh:91-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the three outcomes and the death path, all exit 0. It does not establish behaviour when stdout is closed (an `echo` failure would add a second line), or the exit 1 for a missing default branch, which the help states separately.

The mode is `ges_ok || { echo "refuse baseline: …"; exit 0; }` followed by `ges_run ges_baseline "${CHECK_ARGS[0]}"; exit` (`scripts/dev-cycle.sh:237-238`). Every branch of `ges_baseline` ends with one `echo` and a `return` (`scripts/lib/git-exec-state.sh:133-155`). In E5, the runs printed `refuse baseline: …` (A, C) and `baseline written: …` (B2), each with `exit=0`. E1 test 5 covers `changed again:`.

**Evidence:** `scripts/dev-cycle.sh:145-146`, `scripts/dev-cycle.sh:233-239`, `scripts/lib/git-exec-state.sh:132-159`, `$S/probe1-out.txt`, `$S/bats-ges.txt`

---

## Claim 8: GATE_CODE gains `^devcontainer-config/cc-(exit-scan|gitdir)\.sh$`; its copies in SKILL.md (PATHS line, "all eleven checks … PATHS' eight"), build-loop.sh's header and the tests follow

**Location:** `scripts/lib/dev-cycle-read.sh:1059-1064`
**Type:** Configuration / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the regex, the SKILL.md PATHS line and the release-paste count, and the build-loop.sh header text. It does not establish how the release paste behaves on the host.

The regex is `GATE_CODE='^scripts/(build-loop|d6|dev-cycle|questions)\.sh$|^scripts/lib/|^skills/dev-cycle/|^devcontainer-config/cc-(exit-scan|gitdir)\.sh$'` (`scripts/lib/dev-cycle-read.sh:1064`). The SKILL.md PATHS line lists eight paths (`skills/dev-cycle/SKILL.md:301`). The paste's `case "$n" in 11)` is 1 (`cd`) + 1 (tip) + 8 + 1 (installer). In E3, the pin tests passed. The comment's reason, "cc-gitdir.sh because the digest's section 7c sources them", holds: the scan does `source "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/cc-gitdir.sh"` (`devcontainer-config/cc-exit-scan.sh:12`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1059-1064`, `skills/dev-cycle/SKILL.md:301`, `skills/dev-cycle/SKILL.md:321-327`, `scripts/build-loop.sh:556-557`, `$S/bats-orch.txt`

---

## Claim 9: "standard worktrees dropped, values and path parts with an @ hashed (GES_PERL: a URL can hold a token) … a failed read, or a death in the scan, is "NOT checked — WHY" (H2)"

**Location:** `scripts/lib/git-exec-state.sh:5-7`
**Type:** Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** This covers C values, W records, link targets, F-path `@` parts, and the two NOT checked paths. It does not establish that every path is hashed: C records' config-file field is not (see Claim 2).

C values are hashed (`$f[2] = "$k " . hn($v)`, `scripts/lib/git-exec-state.sh:66`). W records are hashed (`:67`), link targets are hashed (`:62`), and F `@` parts are hashed (`:63`). C records' `$f[1]` passes through unchanged, and in E5 B2 it put `u:SECRET9@h` into the baseline file. The H2 half is verified by Claim 4 (a death) and by E1 test 6 (failed reads: `could not read config`, `cannot enter`, `cannot list everything`). The precise version: "values, W records, link targets and F-record path parts with an @ hashed."

**Evidence:** `scripts/lib/git-exec-state.sh:59-69`, `scripts/lib/git-exec-state.sh:97`, `$S/probe1-out.txt` (part B2), `$S/bats-ges.txt`

---

## Claim 10: "Caller: dev-cycle.sh after git_harden; uses check_answer, main_entry, FENCE_AWK, rawfile and MAIN_SHA (dev-cycle-read.sh)."

**Location:** `scripts/lib/git-exec-state.sh:8`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the call order and the existence of the named symbols. It does not establish that the list of uses is exhaustive: the lib also uses the scan's functions, as its header says separately.

`git_harden` runs at `scripts/dev-cycle.sh:157`, and `GES_LIB` is sourced from `:233` onward. The symbols are defined in `scripts/lib/dev-cycle-read.sh`: `rawfile() {` (`:162`), `FENCE_AWK='` (`:288`), `MAIN_SHA=""` (`:376`), `main_entry() {` (`:393`), and `check_answer() {` (`:1406`).

**Evidence:** `scripts/dev-cycle.sh:157`, `scripts/dev-cycle.sh:233-236`, `scripts/lib/dev-cycle-read.sh:162`, `scripts/lib/dev-cycle-read.sh:288`, `scripts/lib/dev-cycle-read.sh:376-393`, `scripts/lib/dev-cycle-read.sh:1406`

---

## Claim 11: "ges_global WS: ~/.gitconfig, XDG git/config and git/attributes (hardened git reads none) via the scan's _snap_config, under the locals it reads (a renamed one dies: ges_run)."

**Location:** `scripts/lib/git-exec-state.sh:20`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the three files, the hardening, and the death of the renamed `_snap_bytes`. It does not establish that every path `_snap_config` can reach from a global config reads only locals `ges_global` declares; I traced the remote and insteadOf paths, but not every helper.

The files read are `for f in "$HOME/.gitconfig" "$xdg/git/config"` plus `_snap_opt attributes "$xdg/git/attributes"` (`scripts/lib/git-exec-state.sh:26-30`). `git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null` and `core.attributesFile=/dev/null` (`scripts/lib/dev-cycle-read.sh:360`, `:370`). `_snap_cfg_hooks` assigns `_snap_rhs`/`_snap_rrs` before it reads them (`devcontainer-config/cc-exit-scan.sh:678-682`), so not declaring those in `ges_global` is safe. The rename case dies, as Claim 4 shows.

**Evidence:** `scripts/lib/git-exec-state.sh:21-32`, `scripts/lib/dev-cycle-read.sh:360-371`, `devcontainer-config/cc-exit-scan.sh:479-533`, `devcontainer-config/cc-exit-scan.sh:672-683`, `$S/bats-ges.txt`

---

## Claim 12: "its records, hooks dirs missing below it and hooks under its working tree's relative core.hooksPath go."

**Location:** `scripts/lib/git-exec-state.sh:34-35`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** This covers the record drop and the layout test. It does not establish that "its working tree's relative core.hooksPath" means the value that applies there: the code uses any relative value in any C record.

The drop of records and missing hooks dirs is `$drop{$_} = 1 for "$p/commondir", @{$miss{$p}};` (`scripts/lib/git-exec-state.sh:58`), and it is verified by E1 tests 1 and 3. The hook drop matches relative values from all configs (`:43`, `:61`). In E6, a global relative value hid a hook that main's own absolute value runs. The precise version: "hooks under `<its working tree>/<any relative core.hooksPath value recorded>`."

**Evidence:** `scripts/lib/git-exec-state.sh:33-61`, `$S/probe2-out.txt`, `$S/bats-ges.txt`

---

## Claim 13: "write the baseline only when entry ID is ANSWERED on main's commit (check_answer refuses a malformed or duplicated entry) and its one hash line is the current hash. One line, exit 0: written, changed again, or refuse."

**Location:** `scripts/lib/git-exec-state.sh:130-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the answer gate (`drop` and open entries refused, and `check_answer`'s skip lines mapped to refuse) and the hash match. It does not establish that `done` should approve: it does, like `keep`.

The answer gate is the `case "$out"` (`scripts/lib/git-exec-state.sh:135-140`). Under `*) out="${out#"skip $1: "}"; ges_refuse …`, every skip line that `check_answer` emits for a duplicate or malformed entry (`scripts/lib/dev-cycle-read.sh:1430`, `:1434-1436`) becomes a refusal. The hash checks are `[[ "$hs" != *$'\n'* ]] || { ges_refuse "$1 carries more than one hash"` and `[[ "$h" == "$hs" ]] || { echo "changed again: …"` (`:148`, `:151`). E1 test 5 and E5 C cover these.

**Evidence:** `scripts/lib/git-exec-state.sh:130-155`, `scripts/lib/dev-cycle-read.sh:1406-1462`, `$S/bats-ges.txt`, `$S/probe1-out.txt` (part C)

---

## Claim 14: "ges_run FUNCTION ARG: FUNCTION ARG TMPDIR in a subshell (the scan's names stay there), all temp dirs under it; both return 0, so non-zero is a death (set -u): NOT checked."

**Location:** `scripts/lib/git-exec-state.sh:156`
**Type:** Error-handling / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the subshell, `TMPDIR`, and both functions ending on an `echo`. It does not establish that a non-zero exit is always a `set -u` death: a failed final `echo` would also count. Errexit is suspended inside the `( … ) || rc=$?` subshell, so other failures that the code does not check are ignored rather than fatal.

`ges_section` and `ges_baseline` end every path with `echo …; return 0` or `echo …; return` (`scripts/lib/git-exec-state.sh:95-119`, `:133-155`). The `ges_load` source happens inside the subshell, so the scan's globals stay there (`:158`). Executed evidence is in Claim 4.

**Evidence:** `scripts/lib/git-exec-state.sh:95-119`, `scripts/lib/git-exec-state.sh:133-159`, `$S/probe1-out.txt` (part A), `$S/bats-ges.txt`

---

## Claim 15: Test title "secret values and URL key names never reach the output or the baseline"

**Location:** `test/scripts/git-exec-state.bats:97`
**Type:** Invariant
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** This covers the title's universal "never … the baseline". It does not challenge the test's own assertions, which pass: the rewritten path `x/u:SECRET2…` does not exist there, so no C record carries it.

The test greps the baseline only for its own case: `run ! grep -q SECRET .git/cw-git-exec-state` (`test/scripts/git-exec-state.bats:103`). In E5 B2, an existing repo at the path an insteadOf rule with a relative base produced from `https://u:SECRET9@h/r` put `SECRET9` into four C lines of `.git/cw-git-exec-state`, through the config-file field that `GES_PERL` does not hash (Claim 2). The digest output stayed clean. The precise version: "… never reach the output; the baseline holds them only in a C record's config path, when the rewritten path is a repository."

**Evidence:** `test/scripts/git-exec-state.bats:97-107`, `scripts/lib/git-exec-state.sh:64-66`, `$S/probe1-out.txt` (part B2)

---

## Claim 16: Test titles naming what they cover: "samples, loop worktrees and their relative-hooksPath hooks, and data-only keys are not changes" and "… an unparseable config, an unreadable dir or a missing scan prints NOT checked" (with the renamed-local case)

**Location:** `test/scripts/git-exec-state.bats:86`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the A1 case (section mode only) at `:151-153` and the relative-hooksPath drop at `:87-95`. It does not cover A1 in baseline mode, or A2's `(hidden)` reason; I ran both by probe (E5 A, E5 D).

`sed -i 's/_snap_bytes/_snap_nb/g' …/cc-exit-scan.sh` is followed by an assertion of `NOT checked** — the check stopped before it finished` (`test/scripts/git-exec-state.bats:151-153`). Test 3 sets `git config core.hooksPath ./.githooks/` and adds worktrees, then asserts `unchanged: ` (`:87-95`). Both passed in E1, which was not run as root, so `:141`'s skip did not fire.

**Evidence:** `test/scripts/git-exec-state.bats:86-96`, `test/scripts/git-exec-state.bats:132-154`, `$S/bats-ges.txt`

---

## Claim 17: "A1: ges_run turns a non-zero subshell exit (set -u on a renamed scan local) into a NOT checked line, or a refuse baseline line, exit 0; all temp dirs live under its own. Tested with a renamed _snap_bytes."

**Location:** commit c0c5e0af message (lines 5-8)
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers both modes and the temp dirs. It does not establish test coverage of the baseline-mode line: the bats test covers section mode only, and E5 A covered baseline mode.

See Claim 4. E5 A printed `refuse baseline: the state was NOT checked: the check stopped before it finished (exit 1)` with `exit=0`.

**Evidence:** `scripts/lib/git-exec-state.sh:156-159`, `test/scripts/git-exec-state.bats:151-153`, `$S/probe1-out.txt` (part A), `$S/bats-ges.txt`

---

## Claim 18a: "A2: F-path parts holding an @ are hashed and NOT checked reasons hide them, so a URL an insteadOf rule with a relative base made local leaks no userinfo."

**Location:** commit c0c5e0af message (lines 9-11)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the digest output and reason lines, which is what "F-path" names. It does not establish that the baseline file is clean (Claims 2 and 15), or that a part with a space in its userinfo is fully hidden in a reason.

`$f[2] =~ s{[^/]*\@[^/]*}{hn($&)}ge` (`scripts/lib/git-exec-state.sh:63`) and `sed -E 's#[^/ ]*@[^/ ]*#(hidden)#g'` (`:76`) do the hashing and hiding. E5 B showed 0 `SECRET9` lines in the digest, and E5 D printed `e/(hidden)/.git/hooks`.

**Evidence:** `scripts/lib/git-exec-state.sh:63`, `scripts/lib/git-exec-state.sh:76`, `$S/probe1-out.txt` (parts B, D)

---

## Claim 18b: "Tested." (A2, both halves)

**Location:** commit c0c5e0af message (line 11)
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** This covers which half of A2 the suite tests. It does not judge whether the untested half works (E5 D shows it does).

The secrets test adds `git config url.x/.insteadOf 'https://'` and asserts `!= *SECRET*` on the output (`test/scripts/git-exec-state.bats:99-101`). No test sets up a failed read under an `@` path, so the `(hidden)` reason substitution is untested (paraphrased — no quote available because the claim is an absence; no `(hidden)` string appears in `test/scripts/git-exec-state.bats`). The precise version: "the hashed F path is tested; the hidden reason is not."

**Evidence:** `test/scripts/git-exec-state.bats:97-107`, `test/scripts/git-exec-state.bats:132-154`

---

## Claim 19: "A3: only hooks under <worktree>/<relative core.hooksPath> are dropped for a standard loop worktree; an absolute hooksPath into one, or a bare remote in one, is now a change. Tested."

**Location:** commit c0c5e0af message (lines 12-14)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** This covers the two tested cases, both of which pass. It does not hold when a relative `core.hooksPath` in any recorded config, such as the container's global one, names the same subpath.

See Claims 3a and 3b. In E6, main's absolute hooksPath into `.worktrees/in/h` plus a global relative `h` gave `unchanged:` after a hook was planted. The precise version adds "unless any recorded config's relative core.hooksPath names that subpath".

**Evidence:** `scripts/lib/git-exec-state.sh:43`, `scripts/lib/git-exec-state.sh:61`, `test/scripts/git-exec-state.bats:76-77`, `$S/probe2-out.txt`

---

## Claim 20: "A4 (part): a drop answer refuses the baseline."

**Location:** commit c0c5e0af message (line 15)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers `[2]`/`drop` recorded on an ANSWERED entry. It does not establish a bats test for it: none exists, and the commit does not claim one. A drop given only in an answers file against an open entry reads `drop Q-N from P:L` and is refused as "not marked ANSWERED".

The case is `"drop $1") ges_refuse "$1 is answered drop, which does not accept the state"` (`scripts/lib/git-exec-state.sh:137`). E5 C printed exactly that line, with `exit=0`.

**Evidence:** `scripts/lib/git-exec-state.sh:135-140`, `scripts/lib/dev-cycle-read.sh:1172`, `$S/probe1-out.txt` (part C)

---

## Claim 21: "A6 (part): /workspace comes from GIT_EXIT_SCAN_CONTAINER_WS."

**Location:** commit c0c5e0af message (line 16)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** This covers the argument `GES_PERL` receives. It does not establish that `GES_PERL`'s other copies of scan knowledge, the record format and the layout rule, track the scan.

`ges_snapshot` runs `perl -e "$GES_PERL" "$ws" "$GIT_EXIT_SCAN_CONTAINER_WS"` (`scripts/lib/git-exec-state.sh:77`), and the scan defines `GIT_EXIT_SCAN_CONTAINER_WS=/workspace` (`devcontainer-config/cc-exit-scan.sh:1098`), which `ges_load` sources in the same subshell.

**Evidence:** `scripts/lib/git-exec-state.sh:18`, `scripts/lib/git-exec-state.sh:77`, `devcontainer-config/cc-exit-scan.sh:1098`

---

## Claims Requiring Attention

### Incorrect
- **Claim 15** (`test/scripts/git-exec-state.bats:97`): the title says secrets never reach the baseline, but a C record's config-file path (not hashed by `GES_PERL`) carries userinfo into `.git/cw-git-exec-state` when the insteadOf-rewritten path is a repository (E5 B2). Narrow the title, or hash `@` parts of C records' `$f[1]` too.

### Mostly Accurate
- **Claim 2** (`docs/working/research-2026-12-07-git-exec-state-c2.md:46`) and **Claim 9** (`scripts/lib/git-exec-state.sh:5-7`): "path parts with an @ hashed" holds for F records only. A C record's config path keeps its `@` part, which reaches the baseline file but not the output.
- **Claim 3b** (`docs/working/research-2026-12-07-git-exec-state-c2.md:51`), **Claim 12** (`scripts/lib/git-exec-state.sh:34-35`) and **Claim 19** (commit c0c5e0af A3): the relative values come from every recorded config, so a global relative `core.hooksPath` naming the same subpath hides a hook that main's absolute hooksPath into a loop worktree runs (E6).
- **Claim 18b** (commit c0c5e0af A2 "Tested."): the `(hidden)` reason substitution has no bats case.

### Unverifiable
- **Claim 6** (`docs/working/research-2026-12-07-git-exec-state-c2.md:76`): the 6-14 s, 42 s cold and 85% `external/` figures need a timed run on the main checkout.

---

## Goal-Alignment Note

The branch's goal is a fail-closed digest section that flags any new thing git would run, shows no secrets, and is accepted only by an owner answer. The c0c5e0af fixes do what they say in the cases they name, and both a death in the scan and a drop answer now fail closed, as claimed (executed in both modes). Two gaps are narrower than the prose suggests:
- **Redaction.** The redaction claims are true of everything the digest prints, but not of the baseline file. That file is local to `.git` and sits beside a `.git/config` that already holds the URL in plain text, so the practical exposure is small. The test title still overstates it.
- **Worktree hook drop.** The narrowed drop is keyed on any recorded relative `core.hooksPath`, not on the one that applies in the worktree. A hook that main runs can stay hidden when an unrelated config, such as the container's global one, which a loop can write, names the same subpath. That case is outside the two cases the commit tested, and is the one finding that bears on the section's purpose: missing a plant.

Neither gap changes a happy-path result, and no claim names a symbol that does not exist.
