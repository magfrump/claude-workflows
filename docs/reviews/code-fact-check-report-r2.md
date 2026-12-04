Commit: d59141d3

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (branch fix/gate-pin-filter-drivers, HEAD d59141d3)
**Scope:** `git diff d76eb925..HEAD` for scripts/build-loop.sh, test/scripts/build-loop-{check,merge,free,dispatch}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md, plus the commit messages of 80cadb08 and 270999db; enclosing functions read whole (fgit 1046-1074, checkout_gate, edits, land 2051-2141, wt_base 2268-2293, free_one 2298-2330, merge_ident, gate_repo/gate_git, git_harden in scripts/lib/dev-cycle-read.sh:360-371)
**Replication:** k=3, replicate 2 (final confirming pass)
**Checked:** 2026-12-03 (execution timestamps below are UTC, 2026-12-04)
**Total claims checked:** 40
**Summary:** 35 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Execution logs (all under `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review2/fc2/`, git 2.39.5, no network):

- `bats-branch.log` / `bats-branch.ts`: `timeout 900 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats`, cwd the worktree, 2026-12-04T01:37:41Z, exit 0 (8/8 ok).
- `bats-d76eb925.log` / `.ts`: the same command in `fc2/copy-d76eb925` (`git archive d76eb925 scripts test` with HEAD's four test files copied in, `git init` + commit), 2026-12-04T01:37:59Z, exit 1: cases 1-5, 7, 8 not ok; case 6 (lfs fast-forward) ok.
- `bats-80cadb08.log` / `.ts`: the same in `fc2/copy-80cadb08`, 2026-12-04T01:38:03Z, exit 1: cases 1, 3, 5 not ok (case 3 = the GIT_CONFIG case, "the gate ran a filter"; 1 and 5 fail only on the FNOTE text 270999db reworded).
- `bats-ordinary.log`: `timeout 300 bats -f "owner's ordinary git setup" test/scripts/build-loop-merge.bats`, cwd the worktree, 2026-12-04T01:40:50Z, exit 0.
- `probe1.out` (`probe1.sh`, cwd `fc2/p1.*`, 2026-12-04T01:39:13Z, exit 0): GIT_CONFIG vs git config and status, empty clean/process pins, required=true without/with required=false, `-c` split at "=", grep -z exit codes.
- `probe2.out` (`probe2.sh`, cwd `fc2/p2.*`, 2026-12-04T01:39:29Z, exit 0): env pair with "=" in the driver name, env pairs reaching a submodule's child status, raw reads after a timestamp change, owner's status refresh vs GIT_OPTIONAL_LOCKS=0, racily-clean read.
- `probe3.out` (`probe3.sh`, cwd `fc2/p3.*`, 2026-12-04T01:40:20Z, exit 0): config.worktree names enumerated; same-size vs size-change edit under a lying clean filter.
- `probe4.out` (`probe4.sh`, cwd `fc2/p4.*`, 2026-12-04T01:40:34Z, exit 0): a failing required smudge during `merge --ff-only`.
- `fpgrep-d76eb925.txt`, `fpgrep-HEAD.txt`: the research doc's failure-pattern grep run on `git show REF:docs/failure-patterns.md`, cwd the worktree, ~2026-12-04T01:40Z, exit 0.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Claim 1's test count resembles the logged count patterns ("All 85 tests ... hold 97", "mode1-equiv 33 ... holds 25"; first seen in earlier 2026 reports), but this time the count is right. Claim 37b (a residual said to be "named in the research doc" that is not there) resembles no logged fabrication pattern: the finding exists, in the rubric instead.

Prior findings A1-A4 (pass 1): A1 fixed and tested (Claims 7, 31, 37a). A3 fixed (Claim 1). A4 fixed (Claims 17a, 18, 25). A2 is fixed in the build-loop.sh comment (Claim 20) but two research-doc sentences still carry the unscoped wording (Claim 5).

---

## Claim 1: "fails 6 of 7 cases (all but the lfs fast-forward case, which passes on both); on this branch all pass. The GIT_CONFIG case added after review pass 1 also fails without its fix."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the doc's reproduction re-run at d76eb925 (seven 80cadb08-era cases plus the later GIT_CONFIG case), at 80cadb08 for the GIT_CONFIG case, and at HEAD; does not establish the reason for each main failure beyond the log lines quoted (checked for the check, merge, free and dispatch cases only).

At d76eb925 the original seven cases give six `not ok` and one `ok`, the lfs fast-forward case: `ok 6 --merge into W in a git-lfs-shaped repository ...` (bats-d76eb925.log). The eighth case (GIT_CONFIG) also fails there. At 80cadb08 that case fails with `# the gate ran a filter` (bats-80cadb08.log), and at HEAD all 8 pass (bats-branch.log, exit 0). The main failures are the filter's doing: check case 2 refuses with `git status failed or warned in the checkout`; merge case 5 prints `merged ... path ... M shared.txt`; free and dispatch leave `clean-ran` (quoted from bats-d76eb925.log).

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`, bats-branch.log, bats-d76eb925.log, bats-80cadb08.log

---

## Claim 2: "`git_harden` ... exports `HARDEN`'s config pairs as `GIT_CONFIG_KEY_n`/`GIT_CONFIG_VALUE_n` for every git call in the process. It pins hooks, fsmonitor and `core.attributesFile`, but no filter driver."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:9`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers HARDEN's key list and git_harden's export; does not establish that every caller runs after git_harden (checked only for build-loop.sh's top level, `scripts/build-loop.sh:964`).

`scripts/lib/dev-cycle-read.sh:360`: `HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null log.date=default log.showSignature=false commit.gpgSign=false i18n.logOutputEncoding=UTF-8)`. No `filter.` key. `:367-370` exports each as `GIT_CONFIG_KEY_$c`/`GIT_CONFIG_VALUE_$c` and then `GIT_CONFIG_COUNT`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-371`, `scripts/build-loop.sh:964`

---

## Claim 3: Site table: seven sites with their lines at main (1642, 2038, 2063, 2073, 2261, 2222, 2187), modes, read/write kinds and "Confirmed at main by" column

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:13-19`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every line number at d76eb925, and the confirmations for the checkout, W status, fast-forward, free and dispatch rows; does not establish the restore row's "scratch probe" (not re-run here: no bats case exercises a restore with a filter).

Each number holds the named call in `git show d76eb925:scripts/build-loop.sh`: `1642: git status --porcelain=v1 -z ...`, `2038: git -C "$w" status ...`, `2063: git -C "$w" checkout-index -f -q -- "$p"`, `2073: ... merge --ff-only -q "$NEW"`, `2187: ... git worktree add -q --lock ...`, `2222: out="$(git -C "$MAINWT" status ...`, `2261: if git -c status.showUntrackedFiles=normal worktree remove ...` (fc2/main-build-loop.sh, quoted). The confirmations match the main run (Claim 1). The fast-forward's "reads: its up-to-date check runs clean" row cites the existing "ordinary git setup" case. That case still asserts `[ -e "$BATS_TEST_TMPDIR/clean-ran" ]` (`test/scripts/build-loop-merge.bats:71`) and passes at HEAD (bats-ordinary.log), where the W status is pinned, so the clean run is the fast-forward's.

**Evidence:** fc2/main-build-loop.sh:1642,2038,2063,2073,2187,2222,2261; `test/scripts/build-loop-merge.bats:55-72`; bats-d76eb925.log; bats-ordinary.log

---

## Claim 4: "at main a planted clean filter that prints main's bytes hid an owner's edit from the W status, and the fast-forward then overwrote it"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the merge case's same-size edit at d76eb925; does not establish the outcome for an edit of a different size (that one shows in status without the filter, probe3).

At d76eb925 the merge case printed `merged docs/working/briefs/2026-10-01-x.md ...` with `path ... M shared.txt`, where it should have refused and kept W's `edit` (bats-d76eb925.log, quoted). At HEAD the same case refuses and W keeps `edit` (bats-branch.log, case 5 ok).

**Evidence:** `test/scripts/build-loop-merge.bats:74-87`, bats-d76eb925.log, bats-branch.log

---

## Claim 5: "The writes produce what the owner's own git would." (option B) and "That is what the owner's own `git merge` or `git worktree add` would run" (residuals)

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:50`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the three unpinned writes for filters defined in repository config; does not establish the claim for filters defined only in global or system config, where it fails.

Both sentences are unscoped, the wording pass-1 finding A2 scoped in the code comment (`scripts/build-loop.sh:982`: "For a filter in the repository's own config ..."). The gate exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`). So with `filter.lfs.*` only in global config (plain `git lfs install`), the gate's fast-forward runs no smudge and writes pointer files where the owner's git writes content. The same doc states this exception elsewhere: option A's parenthetical at `:29` and the residual at `:46` ("a filter defined only in the owner's global config ... is read by no gate call"). Precise version: "For a filter in the repository's own config, the writes produce (and run) what the owner's own git would."

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:29-30,46,50`, `scripts/lib/dev-cycle-read.sh:370`, `scripts/build-loop.sh:982-986`

---

## Claim 6: "`-c` splits at the first `=`, so a driver named `a=b` would pin the wrong key (tested)" / "They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding \"=\""

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:38`, `scripts/build-loop.sh:1037-1038`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5's `-c` parsing, the env-pair route for a name holding "=", and fgit continuing git_harden's numbering; does not establish fgit's behaviour when GIT_CONFIG_COUNT is unset (it starts at 0, which only matters outside build-loop.sh, since git_harden always exports it).

probe1.out: `git -c 'filter.a=b.clean=' config --show-origin ...` lists `command line:	filter.a b.clean=`, and the planted `a=b` clean filter still ran (`-c pin missed: filter ran`). probe2.out: `env GIT_CONFIG_KEY_0=filter.a=b.clean GIT_CONFIG_VALUE_0= ... git status` printed `env pin worked`, and the unpinned control ran the filter. Continuation: `scripts/build-loop.sh:1047`: `local d="$1" c="${GIT_CONFIG_COUNT:-0}" ...`, and `:1073`: `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"`, where git_harden has exported `GIT_CONFIG_COUNT="$c"` after its own pairs (`scripts/lib/dev-cycle-read.sh:370`). The bats "a=b.c" include case passes (bats-branch.log, case 2).

**Evidence:** `scripts/build-loop.sh:1046-1074`, `scripts/lib/dev-cycle-read.sh:364-370`, probe1.out, probe2.out, bats-branch.log

---

## Claim 7: Name source: "run with `GIT_CONFIG` unset (git config alone reads that legacy variable's one file in place of the repository's ...), at the call's own directory (includes and `config.worktree` counted ...), plus each populated submodule below it, since status recurses into submodules and git passes the pairs to that child (probed, tested)"; fgit's comment "includes counted (with GIT_CONFIG unset: git config alone reads that one file in place of the repository's, which would hide every name), and from each populated submodule below it at any depth, whose own status git runs with these pairs"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:39`, `scripts/build-loop.sh:1032-1036`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers GIT_CONFIG's effect on git config vs git status, includes, config.worktree, one-level submodule pass-through by probe, and the queue that walks deeper submodules (static); does not establish a probe of a nested (depth 2+) submodule.

probe1.out: with `GIT_CONFIG=<empty file>`, `git config --get-regexp '^filter\.'` prints nothing and exits `rc=1` (and `rc=1` for a missing file, so the pre-fix code saw "no names" with no error), while `git status` under the same variable `status ran filter (GIT_CONFIG ignored by status)`. Under `env -u GIT_CONFIG` the name is listed. The code: `scripts/build-loop.sh:1053`: `rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" ...`. probe3.out lists a `git config --worktree` filter name. probe2.out: `env pair reached submodule child`. Depth: `:1062-1065` queues `todo+=("$d/$p")` for each populated gitlink, and the `while` at `:1051` reads each queued directory's config and gitlinks in turn. bats cases 2 (include, submodule) and 3 (GIT_CONFIG empty and missing) pass at HEAD.

**Evidence:** `scripts/build-loop.sh:1046-1065`, probe1.out, probe2.out, probe3.out, bats-branch.log

---

## Claim 8: "`clean`, `smudge`, `process` empty (git treats an empty command as no filter) and `required=false`, without which `filter.lfs.required=true` makes status exit 128"; fgit's "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:40`, `scripts/build-loop.sh:1030-1032`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5 with clean and process set (process takes precedence) and required=true; does not establish other git versions.

probe1.out: an empty clean pair → `no filter ran`. Empty process plus clean pairs, with a real `process` configured → `rc=0`, `no filter ran`. Three empty commands and `required=true` → `fatal: a.txt: clean filter 'plant' failed`, `rc=128`. Adding `required=false` → `rc=0`. Code: `scripts/build-loop.sh:1068`: `for v in clean= smudge= process= required=false; do`.

**Evidence:** `scripts/build-loop.sh:1067-1071`, probe1.out

---

## Claim 9: "A failed name read refuses (`FGIT_WHY`), never runs the call unpinned (H2); tested with a git shim." / "A read that fails sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:41`, `scripts/build-loop.sh:1038-1039`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git config exit ≥2, ls-files failure and grep exit ≥2 (all return 125 before `:1073`), and the checkout_gate refusal text by execution; does not establish that a git config exit 1 (no match) is ever an error (git uses 1 for no match, probe1.out P7).

`scripts/build-loop.sh:1054`: `[[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }`. `:1059`: `git -C "$d" ls-files -z --stage ... || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }`. `:1060-1061`: `rc=0; LC_ALL=C grep -z '^160000 ' ... || rc=$?` then `[[ "$rc" -le 1 ]] || { ...; return 125; }`. grep exits 0 on a match, 1 on none and 2 on an error (probe1.out P6). The final `git "$@"` at `:1073` is reached only after the loop. bats case 4 (shim exiting 3 on the read, 128 on ls-files) passes at HEAD and fails at d76eb925.

**Evidence:** `scripts/build-loop.sh:1046-1074`, `test/scripts/build-loop-check.bats:1036-1043`, probe1.out, bats-branch.log, bats-d76eb925.log

---

## Claim 10: "In `wt_base` the call is inside `$(...)`, so a failed read surfaces as that function's existing \"git status or check-ignore failed\" refusal."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:42`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers fgit's 125 in wt_base; does not establish that wt_base names the way forward for a raw-read false positive (it does not: see Claim 14).

`scripts/build-loop.sh:2286`: `out="$(fgit "$MAINWT" -C "$MAINWT" status ... 2>/dev/null)" || rc=128`. `:2288`: `if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"`. FGIT_WHY is set in the `$(...)` subshell, so it is lost.

**Evidence:** `scripts/build-loop.sh:2268-2293`

---

## Claim 11: "Global lfs config ...: git_harden sets `GIT_CONFIG_GLOBAL=/dev/null`, so a filter defined only in the owner's global config (plain `git lfs install`) is read by no gate call. The fast-forward ... then writes lfs pointer files where the owner's own git writes content."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:46`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git_harden's global/system suppression for every work-tree call; does not establish where plain `git lfs install` writes (git-lfs is not installed here; documented behaviour), and merge_ident's `git var` is the one call that does read the caller's global file, though it runs no filter.

`scripts/lib/dev-cycle-read.sh:370` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`. The only exception is `scripts/build-loop.sh:1940`: `x="$(env "${CALLER_GLOBAL[@]}" git -c user.useConfigOnly=true var "GIT_${w}_IDENT" ...)"`, an identity read.

**Evidence:** `scripts/lib/dev-cycle-read.sh:370`, `scripts/build-loop.sh:957-959,1936-1943`

---

## Claim 12: "Enumeration window: a filter name written to the shared config, or a submodule populated, between fgit's read and its call is not pinned ... git has no wildcard key to close it." / "A name written between this read and the call is not pinned, a window S1 accepts"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47`, `scripts/build-loop.sh:1036-1037`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the read-then-run ordering inside fgit; does not establish how long the window is in practice.

The names are read at `scripts/build-loop.sh:1053` and the pins are built from that snapshot (`:1066-1071`) before `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`:1073`). Nothing locks the config in between. Paraphrased — no quote available because "git has no wildcard key" is a claim about the absence of a feature in git's config grammar: `filter.<driver>.*` keys need a literal driver name.

**Evidence:** `scripts/build-loop.sh:1046-1074`

---

## Claim 13: "A smudge or process filter that fails (git-lfs missing from the gate's PATH with `required=true`) or hangs can stop the fast-forward part way through W, as at main."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a failing required smudge in a plain `merge --ff-only`; does not establish the hang case (not run) or the gate's MERGE_WHY text after it.

probe4.out: with `filter.lfs.smudge false` and `required true`, `merge --ff-only` printed `fatal: b.bin: smudge filter lfs failed`, `ff rc=128`. HEAD stayed at `base`, but `a.txt=new` was already written, and status shows ` M a.txt`: a partial write. The gate's call is unpinned (`scripts/build-loop.sh:2137`), so this applies to it as it did at main.

**Evidence:** `scripts/build-loop.sh:2134-2139`, probe4.out

---

## Claim 14: "False refusal: under the pin git reads a filtered file whose stat changed (or is racily clean ...) raw, so ... it can read as modified ... The gate then refuses (fail closed), and the refusal now ends with the way forward: the owner's own `git status` there refreshes the index."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:51`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the raw read, the racily-clean read, the owner's refresh, and the way forward on checkout_gate's, land's (via edits) and free_one's refusals; does not hold for wt_base's refusal (static reading only, no wt_base false-positive case run).

The mechanism holds. probe2.out: after a timestamp change the pinned status shows `[ M a.bin]`. After the owner's plain `git status` it shows `[]`. After a `GIT_OPTIONAL_LOCKS=0` status (the gate's own setting) it still shows `[ M a.bin]`. Right after checkout + refresh (racily clean) it shows `[ M a.bin]`. The way forward is appended at `scripts/build-loop.sh:1708` (`... (git status)$FGIT_NOTE`), `:2019` (`...:$bad$FGIT_NOTE`) and `:2327` (`why="${FGIT_WHY:-$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE}"`). wt_base's refusals do not carry it. `:2286` runs fgit inside `$(...)`, which drops FGIT_NOTE. A tracked filtered file under `.worktrees` that is stat-dirty then reads as modified, so `-n "$out"` gives `:2289`'s `git does not ignore everything in $b ...; make it ignore the directory's contents ...`: a refusal with no way forward that names the wrong cause. Precise version: "...and the checkout, merge and free refusals now end with the way forward". That case is rare: it needs a tracked file in the worktree base.

