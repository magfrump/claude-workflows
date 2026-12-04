Commit: d59141d3

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (claude-workflows)
**Scope:** branch fix/gate-pin-filter-drivers, `git diff d76eb925..d59141d3` — scripts/build-loop.sh, test/scripts/build-loop-{check,merge,free,dispatch}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md, commit messages of 80cadb08 and 270999db (final confirming pass, replicate r1 of k=3)
**Checked:** 2026-12-03
**Total claims checked:** 31
**Summary:** 25 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first. No claim here matches a logged pattern. The nearest one is "`build-loop.sh --check-answer` claimed": a name asserted without running it. Every command or call this branch names was run or grepped (see Claims 3, 8 and 13).

Execution provenance. All runs happened in the scratch dir `S=/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review2/fc1`, git 2.39.5, with no network. Nothing was written to the worktree except this report.

- **E1 (branch):** cwd `$S/br`, a `git archive d59141d3 scripts test` copy. Command: `timeout 900 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats`. Ran 2026-12-04T01:37:23Z, exit 0, 8 of 8 ok. Output: `$S/bats-br.log`.
- **E2 (main):** cwd `$S/main80`, a `git archive d76eb925 scripts test` copy with the branch's four bats files copied in. Same command. Ran 2026-12-04T01:37:23Z, exit 1. Cases 1-5, 7 and 8 failed; case 6 passed. Output: `$S/bats-main80.log`.
- **E3 (fix removed):** cwd `$S/nofix`, the branch copy with `env -u GIT_CONFIG ` deleted from fgit. Command: `timeout 300 bats -f 'GIT_CONFIG set' test/scripts/build-loop-check.bats`. Ran 2026-12-04T01:37:42Z, exit 1 ("the gate ran a filter"). Output: `$S/bats-nofix.log`.
- **E4 (full files):** cwd `$S/br`. Command: `timeout 1500 bats test/scripts/build-loop-{check,merge,free,dispatch}.bats`. Ran 2026-12-04T01:37:50Z, exit 1, 154 of 156 ok. The two failures, #89 (rubric_parse reads real `docs/reviews/` rubrics) and #141 (reads `skills/dev-cycle/SKILL.md`), come from the archive copy, which has no `docs/` or `skills/`. They are not branch defects. Output: `$S/bats-full.log`.
- **E5 (git probes):** cwd `$S/p1`, command `timeout 60 ./probe1.sh`, ran 2026-12-04T01:38:07Z, exit 0. It covers GIT_CONFIG, the empty pins, required, process vs clean, the `-c` split and racy-clean. Script: `$S/p1/probe1.sh`. Output: `$S/p1/probe1.out`.
- **E6 (git probes):** cwd `$S/p2`, command `timeout 60 ./probe2.sh`, ran 2026-12-04T01:38:48Z, exit 0. It covers the ff clean/smudge runs, the checkout-index smudge, submodule pairs and config.worktree. Output: `$S/p2/probe2.out`.
- **E7 (failing smudge):** cwd `$S/p3`, command `timeout 60 ./probe3.sh`, ran 2026-12-04T01:40:14Z, exit 0. A failing required smudge during `merge --ff-only`. Output: `$S/p3/probe3.out`.
- **E8 (wt_base read failure):** cwd `$S/br`. A temporary copy of build-loop-dispatch.bats got one appended case, run with `timeout 300 bats -f 'fc1 probe' test/scripts/zz-fc1-probe.bats` (the copy was then deleted). The case puts a git shim on PATH that fails `--get-regexp ^filter\.` with exit 3, then runs `dsp --start "$B"`. Ran 2026-12-04T01:40:08Z, exit 0. Output: `$S/bats-wtbase.log`.

---

## Claim 1: "fails 6 of 7 cases (all but the lfs fast-forward case, which passes on both); on this branch all pass. The GIT_CONFIG case added after review pass 1 also fails without its fix."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 8 cases matching `gate-pin-filter-drivers`, run against main's script (d76eb925) and against the branch, plus the GIT_CONFIG case run against the branch with only `env -u GIT_CONFIG` removed. Does not establish the cases' outcomes on another git version (2.39.5 here).
**Legibility-target:** for-orchestrator-synthesis

The branch passes all 8 cases (E1). Main fails 7 of 8 (E2): the 7 original cases minus the lfs ff case (`ok 6 --merge into W in a git-lfs-shaped repository ...`), plus the GIT_CONFIG case. That makes 6 of 7 for the original set. Removing the fix makes the GIT_CONFIG case fail with `# the gate ran a filter` (E3).

**Evidence:** `$S/bats-br.log`, `$S/bats-main80.log`, `$S/bats-nofix.log`, `scripts/build-loop.sh:1053`

---

