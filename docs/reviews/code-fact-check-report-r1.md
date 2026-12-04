Commit: bb7bf9da

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (claude-workflows)
**Scope:** branch fix/gate-pin-filter-drivers, `git diff d76eb925..bb7bf9da` (scripts/build-loop.sh, test/scripts/build-loop-{check,merge,free,dispatch}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md) and the commit messages of 80cadb08, 270999db and bb7bf9da. Final confirming pass (pass 3), replicate r1 of k=3.
**Checked:** 2026-12-03
**Total claims checked:** 26
**Summary:** 20 verified, 4 mostly accurate, 1 stale, 1 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first. The nearest logged pattern is the `GIT_CONFIG_COUNT` / `board.sh` entry: a claim read off a function without reading its caller's startup. The same check applied here turned up Claim 13: a kept-line cause in `--free-worktrees`' header that the mode's own startup (`caller_gate`) makes unreachable. It is a recurrence of that shape (a lib-level refusal claimed for a caller that refuses earlier), not a fabricated symbol, so the log is not extended.

Execution provenance (all runs in `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc1/`, git 2.39.5, bats from /usr/bin; `head/` = `git archive bb7bf9da`, `main/` = `git archive d76eb925` with the branch's four bats files copied in):

- E1: `cd head && timeout 900 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats`, exit 0, 2026-12-04T01:58:25Z (`logs/run-ts.txt`); output `logs/bats-head.txt`. 9 of 9 ok.
- E2: the same command in `main/`, exit 1; output `logs/bats-main.txt`. 8 of 9 fail; only "--merge into W in a git-lfs-shaped repository" passes.
- E3: `timeout 120 ../probe.sh "$T"` (git behaviour probes P1-P6, a fresh mktemp dir under `probe/`), exit 0, 2026-12-04T01:59:00Z; script `probe.sh`, output `logs/probe.txt`.
- E4: a one-off bats case (copy of free.bats' setup) running `GIT_DIR="$R/.git" bash "$BL" --free-worktrees`, 2026-12-04T02:00:23Z; output `logs/probe-free-gitdir.txt` (the case ends in `false` on purpose to print; the file was removed after).
- E5: `cd head && timeout 1500 bats -j 4 test/scripts/build-loop-{check,merge,free,dispatch}.bats`; exit 0, started 2026-12-04T01:59:51Z (`logs/bats-full-ts.txt`); output `logs/bats-full-head.txt`. 157 of 157 ok.

---

## Claim 1: "Reproduction: `bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats` run against main's `scripts/build-loop.sh` ... fails 6 of 7 cases (all but the lfs fast-forward case, which passes on both); on this branch all pass. The GIT_CONFIG case added after review pass 1 also fails without its fix."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`
**Type:** Reference / Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stated command at bb7bf9da against a d76eb925 copy (E1, E2); does not establish which of the failures at main fail for the reason each case's name gives beyond the eight failure messages read in `logs/bats-main.txt`.

The command as written now selects 9 cases, not 7 (or 8 with the GIT_CONFIG case): bb7bf9da added "--merge into W refuses with GIT_DIR set in the caller's environment ..." (`test/scripts/build-loop-merge.bats:89`), whose name carries the same brief tag. At main it fails too: E2 shows `status 0` and a `merged docs/working/briefs/2026-10-01-x.md ...` line where the case wants a refusal. So main fails 8 of 9 (the lfs fast-forward case is still the one that passes on both), and the branch passes 9 of 9 (E1). The doc names the GIT_CONFIG addition but not the GIT_DIR one. Precise version: "fails 8 of 9 cases (all but the lfs fast-forward case ...); the GIT_CONFIG and GIT_DIR cases added by review passes 1 and 2 are among the failures."

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`, `test/scripts/build-loop-merge.bats:89-94`, `logs/bats-head.txt`, `logs/bats-main.txt`

---

## Claim 2: Site table line numbers at main (1642, 2038, 2063, 2073, 2261, 2222, 2187) and the "Confirmed at main by" column

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:17-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each cited line at d76eb925 and that each named bats case fails at main as the column says; does not establish the "scratch probe" row for `checkout-index` (no artefact cited), which was not re-run.

`git show d76eb925:scripts/build-loop.sh` at each number (static) gives the named call, e.g. `1642:   git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status" ...`, `2261:   if git -c status.showUntrackedFiles=normal worktree remove -- "$p" ...`, `2222:     out="$(git -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" ...`, `2187:     elif ! git worktree add -q --lock ...`. E2's failures match the column: the plant case refuses with "git status failed or warned in the checkout" (the planted process filter ran); the lfs honest case gets `ok` where the stale file should refuse; the merge case prints `merged ...` (`path ... M shared.txt`) where W's edit should stop it; the free case lists `clean-ran`; the dispatch case lists `clean-ran`.

**Evidence:** d76eb925:`scripts/build-loop.sh:1642`, `:2038`, `:2063`, `:2073`, `:2187`, `:2222`, `:2261`; `logs/bats-main.txt`

---

## Claim 3: Site table Mode column, "`wt_base` (2222) ... `--start`, `--prompt`", and the false-refusal residual "In `wt_base` (`--start`, `--prompt`) the call runs inside `$(...)`, so the note is lost"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:24`, `:59`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every caller of `wt_base` at bb7bf9da; does not establish how often `--worktree-base` runs in the dev cycle.

`wt_base` has two callers, not one mode pair. Dispatch (`--start`, `--prompt`) calls it for a default DIR:

```bash
# scripts/build-loop.sh:2259
    elif [[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]] && ! wt_base; then x="$WT_BASE_WHY; give --dir"
```

and `--worktree-base` calls it directly:

```bash
# scripts/build-loop.sh:3150-3153 (excerpt of the worktree-base) case arm; arm continues to :3154 — read)
    state_start
    wt_of "" || { echo "refuse worktree-base: the worktrees could not be listed"; exit 2; }
    wt_base || { echo "refuse worktree-base: $WT_BASE_WHY"; exit 2; }
    echo "ok $WT_BASE"
```

So the pinned `wt_base` status (`scripts/build-loop.sh:2298`) and its lost-note false refusal ("git does not ignore everything in $b ...") also reach `--worktree-base`. Precise version: "`--start`, `--prompt`, `--worktree-base`" in both places. The same omission was fixed for `--prompt` and `--land-cycle` in pass 2 (rubric C15).

**Evidence:** `scripts/build-loop.sh:2259`, `:2280-2304`, `:3150-3154`; `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:24,59`

---

## Claim 4: "The fast-forward writes again (or deletes) every path the restore wrote (restored paths are paths the merge changes)"; also the state_gate comment "The ff writes again (or deletes) every path the restore wrote, so a pin on the restore would not keep the filter off those paths"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:36`; `scripts/build-loop.sh:996-998`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the RESTORE membership rule in `edits` and that the fast-forward moves W from MAIN_SHA to NEW; does not establish ordering under a concurrent write between the restore and the ff, nor the `update-ref` (no W) path, where no restore runs.

`edits` adds a path to RESTORE only on the branch where the merge changes it:

```bash
# scripts/build-loop.sh:2023-2024 (excerpt; edits() runs :2018-2033 — read)
    elif [[ -n "${CHANGED[${x:3}]-}" ]]; then
      if [[ "${x:0:1}" == " " ]] && recoverable "$1" "${x:3}"; then RESTORE+=("${x:3}"); else bad+=" $(showpath "${x:3}")"; fi
```

`checkout-index -f` then writes HEAD's (MAIN_SHA's) index entry (`:2139`), and `merge --ff-only -q "$NEW"` (`:2149`) moves W to NEW, whose tree differs from MAIN_SHA at every CHANGED path, so git rewrites or deletes each restored path.

**Evidence:** `scripts/build-loop.sh:2018-2033`, `:2136-2152`

---

## Claim 5: Smaller choices: "`-c` splits at the first `=`, so a driver named `a=b` would pin the wrong key (tested)"; "git config alone reads that legacy variable's one file in place of the repository's"; "includes and `config.worktree` counted"; "status recurses into submodules and git passes the pairs to that child (probed, tested)"; "`clean`, `smudge`, `process` empty (git treats an empty command as no filter) and `required=false`, without which `filter.lfs.required=true` makes status exit 128"; "A failed name read refuses (`FGIT_WHY`) ... tested with a git shim"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:44-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5's behaviour for each named mechanism (E3) and the shim case (E1 case 4); does not establish `config.worktree` (not probed: the include half was) or behaviour on other git versions.

E3 (`logs/probe.txt`) shows: `git -c 'filter.a=b.c.clean=X'` lists `filter.a b.c.clean=X` (the key splits at the first `=`), while the env pair lists `filter.a=b.c.clean X`; `GIT_CONFIG=../empty.cfg git config --get-regexp '^filter\.'` exits 1 with no names while `env -u GIT_CONFIG` lists them; an `include.path` file's `filter.inc.clean` is listed; status with only `clean=` pinned and `required=true` prints `fatal: a.t: clean filter 'lfs' failed` and exits 128, and with `required=false` exits 0 with no marker; a submodule's clean filter runs under the parent's plain status and does not under the env pairs. The shim case passes on the branch (E1 ok 4).

**Evidence:** `logs/probe.txt` (P1-P5), `logs/bats-head.txt`, `test/scripts/build-loop-check.bats:1036-1044`

---

## Claim 6: "In `wt_base` the call is inside `$(...)`, so a failed read surfaces as that function's existing 'git status or check-ignore failed' refusal."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rc path in `wt_base` for any non-zero fgit return (125 included); does not establish the message a caller of `--worktree-base` sees beyond the "refuse worktree-base: " prefix (Claim 3).

```bash
# scripts/build-loop.sh:2298-2300 (excerpt; wt_base() runs :2280-2305 — read)
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
```

FGIT_WHY is set in the `$(...)` subshell only, and rc becomes 128, so the generic text is what prints.

**Evidence:** `scripts/build-loop.sh:2280-2305`

---

## Claim 7: "fgit refuses when `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` or `GIT_COMMON_DIR` is set (`stray_vars`, as the state gate): its name reads would follow the variable while a submodule's status drops it and runs its own filter unpinned (final review security F1). `--merge`, `--land-cycle`, `--start` and `--prompt` did not refuse these before."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:49`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the refusal, git's dropping of GIT_DIR for a submodule's status (E3 P5), name reads following GIT_DIR, and which modes ran `caller_gate` at main; does not establish a relative GIT_DIR's resolution under `git -C`.

```bash
# scripts/build-loop.sh:1062 (excerpt; fgit() runs :1057-1086 — read)
  k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }
```

E3 P5: with `GIT_DIR` set to the parent's absolute git dir, the submodule's clean marker appears (`GIT_DIR abs set, unpinned: [p5-sub]`), so the child ran in the submodule's own repository; with `GIT_DIR` pointing at another repository, `git -C . config --get-regexp '^filter\.'` exits 1 with no names and `ls-files --stage` lists no gitlink. Mode coverage: the startup gate runs `caller_gate` only for `state`, `free-worktrees`, `worktree-base` and `health-prep` (`scripts/build-loop.sh:1131`), and `--check` refuses the variables only in `checkout_gate` (`:1713-1714`), so the four named modes did not refuse them. E2 shows main merging with `GIT_DIR` set (case 6).

**Evidence:** `scripts/build-loop.sh:1024`, `:1057-1086`, `:1131`, `:1710-1721`; `logs/probe.txt` (P5); `logs/bats-main.txt`

---

## Claim 8: Residuals: global lfs config "read by no gate call"; enumeration window; cost "about 0.03 s per 100k entries"; "A smudge or process filter that fails ... or hangs can stop the fast-forward part way through W, as at main"; "A filter still runs in the three write calls"; other config families ("`diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; `log.showSignature` and `commit.gpgSign` pinned")

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:53-60`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the HARDEN pairs and git_harden's exports, the gate diffs' flags and the absence of transport; does not establish the 0.03 s timing (taken from the pass-1 performance review, not re-measured) or the hang behaviour (not run). The `--worktree-base` omission in this section's false-refusal bullet is Claim 3.

```bash
# scripts/lib/dev-cycle-read.sh:360
HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null log.date=default log.showSignature=false commit.gpgSign=false i18n.logOutputEncoding=UTF-8)
```

```bash
# scripts/lib/dev-cycle-read.sh:371 (last line of git_harden(), :362-372 — read)
  export GIT_CONFIG_COUNT="$c" GIT_LITERAL_PATHSPECS=1 GIT_NO_REPLACE_OBJECTS=1 GIT_OPTIONAL_LOCKS=0 GIT_ATTR_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none
```

The gate's diffs carry `--no-ext-diff --no-textconv` (`scripts/build-loop.sh:1496`, `:1505`, `:2564`). The three write calls are unpinned git calls (`:2139`, `:2149`, `:2263`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-372`, `scripts/build-loop.sh:1496,1505,2139,2149,2263,2564`

---

## Claim 9: `--check` usage header: "... or git status failing or warning, or the filter drivers it pins off or the submodules it reads them from unreadable ... git status runs with no filter driver, so a filtered file it must hash again (its timestamps changed, or it was just written) reads as modified unless its raw bytes match, and the line then says so."

**Location:** `scripts/build-loop.sh:403-418`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers checkout_gate's three refusal texts and the E1 cases exercising them; does not establish the "just written" (racily clean) arm by execution (it is git's documented racy-entry rule, read statically).