**Evidence:** `scripts/build-loop.sh:1708,2019,2286-2289,2327`, probe2.out, bats-branch.log (cases 1, 5)

---

## Claim 15: "Other config families ...: none found that the gate's work-tree calls would run once hooks, fsmonitor and filters are pinned. `diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; `log.showSignature` and `commit.gpgSign` pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:52`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the content-diff flags, HARDEN's log/commit keys, and the absence of fetch/push/clone/pull/ls-remote calls in build-loop.sh and its sourced libs; does not establish an exhaustive survey of every git config key that can name a command (none is known to the checker beyond those named).

`scripts/build-loop.sh:1484`: `gate_git diff --numstat ... --no-ext-diff --no-textconv --text`. `:1493`: `gate_git diff -U0 ... --no-ext-diff --no-textconv --text`. The other gate diff, `:2950` `gate_git diff --name-only -z --no-renames`, reads no content. HARDEN holds `log.showSignature=false commit.gpgSign=false` (`scripts/lib/dev-cycle-read.sh:360`), and git_harden sets `GIT_ALLOW_PROTOCOL=none` (`:370`). A grep for `git ... (fetch|push|clone|pull|ls-remote)` over build-loop.sh, dev-cycle-read.sh and rubric-check.sh found nothing (paraphrased — no quote available because the claim covers absence of code).