## Claim 2: "`git_harden` ... pins hooks, fsmonitor and `core.attributesFile`, but no filter driver ... The design pass merged at ab327abf ... named five calls. This pass found seven"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:15`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers HARDEN's key list and the design doc's five-call list at ab327abf. Does not establish anything about calls outside `scripts/build-loop.sh` (see Claim 13 for the enumeration).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/lib/dev-cycle-read.sh:360
HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null log.date=default log.showSignature=false commit.gpgSign=false i18n.logOutputEncoding=UTF-8)
```

The key list holds no `filter.` key. `git log -1 ab327abf` is "Merge branch 'docs/git-hooks-config-writes-design'". Its research doc says "runs in five of the gate's git calls" (`docs/working/research-2026-12-03-git-hooks-config-writes-design.md:199-204`) and lists both statuses, checkout-index, the ff and worktree remove. That list has no wt_base and no worktree add.

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-371`, `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:199-204`

---

## Claim 3: Site table — line numbers at main (1642, 2038, 2063, 2073, 2261, 2222, 2187) and the "Confirmed at main by" column

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:17-25`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each line number in `git show d76eb925:scripts/build-loop.sh` and each confirmation the column cites, reproduced by E2, E6 and E7. Does not establish that main's ff actually overwrote the edit in the merge case: main merged, but no test line shows W's file content (medium on that sub-point). The Mode column is Claim 4.
**Legibility-target:** for-orchestrator-synthesis

`rg` over main's file gives `1642: git status --porcelain=v1 -z ...`, `2038: git -C "$w" status ...`, `2063: git -C "$w" checkout-index -f -q -- "$p"`, `2073: ... merge --ff-only -q "$NEW"`, `2187: elif ! git worktree add -q --lock ...`, `2222: out="$(git -C "$MAINWT" status --porcelain ...`, and `2261: if git -c status.showUntrackedFiles=normal worktree remove -- "$p"`.

E2 output confirms each cited behaviour at main:
- check: `refuse ...; git status failed or warned in the checkout`.
- lfs check: `status 0` / `ok ...` where the branch refuses.
- merge: `status 0` / `merged ...`.
- free: `/tmp/bats-run-.../clean-ran` / `the gate ran a filter`.
- dispatch: the `clean-ran` and `smudge-ran` markers.

E6 shows the restore's smudge (`== P4c checkout-index -f runs smudge` → `smudge-ran`). E6 also shows the ff running clean on a stat-stale unchanged path (`P4a` → `clean-ran`).

**Evidence:** `git show d76eb925:scripts/build-loop.sh` lines 1642, 2038, 2063, 2073, 2187, 2222, 2261; `$S/bats-main80.log`; `$S/p2/probe2.out`

---

## Claim 4: Site table Mode column — `wt_base` and `worktree add` as `--start`; the land rows as `--merge` into W

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:17-25`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which modes reach `wt_base`, `dispatch`'s `worktree add` and `land`. Does not establish anything new about behaviour: the pin and non-pin are the same in every mode.
**Legibility-target:** for-author

`dispatch` serves both `--start` and `--prompt`. When `--prompt` finds the branch with no worktree, it takes the else branch, which runs `wt_base` and `worktree add`:

```bash
# scripts/build-loop.sh:2243-2251 (excerpt; enclosing dispatch() runs 2217-2259 — read)
  else
    [[ -n "$DIR" || -z "$MAINWT" ]] || DIR="$MAINWT/$WT_BASE_NAME/wt-$stem"
    ...
    elif [[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]] && ! wt_base; then x="$WT_BASE_WHY; give --dir"
    ...
    elif ! git worktree add -q --lock --reason "$reason" "$DIR" "$br" > "$GATE_TMP/add" 2>&1; then
