Commit: ce44ea99

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers (claude-workflows)
**Scope:** branch fix/gate-pin-filter-drivers at ce44ea99, `git diff refs/heads/main...HEAD`: scripts/build-loop.sh, test/scripts/build-loop-{check,dispatch,free,merge}.bats, docs/working/research-2026-12-03-gate-pin-filter-drivers.md, the brief's Status line, and the commit messages of 80cadb08, 270999db, bb7bf9da, dad5f52e. Pass 4 (final confirming pass), replicate r1 of k=3.
**Checked:** 2026-12-06
**Total claims checked:** 36
**Summary:** 32 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Hallucination pattern log (`docs/reviews/hallucination-patterns.md`) read first. Two logged shapes were applied as suspects: the `GIT_CONFIG_COUNT`/`board.sh` entry (a refusal claimed for a mode whose startup refuses earlier) was checked against every usage-header line (Claims 12-15); none recurs. The "All 85 tests ... pass" entry (a stated test count) matches the shape of dad5f52e's "280 ok" (Claim 36), which could not be tied to a named suite set; it is left Unverifiable, not logged.

Execution logs (scratch, not in the worktree, per the review's write rule):
- E1: `timeout 900 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats`, cwd the worktree at ce44ea99, 2026-12-07T04:4xZ, exit 0, 10/10 ok. Output: `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-03-gate-pin-filter-drivers/fc-r1/bats-branch.txt` (start time in `bats-branch.ts`).
- E2: same command in a `git archive d76eb925 scripts test` copy with the branch's four bats files dropped in (cwd `fc-r1/main.XXXX`), exit 1: 9 not ok, case 7 (lfs fast-forward) ok. Output: `fc-r1/bats-main.txt` (time in `bats-main.ts`).
- E3: `timeout 60 ./probe1.sh` (git 2.39.5 semantics: empty filter, required, `-c` splitting, GIT_CONFIG), cwd `fc-r1`, 2026-12-07T04:44:50Z, exit 0. Script `fc-r1/probe1.sh`, output `fc-r1/probe1.txt`.
- E4: `timeout 60 ./probe2.sh` sourcing `stray_vars` and `fgit` extracted verbatim from build-loop.sh (`fc-r1/fgit-extract.sh`): depth-2 submodules, stray-variable refusal, pin order, read-failure path. cwd `fc-r1`, 2026-12-07T04:45:38Z, exit 2 (the last `ls` of an absent marker file, which is the expected result). Output `fc-r1/probe2.txt`.

All `fc-r1/` paths are under `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-03-gate-pin-filter-drivers/fc-r1/`.

---

## Claim 1: "fails 9 of the 10 cases it now selects, all but the lfs fast-forward case, which passes on both; on this branch all pass. The first seven are the original reproduction (6 of 7 fail at main)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 10 selected cases' pass/fail at d76eb925 and at ce44ea99 and which commit added each; does not establish the cases' outcome on git versions other than 2.39.5.
**Legibility-target:** for-orchestrator-synthesis

E2 at main: `not ok` for cases 1-6 and 8-10, `ok 7 --merge into W in a git-lfs-shaped repository`. E1 on the branch: `ok` 1-10, exit 0. `git show <c> -- test | grep '^+@test'` puts seven cases in 80cadb08, the GIT_CONFIG case in 270999db, and one GIT_DIR case each in bb7bf9da (review pass 2) and dad5f52e (review pass 3). Of the seven, only case 7 passes at main, so 6 of 7 (paraphrased — no quote available because the evidence is the bats tallies in the captured files).

**Evidence:** `fc-r1/bats-main.txt`, `fc-r1/bats-branch.txt`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`

---

## Claim 2: The seven-site table, "Site (line at main)": checkout_gate (1642), land W check (2038), restore (2063), fast-forward (2073), free_one (2261), wt_base (2222), dispatch (2187)

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:13-19`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each line number naming the stated call in d76eb925's build-loop.sh; the per-row "Confirmed at main by" outcomes are covered by Claim 1, not here.
**Legibility-target:** for-author

`git show d76eb925:scripts/build-loop.sh` lines: `1642:   git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none`, `2038: git -C "$w" status --porcelain=v1 -z`, `2063: git -C "$w" checkout-index -f -q -- "$p"`, `2073: GIT_REFLOG_ACTION="$msg" git -C "$w" ... merge --ff-only`, `2261: if git -c status.showUntrackedFiles=normal worktree remove`, `2222: out="$(git -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME"`, `2187: elif ! git worktree add -q --lock`.

**Evidence:** `d76eb925:scripts/build-loop.sh:1642,2038,2063,2073,2187,2222,2261`

---

## Claim 3: "The design pass merged at ab327abf ... named five calls."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:9`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the cited design doc at ab327abf says the gate runs filters in five calls; does not check which five it listed.
**Legibility-target:** for-author

`ab327abf:docs/working/research-2026-12-03-git-hooks-config-writes-design.md:64`: "The gate does run a repository's filter drivers, in five calls (see the residual section below)." ab327abf is "Merge branch 'docs/git-hooks-config-writes-design' (build-loop self-merge)".

**Evidence:** `ab327abf:docs/working/research-2026-12-03-git-hooks-config-writes-design.md:64`

---

## Claim 4: "The fast-forward writes again (or deletes) every path the restore wrote (restored paths are paths the merge changes)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers RESTORE being a subset of CHANGED, and CHANGED being the MAIN_SHA-to-merge-tree diff, under both check_line and land_cycle; does not establish that the fast-forward completes (a failed or hung smudge stopping it part way is the stated residual at research:52).
**Legibility-target:** for-orchestrator-synthesis

A path enters RESTORE only on the CHANGED branch of `edits`:

```bash
# scripts/build-loop.sh:2024-2025
    elif [[ -n "${CHANGED[${x:3}]-}" ]]; then
      if [[ "${x:0:1}" == " " ]] && recoverable "$1" "${x:3}"; then RESTORE+=("${x:3}"); else bad+=" $(showpath "${x:3}")"; fi
```

CHANGED is filled from `gate_git diff-tree -r --no-renames --raw -z --ignore-submodules=none "$MAIN_SHA" "$tree"` (`scripts/build-loop.sh:1892`, filled at `:1919`) and in `land_cycle` from the same diff against `$r` (`:3060`, `:3069`). NEW's tree is `${VERDICT[tree]}` with parent MAIN_SHA (`:2131`), so `merge --ff-only -q "$NEW"` (`:2150`) moves every CHANGED path from MAIN_SHA's entry to NEW's: written, or deleted for status D (paraphrased — no quote available because the conclusion is the composition of three cited sites with git's fast-forward semantics).