**Evidence:** `scripts/build-loop.sh:1484,1493,2950`, `scripts/lib/dev-cycle-read.sh:360,370`

---

## Claim 16: "Failure-pattern grep: FP-030, FP-051, FP-052, FP-055, FP-084, FP-113, FP-127, FP-162, FP-174, FP-178, FP-185, FP-188, FP-207" (from the quoted grep), with FP-188 "hardened git still honouring a repo-local key" and FP-113 "a guard refusing every existing clone"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:56-58`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the grep's FP set at d76eb925 and HEAD and the two entries' symptom/cause lines; does not establish that the other eleven entries are irrelevant.

Both runs gave exactly the thirteen IDs listed (fpgrep-d76eb925.txt, fpgrep-HEAD.txt). `docs/failure-patterns.md:330`: `**FP-188** ... symptom:hardened-git-log-in-a-checkout-still-honours-repo-local-i18n-logOutputEncoding...`. `:255`: `**FP-113** ... symptom:every-existing-clone-fails-the-new-pre-run-gate cause:overbroad-guard`.

**Evidence:** `docs/failure-patterns.md:255,330`, fpgrep-d76eb925.txt, fpgrep-HEAD.txt

---

## Claim 17a: --check usage: refuses on "git status failing or warning, or the filter drivers it pins off unreadable"