```

`land` is also reached from `--land-cycle`: `land cycle || { echo "refuse HEAD: $MERGE_WHY"; ...` (`scripts/build-loop.sh:3052`). The column should read "--start, --prompt" for the two dispatch rows and "--merge, --land-cycle" for the three land rows. The same `--start`-only wording appears in the state_gate comment (Claim 11b).

**Evidence:** `scripts/build-loop.sh:2217-2259`, `scripts/build-loop.sh:3036-3053`

---

## Claim 5: "at main a planted clean filter that prints main's bytes hid an owner's edit from the W status, and the fast-forward then overwrote it"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers main merging despite the edit, with the lying clean filter in place: the test's own precondition asserts that the owner's status is empty and the filter ran. Does not establish the overwrite by direct observation: the failing test's output does not print W's file. The overwrite is inferred from main's `merged` line plus the ff rewriting a changed path (E6 P4b). Hence Medium.
**Legibility-target:** for-orchestrator-synthesis

At main, E2 case 5 printed `# status 0` and `# merged docs/working/briefs/2026-10-01-x.md ...` with `path ... M shared.txt`. The merge changes `shared.txt`, so the ff writes it (paraphrased — no quote available because the overwrite is inferred from the merge line and git's ff behaviour, not printed by the test).

**Evidence:** `$S/bats-main80.log` (case 5), `test/scripts/build-loop-merge.bats:74-86`, `$S/p2/probe2.out`

---

## Claim 6: "The fast-forward writes again (or deletes) every path the restore wrote (restored paths are paths the merge changes)" (also the state_gate comment, `scripts/build-loop.sh:986-988`)

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:36`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `edits` putting only `CHANGED` paths in RESTORE, `CHANGED` being MAIN_SHA→merge-tree on both land callers, and the ff writing a changed path through smudge. Does not establish the ff's behaviour once a smudge fails part way (Claim 9).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:2011-2012 (excerpt; enclosing edits() runs 2006-2021 — read)
    elif [[ -n "${CHANGED[${x:3}]-}" ]]; then
      if [[ "${x:0:1}" == " " ]] && recoverable "$1" "${x:3}"; then RESTORE+=("${x:3}"); else bad+=" $(showpath "${x:3}")"; fi
```

`CHANGED` comes from `gate_git diff-tree ... "$MAIN_SHA" "$tree"` (`:1879`, `:1906`) or `... "$MAIN_SHA" "$r"` (`:3042`, `:3051`). The ff goes from MAIN_SHA to NEW, whose tree is that tree (`:2118`), so it rewrites or deletes every such path. E6 P4b: an ff over a changed path ran the smudge (`smudge-ran`).

**Evidence:** `scripts/build-loop.sh:1879-1906`, `scripts/build-loop.sh:2006-2021`, `scripts/build-loop.sh:2117-2139`, `scripts/build-loop.sh:3042-3051`, `$S/p2/probe2.out`

---

## Claim 7: Smaller choices — "`-c` splits at the first `=`"; "git config alone reads that legacy variable's one file in place of the repository's"; "includes and `config.worktree` counted"; "status recurses into submodules and git passes the pairs to that child"; "`clean`, `smudge`, `process` empty (git treats an empty command as no filter) and `required=false`, without which `filter.lfs.required=true` makes status exit 128"; "A failed name read refuses ... tested with a git shim"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:44-47`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each git behaviour on git 2.39.5, by direct probe. Does not establish the same behaviour on other git versions, or with a real git-lfs binary (none is installed).
**Legibility-target:** for-orchestrator-synthesis

E5 output:
- `-c` split: `git -c 'filter.a=b.c.clean='` reads back as key `filter.a`, value `b.c.clean=`.
- GIT_CONFIG: with `GIT_CONFIG=<empty file>`, `git config --get-regexp '^filter\.'` printed no names, while `git status` still printed `clean-ran`.
- Empty pins: clean/smudge/process empty → `rc=0` / `none-ran`.
- required: with `filter.f.required true` and only the empty pins, `fatal: a.txt: clean filter 'f' failed` / `rc=128`. Adding `required=false` → `rc=0` / `none-ran`.

E6 output:
- Submodule pairs: unpinned `sub-ran`; pinned via `GIT_CONFIG_KEY_n` → `none`.
- config.worktree: `--get-regexp` listed `filter.wt.clean`, set with `git config --worktree`.

The shim case is E1 case 4 (`ok 4 --check refuses, naming the gap ...`).

**Evidence:** `$S/p1/probe1.out`, `$S/p2/probe2.out`, `$S/bats-br.log`, `test/scripts/build-loop-check.bats:1035-1043`

---

## Claim 8: "In `wt_base` the call is inside `$(...)`, so a failed read surfaces as that function's existing 'git status or check-ignore failed' refusal."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a config-read failure in fgit under `--start`'s default directory. Does not establish the ls-files or grep failure paths in wt_base: they are static only, but take the same `|| rc=128` route.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:2286-2288 (excerpt; enclosing wt_base() runs 2268-2293 — read)
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
```

E8 printed `STATUS=2` and `refuse docs/working/briefs/2026-10-01-x.md: git could not say whether it ignores /tmp/bats-run-JosG6N/test/1/repo/.worktrees (git status or check-ignore failed); give --dir`.

**Evidence:** `scripts/build-loop.sh:2268-2293`, `$S/bats-wtbase.log`

---

## Claim 9: Residuals — "git_harden sets `GIT_CONFIG_GLOBAL=/dev/null`, so a filter defined only in the owner's global config ... is read by no gate call"; "A smudge or process filter that fails ... or hangs can stop the fast-forward part way through W, as at main"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:52-54`
**Type:** Configuration / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the global-config exclusion (static) and a failing required smudge during `merge --ff-only` (executed). Does not establish the hang case, which was not run, or that the "lfs pointers arrive" consequence holds with a real git-lfs.
**Legibility-target:** for-orchestrator-synthesis

The global-config exclusion comes from git_harden's export line: `export GIT_CONFIG_COUNT="$c" ... GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:370`). E7: an ff adding `0.txt`, `m.bin` and `z.txt`, with the lfs smudge set to `exit 1` and `required true`, gave `fatal: m.bin: smudge filter lfs failed` / `ff rc=128` / HEAD not moved. `0.txt` was left written as `?? 0.txt`: part way.

**Evidence:** `scripts/lib/dev-cycle-read.sh:362-371`, `$S/p3/probe3.out`

---

## Claim 10: Residuals — false refusal "the refusal now ends with the way forward"; other config families "`diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; `log.showSignature` and `commit.gpgSign` pinned"; and the failure-pattern grep line

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:57-62`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FNOTE-suffixed refusal (E1 case 1), the flags on every gate_git `diff` with `-p`/numstat output, the HARDEN keys, and the FP grep run at HEAD. Does not establish that no other config family exists that the work-tree calls could run (an absence claim, checked only against the families named).
**Legibility-target:** for-orchestrator-synthesis

The diff flags:
- `gate_git diff --numstat --diff-algorithm=minimal --no-ext-diff --no-textconv --text` (`scripts/build-loop.sh:1484`)
- `gate_git diff -U0 ... --no-ext-diff --no-textconv` (`:1493`)
- `gate_git diff-tree -p -U0 ... --no-ext-diff --no-textconv` (`:2550`)

The other diff calls are `--raw` or `--name-only`. HARDEN holds `log.showSignature=false commit.gpgSign=false` (`scripts/lib/dev-cycle-read.sh:360`). The grep command at `:64` lists `FP-030 FP-051 FP-052 FP-055 FP-084 FP-113 FP-127 FP-162 FP-174 FP-178 FP-185 FP-188 FP-207` at HEAD, matching `:62`. E1 case 1 passes its `coref "$STAT$FNOTE"` step.

**Evidence:** `scripts/build-loop.sh:1484`, `scripts/build-loop.sh:1493`, `scripts/build-loop.sh:2550`, `scripts/lib/dev-cycle-read.sh:360`, `docs/failure-patterns.md`, `$S/bats-br.log`

---

## Claim 11: Usage header, `--check`'s self-merge refusal — "or git status failing or warning, or the filter drivers it pins off unreadable ... git status runs with no filter driver, so a filtered file it must hash again (its timestamps changed) reads as modified unless its raw bytes match, and the line then says so"

**Location:** `scripts/build-loop.sh:406-412`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal causes checkout_gate can produce through fgit, and the FNOTE suffix. Does not establish anything about the `--merge` or `--free-worktrees` header entries (see Claim 12).
**Legibility-target:** for-author

checkout_gate's refusal takes FGIT_WHY whole:

```bash
# scripts/build-loop.sh:1706-1708 (excerpt; enclosing checkout_gate() runs 1698-1709 — read)
  fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status" 2>"$GATE_TMP/err" && [[ ! -s "$GATE_TMP/err" ]] \
    || { CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"; return 1; }
  [[ ! -s "$GATE_TMP/status" ]] || { CHECKOUT_WHY="the checkout's index or tracked files differ from that commit (git status)$FGIT_NOTE"; return 1; }
