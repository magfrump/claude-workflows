Commit: bb7bf9da

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers`, branch `fix/gate-pin-filter-drivers`)
**Scope:** `git diff d76eb925..bb7bf9da` restricted to `scripts/build-loop.sh`, `test/scripts/build-loop-{check,merge,free,dispatch}.bats`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, and the commit messages of 80cadb08, 270999db and bb7bf9da (pass 3, final confirming pass, replicate k=3)
**Checked:** 2026-12-03 (probes ran 2026-12-04T01:57Z-02:01Z UTC)
**Total claims checked:** 48
**Summary:** 42 verified, 4 mostly accurate, 0 stale, 2 incorrect, 0 unverifiable

I read the hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) first. The nearest entry is the `GIT_CONFIG_COUNT`/`board.sh` one: an effect claimed from a lib function without reading the caller's startup. Claim 20 below has the same shape. The usage header promises a `--free-worktrees` kept line for a stray `GIT_DIR`, but the top level refuses that variable before `free_one` runs. It is a reachability error, not a fabricated symbol, so it does not go in the log.

**Execution provenance.** All captured outputs are in the replicate scratch dir `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc3/`, written `FC3/` below. The review rules allow writing nothing in the worktree except this report, so the logs are not under `docs/reviews/execution-logs/`. Git is 2.39.5.

| ID | Command | cwd | Exit | UTC | Output |
|---|---|---|---|---|---|
| E1 | `timeout 60 bash probe1.sh`: process runs in place of clean, empty pins, required=true with and without the required=false pin, GIT_CONFIG versus `git config` and `git status`, the `-c` split, grep -z exit codes, racily clean and the owner's refresh | FC3 | 0 | 2026-12-04T01:58:37Z | `FC3/probe1.out` |
| E2 | `timeout 60 bash probe2.sh`: env pairs reaching a submodule's status, `GIT_DIR` followed by `git -C sub config` but dropped by the submodule's status, and `fgit`/`stray_vars` extracted from the worktree script and run (stray vars, `GIT_CONFIG_COUNT` unset, the populated-submodule test) | FC3 | 0 | 2026-12-04T01:58:55Z | `FC3/probe2.out` |
| E3 | `timeout 1800 bats test/scripts/build-loop-{check,merge,free,dispatch}.bats` at bb7bf9da (all cases, not only the new ones) | worktree | 0 (157/157 ok) | 2026-12-04T01:57:33Z-01:58:52Z | `FC3/bats-full.out` |
| E4 | `timeout 900 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats` on `git archive d76eb925 scripts test`, with bb7bf9da's four bats files dropped in | `FC3/repro-d76eb925` | 1 (8 of 9 fail; only "--merge into W in a git-lfs-shaped repository" passes) | ~2026-12-04T01:59Z | `FC3/bats-d76eb925.out` |
| E5 | the same command on `git archive 270999db scripts test`, with bb7bf9da's bats files | `FC3/repro-270999db` | 1 (only case 6, "--merge into W refuses with GIT_DIR set", fails: status 0, merged) | ~2026-12-04T02:00Z | `FC3/bats-270999db.out` |
| E6 | `timeout 60 bash probe3.sh`: `checkout-index -f` under git_harden's env and under the owner's, for (R1) a repository-config filter chosen by `.gitattributes`, (R2) the same filter chosen by `core.attributesFile`, (R3) a global-config filter | FC3 | 0 | 2026-12-04T02:00:21Z | `FC3/probe3.out` |
| E7 | `timeout 120 bash probe4.sh`: `ls-files -z --stage` plus `grep -z '^160000 '` over a 100k-entry index, three runs | FC3 | 0 | 2026-12-04T02:00:43Z | `FC3/probe4.out` |
| E8 | `git show d76eb925:scripts/build-loop.sh \| sed -n Np` for the seven table lines, and the research doc's failure-pattern grep at HEAD and at d76eb925 | worktree | 0 | 2026-12-04T02:01:29Z | `FC3/lines-fp.out` |

All probes ran in the foreground under `timeout` and finished. A `ps` check before writing this report found no probe or bats process from this replicate still running.

---

## Claim 1: "fails 6 of 7 cases (all but the lfs fast-forward case, which passes on both); on this branch all pass. The GIT_CONFIG case added after review pass 1 also fails without its fix."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated `bats -f 'gate-pin-filter-drivers'` command at d76eb925 and at bb7bf9da, on git 2.39.5. It does not establish behaviour on other git versions.
**Legibility-target:** for-author

Each stated fact holds. In E4, the original seven cases fail except `ok 7 --merge into W in a git-lfs-shaped repository`, and the GIT_CONFIG case (`not ok 3`) fails as well. In E3 every case passes. But the filter now matches nine cases, not eight. bb7bf9da's `--merge into W refuses with GIT_DIR set ... (brief 2026-12-03-gate-pin-filter-drivers, ...)` (`test/scripts/build-loop-merge.bats:89`) also fails at main (`not ok 6`, status 0, merged) and without its fix (E5). Someone who runs the documented reproduction today sees 8 of 9 failing, not the 7 of 8 the paragraph implies. The precise text would add: "the GIT_DIR case added after review pass 2 also fails without its fix (at main and at 270999db)."

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`, `test/scripts/build-loop-merge.bats:89-94`, `FC3/bats-d76eb925.out`, `FC3/bats-270999db.out`, `FC3/bats-full.out`

---

## Claim 2: "`git_harden` ... pins hooks, fsmonitor and `core.attributesFile`, but no filter driver ... The design pass merged at ab327abf ... named five calls."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:9`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the HARDEN list and ab327abf's design doc. It does not establish what the design doc's probes ran.
**Legibility-target:** for-orchestrator-synthesis

`scripts/lib/dev-cycle-read.sh:360`: `HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null log.date=default log.showSignature=false commit.gpgSign=false i18n.logOutputEncoding=UTF-8)`. It has no `filter.` key. In ab327abf's `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:39`: "It pins no filter driver, though: five of the gate's git calls run a repository's filters".

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-371`, `ab327abf:docs/working/research-2026-12-03-git-hooks-config-writes-design.md:39,64`

---

## Claim 3: Site table "line at main" numbers 1642, 2038, 2063, 2073, 2261, 2222, 2187

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:13-19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each cited line at d76eb925. It does not establish that no other line at main runs a filter (Claim 21 covers that).
**Legibility-target:** for-orchestrator-synthesis

E8 prints, for example, `1642:   git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none ...`, `2063:     git -C "$w" checkout-index -f -q -- "$p" ...`, `2187:     elif ! git worktree add -q --lock ...`, `2222:     out="$(git -C "$MAINWT" status --porcelain ...`, and `2261:   if git -c status.showUntrackedFiles=normal worktree remove -- "$p" ...`. Each is the call the row names.