**Location:** `scripts/build-loop.sh:406-407`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both fgit refusals (config read, submodule listing) reaching the self-merge --check line; does not establish that "drivers ... unreadable" makes it obvious that a failed submodule listing is included (the printed text, "the submodules in . could not be listed", says so).

`scripts/build-loop.sh:1707`: `|| { CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"; return 1; }`. bats case 4 asserts both texts through `coref` and passes.

**Evidence:** `scripts/build-loop.sh:403-413,1698-1709`, `test/scripts/build-loop-check.bats:1036-1043`, bats-branch.log

---

## Claim 17b: "git status runs with no filter driver, so a filtered file it must hash again (its timestamps changed) reads as modified unless its raw bytes match, and the line then says so."

**Location:** `scripts/build-loop.sh:410-413`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the raw read and the FNOTE suffix on checkout_gate's refusal; does not cover the racily-clean trigger, which the parenthetical leaves out.

The parenthetical gives timestamp changes as the reason git must hash a file again. git also hashes a racily clean entry, one written in the same second as the index. probe2.out shows `pinned right after checkout+refresh: [ M a.bin]` with no timestamp change. fgit's own comment (`:1041`, "or that is racily clean") and FGIT_NOTE (`:1072`, "or that was just written") already name it. "and the line then says so" holds: `:1708` appends `$FGIT_NOTE`, set whenever any driver is pinned (`:1072`). Precise version: "(its timestamps changed, or it is racily clean)".