```

fgit has two FGIT_WHY families. One is "the filter drivers configured in $d could not be read" (`:1054`). The other is "the submodules in $d could not be listed" (`:1059`, `:1061`), and E1 case 4 exercises it (`coref "the submodules in . could not be listed"`). The header names only the first. Precise version: "or the filter drivers it pins off, or the submodules it reads them from, unreadable".

"The line then says so" holds: the suffix is appended whenever any driver was pinned, which covers every case where a filtered file reads raw.

**Evidence:** `scripts/build-loop.sh:1054-1072`, `scripts/build-loop.sh:1698-1709`, `test/scripts/build-loop-check.bats:1035-1043`, `$S/bats-br.log`

---

## Claim 12: Usage header, `--free-worktrees`' kept line — "DIR missing or a symbolic link, the filter drivers it pins off unreadable, or git refused (a change or an untracked file, say)"

**Location:** `scripts/build-loop.sh:708-709`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the kept-line text free_one prints on an fgit failure. Does not establish what an fgit failure there looks like at run time (not executed; the same FGIT_WHY code path is executed for --check in E1 case 4).
**Legibility-target:** for-author

```bash
# scripts/build-loop.sh:2326-2329 (excerpt; enclosing free_one() runs 2298-2330 — read)
  if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then echo "freed $b $p"; return 0; fi
  why="${FGIT_WHY:-$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE}"
  git worktree lock --reason "${lk#locked }" "$p" 2>/dev/null || why+="; its lock could not be put back"
  echo "kept $b $p: git refused ($why)"