**Evidence:** `FC3/lines-fp.out`

---

## Claim 4: "Confirmed at main by" column (checkout case "main refuses ('git status failed') because the planted process filter ran"; lfs case "main passes a stat-stale file the pin reads raw"; merge, free and dispatch cases "main leaves the clean marker" and so on)

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:13-19`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bats-backed rows. The restore row's "scratch probe" was not re-run here, but Claim 5 shows a smudge filter running in `checkout-index` under the gate env.
**Legibility-target:** for-orchestrator-synthesis

E4 matches each row:
- The planted case: `refuse ...: a self-merge brief needs --check run from a clean checkout ...; git status failed or warned in the checkout`.
- The lfs case: `status 0` and an `ok` verdict where the branch wants the stat refusal.
- The free case: `# the gate ran a filter`.
- The dispatch case: both `clean-ran` and `smudge-ran` listed.
- The merge case: the merge goes through.

**Evidence:** `FC3/bats-d76eb925.out`

---

## Claim 5: "For a filter defined in the repository's own config and chosen by its own attributes, the writes produce what the owner's own git would. The fast-forward writes again (or deletes) every path the restore wrote (restored paths are paths the merge changes)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `checkout-index -f` under git_harden's env against the owner's env, and RESTORE's membership rule. It does not establish real git-lfs behaviour under `GIT_ALLOW_PROTOCOL=none` with hooks off (lfs's post-checkout/post-merge hooks do not run in the gate), or the ff's behaviour on paths it fails part way through.
**Legibility-target:** for-orchestrator-synthesis

In E6, R1 (repository config with repository attributes) prints `owner=content gate=content`. A path enters RESTORE only when the merge changes it: `elif [[ -n "${CHANGED[${x:3}]-}" ]]; then ... RESTORE+=("${x:3}")` (`scripts/build-loop.sh:2023-2024`, excerpt ends :2024; enclosing `edits()` continues to :2033, read). The ff then moves W from `MAIN_SHA` to `NEW` (`scripts/build-loop.sh:2149`), which rewrites or deletes every path where the two trees differ.

**Evidence:** `FC3/probe3.out`, `scripts/build-loop.sh:2018-2033`, `scripts/build-loop.sh:2135-2152`

---

## Claim 6: "`-c` splits at the first `=`, so a driver named `a=b` would pin the wrong key (tested)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `git -c` parsing on 2.39.5. It does not cover `--config-env`.
**Legibility-target:** for-orchestrator-synthesis

E1 P3: `git -c 'filter.a=b.clean='` shows up as `command line:	filter.a b.clean=`, that is, key `filter.a` with value `b.clean=`.

**Evidence:** `FC3/probe1.out`

---

## Claim 7: Name source: run "with `GIT_CONFIG` unset (git config alone reads that legacy variable's one file in place of the repository's ...), at the call's own directory (includes and `config.worktree` counted ...), plus each populated submodule below it, since status recurses into submodules and git passes the pairs to that child (probed, tested)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the GIT_CONFIG asymmetry, pair pass-through to a submodule's status, and the include case in the bats run. `config.worktree` was not probed separately; it is read by the same plain `git config` call.
**Legibility-target:** for-orchestrator-synthesis

E1:
- P2a: under an empty `GIT_CONFIG`, `git config --get-regexp '^filter\.'` gives `rc=1` and no names.
- P2b: with `env -u GIT_CONFIG` it lists `filter.x.clean filter.x.required`.
- P2c: `git status` under the same `GIT_CONFIG` still ran the repository's clean filter.

E2 P4b: a parent status with env pins for `filter.sub.*` ran no submodule filter (`ran: []`), while the owner's status had run it (P4a). The include case passes in E3 (`ok 56 --check runs no filter driver planted in ... an include`).

**Evidence:** `FC3/probe1.out`, `FC3/probe2.out`, `FC3/bats-full.out`, `scripts/build-loop.sh:1065`

---

## Claim 8: "`clean`, `smudge`, `process` empty (git treats an empty command as no filter) and `required=false`, without which `filter.lfs.required=true` makes status exit 128"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 status with these pins. It does not establish other git versions.
**Legibility-target:** for-orchestrator-synthesis

E1:
- P1b: with the three pins, status exits 0 and runs nothing.
- P1c: with `required=true` and empty pins, `exit 128 (fatal: a.t: clean filter 'x' failed)`.
- P1d: with `required=false` added, `exit 0`.

**Evidence:** `FC3/probe1.out`

---

## Claim 9: "A failed name read refuses (`FGIT_WHY`), never runs the call unpinned (H2); tested with a git shim."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:41`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git config exit ≥2, ls-files failure and grep exit ≥2 in fgit. It does not establish behaviour if `$GATE_TMP` is unwritable (the redirect fails, rc>1, and fgit refuses, which also fails closed).
**Legibility-target:** for-orchestrator-synthesis

`[[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }` (`scripts/build-loop.sh:1066`). The shim test passes in E3 (`ok 58 --check refuses, naming the gap ...`).

**Evidence:** `scripts/build-loop.sh:1057-1086`, `test/scripts/build-loop-check.bats:1036-1043`, `FC3/bats-full.out`

---

## Claim 10: "In `wt_base` the call is inside `$(...)`, so a failed read surfaces as that function's existing 'git status or check-ignore failed' refusal."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:42`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers wt_base's whole body. It does not establish the wording a reader gets when the cause is a stray variable rather than a failed read; that also surfaces as this generic line (see Claim 12).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:2298-2300
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
```
(excerpt ends :2300; enclosing `wt_base()` continues to :2305, read). fgit's 125 becomes `rc=128`, and FGIT_WHY, set in the subshell, is lost.

**Evidence:** `scripts/build-loop.sh:2280-2305`

---

## Claim 11: "fgit refuses when `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` or `GIT_COMMON_DIR` is set (`stray_vars`, as the state gate): its name reads would follow the variable while a submodule's status drops it and runs its own filter unpinned"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal and the follow/drop mechanism, with an absolute `GIT_DIR`. It does not establish which modes reach fgit (Claim 12).
**Legibility-target:** for-orchestrator-synthesis

`k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }` (`scripts/build-loop.sh:1062`). E2:
- P4c: `GIT_DIR=<parent> git -C sub config` lists the parent's `filter.par.clean`.
- P4d: a parent status under that `GIT_DIR` ran the submodule's own clean filter (`sub-clean-ran`).
- P7b: the extracted fgit returns `rc=125` with `GIT_DIR is set in the caller's environment, ...`.