**Evidence:** `scripts/build-loop.sh:410-413,1041,1072,1708`, probe2.out

---

## Claim 18: --free-worktrees "kept" line: "... DIR missing or a symbolic link, the filter drivers it pins off unreadable, or git refused (a change or an untracked file, say). A lock it took off is put back ..."

**Location:** `scripts/build-loop.sh:708-711`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers free_one's fgit failure path and re-lock; does not establish the exact printed wording (an fgit failure prints inside "git refused (...)", which the header does not quote), and no bats case runs this path.

`scripts/build-loop.sh:2326-2329`: `if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" ...; then ... fi`, then `why="${FGIT_WHY:-$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE}"`, `git worktree lock --reason "${lk#locked }" "$p" ... || why+="; its lock could not be put back"`, `echo "kept $b $p: git refused ($why)"`.

**Evidence:** `scripts/build-loop.sh:2298-2330`

---

## Claim 19: "fgit pins every filter driver off in the calls that only read a work tree ... A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and --start's worktree add."

**Location:** `scripts/build-loop.sh:978-982`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every git call in build-loop.sh and its sourced libs (dev-cycle-read.sh, rubric-check.sh, migrations.sh's `git mv` text is a remedy string, not a call) that could read or write a work tree; does not establish filter behaviour in gate_repo under a caller's own GIT_CONFIG_PARAMETERS filter pairs (the comment already excludes "the caller's own git -c pairs").

A grep for work-tree subcommands (status, diff, add, checkout, worktree add/remove, update-index, ls-files, hash-object ...) finds only these unpinned work-tree calls: `scripts/build-loop.sh:2127` `git -C "$w" checkout-index -f -q -- "$p"`, `:2137` `... merge --ff-only -q "$NEW"` and `:2251` `git worktree add -q --lock ...`. The four reads go through fgit (`:1706`, `:2102`, `:2286`, `:2326`). Every other work-tree read either disables filters or runs no filter: `hash-object --no-filters` (`:1574,2017,2032,2043,2124`), `diff-index --cached` (`:2757,3030`), `ls-files --stage`/`--others`, `check-ignore`. The grep and filter list is paraphrased — no quote available because the claim covers absence across many lines. The pinned sites ran no filter by execution: bats cases 1, 2, 5, 7, 8 assert no `*-ran` marker and pass.

**Evidence:** `scripts/build-loop.sh:1706,2102,2127,2137,2251,2286,2326`, `scripts/lib/dev-cycle-read.sh:867,923`, bats-branch.log

---

## Claim 20: "For a filter in the repository's own config (git lfs install --local, nbstripout --install) each writes the content the owner's own git would, where an empty smudge would leave git-lfs pointer files."

**Location:** `scripts/build-loop.sh:982-985`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fast-forward and worktree add with a repo-config lfs-shaped filter by execution, and the restore statically (the same unpinned smudge); does not establish the case where the attribute that selects the filter lives in the owner's global `core.attributesFile` or system attributes, which git_harden pins off (`core.attributesFile=/dev/null`, `GIT_ATTR_NOSYSTEM=1`), so there the gate's write is raw where the owner's git would smudge.

bats case 6 (merge lfs) asserts `[ "$(cat "$R/b.bin")" = content ] && [ -e "$BATS_TEST_TMPDIR/smudge-ran" ]` and case 8 (dispatch) asserts `[ "$(cat "$W/a.bin")" = content ]`. Both pass. This is A2's fix: the old unscoped sentence is now scoped to repository config.

**Evidence:** `scripts/build-loop.sh:2127,2137,2251`, `test/scripts/build-loop-merge.bats:89-100`, `test/scripts/build-loop-dispatch.bats:46-55`, `scripts/lib/dev-cycle-read.sh:360,370`, bats-branch.log

---

## Claim 21: "A filter in global or system config no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:985-986`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Same as Claim 11 (merge_ident reads the caller's global file for identity only); does not establish the gate's output for a global filter whose attribute is repo-local (pointers, as stated).

See Claim 11: `scripts/lib/dev-cycle-read.sh:370` `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:370`, `scripts/build-loop.sh:1936-1943`

---

## Claim 22: "The ff writes again (or deletes) every path the restore wrote, so a pin on the restore would not keep the filter off those paths." (also research doc option B: "restored paths are paths the merge changes")

**Location:** `scripts/build-loop.sh:986-988`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers RESTORE's membership rule and the ff that follows the restore; does not establish what happens when the ff fails after the restore (the restored, filter-written bytes then stay; research doc B' names that window).