```

The header lists the unreadable-drivers case beside "git refused" as a separate cause. The printed line reads `kept B DIR: git refused (the filter drivers configured in DIR could not be read ...)`, and a submodule-listing failure prints the same way and is not named. The case is right, but the header could say it appears inside "git refused (...)" and could name the submodule-list failure as well.

**Evidence:** `scripts/build-loop.sh:700-712`, `scripts/build-loop.sh:2298-2330`

---

## Claim 13a: "fgit pins every filter driver off in the calls that only read a work tree ... A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and ... worktree add."

**Location:** `scripts/build-loop.sh:978-982`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every git call in `scripts/build-loop.sh`, `scripts/lib/dev-cycle-read.sh` and `scripts/lib/landings.sh` that can read or write a work tree: status, checkout-index, merge, worktree add/remove, diff-index, hash-object and check-ignore. Does not establish anything about child scripts the gate runs (`questions.sh archive` on copies in GATE_TMP), or about whether gate_repo's merge-tree can run a filter (it reads no repository config, per the comment above).
**Legibility-target:** for-orchestrator-synthesis

The work-tree status calls all go through fgit: `:1706`, `:2102`, `:2286` and `:2326` (worktree remove). The unpinned writes are `git -C "$w" checkout-index -f -q -- "$p"` (`:2127`), `... merge --ff-only -q "$NEW"` (`:2137`) and `git worktree add -q --lock ...` (`:2251`). The others run no filter:
- `diff-index --cached` (`:2757`, `:3030`) compares the index, not the work tree.
- every `hash-object` on a work-tree file carries `--no-filters` (`:2017`, `:2032`, `:2043`, `:2124`).
- `check-ignore` (`:2287`, `:2367`) reads no content.

(paraphrased — no quote available because the claim covers absence of other filter-running calls, established by `rg` over the three files for status/diff/checkout/merge/worktree/hash-object/stash/reset/update-index.)

**Evidence:** `scripts/build-loop.sh:1706`, `scripts/build-loop.sh:2102`, `scripts/build-loop.sh:2127`, `scripts/build-loop.sh:2137`, `scripts/build-loop.sh:2251`, `scripts/build-loop.sh:2286`, `scripts/build-loop.sh:2326`, `scripts/build-loop.sh:2757`, `scripts/build-loop.sh:3030`

---

## Claim 13b: "--start's worktree add"

**Location:** `scripts/build-loop.sh:982`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which modes run dispatch's `worktree add`. Does not establish anything about the pin, which is absent in both modes.
**Legibility-target:** for-author

Under `--prompt` too, a brief whose branch exists with no worktree reaches `elif ! git worktree add -q --lock --reason "$reason" "$DIR" "$br"` (`scripts/build-loop.sh:2251`), as Claim 4 shows. Precise version: "--start's and --prompt's worktree add".

**Evidence:** `scripts/build-loop.sh:2217-2259`

---

## Claim 14: "For a filter in the repository's own config (git lfs install --local, nbstripout --install) each writes the content the owner's own git would ... A filter in global or system config no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:982-986`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the three write calls running a repo-local smudge (E1 cases 6 and 8, E6 P4c), and git_harden dropping global and system config. Does not establish the behaviour of real git-lfs or nbstripout (neither is installed), or that the owner's git has the same PATH for the filter binary. Hence Medium.
**Legibility-target:** for-orchestrator-synthesis

E1 cases 6 and 8 pass, asserting `[ "$(cat "$R/b.bin")" = content ] && [ -e "$BATS_TEST_TMPDIR/smudge-ran" ]` (`test/scripts/build-loop-merge.bats:99`) and `[ "$(cat "$W/a.bin")" = content ]` (`test/scripts/build-loop-dispatch.bats:55`). git_harden exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:370`, `$S/bats-br.log`, `$S/p2/probe2.out`

---

## Claim 15: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused."

**Location:** `scripts/build-loop.sh:1030-1032`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four keys fgit emits for each name, and git's reading of them. Does not establish anything about a filter git would select through a name fgit did not enumerate (the window, Claim 17).
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:1067-1071 (excerpt; enclosing fgit() runs 1046-1074 — read)
  for k in "${!seen[@]}"; do
    for v in clean= smudge= process= required=false; do
      pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}"); c=$((c + 1))
    done
  done
```

E5 P2/P2b/P2c (see Claim 7).

**Evidence:** `scripts/build-loop.sh:1046-1074`, `$S/p1/probe1.out`

---

## Claim 16: "The names come from git config at DIR, includes counted (with GIT_CONFIG unset: git config alone reads that one file in place of the repository's, which would hide every name), and from each populated submodule below it at any depth, whose own status git runs with these pairs."

**Location:** `scripts/build-loop.sh:1032-1036`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the name read, the submodule walk (gitlink plus `.git` present, queued recursively) and pair propagation to a submodule's status. Does not establish the "any depth" claim by execution: it is static, since each queued directory gets its own ls-files and so nested gitlinks are queued too.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:1053 and 1059-1065 (excerpt; enclosing fgit() runs 1046-1074 — read)
    rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
    ...
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
    rc=0; LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg" || rc=$?
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
    while IFS= read -r -d '' k; do
      p="${k#*$'\t'}"
      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
    done < "$GATE_TMP/fg"
```

The process runs at the top level (`cd "$ROOT"`, `:1106`), so `fgit .` lists the whole index. The supporting runs:
- E1 case 2 (include, submodule, `a=b.c` name) and case 3 (GIT_CONFIG) pass.
- E3 shows case 3 fails without `env -u GIT_CONFIG`.
- E5 shows GIT_CONFIG hides names from `git config` only.
- E6 shows submodule status takes the pairs.

**Evidence:** `scripts/build-loop.sh:1046-1074`, `scripts/build-loop.sh:1105-1106`, `$S/bats-br.log`, `$S/bats-nofix.log`, `$S/p1/probe1.out`, `$S/p2/probe2.out`

---

## Claim 17: "A name written between this read and the call is not pinned ... They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='."

**Location:** `scripts/build-loop.sh:1036-1038`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pair index continuing from `GIT_CONFIG_COUNT` (set by git_harden, which runs unconditionally at top level `:964` before any fgit call), the count passed to git, and the `-c` split. Does not establish behaviour if fgit were called before git_harden: then `GIT_CONFIG_COUNT` is unset, `c` starts at 0 and only fgit's pairs are passed, but no such call exists.
**Legibility-target:** for-orchestrator-synthesis

`local d="$1" c="${GIT_CONFIG_COUNT:-0}" k p rc v` (`:1047`) … `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`:1073`). git_harden validates and exports the count (`scripts/lib/dev-cycle-read.sh:364-370`). For the `-c` split, see E5 P3. The window is inherent: the names are read before the call.