```bash
# scripts/build-loop.sh:1718-1720 (last lines of checkout_gate(), :1710-1721 — read)
  fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status" 2>"$GATE_TMP/err" && [[ ! -s "$GATE_TMP/err" ]] \
    || { CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"; return 1; }
  [[ ! -s "$GATE_TMP/status" ]] || { CHECKOUT_WHY="the checkout's index or tracked files differ from that commit (git status)$FGIT_NOTE"; return 1; }
```

E1 case 1 (`coref "$STAT$FNOTE"` after `touch -d '2001-01-01' a.bin`) and case 4 (both shim refusals) pass.

**Evidence:** `scripts/build-loop.sh:403-418`, `:1710-1721`; `test/scripts/build-loop-check.bats:988-1003,1036-1044`; `logs/bats-head.txt`

---

## Claim 10: `--merge` header: "or git status fails or warns there (it runs with no filter driver: a filtered file it must hash again reads as modified unless its raw bytes match, and the line then says so) or the filter drivers it pins off or the submodules it reads them from are unreadable"

**Location:** `scripts/build-loop.sh:614-618`
**Type:** Behavioral / Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which of land's refusal lines carry FGIT_NOTE; does not establish anything about `--land-cycle`'s own lines beyond its shared `land` call.

The parenthetical hangs on "git status fails or warns there", but that refusal never carries the note:

```bash
# scripts/build-loop.sh:2114-2115 (excerpt; land() runs :2063-2153 — read)
    fgit "$w" -C "$w" status --porcelain=v1 -z --untracked-files=no > "$GATE_TMP/wstatus" 2>"$GATE_TMP/err" && [[ ! -s "$GATE_TMP/err" ]] \
      || { MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"; return 1; }
```

The note rides the tracked-edits refusal in `edits`:

```bash
# scripts/build-loop.sh:2031 (excerpt; edits() runs :2018-2033 — read)
  [[ -z "$bad" ]] || { MERGE_WHY="$in has tracked edits the land can neither carry nor restore:$bad$FGIT_NOTE"; return 1; }
```

and a raw-read file refuses only at a path the merge changes whose bytes `recoverable` rejects; at a path the merge leaves alone it is carried, with no refusal (`:2022-2025`). The mechanism and the "line then says so" conclusion are right; the clause sits on the wrong item. Precise version: attach the parenthetical to "has any other tracked edit at a path the merge changes".

**Evidence:** `scripts/build-loop.sh:609-618`, `:2018-2033`, `:2114-2116`; `test/scripts/build-loop-merge.bats:74-87`

---

## Claim 11: `--free-worktrees` kept line: "the filter drivers it pins off or the submodules it reads them from unreadable (or a variable that points git elsewhere set), or git refused (a change or an untracked file, say)"