`scripts/build-loop.sh:2012-2013` (in edits): `elif [[ -n "${CHANGED[${x:3}]-}" ]]; then` / `if [[ "${x:0:1}" == " " ]] && recoverable "$1" "${x:3}"; then RESTORE+=("${x:3}"); ...`. Only paths in CHANGED (the merge's changed paths) are restored. land then restores at `:2126-2129` and fast-forwards at `:2137`. The ff writes each changed path again, or deletes it for a D entry.

**Evidence:** `scripts/build-loop.sh:2006-2021,2051-2141`

---

## Claim 23: fgit doc: "a filter a loop wrote into .git/config, or that git lfs install --local or nbstripout --install wrote there, would otherwise run inside the gate and decide what git status reports"

**Location:** `scripts/build-loop.sh:1026-1029`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a filter in .git/config deciding the status verdict at main (merge, check cases); does not establish nbstripout's or git-lfs's own write target by running them (neither is installed; documented behaviour).

At d76eb925 the merge case's lying clean filter made W's status report no edit, and the gate merged over it (Claim 4). The check case's planted process filter made status fail (bats-d76eb925.log: `git status failed or warned in the checkout`).

**Evidence:** bats-d76eb925.log, `test/scripts/build-loop-merge.bats:74-87`, `test/scripts/build-loop-check.bats:1004-1024`

---

## Claim 24: FGIT_NOTE: "set when any driver was pinned, is the way forward for a status refusal: git reads a filtered file whose timestamps changed, or that is racily clean, raw, so it can show as modified until the owner's own git status (one that may write the index) refreshes it. It is a fragment starting \"; \"" (and the string at :1072)

**Location:** `scripts/build-loop.sh:1039-1044`, `scripts/build-loop.sh:1072`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the set condition, the "; " prefix, both triggers and the refresh condition; does not establish that every status refusal appends it (wt_base's does not: Claim 14).

`:1072`: `[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"`. probe2.out shows the owner's status clearing the raw M, and one with `GIT_OPTIONAL_LOCKS=0` (which may not write the index) not clearing it. This bears out "(one that may write the index)". The racily-clean read is also in probe2.out. Pass-1 Claim 16's missing qualifiers are now present.

**Evidence:** `scripts/build-loop.sh:1039-1044,1072`, probe2.out

---

## Claim 25: checkout_gate comment: "a change git status shows (an unmerged path among them), read by fgit with no filter driver. ... checkout conversions (autocrlf; filters, read raw) and nested repositories are allowed"

**Location:** `scripts/build-loop.sh:1690-1693`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the fgit status call and the lfs-shaped "allowed" case; does not establish autocrlf under the pin (not pinned by fgit; covered by pre-existing cases not re-run here).

`scripts/build-loop.sh:1706`: `fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status" ...`. bats case 1 passes `honest` with a refreshed lfs-shaped file and no `*-ran` marker. This is A4's fix to this comment.

**Evidence:** `scripts/build-loop.sh:1688-1709`, `test/scripts/build-loop-check.bats:988-1002`, bats-branch.log

---

## Claim 26: "# fgit: remove's clean check is a git status in the worktree, run with these pairs."

**Location:** `scripts/build-loop.sh:2325`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pairs reaching remove's child status (no clean marker at HEAD, marker at main); does not establish behaviour for submodules inside a freed worktree (not exercised).

`:2326`: `if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" ...`. bats case 7 passes at HEAD and at d76eb925 lists `clean-ran` with `# the gate ran a filter`.

**Evidence:** `scripts/build-loop.sh:2325-2327`, `test/scripts/build-loop-free.bats:55-63`, bats-branch.log, bats-d76eb925.log

---

## Claim 27: "lfs_filter: filter.lfs as git lfs install --local writes it (required true; its process key left out, which fgit pins all the same), sed standing in for git-lfs (main stores \"pointer\", the checkout \"content\"); each command marks a *-ran file."

**Location:** `test/scripts/build-loop-check.bats:969-977`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the helper's keys and fgit's per-name pinning of process; does not establish git-lfs's exact written values (not installed).

`:973-975` write `filter.lfs.clean` (touch clean-ran; `sed s/^content/pointer/`), `filter.lfs.smudge` (touch smudge-ran; `sed s/^pointer/content/`) and `filter.lfs.required true`, with no process key. fgit pins all four keys per name: `scripts/build-loop.sh:1068` `for v in clean= smudge= process= required=false; do`. Pass-1 Claim 18's qualifier is now in the comment.

**Evidence:** `test/scripts/build-loop-check.bats:969-977`, `scripts/build-loop.sh:1066-1071`

---

## Claim 28: Test "an honest setup passes every gated mode: git-lfs's local filter config, filter.lfs.required true among it, whose filter the gate does not run ..." and its comments ("Not racily clean (an entry as new as the index git hashes again, raw under the pin): an older file, refreshed by the owner's git."; "Its timestamps changed: read raw, the content is not main's pointer, a refusal that names the way forward.")

**Location:** `test/scripts/build-loop-check.bats:988-1002`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the name and comments against the case's own assertions and probe2's racily-clean read; does not establish every gated mode beyond what `honest` runs.

The case passes at HEAD and fails at d76eb925, where the stale file passed (`# status 0 ... ok ...` where the FNOTE refusal was wanted). probe2.out confirms the racily-clean raw read.

**Evidence:** `test/scripts/build-loop-check.bats:988-1002`, bats-branch.log, bats-d76eb925.log, probe2.out

---

## Claim 29: Test "--check runs no filter driver planted in the repository's config, a submodule's or an include, by info/attributes or a .gitattributes, whatever its name" and comment "a process command, which git would run in place of clean, breaks git's protocol once it has marked"

**Location:** `test/scripts/build-loop-check.bats:1004-1024`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three planted names (plant, a=b.c via include, sub via a submodule's .gitattributes) with the setup precheck; does not establish a nested-submodule plant.

The precheck requires `plant-clean-ran`, `inc-process-ran` and `sub-clean-ran` from the owner's status, so each plant is live. At d76eb925 the gate's status fails (`git status failed or warned in the checkout`), as the process comment predicts. At HEAD no marker appears (case 2 ok).

**Evidence:** `test/scripts/build-loop-check.bats:1004-1024`, bats-branch.log, bats-d76eb925.log

---

## Claim 30: Test "--check pins a planted filter driver with GIT_CONFIG set in the caller's environment, which git config alone reads in place of the repository's config"

**Location:** `test/scripts/build-loop-check.bats:1026-1034`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers an empty and a missing GIT_CONFIG file; does not establish a GIT_CONFIG naming a file that itself defines filters.

The case fails at 80cadb08 (`# the gate ran a filter`) and passes at HEAD. probe1.out confirms git config alone honours the variable.

**Evidence:** `test/scripts/build-loop-check.bats:1026-1034`, bats-80cadb08.log, bats-branch.log, probe1.out

---

## Claim 31: Test "--check refuses, naming the gap, when it cannot read the filter drivers it pins or list the submodules" and comment "A git that fails only the one read, so the refusal is fgit's own."

**Location:** `test/scripts/build-loop-check.bats:1036-1043`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two shimmed failures; does not establish the grep exit-2 branch by execution (static, Claim 9).

The shim exits 3 only when argv holds `--get-regexp ^filter\.`, then 128 only on `ls-files -z --stage`. Both refusal texts are asserted with `coref`. The case passes at HEAD.

**Evidence:** `test/scripts/build-loop-check.bats:1036-1043`, bats-branch.log

---

## Claim 32: Test "--start's base check runs no clean filter, and the loop's new worktree gets its lfs-shaped files through the smudge filter, as the owner's git would" and comment "A tracked file in the base, which its git status reads (stale, so git would hash it again)."

**Location:** `test/scripts/build-loop-dispatch.bats:46-55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers repo-config filters only (as Claim 20); does not establish the global-config case.

Asserts `[ ! -e .../clean-ran ] && [ -e .../smudge-ran ] && [ "$(cat "$W/a.bin")" = content ]`. Passes at HEAD; at d76eb925 `clean-ran` is listed.

**Evidence:** `test/scripts/build-loop-dispatch.bats:46-55`, bats-branch.log, bats-d76eb925.log

---

## Claim 33: Test "merged and clean: worktree remove's clean check runs no filter driver, a git-lfs one with required true included, so its view is git's raw one"

**Location:** `test/scripts/build-loop-free.bats:55-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the clean-and-freed path; does not establish a raw-read refusal on this path (not exercised).

The precheck shows the owner's status runs the clean filter. The case asserts `said "freed feat/x $W"` and no `*-ran` marker. It passes at HEAD and fails at d76eb925.

**Evidence:** `test/scripts/build-loop-free.bats:55-63`, bats-branch.log, bats-d76eb925.log

---

## Claim 34: Test "--merge reads W's tracked files without its filter drivers, so a planted clean filter cannot hide an edit the fast-forward would overwrite; the way forward is named" and comment "the owner's own git status sees no edit of the same size (a size change alone shows as one)"

**Location:** `test/scripts/build-loop-merge.bats:74-87`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the same-size lie and the size-change remark; does not establish other lying-filter shapes.

probe3.out: under a clean filter that prints `base`, `same size: []`, `size change: [ M shared.txt]`. The case asserts the refusal line ending in `$FNOTE` and W keeping `edit`. It passes at HEAD.

**Evidence:** `test/scripts/build-loop-merge.bats:74-87`, probe3.out, bats-branch.log

---

## Claim 35: Test "--merge into W in a git-lfs-shaped repository (filter.lfs.required true): no refusal, and the fast-forward writes W's new files through the smudge filter, as the owner's git would"

**Location:** `test/scripts/build-loop-merge.bats:89-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers repo-config lfs; does not establish global-config lfs (pointers there, Claim 11).

Asserts `merged ...`, an empty stderr, `content` in `$R/b.bin`, and `smudge-ran`. It passes at HEAD and at d76eb925, which matches the research doc's "passes on both".

**Evidence:** `test/scripts/build-loop-merge.bats:89-100`, bats-branch.log, bats-d76eb925.log

---

## Claim 36a: Commit 80cadb08: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver repository config named ...; at main a lying clean filter hid an owner's edit that the fast-forward then overwrote. fgit runs those calls with clean/smudge/process empty and required=false for every driver git config names (includes and submodules counted), as GIT_CONFIG_KEY_n pairs after HARDEN's."

**Location:** commit 80cadb08 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four read sites at main and fgit's mechanism; does not cover the GIT_CONFIG blind spot that existed at 80cadb08 (fixed and described in 270999db).

See Claims 1, 4, 6-8 and 19. `git log -1 80cadb08` body quoted above.

**Evidence:** commit 80cadb08, bats-d76eb925.log, `scripts/build-loop.sh:1046-1074`

---

## Claim 36b: Commit 80cadb08: "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** commit 80cadb08 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers repo-config filters (true) and global-config filters (false); does not establish the attribute-source caveat of Claim 20.

The claim holds only for a filter in the repository's own config (Claims 11, 20). 270999db's body records that correction: "the unpinned writes give the content the owner's own git would only for a filter in the repository's own config ..." The history cannot be amended, and the correction already sits next to it. Pass 1 rated this sentence Incorrect, before the correction existed. It is rated Mostly accurate here because the conclusion is right for the case it targets and the missing qualifier is now in the next commit. Nothing more to do.

**Evidence:** commits 80cadb08 and 270999db, `scripts/lib/dev-cycle-read.sh:370`

---

## Claim 37a: Commit 270999db: "security F1: git config alone honours GIT_CONFIG, which hid every driver name, so the call ran filters unpinned with no refusal; the read now runs under env -u GIT_CONFIG, with a bats case; performance F1: gitlinks are found with grep -z before bash reads them; comments, the usage header and the research doc corrected (fact-check claims 1, 9b, 10, 11, 16, 18; api-consistency 1, 3, 5)"; the correction paragraph; and "the enumeration window (security F2) [is a] deferred residual, named in the research doc"

**Location:** commit 270999db (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the F1 mechanism (no refusal: git config exits 1 on an empty or missing GIT_CONFIG file), the grep change, that each cited review ID exists in the pass-1 reports, and the F2 residual; does not establish that each cited pass-1 finding is fully addressed (A2 residue: Claim 5).

probe1.out: `rc=1` under an empty and a missing GIT_CONFIG, which fgit treats as "no names" (`:1054` refuses only `rc > 1`), while status still ran the filter. `scripts/build-loop.sh:1053` now has `env -u GIT_CONFIG`, and `:1060` has the `grep -z '^160000 '`. The IDs exist: fact-check report `## Claim 1`, `9b`, `10`, `11`, `16`, `18` and api-consistency `#### 1.`, `#### 3.`, `#### 5.` (`docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md:25,207,232,253,356,393`; `docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass1.md:34,90,132`). F2 is the residual at `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47`.

**Evidence:** commit 270999db, probe1.out, bats-80cadb08.log, `scripts/build-loop.sh:1053-1061`, the two pass-1 report paths above

---

## Claim 37b: Commit 270999db Notes: "wt_base's whole-index scan (perf F3) ... [is a] deferred residual, named in the research doc."

**Location:** commit 270999db (message body, Notes line)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the research doc at 270999db and at HEAD; does not judge whether deferring F3 is right (the rubric records that decision).

The research doc names no wt_base scan. Its only wt_base mentions are the site-table row (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:18`) and the `$(...)` refusal note (`:42`). Its residuals (`:46-52`) cover global lfs, the enumeration window, a failing smudge, the write calls, false refusals and other config families, and the doc is unchanged between 270999db and HEAD (`git diff --stat 270999db HEAD` on it is empty). The deferral is recorded in the rubric instead: `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:32`: `| C3 | wt_base's status is limited to .worktrees, but fgit scans the whole index and every submodule | performance F3 | Low | ... | Deferred: cost now ~ls-files time ...`. Fix: add a one-line F3 residual to the research doc, which makes the commit note true, or treat the rubric row as the record.

**Evidence:** commit 270999db, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:18,42,46-52`, `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:32`

---

## Claims Requiring Attention

### Incorrect
- **Claim 37b** (commit 270999db Notes): says wt_base's whole-index scan (perf F3) is a deferred residual "named in the research doc". It is named only in the rubric (row C3). Add the residual line to the research doc.

### Stale
- none

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30,50`): "The writes produce what the owner's own git would" / "That is what the owner's own git merge ... would run" still lack A2's qualifier "for a filter in the repository's own config". The doc states the global-config exception at :29 and :46.
- **Claim 14** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:51`): "the refusal now ends with the way forward" holds for checkout, merge and free. wt_base's refusal (`scripts/build-loop.sh:2286-2289`) drops FGIT_NOTE and names the wrong cause for a raw-read false positive.
- **Claim 17b** (`scripts/build-loop.sh:410-413`): the usage header's "(its timestamps changed)" leaves out the racily-clean trigger that fgit's comment and FGIT_NOTE name.
- **Claim 36b** (commit 80cadb08): "content their own git would (git-lfs)" holds only for repo-config filters. Already corrected in 270999db's body; nothing to do.

### Unverifiable
- none

Hallucination-pattern log: no fabricated symbol, API or flag found. Claim 37b misplaces a record that does exist (in the rubric), so it is not a fabrication. Nothing to append, and this pass's rules allow no edit besides this report.

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at the output path below, in the code-fact-check skill's format, first line `Commit: d59141d3`, every claim tagged with a Legibility-target, ending with a Goal-Alignment Note.
- Answered: yes. All eight fc-brief areas were checked, most by execution: the new bats cases at HEAD, d76eb925 and 80cadb08, the ordinary-setup case, and four raw git probes. Every fix for pass-1 findings A1-A4 was checked as correct. A2 is complete in the code comment but not in two research-doc sentences (Claim 5).
- Out of scope: code quality and design merit; git-lfs and nbstripout write targets (not installed, documented behaviour); the hang residual and the restore row's smudge probe (not re-run); nested-submodule depth beyond one level (checked statically).
- Escalate: none blocking. Claim 37b is a commit-note reference error with a doc-only fix. Claims 5, 14 and 17b are doc wording. Claim 14's wt_base behaviour is pass-1 api finding 7, whose status the orchestrator should check in the rubric.
- Decisions I made: I folded the research doc's restatements of fgit-comment claims into one claim with both locations. I rated 80cadb08's lfs sentence Mostly accurate rather than pass 1's Incorrect, because 270999db's body now carries the correction.