**Evidence:** `scripts/build-loop.sh:964`, `scripts/build-loop.sh:1046-1074`, `scripts/lib/dev-cycle-read.sh:362-371`, `$S/p1/probe1.out`

---

## Claim 18: "A read that fails sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `scripts/build-loop.sh:1038-1039`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three failure exits: git config exit ≥2, ls-files failure, and grep exit ≥2. The first two are executed (E1 case 4) and the grep one is static. It also covers the FGIT_WHY consumers at the four call sites (Claims 8, 11, 12 and land's `:2103`). Does not establish grep's exit-2 path by execution.
**Legibility-target:** for-orchestrator-synthesis

The three `return 125` exits at `:1054`, `:1059` and `:1061` each come before `env ... git "$@"` (`:1073`). grep exit 1 (no gitlink) is accepted by `[[ "$rc" -le 1 ]]`. git config exit 1 (no `filter.` key) is accepted the same way at `:1054`. land's site reads `MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"` (`:2103`).

**Evidence:** `scripts/build-loop.sh:1051-1066`, `scripts/build-loop.sh:2102-2103`, `$S/bats-br.log`

---

## Claim 19: "FGIT_NOTE, set when any driver was pinned, is the way forward for a status refusal: git reads a filtered file whose timestamps changed, or that is racily clean, raw, so it can show as modified until the owner's own git status (one that may write the index) refreshes it. It is a fragment starting '; '"

**Location:** `scripts/build-loop.sh:1039-1044`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when FGIT_NOTE is set, its text, its consumers (checkout_gate's differ line, edits' bad line, free_one's git-error line), and git re-hashing racily clean entries. Does not establish the racy-clean case under the pin directly: E5 shows the unpinned re-hash, and the raw read under the pin follows from the empty clean.
**Legibility-target:** for-orchestrator-synthesis

`[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, so a filtered file whose timestamps changed, or that was just written, can read as modified until git status there refreshes the index"` (`:1072`). The consumers are `:1708`, `:2019` and `:2327`. The gate's own status cannot refresh the index because git_harden exports `GIT_OPTIONAL_LOCKS=0` (`scripts/lib/dev-cycle-read.sh:370`), so "the owner's own git status (one that may write the index)" is the right cure. E5 P5: a file staged in the same second ran `clean-ran` on a plain status. E1 case 1 and merge case 5 assert the suffix.

**Evidence:** `scripts/build-loop.sh:1072`, `scripts/build-loop.sh:1708`, `scripts/build-loop.sh:2019`, `scripts/build-loop.sh:2327`, `$S/p1/probe1.out`, `$S/bats-br.log`

---

## Claim 20: checkout_gate comment — "a change git status shows (an unmerged path among them), read by fgit with no filter driver ... checkout conversions (autocrlf; filters, read raw) ... are allowed"

**Location:** `scripts/build-loop.sh:1691-1693`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers checkout_gate's status running through fgit, and an lfs-shaped checkout passing when refreshed. Does not establish autocrlf behaviour (unchanged by this branch).
**Legibility-target:** for-orchestrator-synthesis

`fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none` (`:1706`). E1 case 1 passes: an lfs-shaped checkout (pointer in main, content in the file) passes `honest` once refreshed, and refuses with FNOTE when stale.

**Evidence:** `scripts/build-loop.sh:1698-1709`, `$S/bats-br.log`

---

## Claim 21: "fgit: remove's clean check is a git status in the worktree, run with these pairs."

**Location:** `scripts/build-loop.sh:2325`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the clean-marker absence under the branch and its presence at main, for a stat-stale tracked file with a required lfs-shaped filter. Does not establish the pairs reaching a submodule inside the removed worktree, which was not run (E6 shows this for a plain status).
**Legibility-target:** for-orchestrator-synthesis

E1 case 7 passes on the branch. At main, E2 case 7 fails with `/tmp/bats-run-uatuYq/test/7/clean-ran` / `the gate ran a filter`: the child status ran the filter unpinned, and with fgit it inherits the env pairs.

**Evidence:** `scripts/build-loop.sh:2323-2329`, `$S/bats-br.log`, `$S/bats-main80.log`

---

## Claim 22: lfs_filter comment — "filter.lfs as git lfs install --local writes it (required true; its process key left out, which fgit pins all the same), sed standing in for git-lfs"

**Location:** `test/scripts/build-loop-check.bats:968-971`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fgit pinning `process` for every enumerated name whether or not that key exists, and the helper setting clean, smudge and required. Does not establish exactly which keys `git lfs install --local` writes (git-lfs is not installed; the comment itself flags process as left out).
**Legibility-target:** for-orchestrator-synthesis

The helper sets only `filter.lfs.clean`, `.smudge` and `.required` (`:972-974`). fgit's inner loop emits `process=` for every name in `seen` (`scripts/build-loop.sh:1068`).

**Evidence:** `test/scripts/build-loop-check.bats:968-976`, `scripts/build-loop.sh:1067-1071`

---

## Claim 23: check.bats test names and comments — "an honest setup passes ... whose filter the gate does not run"; "Not racily clean (an entry as new as the index git hashes again, raw under the pin)"; "a process command, which git would run in place of clean, breaks git's protocol once it has marked"; "with GIT_CONFIG set in the caller's environment, which git config alone reads in place of the repository's config"; "refuses, naming the gap, when it cannot read the filter drivers it pins or list the submodules"

**Location:** `test/scripts/build-loop-check.bats:987-1043`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each case passing on the branch and the git behaviours its comments state. Does not establish the cases' strength beyond what they assert (that is the critics' concern).
**Legibility-target:** for-orchestrator-synthesis