**Location:** `scripts/build-loop.sh:714-716`
**Type:** Error-handling
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the "(or a variable that points git elsewhere set)" kept-line cause under `--free-worktrees`; does not affect the unreadable-drivers and git-refused causes, which free_one does print as kept lines (`:2338-2343`).

No kept line ever names a stray variable: `--free-worktrees` runs `caller_gate` at startup, before `free_worktrees`, and exits 2 on one:

```bash
# scripts/build-loop.sh:1131
if [[ "$MODE" == state || "$MODE" == free-worktrees || "$MODE" == worktree-base || "$MODE" == health-prep ]]; then caller_gate || exit 2; fi
```

E4 (`logs/probe-free-gitdir.txt`): `GIT_DIR="$R/.git" bash "$BL" --free-worktrees` prints `status=2` and `out=refuse state GIT_DIR: set in the caller's environment, so git can read another repository, work tree, index or object store`. That outcome is already in this header's closing sentence ("a refuse state line from the state gate, default_gate or a GIT_DIR-style variable set in the caller's environment", `:726-727`), so the parenthetical sends a reader parsing kept lines to a line that never comes. fgit's stray_vars branch is unreachable from free_one. Precise version: drop "(or a variable that points git elsewhere set)" from the kept line.

**Evidence:** `scripts/build-loop.sh:714-716`, `:726-727`, `:1131`, `:2306-2344`, `:3144-3148`; `logs/probe-free-gitdir.txt`

---

## Claim 12: state_gate comment: "fgit pins every filter driver off in the calls that only read a work tree ... A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and the worktree add of --start and --prompt. For a filter in the repository's own config (git lfs install --local, nbstripout --install), chosen by the repository's own attributes, each writes the content the owner's own git would ... A filter in global or system config, or chosen by core.attributesFile, no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:982-998`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a grep of every git call in build-loop.sh that touches a work tree, and E1's write-path cases; does not establish the owner-equivalence of the writes for hooks git-lfs installs (post-checkout/post-merge are pinned off by `core.hooksPath=/dev/null`, which affects lfs lockable-file permissions, not content).