**Evidence:** `scripts/build-loop.sh:2015-2034`, `scripts/build-loop.sh:1892-1919`, `scripts/build-loop.sh:3060-3069`, `scripts/build-loop.sh:2131-2153`

---

## Claim 5: Smaller choices: "-c splits at the first =, so a driver named a=b would pin the wrong key (tested)"; name source run with GIT_CONFIG unset, includes counted, plus each populated submodule; "clean, smudge, process empty (git treats an empty command as no filter) and required=false, without which filter.lfs.required=true makes status exit 128"; "A failed name read refuses (FGIT_WHY), never runs the call unpinned (H2); tested with a git shim."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:38-41`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated git behaviour on git 2.39.5 and fgit's handling; does not establish the behaviours on other git versions.
**Legibility-target:** for-orchestrator-synthesis

E3: `git -c 'filter.a=b.clean=' status` still ran the planted `filter.a=b.clean` (marker `ab-ran` present), while `GIT_CONFIG_KEY_0='filter.a=b.clean' GIT_CONFIG_VALUE_0=` did not; `git -c 'filter.a=b.c.clean=' config --name-only --get-regexp '^filter\.a'` listed the key `filter.a`, the split. Empty clean with `required=true`: `fatal: a.t: clean filter 'f' failed`, `rc=128`; with `required=false`: `rc=0`, no marker. `GIT_CONFIG=empty.cfg git config --get-regexp '^filter\.'` printed nothing (rc=1), `env -u GIT_CONFIG` printed both names, and `GIT_CONFIG=empty.cfg git status` still ran the repository's filter (5b), so git config alone honours the variable. The shim refusal is bats case 4 (E1 ok). E4 shows a failed read returns 125 with `the filter drivers configured in . could not be read (git config exit 5)` and no `status-ran` marker.

**Evidence:** `fc-r1/probe1.txt`, `fc-r1/probe2.txt`, `fc-r1/bats-branch.txt`, `scripts/build-loop.sh:1066-1067`

---

## Claim 6: "Now `--merge --approved` and `--land-cycle` refuse them when the default branch is checked out in a worktree (W), and `--start` and `--prompt` on the default worktree base; with `--dir`, a reused worktree or no such checkout no fgit call runs ... The orchestrator's `--state` refuses them each iteration."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which call sites reach fgit in each named mode; the --merge --approved and --start paths are also executed by bats cases 6 and 10, but the --land-cycle and --prompt paths are traced only, not run with a stray variable set.
**Legibility-target:** for-orchestrator-synthesis

fgit is called only at `scripts/build-loop.sh:1719` (checkout_gate), `:2115` (land, inside `if [[ -n "$w" ]]`), `:2300` (wt_base) and `:2342` (free_one). land is reached by `--merge` (`:3138`) and `land cycle` (`:3070`). wt_base runs from dispatch only on the default base: `elif [[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]] && ! wt_base; then` (`:2260`), inside the `else` of `elif [[ "$WT_N" -eq 1 ]]` (`:2247`), so a reused worktree or a `--dir` elsewhere skips it. `caller_gate` runs for `state`, `free-worktrees`, `worktree-base` and `health-prep` (`:1132`).

**Evidence:** `scripts/build-loop.sh:1132`, `scripts/build-loop.sh:1719`, `scripts/build-loop.sh:2104-2116`, `scripts/build-loop.sh:2245-2264`, `scripts/build-loop.sh:3070`, `scripts/build-loop.sh:3138`, `fc-r1/bats-branch.txt`

---

## Claim 7: "git_harden sets GIT_CONFIG_GLOBAL=/dev/null, so a filter defined only in the owner's global config (plain git lfs install) is read by no gate call. The fast-forward ... then writes lfs pointer files"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers git_harden's exports; does not re-run the pointer-file outcome (cited to a pass-1 probe).
**Legibility-target:** for-author

```bash
# scripts/lib/dev-cycle-read.sh:371
  export GIT_CONFIG_COUNT="$c" GIT_LITERAL_PATHSPECS=1 GIT_NO_REPLACE_OBJECTS=1 GIT_OPTIONAL_LOCKS=0 GIT_ATTR_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none
```

The one gate call that hands back the caller's global config is `env "${CALLER_GLOBAL[@]}" git -c user.useConfigOnly=true var` (`scripts/build-loop.sh:1952`), which writes no work tree.

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-372`, `scripts/build-loop.sh:1952`

---

## Claim 8: "fgit finds nested submodules by a .git under DIR/PATH, so a nested submodule populated only under a submodule's core.worktree elsewhere is not pinned"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:50`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fgit's discovery test; does not re-run the relocated-worktree probe cited to pass 3.
**Legibility-target:** for-author

```bash
# scripts/build-loop.sh:1077
      [[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")
```