E1 cases 1-4 pass. E5 P2d: a `process` command set beside `clean` ran (`process-ran`) and status exited 128, so process runs in place of clean and breaks the protocol. E5 P5 covers racy-clean re-hashing. E5 P1 and E3 cover GIT_CONFIG.

**Evidence:** `test/scripts/build-loop-check.bats:987-1043`, `$S/bats-br.log`, `$S/p1/probe1.out`, `$S/bats-nofix.log`

---

## Claim 24: dispatch.bats test name — "--start's base check runs no clean filter, and the loop's new worktree gets its lfs-shaped files through the smudge filter, as the owner's git would"

**Location:** `test/scripts/build-loop-dispatch.bats:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the test passing on the branch and failing at main on the clean marker. Does not establish "as the owner's git would" beyond repo-local config (see Claim 14).
**Legibility-target:** for-orchestrator-synthesis

E1 case 8 is ok. E2 case 8 failed with `clean-ran` listed, and `smudge-ran` was also present at main.

**Evidence:** `test/scripts/build-loop-dispatch.bats:46-56`, `$S/bats-br.log`, `$S/bats-main80.log`

---

## Claim 25: free.bats test name — "worktree remove's clean check runs no filter driver, a git-lfs one with required true included, so its view is git's raw one"

**Location:** `test/scripts/build-loop-free.bats:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case on the branch and at main. Does not establish removal of a worktree whose raw view differs (a refusal path not in this case).
**Legibility-target:** for-orchestrator-synthesis

E1 case 7 is ok; E2 case 7 fails on `clean-ran`.

**Evidence:** `test/scripts/build-loop-free.bats:55-63`, `$S/bats-br.log`, `$S/bats-main80.log`

---

## Claim 26: merge.bats — "A clean filter that prints main's bytes whatever the file holds: the owner's own git status sees no edit of the same size (a size change alone shows as one)"; the two test names (edit not hidden, way forward named; lfs ff writes through smudge)