The grep for git calls that read or write a work tree (status, checkout-index, merge, worktree add/remove, hash-object, diff without `--cached`; paraphrased — no quote available because the claim covers the absence of other such calls) finds only the seven site-table calls. Every other is index-only (`diff-index --cached` at `:2771`, `:3044`), object-only, `hash-object --no-filters` through `gate_git` (`:2028`, `:2042`), or `check-ignore` (`:2299`, `:2381`). Four of the seven run through fgit (`:1718`, `:2114`, `:2298`, `:2338`). The three writes are plain git (`:2139`, `:2149`, `:2263`). E1 case 7 (W's `b.bin` holds `content`, smudge ran) and case 9 (`$W/a.bin` = content, smudge ran, clean did not) pass. Global/system/attributesFile: HARDEN pins `core.attributesFile=/dev/null`, and git_harden exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ATTR_NOSYSTEM=1` (quoted in Claim 8).

**Evidence:** `scripts/build-loop.sh:982-998`, `:1718`, `:2114`, `:2139`, `:2149`, `:2263`, `:2298`, `:2338`, `:2771`, `:3044`; `scripts/lib/dev-cycle-read.sh:360-372`; `logs/bats-head.txt`

---

## Claim 13: stray_vars comment: "checkout_gate and caller_gate refuse them."

**Location:** `scripts/build-loop.sh:1020-1023`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers every caller of stray_vars; does not establish anything about the comment's other sentence (the honest-slip examples).

The callers are now three: `caller_gate` (`:1031`), `checkout_gate` (`:1713`) and, new in bb7bf9da, `fgit`:

```bash
# scripts/build-loop.sh:1062 (excerpt; fgit() runs :1057-1086 — read)
  k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }
```

Precise version: "checkout_gate, caller_gate and fgit refuse them."

**Evidence:** `scripts/build-loop.sh:1020-1035`, `:1062`, `:1713`

---

## Claim 14: fgit doc comment: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false ... The names come from git config at DIR, includes counted (with GIT_CONFIG unset ...), and from each populated submodule below it at any depth, whose own status git runs with these pairs. A name written between this read and the call is not pinned ... They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='. A read that fails, or a stray_vars variable set (the reads would follow it, a submodule's status would not), sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `scripts/build-loop.sh:1036-1050`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers fgit's whole body against E3's git behaviour and E1's cases; does not establish depth-2+ submodule recursion by execution (the loop is read; only depth 1 ran) or a caller running with GIT_CONFIG_COUNT unset (git_harden always exports it before any fgit call).

```bash
# scripts/build-loop.sh:1058, 1065-1066, 1071-1077, 1079-1085 (excerpts; fgit() runs :1057-1086 — read)
  local d="$1" c="${GIT_CONFIG_COUNT:-0}" k p rc v
    rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
    rc=0; LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg" || rc=$?
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
      pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}"); c=$((c + 1))
  env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"
```

E3: git config exits 1 on no match (so `-le 1` is right), grep exits 1 on no match and 2 on an unreadable file; the gitlink record is `160000 <sha> 0<TAB>sub`, so `${k#*$'\t'}` yields the path. Pairs start at git_harden's count and so outrank the repository's config; `GIT_CONFIG_COUNT` is always set in this process by git_harden (`scripts/lib/dev-cycle-read.sh:371`, quoted in Claim 8). Every refusal path returns before the final `env ... git`. The stray_vars parenthetical is Claim 7's executed result (P5).

**Evidence:** `scripts/build-loop.sh:1036-1086`; `logs/probe.txt`; `logs/bats-head.txt` (cases 2-4, 6)

---

## Claim 15: fgit doc comment: "FGIT_NOTE, set when any driver was pinned, is the way forward for a status refusal: git reads a filtered file whose timestamps changed, or that is racily clean, raw, so it can show as modified until the owner's own git status (one that may write the index) refreshes it. It is a fragment starting '; ', for the end of a refusal."

**Location:** `scripts/build-loop.sh:1050-1055`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers when FGIT_NOTE is set and its three consumers; does not establish that it reaches `--start`/`--worktree-base` (it does not: Claims 3, 6).

```bash
# scripts/build-loop.sh:1084 (excerpt; fgit() runs :1057-1086 — read)
  [[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"
```

Consumers: `:1720` (checkout), `:2031` (land's edits), `:2341` (free_one, inside the parentheses). The gate's own status cannot refresh the index because git_harden exports `GIT_OPTIONAL_LOCKS=0` (Claim 8), so "one that may write the index" matches. E1 cases 1 and 5 match the full FNOTE text.

**Evidence:** `scripts/build-loop.sh:1084`, `:1720`, `:2031`, `:2341`; `test/scripts/build-loop-check.bats:997-999`; `test/scripts/build-loop-merge.bats:85`; `logs/bats-head.txt`

---

## Claim 16: checkout_gate comment: "a change git status shows (an unmerged path among them), read by fgit with no filter driver ... checkout conversions (autocrlf; filters, read raw) ... are allowed"

**Location:** `scripts/build-loop.sh:1702-1708`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers checkout_gate's body; does not establish that the floor walk reads a filtered path's bytes the same way (it reads main's blob, per the comment's next clause, not re-checked).

checkout_gate's status runs through fgit (quoted in Claim 9), and no refusal tests for a filter's presence.

**Evidence:** `scripts/build-loop.sh:1696-1721`

---

## Claim 17: free_one comments: "fgit: remove's clean check is a git status in the worktree, run with these pairs." and "A failed fgit read ran no git: its reason prints on its own, not as git's."

**Location:** `scripts/build-loop.sh:2337`, `:2339`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the env pairs reaching remove's child status (E3 P6, E1 case 8) and free_one's two output shapes; does not establish that the FGIT_WHY shape is reachable via stray vars (it is not: Claim 11), only via a failed config or ls-files read.

```bash
# scripts/build-loop.sh:2338-2343 (last lines of free_one(), :2310-2344 — read)
  if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then echo "freed $b $p"; return 0; fi
  local pre="git refused (" post=")"
  if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""; else why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"; fi
  git worktree lock --reason "${lk#locked }" "$p" 2>/dev/null || why+="; its lock could not be put back"
  echo "kept $b $p: $pre$why$post"
```

E3 P6: `git worktree remove` with the env pairs exits 0 with no clean marker; E1 case 8 (freed, no `*-ran`) passes. Output is `kept B P: FGIT_WHY[; its lock ...]` or `kept B P: git refused (ERR[FGIT_NOTE][; its lock ...])`, as bb7bf9da's body says.

**Evidence:** `scripts/build-loop.sh:2306-2344`; `logs/probe.txt` (P6); `logs/bats-head.txt`

---

## Claim 18: lfs_filter comment: "filter.lfs as git lfs install --local writes it (required true; its process key left out, which fgit pins all the same), sed standing in for git-lfs (main stores 'pointer', the checkout 'content'); each command marks a *-ran file. FNOTE: the way forward a status refusal then adds."

**Location:** `test/scripts/build-loop-check.bats:978-987`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the helper's keys and that fgit pins `process` for any seen name (`:1080`) and that FNOTE equals FGIT_NOTE byte for byte; does not establish git-lfs's exact `install --local` output (external tool, not installed; it writes clean, smudge, process and required, per its documentation).

The helper sets clean, smudge and required (`git config filter.lfs.required true`, `:985`), and fgit's loop `for v in clean= smudge= process= required=false` pins process for every seen name. FNOTE (`:987`) matches `scripts/build-loop.sh:1084`, which E1 case 1 confirms.

**Evidence:** `test/scripts/build-loop-check.bats:978-987`; `scripts/build-loop.sh:1079-1084`; `logs/bats-head.txt`

---

## Claim 19: check.bats test names and comments: "whose filter the gate does not run"; "Not racily clean (an entry as new as the index git hashes again, raw under the pin)"; "a process command, which git would run in place of clean, breaks git's protocol once it has marked"; "with GIT_CONFIG set ..., which git config alone reads in place of the repository's config"; "refuses, naming the gap, when it cannot read the filter drivers it pins or list the submodules"

**Location:** `test/scripts/build-loop-check.bats:988-1044`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each case passing on the branch and failing at main (E1, E2) and the git behaviours behind the comments (E3); does not establish the process-protocol breakage beyond the case's own `|| true` around the owner's status.

All four pass on the branch and fail at main (E1 ok 1-4; E2 not ok 1-4). The GIT_CONFIG behaviour is E3 P3. The case asserts no `*-ran` file after `cook`, which covers "whose filter the gate does not run".

**Evidence:** `test/scripts/build-loop-check.bats:988-1044`; `logs/bats-head.txt`, `logs/bats-main.txt`, `logs/probe.txt`

---

## Claim 20: dispatch.bats test name: "--start's base check runs no clean filter, and the loop's new worktree gets its lfs-shaped files through the smudge filter, as the owner's git would"

**Location:** `test/scripts/build-loop-dispatch.bats:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `--start` with a default DIR; does not establish `--prompt` or `--worktree-base`, which reach the same `wt_base` call (Claim 3) but have no case of their own.

E1 ok 9; E2 not ok 9 with `clean-ran` listed.

**Evidence:** `test/scripts/build-loop-dispatch.bats:46-56`; `logs/bats-head.txt`, `logs/bats-main.txt`

---

## Claim 21: free.bats test name: "worktree remove's clean check runs no filter driver, a git-lfs one with required true included, so its view is git's raw one"

**Location:** `test/scripts/build-loop-free.bats:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the freed outcome with no marker; does not establish a kept outcome caused by a raw read (no case).

E1 ok 8; E2 not ok 8 (`clean-ran`).

**Evidence:** `test/scripts/build-loop-free.bats:55-63`; `logs/bats-head.txt`, `logs/bats-main.txt`

---

## Claim 22: merge.bats: "A clean filter that prints main's bytes whatever the file holds: the owner's own git status sees no edit of the same size (a size change alone shows as one)"; test names "... a planted clean filter cannot hide an edit the fast-forward would overwrite; the way forward is named", "--merge into W refuses with GIT_DIR set ..., before reading W's filter drivers from it (a submodule's status would drop it and run its own filter unpinned ...)", "... the fast-forward writes W's new files through the smudge filter, as the owner's git would"

**Location:** `test/scripts/build-loop-merge.bats:74-106`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three cases on the branch and at main and the GIT_DIR mechanism (E3 P5); does not establish the GIT_DIR refusal for `--land-cycle`, `--start` or `--prompt` (no case; same fgit line).

E1 ok 5-7. At main (E2) case 5 merges (`path ... M shared.txt`) and case 6 merges; case 7 passes on both. The case's own setup check asserts the owner's status is empty with `clean-ran` present, which is the "sees no edit" premise.

**Evidence:** `test/scripts/build-loop-merge.bats:74-106`; `logs/bats-head.txt`, `logs/bats-main.txt`, `logs/probe.txt`

---

## Claim 23a: 80cadb08 body: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver repository config named ... at main a lying clean filter hid an owner's edit that the fast-forward then overwrote. fgit runs those calls with clean/smudge/process empty and required=false for every driver git config names (includes and submodules counted), as GIT_CONFIG_KEY_n pairs after HARDEN's."

**Location:** commit 80cadb08
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the claims against main (E2) and the branch; does not establish the GIT_CONFIG case, which 80cadb08's fgit missed (fixed in 270999db).

E2 cases 2, 5, 8, 9 fail at main as described; fgit's pin loop is quoted in Claim 14.

**Evidence:** `logs/bats-main.txt`; `scripts/build-loop.sh:1079-1085`

---

## Claim 23b: 80cadb08 body: "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** commit 80cadb08
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the condition under which the claim holds; does not reopen the disposition (rubric A7: the branch is only added to, and 270999db's body carries the correction).

True only for a filter in the repository's own config, chosen by the repository's own attributes. git_harden reads no global or system config and pins `core.attributesFile=/dev/null` (quoted in Claim 8), so lfs set up by plain `git lfs install` arrives as pointers. 270999db's "Correction to 80cadb08's body" paragraph states this. History cannot change without a rewrite.

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-372`; commit 270999db body

---

## Claim 24: 270999db body: "security F1: git config alone honours GIT_CONFIG, which hid every driver name, so the call ran filters unpinned with no refusal; the read now runs under env -u GIT_CONFIG, with a bats case; performance F1: gitlinks are found with grep -z before bash reads them"; Correction paragraph; Notes "wt_base's whole-index scan (perf F3) and the enumeration window (security F2) are deferred residuals, named in the research doc"

**Location:** commit 270999db
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each claim at bb7bf9da (the Notes line was false at 270999db and is true now; rubric A6); does not re-run the performance timing.

E3 P3 shows git config reading only GIT_CONFIG's file; E2 case 3 fails at main ("the gate ran a filter") and passes on the branch; `env -u GIT_CONFIG` and `grep -z '^160000 '` are at `scripts/build-loop.sh:1065`, `:1072` (quoted in Claim 14). The research doc names both residuals: "Enumeration window" (`:54`) and "Cost: fgit lists the whole index ... even for `wt_base`'s status" (`:55`).

**Evidence:** `scripts/build-loop.sh:1065,1072`; `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54-55`; `logs/probe.txt`, `logs/bats-main.txt`

---

## Claim 25: bb7bf9da body: "with an absolute GIT_DIR set, fgit read the filter names from that repository while a submodule's status drops the variable and ran its own filter unpinned; --merge, --land-cycle, --start and --prompt did not refuse it. fgit now refuses when stray_vars prints anything, with a bats case on --merge --approved into W; free_one prints a failed fgit read on its own, not inside 'git refused'; usage headers name the submodule-listing refusal, the racily-clean case and, for --merge into W, the raw read; comments and research doc name --prompt and --land-cycle and the repository-attributes condition; research doc names the wt_base whole-index scan residual, which makes 270999db's Notes line true."

**Location:** commit bb7bf9da
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each listed change being present and behaving as stated (E1, E2, E3); does not establish the changes' completeness: the `--worktree-base` omission (Claim 3), the misplaced `--merge` parenthetical (Claim 10) and the unreachable `--free-worktrees` kept cause (Claim 11) are separate findings.

The GIT_DIR case uses `--approved Q-001` (`test/scripts/build-loop-merge.bats:91`) and passes (E1 ok 6), failing at main (E2). The submodule-listing refusal is in the `--check` (`:405-406`), `--merge` (`:617-618`) and `--free-worktrees` (`:714-715`) headers. "or it was just written" is in `--check`'s (`:411`). The raw read is in `--merge`'s (`:614-616`). The state_gate comment names `--prompt` and "chosen by the repository's own attributes" (`:990-992`). The site table names `--land-cycle` and `--prompt` (`:19-25`).

**Evidence:** `scripts/build-loop.sh:403-418,609-618,711-716,982-998,2337-2343`; `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:17-25,55`; `logs/bats-head.txt`, `logs/bats-main.txt`

---

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`scripts/build-loop.sh:714-716`): the `--free-worktrees` kept line lists "(or a variable that points git elsewhere set)", but `caller_gate` at `:1131` refuses that at startup with a `refuse state` line (E4), so no kept line ever names it. Drop the parenthetical.

### Stale
- **Claim 1** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`): the reproduction now selects 9 cases; main fails 8 of 9 (the GIT_DIR case added in bb7bf9da fails there too, unmentioned).

### Mostly Accurate
- **Claim 3** (`research ...:24`, `:59`): `wt_base` is also reached by `--worktree-base` (`scripts/build-loop.sh:3152`); the Mode column and the false-refusal residual name only `--start`, `--prompt`.
- **Claim 10** (`scripts/build-loop.sh:614-618`): the "line then says so" parenthetical hangs on "git status fails or warns", whose line carries no note; it belongs to the tracked-edit-at-a-changed-path item.
- **Claim 13** (`scripts/build-loop.sh:1020-1023`): stray_vars' comment names checkout_gate and caller_gate as refusers; fgit is now a third.
- **Claim 23b** (commit 80cadb08): lfs "content their own git would" holds only for repository-local config and attributes; already corrected by 270999db (rubric A7).

### Unverifiable
- None.

---

## Goal-Alignment Note

**Success criterion (restated verbatim):** a code-fact-check report saved at the output path below, in the code-fact-check skill's format, first line `Commit: bb7bf9da`, every claim tagged with a Legibility-target, ending with a Goal-Alignment Note.

**Answered:** Every comment, doc line, test name and commit-message claim in the brief's nine areas was checked against bb7bf9da, by execution where git behaviour or a gate outcome was the subject (E1-E4). The bb7bf9da fixes are present and behave as stated (Claims 7, 14, 17, 25). The stray_vars refusal breaks no legitimate caller I could find: the script's own GIT_DIR/GIT_OBJECT_DIRECTORY settings live only in GATE_ENV, which `gate_git`/`union_git` pass via `env` to their own calls and never export (`scripts/build-loop.sh:1418-1456`); and E5, the full four-file bats run at bb7bf9da (157 cases), passes with no failure, so no existing case sets one of the variables before a pinned call. Five findings on the branch's own text, all wording, none blocking: one Incorrect (Claim 11), one Stale (Claim 1), three Mostly accurate on the branch's own text (Claims 3, 10, 13), plus the known 80cadb08 history item (Claim 23b, rubric A7).

**Out of scope:** code quality, whether the four-read/three-write split is the right design, and hostile-author filters (S1). The pass-1 performance timing (0.03 s per 100k entries) was not re-measured.

**Escalate:** none at blocking grade. Claim 11 is the only Incorrect: a header line that promises an output that cannot occur. It is a one-phrase fix if pass 3 takes fixes, else a rubric row.

**Questions/Decisions:** Claim 3's `--worktree-base` gap is the same shape as rubric C15 (fixed for `--prompt`/`--land-cycle` in pass 2). The orchestrator may want to fold it into C15's row rather than open a new one.