**Evidence:** `scripts/build-loop.sh:1072-1078`

---

## Claim 9: "False refusal: under the pin git reads a filtered file whose stat changed (or is racily clean ...) raw ... The gate then refuses (fail closed), and the checkout, merge and free refusals now end with the way forward ... In wt_base ... the refusal still names .gitignore, and the note follows it."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stat-changed case and the note on the checkout and merge refusals (bats 1, 5) plus the code paths for free and wt_base; the racily-clean case and the free and wt_base note texts are read, not run.
**Legibility-target:** for-orchestrator-synthesis

Bats case 1 asserts `touch -d '2001-01-01' a.bin; coref "$STAT$FNOTE"` then passes again after `git update-index -q --refresh`; case 5 asserts the refusal ends `shared.txt$FNOTE` (E1 ok). free_one appends the note: `why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"` (`scripts/build-loop.sh:2345`); wt_base: `make it ignore the directory's contents, as a .gitignore of * does${out:+$FGIT_NOTE}` (`:2305`).

**Evidence:** `test/scripts/build-loop-check.bats:985-1000`, `test/scripts/build-loop-merge.bats:74-86`, `scripts/build-loop.sh:2305`, `scripts/build-loop.sh:2345`, `fc-r1/bats-branch.txt`

---

## Claim 10: "Other config families ...: none found that the gate's work-tree calls would run ... diff.*.textconv/diff.external are kept off by --no-textconv --no-ext-diff in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; log.showSignature and commit.gpgSign pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:55`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers HARDEN's pins, GIT_ALLOW_PROTOCOL, and the patch-producing gate_git diffs carrying both flags; does not establish that no other git config family (for example core.sshCommand under a future transport) is reachable.
**Legibility-target:** for-author