**Location:** `test/scripts/build-loop-merge.bats:74-99`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both cases passing on the branch, the setup's own assertion that the owner's status is empty under the lying filter, and the lfs case passing at main too. Does not establish the "size change alone" parenthetical by execution (static knowledge of git's stat check; the test uses same-size "base"/"edit").
**Legibility-target:** for-orchestrator-synthesis

The setup asserts `[ -z "$(git -C "$R" status --porcelain --untracked-files=no)" ] && [ -e "$BATS_TEST_TMPDIR/clean-ran" ]` (`:82`), and it passes. E1 cases 5 and 6 are ok. E2 case 5 fails (main merges) and E2 case 6 passes, matching Claim 1.

**Evidence:** `test/scripts/build-loop-merge.bats:74-99`, `$S/bats-br.log`, `$S/bats-main80.log`

---

## Claim 27: 80cadb08 body — "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** `git:80cadb08` (commit message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the content claim's dependence on where the filter is configured. Does not establish anything new: the rest of the body (the four pinned calls, the lying-filter overwrite at main, the pair transport) is Verified by Claims 3, 5, 13a and 17.
**Legibility-target:** for-author

The claim holds only for repo-local filter config. git_harden drops global config (`GIT_CONFIG_GLOBAL=/dev/null`, `scripts/lib/dev-cycle-read.sh:370`), so a filter set in global config yields pointers. 270999db's body already records this correction, and a commit body cannot be edited, so no action is needed beyond noting it.

**Evidence:** `scripts/lib/dev-cycle-read.sh:370`, `git log -1 --format=%B 80cadb08`, `git log -1 --format=%B 270999db`

---

## Claim 28: 270999db body — "security F1: git config alone honours GIT_CONFIG, which hid every driver name, so the call ran filters unpinned with no refusal; the read now runs under env -u GIT_CONFIG, with a bats case; performance F1: gitlinks are found with grep -z before bash reads them"; and the correction paragraph on global config

**Location:** `git:270999db` (commit message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the GIT_CONFIG fix and its test (E3, E1 case 3), the grep pre-filter (`:1060`), the global-config correction (`dev-cycle-read.sh:370`), and the cited pass-1 claim IDs existing in the pass-1 reports. Does not establish the Notes line (Claim 29).
**Legibility-target:** for-orchestrator-synthesis

`env -u GIT_CONFIG git -C "$d" config ...` (`scripts/build-loop.sh:1053`); `LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg"` (`:1060`). Removing `env -u GIT_CONFIG` makes the case fail (E3). `docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md` holds `## Claim 1:`, `9b`, `10`, `11`, `16` and `18`. The api-consistency pass-1 review holds findings `1.`, `3.` and `5.`.

**Evidence:** `scripts/build-loop.sh:1053`, `scripts/build-loop.sh:1060`, `$S/bats-nofix.log`, `docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md`, `docs/reviews/api-consistency-review-2026-12-03-gate-pin-filter-pass1.md`

---

## Claim 29a: 270999db Notes — "wt_base's whole-index scan (perf F3) ... [is a] deferred residual, named in the research doc"

**Location:** `git:270999db` (commit message, Notes line)
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc at d59141d3 and the rubric. Does not establish anything about whether the deferral itself is sound (the rubric records its reasoning).
**Legibility-target:** for-author

The research doc's residuals (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:50-58`) name global lfs, the enumeration window, a failing or hanging smudge, the write calls, false refusal and other config families. `rg -i 'scan|perf|F3|whole'` over the doc finds no wt_base scan entry. That deferral is recorded only in the rubric: `| C3 | wt_base's status is limited to .worktrees, but fgit scans the whole index and every submodule | performance F3 | Low | ... | Deferred: cost now ~ls-files time ...` (`docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:32`). The commit is immutable. The fix is to add a residual line to the research doc, or to treat the rubric as the record.

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:50-58`, `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:32`

---

## Claim 29b: 270999db Notes — "the enumeration window (security F2) [is a] deferred residual, named in the research doc"

**Location:** `git:270999db` (commit message, Notes line)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the residual's presence in the research doc. Does not establish anything else.
**Legibility-target:** for-orchestrator-synthesis

"Enumeration window: a filter name written to the shared config, or a submodule populated, between fgit's read and its call is not pinned." (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:53`).

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:53`

---

## Claims Requiring Attention

### Incorrect
- **Claim 29a** (`git:270999db` Notes): says wt_base's whole-index scan (perf F3) is named in the research doc. It is named only in the rubric (row C3). Add a residual line to the research doc, or accept the rubric as the record.

### Mostly Accurate
- **Claim 4** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:17-25`): the Mode column omits `--prompt` (wt_base, worktree add) and `--land-cycle` (the three land rows).
- **Claim 11** (`scripts/build-loop.sh:406-412`): the --check header omits the "submodules ... could not be listed" refusal.
- **Claim 12** (`scripts/build-loop.sh:708-709`): the --free-worktrees header lists unreadable drivers as a separate cause, but the line prints it inside "git refused (...)", and the submodule-list failure is not named.
- **Claim 13b** (`scripts/build-loop.sh:982`): "--start's worktree add" should read "--start's and --prompt's".
- **Claim 27** (`git:80cadb08`): "content their own git would" holds only for repo-local filter config. Already corrected in 270999db's body.

### Unverifiable
- None. The git-lfs and nbstripout specifics are bounded in the Scope fields of Claims 14 and 22 rather than verdicted.

---

## Goal-Alignment Note

**Success criterion (restated verbatim):** a code-fact-check report saved at the output path below, in the code-fact-check skill's format, first line `Commit: d59141d3`, every claim tagged with a Legibility-target, ending with a Goal-Alignment Note.

**Answered:**
- Every claim area in the fc-brief was checked.
- The state_gate comment block: Claims 6, 13a, 13b and 14.
- fgit's doc comment and code: Claims 15-19.
- The usage header and checkout_gate comment: Claims 11, 12 and 20.
- The call-site refusal wiring and wt_base's generic refusal: Claims 8, 18 and 21.
- The research doc's reproduction, site table and residuals: Claims 1-10.
- Both commit messages: Claims 27-29.
- The test names and comments: Claims 22-26.

Prior pass-1 fixes A1-A4 are correct and complete:
- A1: the GIT_CONFIG fix was executed with and without the fix.
- A2: the comment is scoped to repo-local config.
- A3: "6 of 7" was reproduced.
- A4: the header and comment were updated. The two header residues are in Claims 11 and 12.

**Out of scope:**
- Code quality, the strength of the tests, and the soundness of deferring perf F3.
- Hostile-author filters (per the threat model).
- E4's two failures, which come from the archive copy lacking `docs/` and `skills/`, not from the branch.

**Escalate:** nothing blocking. The one Incorrect (Claim 29a) is in an immutable commit body. Its fix is a one-line research-doc residual or accepting the rubric row. All Mostly-accurate items are doc wording.

**Questions/Decisions:** none.