**Evidence:** `scripts/build-loop.sh:1024`, `scripts/build-loop.sh:1062`, `FC3/probe2.out`

---

## Claim 12: "`--merge`, `--land-cycle`, `--start` and `--prompt` did not refuse these before."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the "before" half (executed for `--merge`, static for the others) and the paths by which these modes now reach fgit. It does not establish whether the paths that still do not refuse are harmful; that is the security critic's call.
**Legibility-target:** for-author

The "before" half holds. In E5 (270999db), `--merge --approved` with `GIT_DIR` set exits 0 and merges. The startup refusal covers only `state`, `free-worktrees`, `worktree-base` and `health-prep`: `if [[ "$MODE" == state || "$MODE" == free-worktrees || "$MODE" == worktree-base || "$MODE" == health-prep ]]; then caller_gate || exit 2; fi` (`scripts/build-loop.sh:1131`).

The sentence follows the fix, so a reader takes it to mean these modes refuse now. That is true only where they reach fgit:
- `--merge` and `--land-cycle` refuse only when the default branch is checked out in W (`if [[ -n "$w" ]]; then ... fgit "$w" ...`, `scripts/build-loop.sh:2104-2115`).
- `--start` and `--prompt` refuse only on the default-directory path that calls `wt_base` (`elif [[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]] && ! wt_base; then`, `scripts/build-loop.sh:2259`), and then with the generic "git status or check-ignore failed" text (Claim 10). With `--dir`, or a `--prompt` that reuses a worktree, they do not refuse.

The precise text would name that coverage.

**Evidence:** `scripts/build-loop.sh:1131`, `scripts/build-loop.sh:2104-2115`, `scripts/build-loop.sh:2229-2271`, `FC3/bats-270999db.out`

---

## Claim 13: "git_harden sets `GIT_CONFIG_GLOBAL=/dev/null`, so a filter defined only in the owner's global config ... is read by no gate call. The fast-forward ... then writes lfs pointer files where the owner's own git writes content"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `checkout-index` (the same smudge path the ff's checkout uses) under the gate env. It does not run a real ff with real git-lfs.
**Legibility-target:** for-orchestrator-synthesis

`export GIT_CONFIG_COUNT="$c" ... GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:370`). In E6, R3 (global config filter, repository attributes) prints `owner=content gate=pointer`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:362-371`, `FC3/probe3.out`

---

## Claim 14: "Cost: fgit lists the whole index (and each populated submodule's) even for `wt_base`'s status limited to `.worktrees`; about 0.03 s per 100k entries after the grep pre-filter"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:49`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers ls-files plus grep on a 100k-entry index on this host. It does not measure a slow filesystem or a large `.git/config`.
**Legibility-target:** for-orchestrator-synthesis

fgit takes no pathspec: `git -C "$d" ls-files -z --stage > "$GATE_TMP/fs"` (`scripts/build-loop.sh:1071`). E7: three runs of 0.023, 0.025 and 0.024 s for 100,000 entries. Confidence is Medium only because timing depends on the host.

**Evidence:** `scripts/build-loop.sh:1070-1077`, `FC3/probe4.out`

---

## Claim 15: "False refusal: under the pin git reads a filtered file whose stat changed (or is racily clean ...) raw ... the checkout, merge and free refusals now end with the way forward ... In `wt_base` ... the note is lost"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:53`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the racily-clean read, the owner's refresh, and the three call sites that append FGIT_NOTE. It does not establish how often this fires in real use.
**Legibility-target:** for-orchestrator-synthesis

E1:
- P6a: a file committed in the same second reads ` M b.t` under the pin (with `GIT_OPTIONAL_LOCKS=0`, as the gate runs).
- P6b: the owner's status runs the filter and is clean.
- P6c: the pinned status is clean after that refresh.

The note is appended at `scripts/build-loop.sh:1720` (`...(git status)$FGIT_NOTE"`), `:2031` (`...:$bad$FGIT_NOTE"`) and `:2341` (`why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"`). wt_base never reads `FGIT_NOTE` (paraphrased — no quote available because the claim covers the absence of a reference in `scripts/build-loop.sh:2280-2305`).

**Evidence:** `FC3/probe1.out`, `scripts/build-loop.sh:1720`, `scripts/build-loop.sh:2031`, `scripts/build-loop.sh:2341`, `scripts/lib/dev-cycle-read.sh:370`

---

## Claim 16: "Other config families: ... `diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; `log.showSignature` and `commit.gpgSign` pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the gate_git diff call sites found by grep, the HARDEN list and `GIT_ALLOW_PROTOCOL`. It does not establish that no other config family exists that git runs in these calls (an open-ended negative).
**Legibility-target:** for-orchestrator-synthesis

