# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (branch fix/gate-pin-filter-drivers)
**Scope:** branch diff d76eb925..80cadb08 (scripts/build-loop.sh, docs/working/research-2026-12-03-gate-pin-filter-drivers.md, test/scripts/build-loop-{check,merge,free,dispatch}.bats, commit message of 80cadb08); git calls in scripts/lib/dev-cycle-read.sh, rubric-check.sh, migrations.sh read for completeness
**Commit:** 80cadb08
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-03
**Total claims checked:** 25
**Summary:** 18 verified, 4 mostly accurate, 0 stale, 3 incorrect, 0 unverifiable

Execution logs (all under `/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review1/fc/`, git 2.39.5):

- `bats-branch.txt`: `bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats`, cwd the worktree, 2026-12-04T01:18:51Z, every file rc=0 (7/7 ok).
- `bats-main.txt`: the same seven cases against `git archive d76eb925 scripts test` with the branch's four test files copied in, cwd `fc/mainrepro`, 2026-12-04T01:18:59Z: check rc=1, merge rc=1, free rc=1, dispatch rc=1 (6 not ok, 1 ok).
- `bats-main-ffprobe.txt`: the merge "planted clean filter" case at main with one added `echo PROBE ...` line (in the scratch copy only), 2026-12-04T01:20:39Z, rc=1.
- `bats-ordinary.txt`: `bats -f 'ordinary git setup' test/scripts/build-loop-merge.bats`, cwd the worktree, 2026-12-04T01:20:28Z, rc=0.
- `probe-p1.txt`: raw git probes (pins, required, refresh, `-c` split, includes, pair order), cwd `fc/p1b`, 2026-12-04T01:21:44Z, exit 0.
- `probe-p2-submodule.txt`: submodule child status under env pairs, cwd `fc/p2b`, 2026-12-04T01:21:51Z.
- `probe-p3.txt`: global-config lfs filter vs `GIT_CONFIG_GLOBAL=/dev/null`, cwd `fc/p3`, 2026-12-04T01:19:42Z.

Hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) read first. Claim 1 resembles the logged test-count patterns ("All 85 tests ... but the suites hold 97", "mode1-equiv 33 ... holds 25"). No other claim matches a logged pattern.

---

## Claim 1: "fails 5 of 7 cases; on this branch all 7 pass"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the count of failing/passing cases for the doc's own reproduction command at d76eb925 and at 80cadb08; does not establish why the doc counted 5 (for example, whether the H2 case was added after the count).

The doc's reproduction, re-run as described (main's `scripts` and `test` from `git archive d76eb925`, with the branch's four test files copied in), fails **6** of 7, not 5. The failures are check 1, 2 and 3, merge 1, free 1 and dispatch 1. Only merge 2 (the lfs fast-forward case) passes at main. Check case 3 ("--check refuses, naming the gap, when it cannot read the filter drivers ...") cannot pass at main because `fgit` does not exist there. It reports `status 0 / ok docs/working/briefs/2026-10-01-x.md ...` where the test wants the refusal (bats-main.txt). "On this branch all 7 pass" is correct (bats-branch.txt: 7 `ok` lines).

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`, bats-main.txt, bats-branch.txt

---

## Claim 2: "git_harden ... pins hooks, fsmonitor and core.attributesFile, but no filter driver ... The design pass merged at ab327abf ... named five calls. This pass found seven"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:15`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers HARDEN's contents, ab327abf's ancestry, and the design doc's "five calls" wording; does not establish that the design doc's five calls are a subset of these seven (not compared one by one).

`HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null log.date=default log.showSignature=false commit.gpgSign=false i18n.logOutputEncoding=UTF-8)` (`scripts/lib/dev-cycle-read.sh:360`). It has no `filter.` key. ab327abf is an ancestor of d76eb925 (`git merge-base --is-ancestor` exit 0). The design doc says "`HARDEN` pins no filter driver. A repository filter ... therefore runs in five of the gate's git calls" (`docs/working/research-2026-12-03-git-hooks-config-writes-design.md:199`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-372`, `docs/working/research-2026-12-03-git-hooks-config-writes-design.md:64,197-205`

---

## Claim 3: Site table: lines at main 1642, 2038, 2063, 2073, 2261, 2222, 2187, with their modes, kinds and main-side confirmations

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:17-25`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each line number at d76eb925, each call's text, and the "Confirmed at main by" outcomes for the check, merge, free and dispatch cases; does not establish the restore row's "scratch probe" as the author ran it (I re-probed `checkout-index` smudging separately).

At d76eb925 (`git show d76eb925:scripts/build-loop.sh`):

- 1642 is `git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status" ...`.
- 2038 is `git -C "$w" status --porcelain=v1 -z --untracked-files=no ...`.
- 2063 is `git -C "$w" checkout-index -f -q -- "$p"`.
- 2073 is `... merge --ff-only -q "$NEW"`.
- 2187 is `elif ! git worktree add -q --lock ...`.
- 2222 is `out="$(git -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)"`.
- 2261 is `if git -c status.showUntrackedFiles=normal worktree remove -- "$p" ...`.

All seven match. Outcomes at main (bats-main.txt):

- The check planted case refuses with "git status failed or warned in the checkout".
- The check lfs case gets `status 0` where the branch wants the stat-stale refusal.
- The free case fails on `/tmp/bats-run-.../clean-ran`.
- The dispatch case lists `clean-ran`.

The "ordinary git setup" merge case still passes on the branch (bats-ordinary.txt), so the ff still runs a clean filter, as the table says. `checkout-index -f` ran the smudge filter in probe-p3.txt ("== checkout-index runs smudge ... W holds: content").

**Evidence:** `scripts/build-loop.sh@d76eb925:1642,2038,2063,2073,2187,2222,2261`, `test/scripts/build-loop-merge.bats:55-70`, bats-main.txt, bats-ordinary.txt, probe-p3.txt

---

## Claim 4: "at main a planted clean filter that prints main's bytes hid an owner's edit from the W status, and the fast-forward then overwrote it"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:19,27` (and commit 80cadb08 body: "at main a lying clean filter hid an owner's edit that the fast-forward then overwrote")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the merge test's scenario at d76eb925 (same-size edit, `echo base` clean filter in `.git/config` via `info/attributes`); does not establish the outcome for an edit that changes the file's size (git sees that without hashing, as the test comment notes).

At main, the scratch copy of the merge case printed `PROBE W-shared=landed main-moved=yes clean-ran=yes` and `merged docs/working/briefs/2026-10-01-x.md ...` (bats-main-ffprobe.txt, bats-main.txt). So the gate's W status ran the lying filter, the gate merged, and W's `shared.txt` (the owner's `edit`) now holds the landed `landed`. On the branch the same case refuses with "... tracked edits the land can neither carry nor restore: shared.txt" plus FNOTE, and `edit` survives (bats-branch.txt, merge `ok 1`).

**Evidence:** `test/scripts/build-loop-merge.bats:74-87`, bats-main-ffprobe.txt, bats-branch.txt

---

## Claim 5: "In `wt_base` the call is inside `$(...)`, so a failed read surfaces as that function's existing 'git status or check-ignore failed' refusal"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers how fgit's return 125 maps to the refusal in wt_base; does not establish that FGIT_WHY's text reaches the operator there (it does not: it is set in the subshell and lost, as the doc implies).

```bash
# scripts/build-loop.sh:2268-2270
out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
[[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
```
(excerpt ends :2270; the enclosing if/elif/else continues to :2272 — read)

Any nonzero exit, 125 included, sets rc=128 and takes the first branch.

**Evidence:** `scripts/build-loop.sh:2268-2272`

---

## Claim 6: "under the pin git reads a filtered file whose stat changed (or is racily clean ...) raw, so ... it can read as modified ... the owner's own `git status` there refreshes the index"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a stat-changed lfs-shaped file under the pin and its refresh by an unpinned `git status`; does not establish the refresh when the owner's status cannot take the index lock (with `GIT_OPTIONAL_LOCKS=0` it does not refresh: P1d). The racily-clean case was not probed separately.

probe-p1.txt:

- P1a: the pinned status prints ` M a.bin` and no marker. Raw `content` differs from the stored `pointer`.
- P1c: an unpinned `git status` runs `clean-ran`, after which the pinned status prints nothing.
- P1d: with `GIT_OPTIONAL_LOCKS=0`, the owner's status leaves the index unrefreshed, and the pinned read still prints ` M a.bin`.

**Evidence:** probe-p1.txt, `test/scripts/build-loop-check.bats:987-1001`

---

## Claim 7: "Other config families ...: none found that the gate's work-tree calls would run once hooks, fsmonitor and filters are pinned" (textconv/ext-diff off, merge drivers not in a ff, no transport, showSignature/gpgSign pinned)

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54`
**Type:** Architectural / Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the families the doc names, checked against the gate's git calls; does not establish an exhaustive survey of every git config key that can run a command. I checked only the calls listed in Claim 8.

The textual-diff calls carry the flags: `gate_git diff --numstat ... --no-ext-diff --no-textconv --text` (`scripts/build-loop.sh:1467`) and `gate_git diff -U0 ... --no-ext-diff --no-textconv --text` (`:1476`). The one without them, `gate_git diff --name-only -z --no-renames` (`:2932`), prints names only, and gate_git runs in `$GATE_TMP/work`, the gate repository (`:1425-1430`). Transport is off: `GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:371`). `log.showSignature=false` and `commit.gpgSign=false` are in HARDEN (`:360`). The ff runs with `-c gc.auto=0 -c maintenance.auto=false` (`scripts/build-loop.sh:2119`).

**Evidence:** `scripts/build-loop.sh:1425-1430,1467,1476,2119,2932`, `scripts/lib/dev-cycle-read.sh:360-372`

---

## Claim 8: "A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and --start's worktree add"

**Location:** `scripts/build-loop.sh:974-976` (also `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:52`)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every git call in scripts/build-loop.sh and in the libs it sources (dev-cycle-read.sh, rubric-check.sh, migrations.sh), under repository-local filter config; does not establish behaviour for a filter defined only in the caller's global/system config (git_harden's `GIT_CONFIG_GLOBAL=/dev/null`/`GIT_CONFIG_NOSYSTEM=1` hide it, so no gate call runs it: see Claim 9b), or for a caller's own `git -c filter.*` pair, which overrides fgit's pin (P4: `-c` beats a `GIT_CONFIG_COUNT` pair).

I enumerated the non-comment git calls by grep (paraphrased — no quote available because the claim covers the absence of other work-tree-reading calls across ~3100 lines):

- Remaining work-tree reads: only the four fgit calls (`:1688`, `:2084`, `:2268`, `:2308`).
- `git diff-index` (`:2739`, `:3012`) runs only with `--cached`, which reads the index, not the work tree.
- `hash-object` always carries `--no-filters` (`:1557,1999,2014,2025,2106`).
- `check-ignore`, `worktree list/lock/unlock`, `rev-parse`, `show-ref`, `cat-file`, `merge-base`, `update-ref` and `ls-files --stage` read no file content.
- The `gate_git`/`union_git` calls run in the gate repository.
- The sourced libs call `cat-file`, `log`, `grep` at `$MAIN_SHA`, `ls-files` (index or `--others`), `ls-tree`, `rev-list`, `rev-parse`, `show-ref`, `symbolic-ref` and `check-ref-format`. None reads work-tree content.
- `questions.sh archive` (`:2023`) runs on copies in `$GATE_TMP/qa`.
- The three named writes are at `:2109`, `:2119` and `:2233`.

Executed support: on the branch the seven new cases show no filter run in the four pinned calls (bats-branch.txt), and the existing "ordinary git setup" case still records `clean-ran` (bats-ordinary.txt). The ff is the only unpinned call on that path that reads W.

**Evidence:** `scripts/build-loop.sh:1688,2084,2106-2119,2233,2268,2308,2739,3012`, bats-branch.txt, bats-ordinary.txt, probe-p1.txt (P4)

---

## Claim 9a: "Each writes the content the owner's own git would (an empty smudge would leave git-lfs pointer files where the owner expects content)" — for filter config in the repository

**Location:** `scripts/build-loop.sh:976-978` (also research doc `:35-36`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a filter configured in the repository's own config (`git lfs install --local`, `nbstripout --install`), for the ff and `worktree add`; does not establish the case in Claim 9b.

The merge lfs case shows `W holds content` with `smudge-ran` after the ff, and the dispatch case shows `$W/a.bin` = `content` with `smudge-ran` (bats-branch.txt, merge ok 2 and dispatch ok 1). The assertions are at `test/scripts/build-loop-merge.bats:99-100` and `test/scripts/build-loop-dispatch.bats:55`.

**Evidence:** `scripts/build-loop.sh:2109,2119,2233`, bats-branch.txt

## Claim 9b: same sentence, for the git-lfs setup the owner's git most often has (filter.lfs.* in the global config)

**Location:** `scripts/build-loop.sh:976-978` (also research doc `:35` "every merge into the owner's main checkout of an lfs repository would leave pointers", `:52`)
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the gate's ff (and, by the same env, its checkout-index and worktree add) when the filter is defined in the caller's global config; does not establish how many owner repositories use global rather than `--local` lfs config. That plain `git lfs install` writes the global config is from git-lfs's documented behaviour, which I could not run (git-lfs is not installed here).

`git_harden` exports `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` for every git call (`scripts/lib/dev-cycle-read.sh:371`). A filter defined there is therefore invisible to the gate's writes. In probe-p3.txt, with the lfs filter in a global config file and `.gitattributes` committed:

```
== gate-style ff (GIT_CONFIG_GLOBAL=/dev/null as git_harden exports)
rc=0 W holds: pointer
== owner's own ff (global config read)
rc=0 W holds: content
```

The gate's ff already writes pointer files where the owner's git writes content. This was true at main too (not introduced by this branch). Still, the comment's stated rationale, and the commit message's "so the owner's and loops' checkouts get the content their own git would (git-lfs)", hold only for repository-local filter config. A precise version: "Each writes what the owner's git would for a filter in the repository's own config. A filter in global or system config is not read by any gate call, so lfs content set up that way arrives as pointers."

**Evidence:** `scripts/lib/dev-cycle-read.sh:371`, `scripts/build-loop.sh:2119`, probe-p3.txt

---

## Claim 10: "the ff rewrites every path the restore wrote, so a pin there would remove no run" / "restored paths are paths the merge changes, so pinning the restore alone would remove no run of the filter"

**Location:** `scripts/build-loop.sh:978-979` (also research doc `:36`)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers RESTORE ⊆ CHANGED and the ff's rewrite of changed paths; does not establish the ff's behaviour on a mode-only change, which was not probed.

RESTORE only ever takes paths in CHANGED: `elif [[ -n "${CHANGED[${x:3}]-}" ]]; then if [[ "${x:0:1}" == " " ]] && recoverable ...; then RESTORE+=("${x:3}")` (`scripts/build-loop.sh:1993-1994`). CHANGED is the diff-tree from MAIN_SHA to the merge tree (`:1861`, `:1888`). The ff writes each changed path, through the smudge filter. Two imprecisions:

1. Pinning the restore *would* remove the restore's own smudge runs. What it would not remove is the filter running on those paths, because the ff runs it on them again.
2. A path the merge deletes is not rewritten by the ff, only removed. `recoverable` admits such a path only through the questions-archive rule: `[[ "$b" == "${QA[$2]-}" ]] && QA[rule]+=" $2"` (`:2027`), after `[[ "$b" != "$(gate_git rev-parse -q --verify "${VERDICT[tree]}:$2")" ]] || return 0` (`:2015`). So "every path" has a narrow edge case.

Precise version: "every path the restore wrote is written again by the ff (or deleted, for a questions file the merge removes), so pinning the restore would not keep the filter from running on them."

**Evidence:** `scripts/build-loop.sh:1861,1888,1990-2003,2011-2028,2105-2120`

---

## Claim 11: "a filter a loop wrote into .git/config, or that git lfs install or nbstripout --install wrote there"

**Location:** `scripts/build-loop.sh:1018-1019`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers where each installer writes filter config, from the tools' documented defaults; does not establish it by running them (neither is installed in the sandbox).

`nbstripout --install` writes the repository's `.git/config` by default. Plain `git lfs install` writes the global `~/.gitconfig`; only `git lfs install --local` writes `.git/config`. That is the form the research doc (`:31`) and the test helper (`test/scripts/build-loop-check.bats:969`) name. Paraphrased — no quote available because the claim concerns third-party tools' default write targets, not code in this repo. Precise version: "or that git lfs install --local or nbstripout --install wrote there". This matters because of Claim 9b: the global form is never seen or pinned by fgit.

**Evidence:** `scripts/build-loop.sh:1017-1020`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:31`, `test/scripts/build-loop-check.bats:969-976`

---

## Claim 12: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused"

**Location:** `scripts/build-loop.sh:1021-1023` (also research doc `:46` "without which filter.lfs.required=true makes status exit 128")
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git 2.39.5's status with these four env pairs against a configured lfs-shaped driver; does not establish behaviour on other git versions.

probe-p1.txt:

- P1a: the four pins give ` M a.bin`, rc=0, and no marker.
- P1b: the same pins without `required=false` give `fatal: a.bin: clean filter 'lfs' failed`, rc=128.

The code emits exactly these four: `for v in clean= smudge= process= required=false; do pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}")` (`scripts/build-loop.sh:1051-1052`).

**Evidence:** `scripts/build-loop.sh:1050-1056`, probe-p1.txt

---

## Claim 13: "The names come from git config at DIR, includes counted, and from each populated submodule below it at any depth, whose own status git runs with these pairs"

**Location:** `scripts/build-loop.sh:1023-1025` (also research doc `:45`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers include resolution, the gitlink walk, and env-pair inheritance by the submodule child status; does not establish depth beyond one level by execution (depth comes from the queue in the code), nor names supplied only by a caller's `-c`, whose values override the pin (P4).

The walk:

```bash
# scripts/build-loop.sh:1039-1048
rc=0; git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk" 2>/dev/null || rc=$?
...
git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
while IFS= read -r -d '' k; do
  p="${k#*$'\t'}"
  [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
done < "$GATE_TMP/fs"
```
(excerpt ends :1048; the enclosing fgit() continues to :1057 — read)

The outer `while [[ ${#todo[@]} -gt 0 ]]` (`:1037`) gives the depth. The probes:

- Includes (P3): `filter.inc.clean` from an `include.path` file is listed.
- Submodule (probe-p2-submodule.txt): the unpinned superproject status runs `sub-clean-ran`. With env pairs pinning `filter.sub.*`, no marker appears.
- bats: check case 2 (a submodule's filter, an include, a name `a=b.c`) passes on the branch and fails at main.

**Evidence:** `scripts/build-loop.sh:1032-1057`, probe-p1.txt (P3, P4), probe-p2-submodule.txt, bats-branch.txt

---

## Claim 14: "They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='"

**Location:** `scripts/build-loop.sh:1025-1026` (also research doc `:44`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers pair numbering and `-c`'s split point; does not establish the relative order with the caller's own `-c` pairs (those win: P4 prints `dashc`).

`local d="$1" c="${GIT_CONFIG_COUNT:-0}"` (`:1033`) starts after HARDEN's exported count, and `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`:1056`). P2: `git -c 'filter.a=b.c.clean=X'` yields key `filter.a`, value `b.c.clean=X`. The env pair yields `filter.a=b.c.clean X`.

**Evidence:** `scripts/build-loop.sh:1033,1052,1056`, probe-p1.txt (P2, P4)

---

## Claim 15: "A read that fails sets FGIT_WHY and returns 125 without running git (H2)"

**Location:** `scripts/build-loop.sh:1026-1027` (also research doc `:47`)
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers git config exit >1 and ls-files failure, and the checkout_gate refusal text; does not establish the text in wt_base (lost in the subshell, Claim 5). A `$GATE_TMP/fk` redirection failure gives rc=1 and is read as "no drivers", but the next `> "$GATE_TMP/fs"` would then fail and still return 125.

`[[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }` (`:1040`) and the ls-files line (`:1044`) both return before `env ... git "$@"` (`:1056`). The observers: checkout_gate (`CHECKOUT_WHY="${FGIT_WHY:-...}"`, `:1689`), land (`:2085`) and free_one (`:2309`). Check case 3 passes on the branch. Its git shims exit 3 and 128 for the two reads, and the expected refusals "the filter drivers configured in . could not be read (git config exit 3)" and "the submodules in . could not be listed" print (bats-branch.txt).

**Evidence:** `scripts/build-loop.sh:1040,1044,1689,2085,2309`, `test/scripts/build-loop-check.bats:1025-1033`, bats-branch.txt

---

## Claim 16: "FGIT_NOTE ... git reads a filtered file whose timestamps changed raw, so it can show as modified until the owner's own git status refreshes the index" (note text: "until git status there refreshes the index")

**Location:** `scripts/build-loop.sh:1027-1030`, `:1055`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the stat-changed case and refresh by an ordinary `git status`; does not establish the racily-clean case, which the research doc (`:53`) includes and the note omits.

P1a/P1c in probe-p1.txt confirm the mechanism and the remedy. Two qualifiers are missing:

1. A racily clean file (mtime not older than the index) also reads raw without any timestamp change. The research doc says so ("or is racily clean, as files just written in the same second as the index are"), and check.bats:991 sets up around it.
2. The refresh happens only when that status can write the index. P1d: under `GIT_OPTIONAL_LOCKS=0` the owner's status refreshes nothing.

Also, FGIT_NOTE is set only "when any driver was pinned" (`[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE=...`, `:1055`). For a global-config lfs filter (Claim 9b) the gate reads raw but adds no note. That part is accurate as stated, but a reader may assume the note always accompanies a raw read.

**Evidence:** `scripts/build-loop.sh:1027-1030,1055`, probe-p1.txt, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:53`

---

## Claim 17: "fgit: remove's clean check is a git status in the worktree, run with these pairs."

**Location:** `scripts/build-loop.sh:2307`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the free case with a required lfs-shaped driver in the repository config; does not establish worktree remove's behaviour with populated submodules in the loop worktree.

`if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"` (`:2308`): the names are read at `$p`, the worktree the child status runs in. The free case passes on the branch ("freed feat/x", no `*-ran`). At main it fails on `clean-ran` (bats-branch.txt, bats-main.txt).

**Evidence:** `scripts/build-loop.sh:2300-2312`, `test/scripts/build-loop-free.bats:55-63`, bats-branch.txt, bats-main.txt

---

## Claim 18: "lfs_filter: filter.lfs as git lfs install --local writes it (required true), sed standing in for git-lfs"

**Location:** `test/scripts/build-loop-check.bats:969-976`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the set of keys the helper writes against what git-lfs writes; does not establish git-lfs's exact output by running it (not installed).

The helper writes `clean`, `smudge` and `required true` (`:973-975`). `git lfs install --local` also writes `filter.lfs.process = git-lfs filter-process`. Paraphrased — no quote available because git-lfs's config output is third-party behaviour, not repo code. fgit pins `process` for any collected name, so the missing key does not change what these tests show. "As git lfs install --local writes it" is still a shape claim, short one key.

**Evidence:** `test/scripts/build-loop-check.bats:969-977`, `scripts/build-loop.sh:1051`

---

## Claim 19: check.bats test names and comments (lfs honest case, planted-driver case, H2 refusal case; "Not racily clean ... an older file, refreshed by the owner's git")

**Location:** `test/scripts/build-loop-check.bats:987-1033`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what each case asserts and that it passes on the branch and fails at main; "every gated mode" is the file's pre-existing prefix and means what `honest()` runs (`--state` and `--check`, `:981-985`), not --merge/--free/--start.

All three cases are `ok` on the branch and `not ok` at main (bats-branch.txt, bats-main.txt). Each title states what its asserts check: no `*-ran` after `honest` or `cook`, the `$STAT$FNOTE` refusal after a timestamp change, and the two FGIT_WHY texts.

**Evidence:** `test/scripts/build-loop-check.bats:981-1033`, bats-branch.txt, bats-main.txt

---

## Claim 20: dispatch test: "--start's base check runs no clean filter, and the loop's new worktree gets its lfs-shaped files through the smudge filter, as the owner's git would"

**Location:** `test/scripts/build-loop-dispatch.bats:46-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers repository-local filter config; "as the owner's git would" carries Claim 9b's residue for global config.

It passes on the branch. At main it fails, listing `clean-ran` (bats-main.txt).

**Evidence:** `test/scripts/build-loop-dispatch.bats:46-56`, bats-branch.txt, bats-main.txt

---

## Claim 21: free test: "worktree remove's clean check runs no filter driver, a git-lfs one with required true included, so its view is git's raw one"

**Location:** `test/scripts/build-loop-free.bats:55-63`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the single-driver case in the case's setup; does not establish submodules inside the loop worktree.

It passes on the branch. At main it fails, with `clean-ran` present (bats-main.txt).

**Evidence:** `test/scripts/build-loop-free.bats:55-63`, bats-branch.txt, bats-main.txt

---

## Claim 22: merge tests' names and the comment "the owner's own git status sees no edit of the same size (a size change alone shows as one)"

**Location:** `test/scripts/build-loop-merge.bats:74-100`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the two cases' assertions and outcomes on both commits; "as the owner's git would" carries Claim 9b's residue.

The case's own setup guard asserts that the owner's status shows nothing with the lying filter (`[ -z "$(git -C "$R" status --porcelain --untracked-files=no)" ] && [ -e "$BATS_TEST_TMPDIR/clean-ran" ]`, `:81`), and it passed on both commits. `edit` and `base` are the same size. Case 1 is ok on the branch and not ok at main (Claim 4). Case 2 is ok on both. It is a no-regression case, consistent with the research table using it as main-side evidence that the ff smudges.

**Evidence:** `test/scripts/build-loop-merge.bats:74-100`, bats-branch.txt, bats-main.txt

---

## Claim 23a: Commit message: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver repository config named ... fgit runs those calls with clean/smudge/process empty and required=false for every driver git config names (includes and submodules counted), as GIT_CONFIG_KEY_n pairs after HARDEN's"

**Location:** commit 80cadb08 message body
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the four sites at main and on the branch, plus the mechanism (Claims 3, 12-15); "every driver" excludes global/system-config drivers, which no gate call reads (Claim 9b), and a caller's `-c` filter pair overrides the pin.

See Claims 3, 4, 12, 13, 14 and 17 for the executed evidence. "Lying clean filter ... overwrote" is verified in Claim 4.

**Evidence:** `git log -1 80cadb08`, bats-main.txt, bats-branch.txt, probe-p1.txt

## Claim 23b: Commit message: "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)"

**Location:** commit 80cadb08 message body
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Same split as Claims 9a/9b: true for repository-local lfs config, false for global lfs config; does not establish which form the owner's repositories use.

With the lfs filter in global config, the gate-environment ff wrote `pointer` and the owner's own ff wrote `content` (probe-p3.txt). This was the same at main. The claim's "(git-lfs)" is the setup where the difference shows.

**Evidence:** probe-p3.txt, `scripts/lib/dev-cycle-read.sh:371`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11`): The reproduction fails 6 of 7 cases at main, not 5. The H2 refusal case also fails there.
- **Claim 9b** (`scripts/build-loop.sh:976-978`, research doc `:35,:52`): "Each writes the content the owner's own git would" holds only for repository-local filter config. With `filter.lfs.*` in global config (plain `git lfs install`), git_harden's `GIT_CONFIG_GLOBAL=/dev/null` makes the gate's ff write pointer files where the owner's git writes content. Scope the sentence to repository-local config.
- **Claim 23b** (commit 80cadb08): The same overstatement in "checkouts get the content their own git would (git-lfs)".

### Stale
- none

### Mostly Accurate
- **Claim 10** (`scripts/build-loop.sh:978-979`, research `:36`): Pinning the restore would remove its own runs. What it would not do is keep the filter off those paths, since the ff runs it on them again. "Every path" also misses a questions file the merge deletes.
- **Claim 11** (`scripts/build-loop.sh:1019`): Should say `git lfs install --local`. Plain `git lfs install` writes the global config, not `.git/config`.
- **Claim 16** (`scripts/build-loop.sh:1027-1030,1055`): FGIT_NOTE omits the racily-clean case and the condition that the refreshing status can take the index lock.
- **Claim 18** (`test/scripts/build-loop-check.bats:969`): git lfs install --local also writes `filter.lfs.process`. The helper omits it, which is harmless to the tests.

### Unverifiable
- none

Hallucination-pattern log: no fabricated symbol, API or flag found. Claim 1 is a test-count misstatement of the kind the log already records (two prior entries). This pass may not edit files other than this report, so the log was not appended. The orchestrator may add: `- **"fails 5 of 7 cases" claimed in research-2026-12-03-gate-pin-filter-drivers.md but main fails 6 of 7** — the H2 refusal case also fails at main. First seen: 2026-12-03, report: docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md.`

## Goal-Alignment Note
- Success criterion (restated verbatim): a code-fact-check report saved at /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers/docs/reviews/code-fact-check-report-gate-pin-filter-pass1.md, structured per the skill, header carrying `**Commit:** 80cadb08` and `**Replication:** k=1 (loop pass, decision 031)`.
- Answered: yes. All six claim areas were checked, most by execution (bats on both commits, raw git probes).
- Out of scope: code quality and design merit; git-lfs/nbstripout default write targets (not installed, so taken from their documented behaviour); the hallucination-log append (edit restriction).
- Escalate: Claim 9b/23b, the unpinned writes' lfs rationale, which does not hold for global-config lfs (pre-existing behaviour, newly asserted in the comment, research doc and commit); Claim 1's count.
- Decisions I made: I treated the global-config lfs case as a refutation of "writes what the owner's git would" rather than as out-of-scope trust-model detail. I folded the research-doc restatements of fgit-comment claims into the comment's claims, with both locations listed.