`HARDEN=(core.useReplaceRefs=false core.hooksPath=/dev/null core.fsmonitor=false core.attributesFile=/dev/null log.date=default log.showSignature=false commit.gpgSign=false i18n.logOutputEncoding=UTF-8)` (`scripts/lib/dev-cycle-read.sh:360`). The patch diffs carry the flags: `gate_git diff --numstat --diff-algorithm=minimal --no-ext-diff --no-textconv --text` (`scripts/build-loop.sh:1497`), `:1506`, `:2568`. The diffs without them are `--raw`/`--name-only` (`:1892`, `:2555`, `:2968`), which run no textconv, and gate_repo has no repository config anyway (paraphrased — no quote available because the claim covers the absence of a textconv path across several call sites).

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-372`, `scripts/build-loop.sh:1409-1430`, `scripts/build-loop.sh:1497-1506`, `scripts/build-loop.sh:2555-2568`, `scripts/build-loop.sh:2968`

---

## Claim 11: "Failure-pattern grep: FP-030, FP-051, FP-052, FP-055, FP-084, FP-113, FP-127, FP-162, FP-174, FP-178, FP-185, FP-188, FP-207" (the stated grep), FP-188 and FP-113 the bearing ones

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:59-63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's FP set at d76eb925 and at HEAD and the two entries' subjects; does not judge the skip decision.
**Legibility-target:** for-author

Running the stated `grep -inE` on `d76eb925:docs/failure-patterns.md` and on HEAD's file both yield exactly `FP-030 FP-051 FP-052 FP-055 FP-084 FP-113 FP-127 FP-162 FP-174 FP-178 FP-185 FP-188 FP-207`. FP-188: `symptom:hardened-git-log-in-a-checkout-still-honours-repo-local-i18n-logOutputEncoding`; FP-113: `symptom:every-existing-clone-fails-the-new-pre-run-gate cause:overbroad-guard`.

**Evidence:** `docs/failure-patterns.md:255`, `docs/failure-patterns.md:330`, command `git show d76eb925:docs/failure-patterns.md | grep -inE '...' | grep -oE 'FP-[0-9]{3}' | sort -u` run in the worktree 2026-12-07, exit 0 (output inline above; no file captured)

---

## Claim 12: --check header: "or the filter drivers it pins off or the submodules it reads them from unreadable ... git status runs with no filter driver, so a filtered file it must hash again (its timestamps changed, or it was just written) reads as modified unless its raw bytes match, and the line then says so."

**Location:** `scripts/build-loop.sh:403-416`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the read-failure refusals and the stat-changed raw read with its note under --check (bats 1, 4); does not cover the just-written (racily clean) case by execution.
**Legibility-target:** for-orchestrator-synthesis

checkout_gate: `|| { CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"; return 1; }` and `CHECKOUT_WHY="the checkout's index or tracked files differ from that commit (git status)$FGIT_NOTE"` (`scripts/build-loop.sh:1720-1721`). Case 4 asserts both `the filter drivers configured in . could not be read (git config exit 3)` and `the submodules in . could not be listed`; case 1 asserts `$STAT$FNOTE` (E1 ok).

**Evidence:** `scripts/build-loop.sh:1711-1722`, `test/scripts/build-loop-check.bats:1037-1045`, `fc-r1/bats-branch.txt`

---

## Claim 13: --merge W list: "or a questions.md not holding HEAD's bytes ... restoring questions-archive.md by the archive rule (git status reads W with no filter driver: a filtered file it must hash again reads as such an edit unless its raw bytes match, and the line then says so)"

**Location:** `scripts/build-loop.sh:611-617`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers which of land's refusals carry FGIT_NOTE; does not judge the wording beyond where the parenthetical attaches.
**Legibility-target:** for-author

The note is appended only to the tracked-edits refusal: `[[ -z "$bad" ]] || { MERGE_WHY="$in has tracked edits the land can neither carry nor restore:$bad$FGIT_NOTE"; return 1; }` (`scripts/build-loop.sh:2032`). The questions.md refusal it sits after carries none: `[[ -z "$lose" ]] || { MERGE_WHY="$in has an edited questions file the land would carry while restoring docs/working/questions-archive.md, losing the entries moved out of it:$lose"; return 1; }` (`:2033`), and that check reads bytes with `gate_git hash-object --no-filters` (`:2030`), not status. By placement, the parenthetical reads as part of the questions.md clause. dad5f52e meant to attach it to "the tracked-edits refusal that carries it" (its body). More precise: put the parenthetical after "(WHY names each such PATH, a rename by its destination)" at `:610-611`. Wording only. No behaviour is wrong.

**Evidence:** `scripts/build-loop.sh:605-620`, `scripts/build-loop.sh:2018-2034`

---

## Claim 14: --merge W list: "or GIT_DIR, GIT_WORK_TREE, GIT_INDEX_FILE, GIT_OBJECT_DIRECTORY or GIT_COMMON_DIR is set"

**Location:** `scripts/build-loop.sh:618-620`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers reachability for a non-self-merge (--approved) merge into W; for a self-merge brief, checkout_gate refuses first with its own text, which the header covers ("a checkout refusal still names --check"); --land-cycle not executed.
**Legibility-target:** for-orchestrator-synthesis

`fgit "$w" -C "$w" status ... || { MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"; return 1; }` (`scripts/build-loop.sh:2115-2116`). Bats case 6 (`GIT_DIR="$R/.git" mrg "$B" --expect "$T" --approved Q-001`) asserts status 2, a first line ending `GIT_DIR is set in the caller's environment, so git can read another repository, work tree, index or object store`, and main unmoved (E1 ok). `--merge` is not among caller_gate's modes (`:1132`), so the line is reachable.

**Evidence:** `scripts/build-loop.sh:1132`, `scripts/build-loop.sh:2115-2116`, `test/scripts/build-loop-merge.bats:88-93`, `fc-r1/bats-branch.txt`

---

## Claim 15: --free-worktrees kept line: "the filter drivers it pins off or the submodules it reads them from unreadable"

**Location:** `scripts/build-loop.sh:713-718`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers reachability and the printed form; no bats case exercises the read failure in free_one; the stray-variable form is correctly absent (caller_gate refuses first).
**Legibility-target:** for-orchestrator-synthesis

`if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""; ...` then `echo "kept $b $p: $pre$why$post"` (`scripts/build-loop.sh:2345-2347`). `free-worktrees` runs `caller_gate || exit 2` at startup (`:1132`), so the only FGIT_WHY reachable here is a read failure, which is what the line names.

**Evidence:** `scripts/build-loop.sh:1132`, `scripts/build-loop.sh:2314-2348`

---

## Claim 16: "A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and the worktree add of --start and --prompt."

**Location:** `scripts/build-loop.sh:989-991`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every git invocation in build-loop.sh (enumerated below) for filter-capable reads or writes of a work tree, with git_harden's attribute pins; does not cover the caller's own `git -c filter.*` pairs (GIT_CONFIG_PARAMETERS, kept by callervar), which git reads after fgit's env pairs and could re-enable a driver in a pinned call; that is the caller's own setting, not repository config.
**Legibility-target:** for-orchestrator-synthesis

Every non-comment `git`/`gate_git`/`fgit` call was listed (`rg -n '(^|[^A-Za-z_-])(git|gate_git|fgit)( |$)' scripts/build-loop.sh`). Work-tree-touching calls are:
- the four fgit calls (`:1719`, `:2115`, `:2300`, `:2342`), pinned;
- `git -C "$w" checkout-index -f -q -- "$p"` (`:2140`), `... merge --ff-only -q "$NEW"` (`:2150`) and `git worktree add -q --lock --reason "$reason" "$DIR" "$br"` (`:2264`), the three unpinned writes.

The rest run no filter (paraphrased — no quote available because the claim covers the absence of a filter path across about 90 call sites):
- every `hash-object` passes `--no-filters` (`:1587`, `:2030`, `:2045`, `:2056`, `:2137`);
- `diff-index --cached` (`:2775`, `:3048`) compares index to tree;
- `check-ignore`, `worktree lock/unlock/list`, `update-ref`, `rev-parse`, `symbolic-ref`, `cat-file blob` (no `--filters`), `ls-files --stage`, `config` and `var` read no file content;
- gate_git runs in gate_repo, which has no repository config or attributes (`:1409-1430`).

**Evidence:** `scripts/build-loop.sh:1058-1087`, `scripts/build-loop.sh:2115-2150`, `scripts/build-loop.sh:2264`, `scripts/build-loop.sh:2300`, `scripts/build-loop.sh:2342`, `scripts/build-loop.sh:1409-1458`, `scripts/build-loop.sh:2771-2775`, `scripts/build-loop.sh:3046-3048`

---

## Claim 17: "For a filter in the repository's own config ..., chosen by the repository's own attributes, each writes the content the owner's own git would ... A filter in global or system config, or chosen by core.attributesFile, no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:991-997`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the repo-local lfs-shaped case for the fast-forward (bats 7) and worktree add (bats 9), and git_harden's global/system/attributes pins by reading; the checkout-index restore with a smudge filter and the global-config pointer outcome are not re-executed here.
**Legibility-target:** for-orchestrator-synthesis

Bats case 7 asserts `[ "$(cat "$R/b.bin")" = content ] && [ -e "$BATS_TEST_TMPDIR/smudge-ran" ]` after a merge whose blob is `pointer`, and case 9 asserts `[ "$(cat "$W/a.bin")" = content ]` (E1 ok). git_harden: `HARDEN=(... core.attributesFile=/dev/null ...)` and `export ... GIT_ATTR_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:360,371`). The caller-global exception is `git var` alone (`scripts/build-loop.sh:1952`), which writes nothing.