`gate_git diff --numstat --diff-algorithm=minimal --no-ext-diff --no-textconv --text "$1" "$2"` (`scripts/build-loop.sh:1496`), and the same flags at `:1505` and `:2564`. HARDEN holds `log.showSignature=false commit.gpgSign=false` (`scripts/lib/dev-cycle-read.sh:360`), and git_harden exports `GIT_ALLOW_PROTOCOL=none` (`:370`). A `merge --ff-only` performs no content merge, so no merge driver runs (paraphrased — no quote available because this is git's documented behaviour, not code in the repo).

**Evidence:** `scripts/build-loop.sh:1496,1505,2564`, `scripts/lib/dev-cycle-read.sh:360,370`

---

## Claim 17: "Failure-pattern grep: FP-030, FP-051, FP-052, FP-055, FP-084, FP-113, FP-127, FP-162, FP-174, FP-178, FP-185, FP-188, FP-207" with the stated grep command

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:58-60`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's ID set at HEAD and at d76eb925. It does not judge relevance.
**Legibility-target:** for-orchestrator-synthesis

E8 gives the identical 13-ID list at both commits. FP-188 (`hardened-git-log-in-a-checkout-still-honours-repo-local-i18n-logOutputEncoding`) and FP-113 (`every-existing-clone-fails-the-new-pre-run-gate cause:overbroad-guard`) match the descriptions given (`docs/failure-patterns.md:330`, `:255`).

**Evidence:** `FC3/lines-fp.out`, `docs/failure-patterns.md:255,330`

---

## Claim 18: --check usage header: refuses on "the filter drivers it pins off or the submodules it reads them from unreadable"; "git status runs with no filter driver, so a filtered file it must hash again (its timestamps changed, or it was just written) reads as modified unless its raw bytes match, and the line then says so."

**Location:** `scripts/build-loop.sh:405-413`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the checkout refusal's FGIT_WHY and FGIT_NOTE paths. It does not establish the line for a filtered file whose filter is defined only in global config (no pin, so no note; that file is read raw anyway).
**Legibility-target:** for-orchestrator-synthesis

`|| { CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"; return 1; }` and `... (git status)$FGIT_NOTE"` (`scripts/build-loop.sh:1719-1720`). Both lines pass in E3: `ok 55` (the timestamp case expects `"$STAT$FNOTE"`) and `ok 58` (both FGIT_WHY texts). The racily-clean case is shown in Claim 15.

**Evidence:** `scripts/build-loop.sh:1710-1721`, `test/scripts/build-loop-check.bats:988-1002,1036-1043`, `FC3/bats-full.out`

---

## Claim 19: --merge usage header: "or git status fails or warns there (it runs with no filter driver: a filtered file it must hash again reads as modified unless its raw bytes match, and the line then says so) or the filter drivers it pins off or the submodules it reads them from are unreadable"

**Location:** `scripts/build-loop.sh:614-618`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers W's status and the tracked-edits refusal it feeds. "The line" is the tracked-edits refusal (`edits`), not the "git status failed or warned" line, which never carries the note. A raw-modified file at a path the merge does not change causes no refusal at all.
**Legibility-target:** for-orchestrator-synthesis

`|| { MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"; return 1; }` (`scripts/build-loop.sh:2115`). Then `MERGE_WHY="$in has tracked edits the land can neither carry nor restore:$bad$FGIT_NOTE"` (`:2031`). E3 `ok 103` expects `... restore: shared.txt$FNOTE`.

**Evidence:** `scripts/build-loop.sh:2018-2033`, `scripts/build-loop.sh:2104-2116`, `test/scripts/build-loop-merge.bats:74-87`, `FC3/bats-full.out`

---

## Claim 20: --free-worktrees "kept BRANCH DIR: WHY" covers "the filter drivers it pins off or the submodules it reads them from unreadable (or a variable that points git elsewhere set)"

**Location:** `scripts/build-loop.sh:714-717`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the parenthesised stray-variable case only; the unreadable-drivers and unreadable-submodules part is reachable and correct. It does not judge whether free_one's FGIT_WHY branch is otherwise worth keeping.
**Legibility-target:** for-author

`--free-worktrees` never prints a kept line for a stray variable. The top level refuses such a variable before any worktree is read: `if [[ "$MODE" == state || "$MODE" == free-worktrees || ... ]]; then caller_gate || exit 2; fi` (`scripts/build-loop.sh:1131`). `free_one` runs only later, from the mode body (`"") free_one "$p" "$b" "$lk" ;;`, `:2422`). E3 runs the existing case `ok 134 ... a GIT_DIR-style variable refuses before anything is read`, which asserts `status 2` and `refuse state GIT_DIR: ...` (`test/scripts/build-loop-free.bats:142-148`). The same header's closing sentence already gives the real outcome ("or, as for --state, a refuse state line from the state gate, default_gate or a GIT_DIR-style variable set in the caller's environment", `:723-727`). Fix: drop "(or a variable that points git elsewhere set)" from the kept line. bb7bf9da added it.

**Evidence:** `scripts/build-loop.sh:711-727`, `scripts/build-loop.sh:1131`, `scripts/build-loop.sh:2338-2343`, `test/scripts/build-loop-free.bats:142-148`, `FC3/bats-full.out`

---

## Claim 21: "fgit pins every filter driver off in the calls that only read a work tree ... A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and the worktree add of --start and --prompt."

**Location:** `scripts/build-loop.sh:986-990`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every git call in `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` that grep finds reading or writing a work tree. It does not cover gate_repo's calls (no attributes there) or a caller's `git -c filter...` pair, which comes after fgit's pairs and would override them (caller-owned, H1-neutral).
**Legibility-target:** for-orchestrator-synthesis

The grep for `status|diff|add|checkout|checkout-index|reset|stash|hash-object|update-index|merge|read-tree|restore|switch|worktree add/remove` outside comments shows:
- the four `fgit` sites (`:1718`, `:2114`, `:2298`, `:2338`);
- the three plain writes, `git -C "$w" checkout-index -f -q -- "$p"` (`:2139`), `... merge --ff-only -q "$NEW"` (`:2149`) and `git worktree add -q --lock ...` (`:2263`);
- `gate_git hash-object --no-filters` (`:1586`, `:2029`, `:2044`, `:2055`, `:2136`);
- `git diff-index --cached` (`:2771`, `:3044`), which reads index against tree, not the work tree.

`check-ignore`, `ls-files --stage`, `rev-parse` and `worktree lock/unlock/list` read no file content (paraphrased — no quote available because this is the result of a grep over two files with no matching filter-capable call).

**Evidence:** `scripts/build-loop.sh:1718,2114,2139,2149,2263,2298,2338`, `scripts/build-loop.sh:2771,3044`, `scripts/lib/dev-cycle-read.sh:513,1293`

---

## Claim 22: "For a filter in the repository's own config ..., chosen by the repository's own attributes, each writes the content the owner's own git would ... A filter in global or system config, or chosen by core.attributesFile, no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:990-996`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three config/attribute sources via `checkout-index`. It does not establish real git-lfs under the gate env, or system attributes (`GIT_ATTR_NOSYSTEM=1` drops those too, which the comment does not mention).
**Legibility-target:** for-orchestrator-synthesis

E6: R1 `owner=content gate=content`, R2 (`core.attributesFile`) `owner=content gate=pointer`, R3 (global config) `owner=content gate=pointer`. The cause: `core.attributesFile=/dev/null` in HARDEN (`scripts/lib/dev-cycle-read.sh:360`) and `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`:370`). Pass 2's attribute-source qualifier (pass-2 Claim 19) is now present.

**Evidence:** `FC3/probe3.out`, `scripts/lib/dev-cycle-read.sh:360,370`

---

## Claim 23: "The ff writes again (or deletes) every path the restore wrote, so a pin on the restore would not keep the filter off those paths."

**Location:** `scripts/build-loop.sh:996-998`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers RESTORE's membership and the ff target. It does not cover an ff that fails part way (a stated residual).
**Legibility-target:** for-orchestrator-synthesis

The reasoning is the same as Claim 5. RESTORE holds only paths in `CHANGED` (`scripts/build-loop.sh:2023-2024`). The restore runs `checkout-index` at `:2139` and is followed directly by `merge --ff-only -q "$NEW"` at `:2149` (excerpt context `land()` `:2063-2153`, read whole).

**Evidence:** `scripts/build-loop.sh:2018-2033`, `scripts/build-loop.sh:2135-2152`

---

## Claim 24: "stray_vars: ... checkout_gate and caller_gate refuse them."

**Location:** `scripts/build-loop.sh:1020-1023`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the callers of `stray_vars` in the script. It does not cover `scripts/d6.sh`, which has its own copy of the list.
**Legibility-target:** for-author

Since bb7bf9da, `fgit` also calls `stray_vars` and refuses on it: `k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY=...; return 125; }` (`scripts/build-loop.sh:1062`). The three callers are `caller_gate` (`:1031`), `fgit` (`:1062`) and `checkout_gate` (`:1713`). The precise version would say "checkout_gate, caller_gate and fgit refuse them".

**Evidence:** `scripts/build-loop.sh:1020-1035`, `scripts/build-loop.sh:1062`, `scripts/build-loop.sh:1713-1714`

---

## Claim 25: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused."

**Location:** `scripts/build-loop.sh:1040-1042`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 8, plus the code that builds the pairs.
**Legibility-target:** for-orchestrator-synthesis

`for v in clean= smudge= process= required=false; do pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}"); c=$((c + 1))` (`scripts/build-loop.sh:1080-1081`, excerpt ends inside the loops; `fgit()` continues to :1086, read). E1 P1b, P1c and P1d confirm the behaviour.

**Evidence:** `scripts/build-loop.sh:1079-1086`, `FC3/probe1.out`

---

## Claim 26: "The names come from git config at DIR, includes counted (with GIT_CONFIG unset: git config alone reads that one file in place of the repository's, which would hide every name), and from each populated submodule below it at any depth, whose own status git runs with these pairs."

**Location:** `scripts/build-loop.sh:1042-1046`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the read, the work queue, and pass-through to a submodule's status. Nesting deeper than one level was checked by reading the queue, not by a probe.
**Legibility-target:** for-orchestrator-synthesis

`env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.'` (`:1065`). Each populated gitlink is appended to the same queue, `|| todo+=("$d/$p")` (`:1076`), and the `while [[ ${#todo[@]} -gt 0 ]]` loop (`:1063`) reads it, so depth is unbounded. E2 P7e/P7f: with the submodule unpopulated, 1 ls-files call; populated, 2. Claim 7 covers GIT_CONFIG and pass-through.

**Evidence:** `scripts/build-loop.sh:1057-1086`, `FC3/probe2.out`, `FC3/probe1.out`

---

## Claim 27: "They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='."

**Location:** `scripts/build-loop.sh:1047-1048`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers pair numbering from the exported count and the `-c` split. It does not cover a caller's own `-c` (GIT_CONFIG_PARAMETERS) pairs, which git applies after these.
**Legibility-target:** for-orchestrator-synthesis

`local d="$1" c="${GIT_CONFIG_COUNT:-0}"` (`:1058`), with `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`:1085`). git_harden exports `GIT_CONFIG_COUNT="$c"` after appending HARDEN (`scripts/lib/dev-cycle-read.sh:366-370`). With `GIT_CONFIG_COUNT` unset (fgit before git_harden, which never happens in the script), E2 P7d shows that `c` starts at 0 and the pins still work. The split is shown in E1 P3.

**Evidence:** `scripts/build-loop.sh:1058,1085`, `scripts/lib/dev-cycle-read.sh:362-371`, `FC3/probe1.out`, `FC3/probe2.out`

---

## Claim 28: "A read that fails, or a stray_vars variable set (the reads would follow it, a submodule's status would not), sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `scripts/build-loop.sh:1048-1050`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all four refusal returns in fgit. With several stray variables set, FGIT_WHY names only the first, in `stray_vars`' order (E2 P7c names `GIT_WORK_TREE` when `GIT_INDEX_FILE` is also set).
**Legibility-target:** for-orchestrator-synthesis

The returns are at `:1062`, `:1066`, `:1071` and `:1073`, each `...; return 125; }`, and each comes before the final `env ... git "$@"` (`:1085`). E2 P7b and P7c return `rc=125` with FGIT_WHY set. E3 `ok 58` and `ok 104` pass. The follow/drop mechanism is Claim 11.

**Evidence:** `scripts/build-loop.sh:1057-1086`, `FC3/probe2.out`, `FC3/bats-full.out`

---

## Claim 29: "FGIT_NOTE, set when any driver was pinned, is the way forward for a status refusal: git reads a filtered file whose timestamps changed, or that is racily clean, raw, so it can show as modified until the owner's own git status (one that may write the index) refreshes it. It is a fragment starting '; '"

**Location:** `scripts/build-loop.sh:1050-1055`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the note's condition, its text and the refresh. It does not establish that the owner's status always writes the index (it does not with `GIT_OPTIONAL_LOCKS=0` or a read-only `.git`).
**Legibility-target:** for-orchestrator-synthesis

`[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, ..."` (`:1084`). The gate's own status cannot refresh, because of `GIT_OPTIONAL_LOCKS=0` (`scripts/lib/dev-cycle-read.sh:370`). E1 P6a, P6b and P6c confirm the read and the refresh.

**Evidence:** `scripts/build-loop.sh:1084`, `scripts/lib/dev-cycle-read.sh:370`, `FC3/probe1.out`

---

## Claim 30: fgit's gitlink handling: `# Gitlinks only (mode 160000), filtered by grep`, grep exit 0/1 accepted and ≥2 refused, gitlink plus populated test

**Location:** `scripts/build-loop.sh:1070-1077`
**Type:** Error-handling / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers grep's exit codes and the populated test (`.git` file, directory or link). It does not cover a gitlink path that holds a newline; `-z` handles that.
**Legibility-target:** for-orchestrator-synthesis

`rc=0; LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg" || rc=$?` and `[[ "$rc" -le 1 ]] || { FGIT_WHY=...; return 125; }` (`:1072-1073`). E1 P5: no match gives `rc=1`, a match `rc=0`, a missing file `rc=2`. The populated test is `[[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")` (`:1076`), exercised by E2 P7e and P7f.

**Evidence:** `scripts/build-loop.sh:1070-1077`, `FC3/probe1.out`, `FC3/probe2.out`

---

## Claim 31: checkout_gate comment: "a change git status shows (an unmerged path among them), read by fgit with no filter driver ... checkout conversions (autocrlf; filters, read raw) ... are allowed"

**Location:** `scripts/build-loop.sh:1701-1705`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the status call and the lfs case's two outcomes. "Allowed" for filters means passes when the raw read is clean. A stat-stale filtered file refuses, which the usage header states (Claim 18).
**Legibility-target:** for-orchestrator-synthesis

`fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status"` (`:1718`). E3 `ok 55` passes the refreshed lfs checkout and refuses the touched one.

**Evidence:** `scripts/build-loop.sh:1695-1721`, `FC3/bats-full.out`

---

## Claim 32: Call-site wiring: `${FGIT_WHY:-...}` fallback in checkout_gate and land, `$FGIT_NOTE` appended to the checkout and tracked-edits refusals

**Location:** `scripts/build-loop.sh:1719-1720`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers checkout_gate, land and edits. FGIT_WHY is reset at the start of each fgit call (`:1061`), so a git failure after a successful read falls back to the generic text. It does not establish a stale FGIT_NOTE leaking into another mode: edits runs immediately after land's fgit (`:2114-2116`).
**Legibility-target:** for-orchestrator-synthesis

`shift; FGIT_WHY=""; FGIT_NOTE=""` (`:1061`), then `CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"` (`:1719`) and `MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"` (`:2115`). E3 passes `ok 58`, `ok 103` and `ok 104`.

**Evidence:** `scripts/build-loop.sh:1061`, `scripts/build-loop.sh:1718-1720`, `scripts/build-loop.sh:2031`, `scripts/build-loop.sh:2114-2116`, `FC3/bats-full.out`

---

## Claim 33: "fgit: remove's clean check is a git status in the worktree, run with these pairs."

**Location:** `scripts/build-loop.sh:2337`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's `worktree remove`. It does not cover future git versions changing the child.
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 126 merged and clean: worktree remove's clean check runs no filter driver ...` passes. The same case at main (E4 `not ok 8`) reports `the gate ran a filter`, so the child status inherits the env pairs.

**Evidence:** `scripts/build-loop.sh:2338`, `test/scripts/build-loop-free.bats:55-63`, `FC3/bats-full.out`, `FC3/bats-d76eb925.out`

---

## Claim 34: "A failed fgit read ran no git: its reason prints on its own, not as git's." (and the "git refused (...)" shape with the lock note inside)

**Location:** `scripts/build-loop.sh:2339-2343`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the output construction. FGIT_WHY is reachable here only from a failed config, ls-files or grep read, never from a stray variable (see Claim 20). No bats case runs this branch.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:2340-2343
  local pre="git refused (" post=")"
  if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""; else why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"; fi
  git worktree lock --reason "${lk#locked }" "$p" 2>/dev/null || why+="; its lock could not be put back"
  echo "kept $b $p: $pre$why$post"
```
On the git path, FGIT_NOTE and the lock note both sit inside the parentheses.

**Evidence:** `scripts/build-loop.sh:2310-2344`

---

## Claim 35: "lfs_filter: filter.lfs as git lfs install --local writes it (required true; its process key left out, which fgit pins all the same), sed standing in for git-lfs (main stores 'pointer', the checkout 'content'); each command marks a *-ran file."

**Location:** `test/scripts/build-loop-check.bats:969-972`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the helper and fgit's pin of `process` for every seen name. It does not claim the helper matches real git-lfs's exact keys.
**Legibility-target:** for-orchestrator-synthesis

The helper sets clean, smudge (each `touch ...-ran; sed ...`) and `required true`, and no process key (`test/scripts/build-loop-check.bats:973-976`). fgit pins `process=` for every name whatever keys it has (`scripts/build-loop.sh:1080`). The case using it passes in E3 (`ok 55`).

**Evidence:** `test/scripts/build-loop-check.bats:969-977`, `scripts/build-loop.sh:1079-1083`, `FC3/bats-full.out`

---

## Claim 36: --check test names (honest lfs "whose filter the gate does not run"; "runs no filter driver planted in the repository's config, a submodule's or an include, by info/attributes or a .gitattributes, whatever its name"; "pins ... with GIT_CONFIG set"; "refuses, naming the gap ...")

**Location:** `test/scripts/build-loop-check.bats:988`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four cases at `:988`, `:1004`, `:1026` and `:1036`, at HEAD and at main.
**Legibility-target:** for-orchestrator-synthesis

All four pass in E3 (`ok 55`-`ok 58`) and fail at main in E4 (`not ok 1`-`not ok 4`). The planted case's setup covers repository config (`plant`), an include (`a=b.c`, process), a submodule's config (`sub`, chosen by its `.gitattributes`) and `info/attributes`, and its precondition asserts that the owner's status ran each (`test/scripts/build-loop-check.bats:1019-1021`).

**Evidence:** `test/scripts/build-loop-check.bats:988-1043`, `FC3/bats-full.out`, `FC3/bats-d76eb925.out`

---

## Claim 37: "(a process command, which git would run in place of clean, breaks git's protocol once it has marked)"

**Location:** `test/scripts/build-loop-check.bats:1009-1011`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers process taking precedence over clean. It does not establish the exact protocol error text.
**Legibility-target:** for-orchestrator-synthesis

E1 P1a: with both clean and process set, the owner's status ran `process-ran` only. The include's process is `touch ...; cat`, which echoes the handshake instead of answering it.

**Evidence:** `FC3/probe1.out`, `test/scripts/build-loop-check.bats:1013`

---

## Claim 38: "A clean filter that prints main's bytes whatever the file holds: the owner's own git status sees no edit of the same size (a size change alone shows as one)."

**Location:** `test/scripts/build-loop-merge.bats:78-79`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case's setup. It does not separately probe the size short-circuit.
**Legibility-target:** for-orchestrator-synthesis

`base` and `edit` are both 5 bytes with the newline. The case's own precondition `[ -z "$(git -C "$R" status --porcelain --untracked-files=no)" ] && [ -e ".../clean-ran" ]` (`test/scripts/build-loop-merge.bats:82`) passes in E3 (`ok 103`), and at main the merge overwrote the edit (E4 `not ok 5`).

**Evidence:** `test/scripts/build-loop-merge.bats:74-87`, `FC3/bats-full.out`, `FC3/bats-d76eb925.out`

---

## Claim 39: "--merge into W refuses with GIT_DIR set in the caller's environment, before reading W's filter drivers from it (a submodule's status would drop it and run its own filter unpinned; ...)"

**Location:** `test/scripts/build-loop-merge.bats:89`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `--merge --approved` into W. The case has no submodule; the parenthesis is the rationale, verified by E2 P4d. It does not cover `--land-cycle`, `--start` or `--prompt`.
**Legibility-target:** for-orchestrator-synthesis

E3 `ok 104`, E5 (270999db) `not ok 6` with `status 0` and `merged ...`, so the case discriminates the fix. The `rv` brief is review policy, so `checkout_gate`'s own stray-variable check does not pre-empt fgit's.

**Evidence:** `test/scripts/build-loop-merge.bats:89-94`, `FC3/bats-full.out`, `FC3/bats-270999db.out`, `FC3/probe2.out`

---

## Claim 40: Test names of the merge lfs case, the free case and the dispatch case ("as the owner's git would"; "so its view is git's raw one"; "--start's base check runs no clean filter, and the loop's new worktree gets its lfs-shaped files through the smudge filter")

**Location:** `test/scripts/build-loop-dispatch.bats:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `test/scripts/build-loop-dispatch.bats:46`, `test/scripts/build-loop-free.bats:55` and `test/scripts/build-loop-merge.bats:96`. "As the owner's git would" holds for repository config with repository attributes (Claim 22).
**Legibility-target:** for-orchestrator-synthesis

E3 shows `ok 145`, `ok 126` and `ok 105`. E4: the free and dispatch cases fail at main, and the merge lfs case passes at main, as the research doc says.

**Evidence:** `FC3/bats-full.out`, `FC3/bats-d76eb925.out`

---

## Claim 41: 80cadb08 body: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver repository config named ... at main a lying clean filter hid an owner's edit that the fast-forward then overwrote. fgit runs those calls with clean/smudge/process empty and required=false for every driver git config names (includes and submodules counted), as GIT_CONFIG_KEY_n pairs after HARDEN's."

**Location:** commit 80cadb08 (body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four sites and the mechanism. It does not cover the GIT_CONFIG gap that 80cadb08 still had (fixed in 270999db).
**Legibility-target:** for-orchestrator-synthesis

E4 confirms that each read site ran a filter at main and that the edit was overwritten (`not ok 5`). The mechanism is Claims 25-27.

**Evidence:** `FC3/bats-d76eb925.out`, `scripts/build-loop.sh:1057-1086`

---

## Claim 42: 80cadb08 body: "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** commit 80cadb08 (body)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the unqualified claim. True for a repository-config filter chosen by repository attributes.
**Legibility-target:** for-author

E6 R2 and R3 print `owner=content gate=pointer`: a filter in global config, or one chosen by `core.attributesFile`, does not run in the gate's writes. 270999db's body corrects this for global config, and bb7bf9da's Notes record that the wording stays in history because the branch only adds commits. No action is possible on an existing commit. It is listed for completeness.

**Evidence:** `FC3/probe3.out`

---

## Claim 43: 80cadb08 Notes: "divergent design picked 'pin the reads' (Path A)"

**Location:** commit 80cadb08 (Notes)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the research doc. "Path A" is the DD dominance label, not option A ("Pin all seven").
**Legibility-target:** for-orchestrator-synthesis

The research doc: "Path A: B dominates." (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:35`). Option B is "Pin the four read-only calls" (`:30`).

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30,35`

---

## Claim 44: 270999db body: "git config alone honours GIT_CONFIG, which hid every driver name, so the call ran filters unpinned with no refusal; the read now runs under env -u GIT_CONFIG, with a bats case; performance F1: gitlinks are found with grep -z before bash reads them"

**Location:** commit 270999db (body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an empty and a missing GIT_CONFIG file (both give `rc=1`, so no refusal and no names).
**Legibility-target:** for-orchestrator-synthesis

E1: P2a `rc=1` for an empty file, P2d `rc=1` for a missing file, and P2c shows status still running the repository's filter. The fix is `env -u GIT_CONFIG` (`scripts/build-loop.sh:1065`) and the grep is at `:1072`. E3 passes `ok 57`.

**Evidence:** `FC3/probe1.out`, `scripts/build-loop.sh:1065,1072`, `FC3/bats-full.out`

---

## Claim 45: 270999db body: "Correction to 80cadb08's body: the unpinned writes give the content the owner's own git would only for a filter in the repository's own config; a filter in global config no gate call reads, so lfs set up that way already arrives as pointers"

**Location:** commit 270999db (body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the commit text only. The comment and the research doc now carry the full qualifier (Claim 22).
**Legibility-target:** for-author

E6 R3 confirms the global-config half. The "only for a filter in the repository's own config" condition also needs "chosen by the repository's own attributes": E6 R2 (repository config chosen by `core.attributesFile`) gives `gate=pointer`. The pass-2 finding already covers this. bb7bf9da put the qualifier into the comment and doc. Commit history is immutable, so nothing is left to fix.

**Evidence:** `FC3/probe3.out`, `scripts/build-loop.sh:990-996`

---

## Claim 46: 270999db Notes: "wt_base's whole-index scan (perf F3) and the enumeration window (security F2) are deferred residuals, named in the research doc."

**Location:** commit 270999db (Notes)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** True at bb7bf9da (pass 2 found it false at 270999db and d59141d3). It does not establish the residuals' content (Claim 14).
**Legibility-target:** for-orchestrator-synthesis

`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48`: "- Enumeration window: a filter name written ...". `:49`: "- Cost: fgit lists the whole index ... (review pass 1 performance F3, rubric C3)".

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48-49`

---

## Claim 47: bb7bf9da body: "security F1: with an absolute GIT_DIR set, fgit read the filter names from that repository while a submodule's status drops the variable and ran its own filter unpinned; --merge, --land-cycle, --start and --prompt did not refuse it. fgit now refuses when stray_vars prints anything, with a bats case on --merge --approved into W"

**Location:** commit bb7bf9da (body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the before/after mechanism and the bats case. It does not cover the coverage limits of the new refusal in each mode (Claim 12), which the message does not claim.
**Legibility-target:** for-orchestrator-synthesis

E2 P4c and P4d show the mechanism, E5 the before (merged with GIT_DIR set), E3 `ok 104` the after. `scripts/build-loop.sh:1131` shows the four modes are not in the startup refusal.

**Evidence:** `FC3/probe2.out`, `FC3/bats-270999db.out`, `FC3/bats-full.out`, `scripts/build-loop.sh:1062,1131`

---

## Claim 48: bb7bf9da body: "free_one prints a failed fgit read on its own, not inside 'git refused'; usage headers name the submodule-listing refusal, the racily-clean case and, for --merge into W, the raw read; comments and research doc name --prompt and --land-cycle and the repository-attributes condition; research doc names the wt_base whole-index scan residual"

**Location:** commit bb7bf9da (body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each named change is present. Claim 20 is a separate defect in one of these header edits, and Claim 1 is a count the fix left behind.
**Legibility-target:** for-orchestrator-synthesis

The changes are present:
- free_one: `scripts/build-loop.sh:2340-2343` (Claim 34).
- Submodule-listing refusal: "or the submodules it reads them from unreadable" (`:406-407`, `:617-618`, `:714-716`).
- Racily clean: "or it was just written" (`:413`).
- --merge raw read: `:614-616`.
- --prompt and --land-cycle: the comment's "worktree add of --start and --prompt" (`:989-990`), and the research table's `(and --land-cycle)` and `--start, --prompt` (doc `:14-19`).
- Attributes: "chosen by the repository's own attributes" (`:991-992`).
- Cost residual: doc `:49`.

**Evidence:** `scripts/build-loop.sh:405-413,611-618,711-716,986-998,2337-2343`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:13-19,49`

---

## Claims Requiring Attention

### Incorrect
- **Claim 20** (`scripts/build-loop.sh:714-716`): The --free-worktrees kept line promises a case for a "variable that points git elsewhere", which cannot occur. `caller_gate` refuses such a variable at startup (`:1131`) with a `refuse state` line and exit 2 before `free_one` runs. Drop the parenthesis. bb7bf9da added it.
- **Claim 42** (commit 80cadb08 body): "content their own git would" is false for a filter in global config or one chosen by `core.attributesFile`. 270999db corrects it, and the history cannot change, so no action is needed.

### Stale
- (none)

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`): The reproduction's count predates bb7bf9da's GIT_DIR case. The stated command now gives 8 of 9 failing at main, and that case also fails at 270999db. Add one clause.
- **Claim 12** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`): After the fix, these modes refuse only on paths that reach fgit: --merge and --land-cycle with W, and --start and --prompt on the default-directory `wt_base` path, with the generic "git status or check-ignore failed" text. With `--dir`, a reused worktree or no W, they still do not refuse.
- **Claim 24** (`scripts/build-loop.sh:1020-1023`): stray_vars' comment lists checkout_gate and caller_gate as the refusers; fgit now refuses too.
- **Claim 45** (commit 270999db): The correction lacks the attribute-source qualifier. The code comment and doc now carry it, so nothing is left to fix.

### Unverifiable
- (none). Real git-lfs behaviour under the gate env (no global config, hooks off, `GIT_ALLOW_PROTOCOL=none`) was not run. It is named in the Scope fields of Claims 5 and 22 as not established, not verdicted.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a code-fact-check report saved at the output path below, in the code-fact-check skill's format, first line `Commit: bb7bf9da`, every claim tagged with a Legibility-target, ending with a Goal-Alignment Note.

**Answered:** I checked all 9 areas of the brief:
1. state_gate block: "three calls alone" was enumerated across the script and the lib. The owner's-git, global/attributesFile and ff-rewrite claims were verified with executed probes (E6).
2. fgit's doc comment: every sentence was probed (E1, E2), including `-c` splitting, GIT_CONFIG, required=false, pass-through to the submodule's status and racily clean.
3. fgit's code: grep exit codes, the populated test, and `GIT_CONFIG_COUNT` continuation and unset.
4. Usage headers: --check and --merge are verified. The --free-worktrees kept-line addition is Incorrect (Claim 20).
5. Call-site wiring and wt_base: verified.
6. Research doc: the table and residuals are verified, and the cost figure was measured (0.024 s per 100k). The reproduction count is now behind by one case.
7. Commit messages: as in pass 2, plus bb7bf9da's body, which is verified.
8. Test names and comments: verified by a full run of the four bats files at HEAD (157/157), at main and at 270999db.
9. bb7bf9da's additions: the stray_vars refusal is correct and the bats case discriminates the fix.

Legitimate callers: the script never sets GIT_DIR and the like for its own calls (GATE_ENV goes only to `gate_git` through `env`, `:1421-1426`), and the full suite passes, so the refusal breaks no existing caller or test. Pass-2 findings A4 (headers), A5 (GIT_DIR), A6 (270999db Notes) and the attribute qualifier are fixed and present.

**Out of scope:** code quality and design merit (the critics' job); hostile-author filters (S1); whether the remaining paths without a stray-variable refusal (Claim 12) matter for security, which is the security critic's call; git versions other than 2.39.5; real git-lfs network behaviour.

**Escalate:** nothing blocking. Claim 20 is an author-side usage-header wording error in bb7bf9da: it describes an unreachable kept line, and the code behaves safely, refusing at startup. Claims 1, 12 and 24 are doc or comment qualifiers. None refutes a mechanism the gate relies on.

**Questions/Decisions:** whether to fix Claim 20's parenthesis (and optionally Claims 1, 12 and 24) before landing, or accept them as recorded. All are one-line wording edits with no code change.