**Evidence:** `test/scripts/build-loop-merge.bats:95-106`, `test/scripts/build-loop-dispatch.bats:46-55`, `scripts/lib/dev-cycle-read.sh:360-372`, `fc-r1/bats-branch.txt`

---

## Claim 18: "The ff writes again (or deletes) every path the restore wrote, so a pin on the restore would not keep the filter off those paths."

**Location:** `scripts/build-loop.sh:997-999`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same evidence and limits as Claim 4: RESTORE is a subset of CHANGED in both callers; a fast-forward that stops part way is a stated residual.
**Legibility-target:** for-author

See Claim 4: `elif [[ -n "${CHANGED[${x:3}]-}" ]]; then ... RESTORE+=("${x:3}")` (`scripts/build-loop.sh:2024-2025`), with CHANGED the MAIN_SHA-to-merge-tree diff (`:1892-1919`, `:3060-3069`).

**Evidence:** `scripts/build-loop.sh:2015-2034`, `scripts/build-loop.sh:1892-1919`, `scripts/build-loop.sh:3060-3069`

---

## Claim 19: "checkout_gate, caller_gate and fgit refuse them."

**Location:** `scripts/build-loop.sh:1021-1024`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three callers of stray_vars; does not establish that every mode reaches one of them (Claim 6).
**Legibility-target:** for-author

Callers: `x="$(stray_vars)"; v="${x%%$'\n'*}"` (`:1714`, checkout_gate), `for v in $(stray_vars); do` (`:1032`, caller_gate), `k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY=...; return 125; }` (`:1063`, fgit). E4: `GIT_WORK_TREE=. fgit . status` returned `rc=125`, with FGIT_WHY naming GIT_WORK_TREE. With two variables set, it names the first (GIT_DIR).

**Evidence:** `scripts/build-loop.sh:1025-1036`, `scripts/build-loop.sh:1063`, `scripts/build-loop.sh:1714-1715`, `fc-r1/probe2.txt`

---

## Claim 20: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused."

**Location:** `scripts/build-loop.sh:1040-1042`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5 status with an empty clean, an empty process overriding a process-only driver, and required true vs false; does not cover other git versions.
**Legibility-target:** for-orchestrator-synthesis

E3: empty clean with required true gave `fatal: a.t: clean filter 'f' failed` and `rc=128`. With `required=false` it gave `rc=0` and no marker. A process-only driver with all four pins gave `rc=0` and no `proc-ran`. The pins are written by `for v in clean= smudge= process= required=false; do` (`scripts/build-loop.sh:1081`). Bats cases 1, 7 and 8 use `filter.lfs.required true` and pass (E1).

**Evidence:** `scripts/build-loop.sh:1079-1084`, `fc-r1/probe1.txt`, `fc-r1/bats-branch.txt`

---

## Claim 21: "The names come from git config at DIR, includes counted (with GIT_CONFIG unset ...), and from each populated submodule below it at any depth, whose own status git runs with these pairs."

**Location:** `scripts/build-loop.sh:1042-1046`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an include-defined driver, a depth-1 submodule (bats 2), a depth-2 submodule (E4) and GIT_CONFIG set to an empty and a missing file (bats 3); a submodule whose work tree is relocated is the stated residual (Claim 8).
**Legibility-target:** for-orchestrator-synthesis

E4 (fgit extracted verbatim): with drivers planted in top, `mid` and `mid/inner`, plain `git status --ignore-submodules=none` left `inner-ran`, `mid-ran` and `top-ran`. `fgit . status` left none (`rc=0`), and `--show-origin` listed `filter.d2.*`, `filter.d1.*` and `filter.d0.*` pins as `command line`. The read is `env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.'` (`scripts/build-loop.sh:1066`), and bats cases 2 and 3 pass (E1).

**Evidence:** `scripts/build-loop.sh:1062-1079`, `fc-r1/probe2.txt`, `test/scripts/build-loop-check.bats:1002-1035`, `fc-r1/bats-branch.txt`

---

## Claim 22: "They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='."

**Location:** `scripts/build-loop.sh:1046-1047`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pair index starting at the inherited GIT_CONFIG_COUNT, and the -c split; does not cover the caller's `git -c` pairs (GIT_CONFIG_PARAMETERS), which git applies after env pairs (see Claim 16's scope).
**Legibility-target:** for-author

`local d="$1" c="${GIT_CONFIG_COUNT:-0}"` (`:1059`), and `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`:1086`). E4 with a preset `GIT_CONFIG_COUNT=2` (hooksPath, fsmonitor) listed those two first, then the filter pins. The -c split is shown in E3 (Claim 5).

**Evidence:** `scripts/build-loop.sh:1058-1087`, `fc-r1/probe1.txt`, `fc-r1/probe2.txt`

---

## Claim 23: "A read that fails, or a stray_vars variable set (the reads would follow it, a submodule's status would not), sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `scripts/build-loop.sh:1047-1049`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "without running git" as "without running the wrapped call" (the failing read is itself a git call), for the config read, the ls-files listing and the grep; the parenthetical about a submodule's status dropping GIT_DIR rests on git's submodule environment handling, which this pass did not re-probe.
**Legibility-target:** for-orchestrator-synthesis

Each failure path returns before line 1086: `[[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }` (`:1067`), `|| { FGIT_WHY="the submodules in $d could not be listed"; return 125; }` (`:1072`, `:1074`), and the stray check at `:1063`. E4 with a shim failing `--get-regexp`: `rc=125`, and the shim's `status-ran` marker is absent. Observers: checkout_gate (`:1720`), land (`:2116`), wt_base (`:2303`), free_one (`:2345`) all prefer FGIT_WHY.

**Evidence:** `scripts/build-loop.sh:1058-1087`, `fc-r1/probe2.txt`, `test/scripts/build-loop-check.bats:1037-1045`

---

## Claim 24: "FGIT_NOTE, set when any driver was pinned, is the way forward for a status refusal: git reads a filtered file whose timestamps changed, or that is racily clean, raw, so it can show as modified until the owner's own git status (one that may write the index) refreshes it. It is a fragment starting '; '"

**Location:** `scripts/build-loop.sh:1049-1056`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the note is set, its "; " prefix, and the refresh cure for a stat-changed file (bats 1); the racily-clean half is read, not run.
**Legibility-target:** for-orchestrator-synthesis

`[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, ..."` (`scripts/build-loop.sh:1085`); reset at entry `shift; FGIT_WHY=""; FGIT_NOTE=""` (`:1061`). Bats case 1 refuses with `$STAT$FNOTE`, then passes after `git update-index -q --refresh` (E1). The gate's own status cannot refresh it: `GIT_OPTIONAL_LOCKS=0` (`scripts/lib/dev-cycle-read.sh:371`).

**Evidence:** `scripts/build-loop.sh:1061`, `scripts/build-loop.sh:1085`, `test/scripts/build-loop-check.bats:985-1000`, `fc-r1/bats-branch.txt`

---

## Claim 25: checkout_gate comment: "a change git status shows (an unmerged path among them), read by fgit with no filter driver. ... checkout conversions (autocrlf; filters, read raw) ... are allowed"

**Location:** `scripts/build-loop.sh:1703-1706`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the fgit status and the lfs-shaped pass in bats 1 and 2; "allowed" holds only while the filtered file's stat is fresh (Claim 24).
**Legibility-target:** for-author

`fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status"` (`scripts/build-loop.sh:1719`). Bats case 1 (`honest` passes with a pointer/content lfs shape) and case 2 (`cook` passes, no `*-ran`) are ok (E1).

**Evidence:** `scripts/build-loop.sh:1711-1722`, `fc-r1/bats-branch.txt`

---

## Claim 26: edits' refusal ends with the way forward (`...:$bad$FGIT_NOTE`), the FGIT_NOTE being land's W status's

**Location:** `scripts/build-loop.sh:2032`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the note reaching the tracked-edits refusal from the fgit call immediately before edits; the questions.md refusal at :2033 does not carry it (Claim 13).
**Legibility-target:** for-author

`edits "$w" || return 1` directly follows the fgit status (`scripts/build-loop.sh:2115-2117`), with no fgit call in between. Bats case 5 asserts `refuse $B: the worktree with the default branch checked out has tracked edits the land can neither carry nor restore: shared.txt$FNOTE` and `[ "$(cat "$R/shared.txt")" = edit ]` (E1 ok; not ok at main, E2).

**Evidence:** `scripts/build-loop.sh:2015-2034`, `scripts/build-loop.sh:2115-2117`, `test/scripts/build-loop-merge.bats:74-86`, `fc-r1/bats-branch.txt`, `fc-r1/bats-main.txt`

---

## Claim 27: "fgit writes to a file, not $(...), so its FGIT_WHY and FGIT_NOTE survive." (and the rc handling that routes FGIT_WHY into WT_BASE_WHY)

**Location:** `scripts/build-loop.sh:2299-2306`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers FGIT_WHY reaching the --start refusal (bats 10) and the branch order; FGIT_NOTE's survival follows from the same call form but no case asserts the wt_base note.
**Legibility-target:** for-orchestrator-synthesis

```bash
# scripts/build-loop.sh:2300-2305
    fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" > "$GATE_TMP/wb" 2>/dev/null || rc=128
    out="$(cat "$GATE_TMP/wb")"
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 && -n "$FGIT_WHY" ]]; then WT_BASE_WHY="$FGIT_WHY"
    elif [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
    elif [[ "$rc" -eq 1 || -n "$out" ]]; then WT_BASE_WHY="... as a .gitignore of * does${out:+$FGIT_NOTE}"
```
(excerpt ends :2305; enclosing wt_base() continues to :2309 — read)

A redirected function call runs in the current shell, so the globals persist. A check-ignore failure runs only when fgit succeeded, and fgit reset FGIT_WHY to empty on entry (`:1061`), so a check-ignore failure falls to the generic line. Bats case 10 asserts the exact output `refuse $B: GIT_DIR is set in the caller's environment, ...; give --dir` (E1 ok).

**Evidence:** `scripts/build-loop.sh:2281-2309`, `scripts/build-loop.sh:2260`, `test/scripts/build-loop-dispatch.bats:57-61`, `fc-r1/bats-branch.txt`

---

## Claim 28: "fgit: remove's clean check is a git status in the worktree, run with these pairs."

**Location:** `scripts/build-loop.sh:2341`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the clean check running no planted lfs filter (required true) at the branch and running it at main; does not establish which other subprocesses `worktree remove` starts.
**Legibility-target:** for-author

`if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then` (`:2342`). Bats case 8 asserts `freed feat/x $W`, the worktree gone, and no `*-ran`, after a setup check that the owner's own status ran the clean filter. It passes at the branch (E1) and fails at main (E2), so the clean check's child process gets the env pairs.

**Evidence:** `scripts/build-loop.sh:2338-2347`, `test/scripts/build-loop-free.bats:55-63`, `fc-r1/bats-branch.txt`, `fc-r1/bats-main.txt`

---

## Claim 29: "A failed fgit read ran no git: its reason prints on its own, not as git's."

**Location:** `scripts/build-loop.sh:2343`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "kept" line form and the lock put back; "ran no git" means the remove itself did not run (fgit's own config/ls-files reads did); no bats case runs this path, but E4 runs fgit's read-failure return.
**Legibility-target:** for-author

```bash
# scripts/build-loop.sh:2344-2347
  local pre="git refused (" post=")"
  if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""; else why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"; fi
  git worktree lock --reason "${lk#locked }" "$p" 2>/dev/null || why+="; its lock could not be put back"
  echo "kept $b $p: $pre$why$post"
```

FGIT_WHY is non-empty only on a 125 return, which precedes `env ... git "$@"` (`:1063-1074` vs `:1086`).

**Evidence:** `scripts/build-loop.sh:2314-2348`, `scripts/build-loop.sh:1058-1087`, `fc-r1/probe2.txt`

---

## Claim 30: The ten bats case names state what each asserts

**Location:** `test/scripts/build-loop-check.bats:985-1045`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions (check 1-4, merge 5-7, free 8, dispatch 9-10), all passing at the branch. Two names carry rationale the case does not assert: case 6's "before reading W's filter drivers from it" and case 10's "before its base check reads filter drivers". The code order confirms both (`:1063` precedes `:1066`).
**Legibility-target:** for-orchestrator-synthesis

Examples:
- case 2 checks `ls .../plant-clean-ran .../inc-process-ran .../sub-clean-ran` as a setup gate, then `! ls "$BATS_TEST_TMPDIR"/*-ran` after `cook`, which matches "a submodule's or an include ... whatever its name" (the include defines `a=b.c`);
- case 9 asserts `[ ! -e .../clean-ran ] && [ -e .../smudge-ran ] && [ "$(cat "$W/a.bin")" = content ]`, which matches "runs no clean filter ... gets its lfs-shaped files through the smudge filter".

Other cases (paraphrased — no quote available because ten case bodies are summarised): each name's verb matches the case's final assertion.

**Evidence:** `test/scripts/build-loop-check.bats:985-1045`, `test/scripts/build-loop-merge.bats:74-106`, `test/scripts/build-loop-free.bats:55-63`, `test/scripts/build-loop-dispatch.bats:46-61`, `fc-r1/bats-branch.txt`

---

## Claim 31: 80cadb08: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver repository config named ...; at main a lying clean filter hid an owner's edit that the fast-forward then overwrote. fgit runs those calls with clean/smudge/process empty and required=false ... as GIT_CONFIG_KEY_n pairs after HARDEN's."

**Location:** `80cadb08` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four read sites failing at main and passing at the branch (bats 1/2, 5, 8, 9) and the pin mechanism as it stands at HEAD; the edit-overwrite claim rests on case 5's main failure, whose exact failure output was not inspected line by line.
**Legibility-target:** for-orchestrator-synthesis

E2 at main: cases 2, 5, 8 and 9 are not ok; at the branch (E1) they are ok. Pins: `for v in clean= smudge= process= required=false` (`scripts/build-loop.sh:1081`), counter from `${GIT_CONFIG_COUNT:-0}` (`:1059`).

**Evidence:** `fc-r1/bats-main.txt`, `fc-r1/bats-branch.txt`, `scripts/build-loop.sh:1058-1087`

---

## Claim 32: 80cadb08: "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** `80cadb08` (commit message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the conditional truth of the conclusion; the mechanism (writes unpinned) is right. Known open item A7, corrected in 270999db's body.
**Legibility-target:** for-orchestrator-synthesis

It holds for a filter in the repository's own config chosen by its own attributes (Claim 17). For lfs set up by plain `git lfs install`, the filter is in global config, and `GIT_CONFIG_GLOBAL=/dev/null` (`scripts/lib/dev-cycle-read.sh:371`) means the gate's writes produce pointers where the owner's git writes content. 270999db's body states the correction: "the unpinned writes give the content the owner's own git would only for a filter in the repository's own config". Mostly accurate rather than Incorrect: the mechanism is right, the conclusion only lacks its qualifier, and later history carries the qualifier.

**Evidence:** `scripts/lib/dev-cycle-read.sh:371`, `270999db` (commit message)

---

## Claim 33: 270999db: "security F1: git config alone honours GIT_CONFIG, which hid every driver name ...; the read now runs under env -u GIT_CONFIG, with a bats case; performance F1: gitlinks are found with grep -z before bash reads them"

**Location:** `270999db` (commit message)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the GIT_CONFIG behaviour (E3), the env -u read, the bats case and the grep pre-filter; the "comments ... corrected (fact-check claims 1, 9b, ...)" list was not re-traced item by item.
**Legibility-target:** for-author

E3 5/5b: git config with `GIT_CONFIG=empty.cfg` lists no filter names, while git status still runs the repository's filter. Code: `env -u GIT_CONFIG git -C "$d" config ...` (`scripts/build-loop.sh:1066`), `LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg"` (`:1073`). Bats case 3 is ok on the branch and not ok at main.

**Evidence:** `scripts/build-loop.sh:1066-1074`, `fc-r1/probe1.txt`, `fc-r1/bats-branch.txt`, `fc-r1/bats-main.txt`

---

## Claim 34: bb7bf9da: "with an absolute GIT_DIR set, fgit read the filter names from that repository while a submodule's status drops the variable ...; --merge, --land-cycle, --start and --prompt did not refuse it."

**Location:** `bb7bf9da` (commit message)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mode list. "--merge" is too broad: a self-merge --merge already refused through checkout_gate. dad5f52e's body records this overstatement.
**Legibility-target:** for-orchestrator-synthesis

checkout_gate refuses a stray variable before fgit: `[[ -z "$v" ]] || { CHECKOUT_WHY="$v is set, so git can read ..."; return 1; }` (`scripts/build-loop.sh:1715`), reached from check_line for self-merge briefs (`:1905`). The precise version: `--merge --approved`, `--land-cycle`, `--start` and `--prompt`. dad5f52e says: "bb7bf9da's body overstated it: self-merge --merge already refused these".

**Evidence:** `scripts/build-loop.sh:1711-1715`, `scripts/build-loop.sh:1905`, `dad5f52e` (commit message)

---

## Claim 35: dad5f52e: "fgit's stray-variable refusal reuses its siblings' wording; wt_base reads fgit's output from a file ... with a --start GIT_DIR bats case; the usage header names the stray-variable refusal under --merge into W, not under --free-worktrees (caller_gate refuses there first), and hangs the raw-read note on the tracked-edits refusal that carries it; stray_vars' comment names fgit"

**Location:** `dad5f52e` (commit message)
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers each listed change being present at HEAD; "hangs the raw-read note on the tracked-edits refusal" is the intent, and its placement is Claim 13's Mostly accurate.
**Legibility-target:** for-author

The texts match:
- fgit: `"${k%%$'\n'*} is set in the caller's environment, so git can read another repository, work tree, index or object store"` (`scripts/build-loop.sh:1063`);
- d6.sh: `"$v is set in the caller's environment, so git can read another repository, work tree, index or object store; unset it"` (`scripts/d6.sh:63`);
- caller_gate: `set in the caller's environment, so git can read ...` (`scripts/build-loop.sh:1033`).

dad5f52e's diff removes `unreadable (or a variable that points git elsewhere set),` from the free-worktrees kept line and adds the GIT_DIR list to the --merge W list (`:618-620`). It changes stray_vars' comment to `checkout_gate, caller_gate and fgit refuse them.` (`:1023-1024`), and adds dispatch case 10.

**Evidence:** `scripts/build-loop.sh:611-620`, `scripts/build-loop.sh:713-718`, `scripts/build-loop.sh:1023-1033`, `scripts/build-loop.sh:1063`, `scripts/d6.sh:63`, `test/scripts/build-loop-dispatch.bats:57-61`

---

## Claim 36: dad5f52e Notes: "covered by the full suites (280 ok)"

**Location:** `dad5f52e` (commit message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers nothing beyond the case counts below; does not establish which suites "the full suites" were or that 280 passed.
**Legibility-target:** for-orchestrator-synthesis

The message names no suite set. At dad5f52e the seven build-loop-*.bats files hold 251 `@test` cases, and the four touched files hold 158 (100 + 15 + 19 + 24) (paraphrased — no quote available because these are counts from `git show dad5f52e:<file> | grep -c '^@test'`). Neither is 280. To verify, one would need the command the loop ran, or a run of a named suite set at dad5f52e. A shape similar to the logged "All 85 tests ... pass" entry, but nothing shows a mismatch, so it is not logged.

**Evidence:** `dad5f52e:test/scripts/build-loop-check.bats`, `dad5f52e:test/scripts/build-loop-dispatch.bats`, `dad5f52e:test/scripts/build-loop-free.bats`, `dad5f52e:test/scripts/build-loop-merge.bats`

---

## Claims Requiring Attention

### Incorrect
- none

### Stale
- none

### Mostly Accurate
- **Claim 13** (`scripts/build-loop.sh:611-617`): the parenthetical saying the raw-read note appears ("the line then says so") sits after the questions.md clause, whose refusal (`:2033`) has no FGIT_NOTE. Move it to follow "(WHY names each such PATH, a rename by its destination)".
- **Claim 32** (`80cadb08` message): "content their own git would (git-lfs)" holds only for a filter in repository config. Known item A7, corrected in 270999db's body.
- **Claim 34** (`bb7bf9da` message): "--merge ... did not refuse it" is too broad: self-merge --merge already refused through checkout_gate. Corrected in dad5f52e's body.

### Unverifiable
- **Claim 36** (`dad5f52e` message): "280 ok" names no suite set; build-loop-*.bats has 251 cases and the four touched files have 158 at dad5f52e. Needs the command that produced the count.

## Goal-Alignment Note

**Success criterion (restated verbatim):** a code-fact-check report saved at the path below with first line `Commit: ce44ea99`, every claim tagged with a Legibility-target and a Scope: line, ending with a Goal-Alignment Note; your final message carries the summary (Incorrect/Stale/Mostly Accurate claims with file:line and evidence, plus escalations). Do not commit.

**Answered:** All ten areas the brief named were checked against ce44ea99. Where git behaviour or a gate outcome was the subject, the check ran it: the 10 branch cases (E1), the same cases at main (E2), and two git/fgit probes (E3, E4).
- The STATE_KEYS_RE comment's "three calls alone" holds: every git call in build-loop.sh was enumerated, and no other one can run a filter (Claim 16).
- The pass-3 fixes in dad5f52e are present and behave as stated: wt_base's FGIT_WHY routing (bats 10), the free-worktrees header no longer promises an unreachable stray-variable line, and the --merge W list gains the reachable one (Claims 14, 15, 27, 35).
- The research doc's counts reproduce exactly: 9 of 10 cases fail at main, 6 of the original 7, and the FP grep set matches (Claims 1, 11).

No Incorrect or Stale claim. One Mostly accurate finding on the branch's own text (Claim 13, a header parenthetical attached to the wrong refusal). Two concern commit-message history that later commits already correct (Claims 32 = A7, 34). One unverifiable test count (Claim 36).

**Out of scope:** code quality, the four-read/three-write design choice, hostile-author filters (S1), and the caller's own `git -c filter.*` pairs, which git applies after fgit's env pairs (named in Claims 16 and 22's Scope as residue, not a finding). The 0.03 s per 100k entries timing was not re-measured.

**Escalate:** none at blocking grade. Claim 13 is a one-phrase wording move in the usage header if this pass takes fixes; otherwise a rubric row.
