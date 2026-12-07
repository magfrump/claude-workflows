Commit: ce44ea99

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers`, branch `fix/gate-pin-filter-drivers`)
**Scope:** `git diff refs/heads/main...ce44ea99` restricted to `scripts/build-loop.sh`, `test/scripts/build-loop-{check,dispatch,free,merge}.bats`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`, the brief's Status line, and the commit messages of 80cadb08, 270999db, bb7bf9da and dad5f52e (review pass 4, final confirming pass, replicate r3 of k=3)
**Checked:** 2026-12-06 (probes ran 2026-12-07T04:44Z-04:52Z UTC)
**Total claims checked:** 27
**Summary:** 22 verified, 4 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

I read the hallucination-pattern log (`docs/reviews/hallucination-patterns.md`) first. Its one git-adjacent entry (a `GIT_CONFIG_COUNT` effect claimed without reading the caller's startup) is the shape behind Claims 6 and 7 below, which check reachability against the top-level `caller_gate` call. No claim here matches a logged fabrication, and none is a fabrication, so the log is not updated.

**Execution provenance.** The review rules allow no write in the worktree except this report, so captured output lives in the replicate scratch dir `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-03-gate-pin-filter-drivers/fc-r3/`, written `FC/` below. Git 2.39.5, bash 5.2.15.

| ID | Command | cwd | Exit | UTC | Output |
|---|---|---|---|---|---|
| E1 | `timeout 900 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats` | worktree at ce44ea99 | 0 (10/10 ok) | 2026-12-07T04:44:58Z | `FC/branch-bats.txt` |
| E2 | same command on `git archive d76eb925 scripts test` with the branch's four bats files copied in | `FC/main-KCjC` | 1 (9 of 10 fail; only case 7, the lfs fast-forward, passes) | 2026-12-07T04:45:13Z | `FC/main-bats.txt` |
| E3 | probe 1/2: a repo with a marking clean/smudge filter (required true); git status unpinned, with the three empty pins, with the pins plus required=false, raw bytes that only the clean filter maps; `git -c 'filter.a=b.c.clean='`; `GIT_CONFIG` against `git config` and `git status`; includes; and the gate's other work-tree calls (check-ignore, diff-index --cached [--quiet], ls-files --stage, worktree list/lock/unlock, hash-object --no-filters, rev-parse, worktree add, worktree remove) | `FC/probe1-YQn0`, `FC/probe2-tnXd` | 0 | 2026-12-07T04:46:32Z, 04:46:57Z | `FC/probe1.txt`, `FC/probe2.txt` |
| E4 | probe 3: `stray_vars` and `fgit` extracted verbatim from the worktree script (`FC/fgit-extract.sh.txt`) and run on a repo with a submodule holding a nested submodule, each with its own planted clean filter; a stray `GIT_DIR`; a git shim failing only the name read and logging any later git call | `FC/probe3-*` | 0 | 2026-12-07T04:47:14Z | `FC/probe3.txt`, `FC/probe3-run.bash.txt` |
| E5 | probe 4: `merge --ff-only` over a content change and a mode-only change, smudge filter logging each path it writes | `FC/probe4-hUb6` | 0 | 2026-12-07T04:49:11Z | `FC/probe4.txt` |
| E6 | `git ls-files -z --stage > fs; LC_ALL=C grep -z '^160000 ' fs > fg`, 100k-entry index, three runs under bash `time` | `FC/perf-*/r` | 0 | 2026-12-07T04:48:19Z | `FC/perf.txt` |
| E7 | `timeout 1800 bats test/scripts/build-loop-{check,merge,free,dispatch}.bats` (all cases) | worktree at ce44ea99 | 0 (158/158 ok) | 2026-12-07T04:49Z-04:52:31Z | `FC/bats-full.txt` |

Every probe ran in the foreground under `timeout` (or as a short foreground script) and finished. A `ps` check before writing found no process of this replicate still running (the bats processes listed belonged to another worktree's session).

---

## Claim 1: "fails 9 of the 10 cases it now selects, all but the lfs fast-forward case, which passes on both; on this branch all pass. The first seven are the original reproduction (6 of 7 fail at main); the GIT_CONFIG case (review pass 1) and the two GIT_DIR cases (review passes 2 and 3) were added with their fixes."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stated bats command at d76eb925 and at ce44ea99 on git 2.39.5, and which commit added each case; does not establish behaviour on other git versions.
**Legibility-target:** for-author

E2 prints `not ok` for cases 1-6 and 8-10 and `ok 7 --merge into W in a git-lfs-shaped repository (filter.lfs.required true) ...`; E1 prints 10/10 ok. 80cadb08 adds seven `@test`s (the honest-lfs, planted, H2-refusal, --start, free, --merge-edit and lfs-ff cases), 270999db the GIT_CONFIG case, bb7bf9da and dad5f52e one GIT_DIR case each (paraphrased — no quote available because the evidence is `git show <c> -- test | grep '^+@test'` output across four commits). Of the original seven only the lfs-ff case passes at main, so 6 of 7.

**Evidence:** `FC/main-bats.txt`, `FC/branch-bats.txt`, `test/scripts/build-loop-merge.bats:74-107`

---

## Claim 2: The seven-site table: lines at main 1642, 2038, 2063, 2073, 2261, 2222, 2187, their modes, read/write kinds and how each was confirmed at main

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:11-19`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the line numbers at d76eb925, the call at each, and the main-side failures E2 shows for the cited cases; does not establish the "scratch probe" row for the restore (not re-run here beyond E3's equivalent smudge on worktree add).
**Legibility-target:** for-orchestrator-synthesis

`git show d76eb925:scripts/build-loop.sh | sed -n Np` returns, e.g., `:1642` `git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status"`, `:2063` `git -C "$w" checkout-index -f -q -- "$p"`, `:2261` `if git -c status.showUntrackedFiles=normal worktree remove -- "$p"`, `:2187` `elif ! git worktree add -q --lock ...`. E2's failure of case 5 shows the harm row: at main `status 0`, `merged docs/working/briefs/2026-10-01-x.md ...`, so the owner's `edit` was overwritten.

**Evidence:** d76eb925 `scripts/build-loop.sh:1642,2038,2063,2073,2187,2222,2261`; `FC/main-bats.txt` (case 5, case 9)

---

## Claim 3: "The fast-forward writes again (or deletes) every path the restore wrote (restored paths are paths the merge changes), so pinning the restore would not keep the filter off those paths"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:30` (same claim at `scripts/build-loop.sh:997-999`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers RESTORE being a subset of CHANGED, CHANGED being main-to-merge-tree's diff, and the ff rewriting content and mode-only changes through smudge; does not establish what happens if the ff fails part way (a stated residual).

`edits` adds a path to RESTORE only under `elif [[ -n "${CHANGED[${x:3}]-}" ]]` (`scripts/build-loop.sh:2024-2025`); CHANGED comes from `ps` in `verdict_ok` (`:1919`) and, for `--land-cycle`, from `gate_git diff-tree -r --no-renames --raw -z ... "$MAIN_SHA" "$r"` (`:3061`, `:3069`); the ff is `merge --ff-only -q "$NEW"` from MAIN_SHA (`:2150`). E5: a content change and a mode-only change both pass through smudge (`smudged paths: a.t m.t`).

**Evidence:** `scripts/build-loop.sh:2018-2033`, `:2136-2154`, `:3061-3069`; `FC/probe4.txt`

---

## Claim 4: "`-c` splits at the first `=`, so a driver named `a=b` would pin the wrong key (tested)"; "`required=false`, without which `filter.lfs.required=true` makes status exit 128"; "`clean`, `smudge`, `process` empty (git treats an empty command as no filter)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:38,40`; same atoms in the fgit header `scripts/build-loop.sh:1041-1043,1048-1049`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's handling of these three facts; does not establish a caller's own `git -c filter.X.process=CMD` (it would come after the pins and re-enable the driver; a caller's `-c ...clean=` alone stays off because the empty `process` pin wins, E3).

E3: `git -c 'filter.a=b.c.clean=' config --list --show-scope` prints `command	filter.a=b.c.clean=` and `git config --get filter.a` returns `b.c.clean=` (key split at the first `=`). With the three empty pins and required true, `fatal: a.t: clean filter 'x' failed` / `rc=128`; adding `required=false`, `rc=0` and no filter ran. With raw bytes that only the clean filter maps, the owner's status ran the filter and showed nothing, the pinned one showed ` M a.t` and ran nothing.

**Evidence:** `FC/probe2.txt` lines 6-16, `FC/probe1.txt` line 20, `FC/probe3.txt` (`b.c.clean=`)

---

## Claim 5: "Name source: ... run with `GIT_CONFIG` unset (git config alone reads that legacy variable's one file ...), at the call's own directory (includes and `config.worktree` counted ...), plus each populated submodule below it, since status recurses into submodules and git passes the pairs to that child (probed, tested)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:39`; same atoms in the fgit header `scripts/build-loop.sh:1043-1047`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GIT_CONFIG affecting `git config` but not `git status`, includes counted, and pins reaching submodule statuses two levels deep; does not establish `config.worktree` (not probed; git reads it only with `extensions.worktreeConfig`) or a submodule populated only under a relocated `core.worktree` (a stated residual).

`rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk"` (`scripts/build-loop.sh:1066`). E3: with `GIT_CONFIG=empty.cfg`, `git config --get-regexp` lists nothing and with a missing file `rc(missing)=1`, while `env -u GIT_CONFIG` lists `filter.x.*`; an `include.path` file adds `filter.inc.clean`. E4: with top, mid and deep planted filters, the owner's status ran `deep-ran mid-ran top-ran`; the extracted `fgit . status ... --ignore-submodules=none` ran none (`fgit status ran: []`).

**Evidence:** `scripts/build-loop.sh:1058-1087`; `FC/probe1.txt` lines 21-35; `FC/probe3.txt`; E1 cases 2 and 3

---

## Claim 6: "Now `--merge --approved` and `--land-cycle` refuse them when the default branch is checked out in a worktree (W), and `--start` and `--prompt` on the default worktree base; with `--dir`, a reused worktree or no such checkout no fgit call runs ... The orchestrator's `--state` refuses them each iteration."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the call sites of fgit and caller_gate and E1's two GIT_DIR cases (--merge --approved into W, --start); does not establish a run of --land-cycle or --prompt with GIT_DIR set (static only), nor what earlier git calls do when GIT_DIR points at a different repository.

fgit runs only at `checkout_gate` (`:1719`), `land` inside `if [[ -n "$w" ]]` (`:2115`), `wt_base` (`:2300`, reached from dispatch only when `[[ "$DIR" == "$MAINWT/$WT_BASE_NAME/wt-$stem" ]]`, `:2260`, and from `--worktree-base`, `:3156`) and `free_one` (`:2342`). `land cycle` is called from `--land-cycle` (`:3070`). `caller_gate` runs at startup only for `state|free-worktrees|worktree-base|health-prep` (`:1132`). E1 cases 6 and 10 pass with the exact refusal text.

**Evidence:** `scripts/build-loop.sh:1132,1719,2115,2260,2300,2342,3070,3156`; `FC/branch-bats.txt`

---

## Claim 7: Residuals: global lfs config read by no gate call; enumeration window; relocated submodule work tree; failing or hanging smudge; filters still run in the three writes; false refusal and where the way forward is named

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47-54`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the mechanisms each residual names, read from git_harden, fgit and the four call sites; does not establish the frequency claims ("rarely", "unusual layout") or the fail-part-way behaviour of a real git-lfs.

`export GIT_CONFIG_COUNT="$c" ... GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:370`); nested submodules are found by `[[ "$k" != 160000\ * || ! ( -e "$d/$p/.git" || -L "$d/$p/.git" ) ]] || todo+=("$d/$p")` (`scripts/build-loop.sh:1077`), so only a `.git` under DIR/PATH counts. The way forward is appended at `checkout_gate` (`...(git status)$FGIT_NOTE"`, `:1721`), `edits` (`:$bad$FGIT_NOTE"`, `:2031`), `free_one` (`$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"`, `:2345`) and in `wt_base` after the `.gitignore` text (`...as a .gitignore of * does${out:+$FGIT_NOTE}"`, `:2305`).

**Evidence:** `scripts/lib/dev-cycle-read.sh:362-371`; `scripts/build-loop.sh:1058-1087,1721,2031,2305,2345`

---

## Claim 8: "Cost: ... about 0.03 s per 100k entries after the grep pre-filter"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:49`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the ls-files plus grep step on a 100k-entry index on this host; does not establish the cost of the per-directory `git config` read or other hosts.

E6 measured `0.047 s`, `0.047 s`, `0.052 s` for `git ls-files -z --stage > fs; LC_ALL=C grep -z "^160000 " fs > fg` over 100,000 entries; pass 3's replicate measured 0.024 s on its host. The figure is host-dependent; "about 0.03-0.05 s" would be the precise version.

**Evidence:** `scripts/build-loop.sh:1072-1073`; `FC/perf.txt`

---

## Claim 9: "Other config families ...: none found that the gate's work-tree calls would run once hooks, fsmonitor and filters are pinned. `diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; ... `log.showSignature` and `commit.gpgSign` pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:55`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the flags at the gate's diff calls and HARDEN's pins; does not establish an exhaustive audit of every git config key that names a command (e.g. `submodule.recurse` making the ff or worktree add recurse, which runs submodule filters already unpinned in those writes).

`gate_git diff --numstat ... --no-ext-diff --no-textconv --text` (`scripts/build-loop.sh:1497`), `diff -U0 ... --no-ext-diff --no-textconv` (`:1506`), `diff-tree -p ... --no-ext-diff --no-textconv` (`:2568`); `HARDEN=(... log.showSignature=false commit.gpgSign=false ...)` (`scripts/lib/dev-cycle-read.sh:359`).

**Evidence:** `scripts/build-loop.sh:1497,1506,2568`; `scripts/lib/dev-cycle-read.sh:359`

---

## Claim 10: "Failure-pattern grep: FP-030, FP-051, FP-052, FP-055, FP-084, FP-113, FP-127, FP-162, FP-174, FP-178, FP-185, FP-188, FP-207" with the stated grep; FP-188 and FP-113 as the bearing ones; "Failure-pattern skip: a recurrence of FP-188's class"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:59-63`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the grep's ID set at ce44ea99 and the two entries' subjects; does not judge whether a new FP entry was warranted.

Running the quoted grep and extracting IDs gives exactly `FP-030 FP-051 FP-052 FP-055 FP-084 FP-113 FP-127 FP-162 FP-174 FP-178 FP-185 FP-188 FP-207`. `- **FP-113** ... symptom:every-existing-clone-fails-the-new-pre-run-gate cause:overbroad-guard` (`docs/failure-patterns.md:255`); `- **FP-188** ... symptom:hardened-git-log-in-a-checkout-still-honours-repo-local-i18n-logOutputEncoding...` (`:330`).

**Evidence:** `docs/failure-patterns.md:255,330`; command run in the worktree at 2026-12-07T04:48Z (output in this session's transcript; ID list reproduced above)

---

## Claim 11: --check usage: the self-merge checkout refusal includes "the filter drivers it pins off or the submodules it reads them from unreadable"; "git status runs with no filter driver, so a filtered file it must hash again ... reads as modified unless its raw bytes match, and the line then says so"

**Location:** `scripts/build-loop.sh:403-415`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two fgit refusals and the appended note on --check's checkout line; does not establish the note for a status difference that is not a filtered file (the note is appended whenever any driver is pinned, worded "can").

`CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"` and `"the checkout's index or tracked files differ from that commit (git status)$FGIT_NOTE"` (`scripts/build-loop.sh:1720-1721`). E1 case 4: `coref "the filter drivers configured in . could not be read (git config exit 3)"` and `coref "the submodules in . could not be listed"` pass; case 1: `coref "$STAT$FNOTE"` passes. E3 showed the raw-bytes behaviour (` M a.t` pinned, clean unpinned).

**Evidence:** `scripts/build-loop.sh:1711-1722`; `test/scripts/build-loop-check.bats:985-1044`; `FC/branch-bats.txt`; `FC/probe2.txt`

---

## Claim 12: --merge into W usage: "... restoring questions-archive.md by the archive rule (git status reads W with no filter driver: a filtered file it must hash again reads as such an edit unless its raw bytes match, and the line then says so), or git status fails or warns there, or the filter drivers it pins off or the submodules it reads them from are unreadable, or GIT_DIR ... is set"

**Location:** `scripts/build-loop.sh:611-620`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which refusals carry FGIT_NOTE and the reachability of the fgit and stray-variable refusals under --merge into W; does not establish the self-merge path (checkout_gate refuses a stray variable first, as "--check's own refusals").

The refusals are reachable (E1 cases 5 and 6). But the parenthetical sits directly after the questions.md clause, whose refusal carries no note: `MERGE_WHY="$in has an edited questions file the land would carry while restoring docs/working/questions-archive.md, losing the entries moved out of it:$lose"` (`scripts/build-loop.sh:2032`), and that check is a raw `hash-object --no-filters` (`:2030`), not status. Only the tracked-edits refusal ends `...:$bad$FGIT_NOTE"` (`:2031`). The precise version places the parenthetical after "(WHY names each such PATH, a rename by its destination)". dad5f52e's body describes the intent ("hangs the raw-read note on the tracked-edits refusal").

**Evidence:** `scripts/build-loop.sh:599-628,2018-2033,2115-2116`; `test/scripts/build-loop-merge.bats:74-90`

---

## Claim 13: --free-worktrees kept line: "... the filter drivers it pins off or the submodules it reads them from unreadable, or git refused"

**Location:** `scripts/build-loop.sh:713-718`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers reachability from free_one and that the stray-variable case is (correctly) left to the startup refuse-state line; does not rest on a bats case for free_one's read failure (none exists).

`if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""; else why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"; fi` then `echo "kept $b $p: $pre$why$post"` (`scripts/build-loop.sh:2345-2347`). With a stray variable `caller_gate || exit 2` runs first for `free-worktrees` (`:1132`), matching the header's "as for --state, a refuse state line ... a GIT_DIR-style variable" (`:727-729`).

**Evidence:** `scripts/build-loop.sh:1132,2314-2348,699-729`

---

## Claim 14: --worktree-base refusal list: "a mkdir or write failed, or git status or check-ignore failed"

**Location:** `scripts/build-loop.sh:746`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the refusal texts wt_base can now produce under --worktree-base; this header line is unchanged by the branch, and the residue is only that a new reachable refusal wording is not named.

The branch adds `if [[ "$rc" -gt 1 && -n "$FGIT_WHY" ]]; then WT_BASE_WHY="$FGIT_WHY"` (`scripts/build-loop.sh:2303`), so `--worktree-base` can print `refuse worktree-base: the filter drivers configured in MAINWT could not be read (git config exit N)` or `... the submodules in MAINWT could not be listed` (`:3156`). "git status ... failed" covers it only loosely; the --check, --merge and --free-worktrees lines name it explicitly. (The stray-variable case is unreachable here: `caller_gate` runs first, `:1132`.)

**Evidence:** `scripts/build-loop.sh:731-752,2281-2311,3156`

---

## Claim 15: "fgit pins every filter driver off in the calls that only read a work tree ... A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and the worktree add of --start and --prompt."

**Location:** `scripts/build-loop.sh:987-991`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every git call in build-loop.sh and its sourced libs that touches a work tree, for a filter defined in repository or submodule config; does not establish the stated residuals (enumeration window, relocated submodule), nor a filter the caller itself supplies by `git -c filter.X.process=...` (comes after the pins).

Enumeration (paraphrased — no quote available because the claim covers every call site across build-loop.sh, lib/dev-cycle-read.sh, lib/rubric-check.sh and lib/migrations.sh): work-tree reads under fgit are the three statuses (`:1719`, `:2115`, `:2300`) and `worktree remove` (`:2342`); unpinned writes are `checkout-index -f` (`:2140`), `merge --ff-only` (`:2150`) and `worktree add` (`:2264`, both modes). Every other call runs no filter: E3 shows none for `check-ignore` (`:2302`, `:2385`), `diff-index --cached [--quiet]` (`:2775`, `:3048`), `ls-files -z --stage` (fgit's own, `:1072`), `worktree list/lock/unlock`, `hash-object --no-filters` (`:2030`, `:2045`, `:2137`) and rev-parse/symbolic-ref; `gate_git` calls (merge-tree, diff, diff-tree, commit-tree) run in gate_repo, whose config and attributes are empty (`:1419-1431`); lib reads are object reads (`git log`, `git grep "$MAIN_SHA"`, `ls-files --others`) and migrations' `git init` in a temp dir. E3 also shows `worktree add` running smudge and `worktree remove` running clean when unpinned; E1 case 8 shows remove pinned.

**Evidence:** `scripts/build-loop.sh:1058-1087,1719,2115,2140,2150,2264,2300,2302,2342,2385,2775,3048`; `FC/probe1.txt`; `FC/branch-bats.txt`

---

## Claim 16: "For a filter in the repository's own config ..., chosen by the repository's own attributes, each writes the content the owner's own git would ... A filter in global or system config, or chosen by core.attributesFile, no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:991-997`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git_harden's exports and E1's lfs-shaped write cases; does not establish that the owner's git uses no global override for the same driver (a repo `clean`/`smudge` plus a global `process` would differ), nor a filter supplied by the caller's own `git -c`.

`HARDEN=(... core.attributesFile=/dev/null ...)` and `export ... GIT_ATTR_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` (`scripts/lib/dev-cycle-read.sh:359,370`). E1 cases 7 and 9: W's and the loop's new `.bin` files hold `content` and `smudge-ran` exists.

**Evidence:** `scripts/lib/dev-cycle-read.sh:359-371`; `test/scripts/build-loop-merge.bats:94-107`; `test/scripts/build-loop-dispatch.bats:46-55`

---

## Claim 17: "stray_vars: ... checkout_gate, caller_gate and fgit refuse them."

**Location:** `scripts/build-loop.sh:1021-1024`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three callers; does not establish that every mode reaches one of them (Claim 6 lists the modes where none runs).

`x="$(stray_vars)"; v="${x%%$'\n'*}"` (`:1714`), `for v in $(stray_vars); do` (`:1032`), `k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY=...; return 125; }` (`:1063`). E4: `stray rc=125 WHY=[GIT_DIR is set in the caller's environment, ...]`.

**Evidence:** `scripts/build-loop.sh:1025-1036,1063,1711-1715`; `FC/probe3.txt`

---

## Claim 18: fgit header: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false, so a git-lfs repository (filter.lfs.required=true) is read, not refused."

**Location:** `scripts/build-loop.sh:1041-1043`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same evidence and residue as Claim 4, for the code comment.

`for v in clean= smudge= process= required=false; do pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}")` (`:1081-1082`); E3 as in Claim 4.

**Evidence:** `scripts/build-loop.sh:1080-1084`; `FC/probe2.txt`

---

## Claim 19: fgit header: "The names come from git config at DIR, includes counted (with GIT_CONFIG unset ...), and from each populated submodule below it at any depth, whose own status git runs with these pairs."

**Location:** `scripts/build-loop.sh:1043-1047`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as Claim 5, for the code comment; "populated" means a `.git` file, directory or link at DIR/PATH.

E4 ran the extracted function over a two-level nesting with no filter running; `todo+=("$d/$p")` (`:1077`) queues each populated gitlink and the `while [[ ${#todo[@]} -gt 0 ]]` loop (`:1064`) reads each in turn.

**Evidence:** `scripts/build-loop.sh:1064-1079`; `FC/probe3.txt`

---

## Claim 20: fgit header: "They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding "="."

**Location:** `scripts/build-loop.sh:1048-1049`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers index ordering and the `-c` split; does not establish precedence over the caller's own `git -c` pairs (git reads GIT_CONFIG_PARAMETERS after the env pairs, E3's `--show-origin` output).

`local d="$1" c="${GIT_CONFIG_COUNT:-0}"` (`:1059`), where git_harden left `GIT_CONFIG_COUNT` past HARDEN's pairs (`scripts/lib/dev-cycle-read.sh:367-370`), and the call is `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`:1086`). E3: `-c 'filter.a=b.c.clean='` stores key `filter.a`.

**Evidence:** `scripts/build-loop.sh:1059,1086`; `scripts/lib/dev-cycle-read.sh:362-371`; `FC/probe2.txt` lines 19-22

---

## Claim 21: fgit header: "A read that fails, or a stray_vars variable set ..., sets FGIT_WHY and returns 125 without running git (H2). FGIT_NOTE, set when any driver was pinned, ... a fragment starting "; ", for the end of a refusal."

**Location:** `scripts/build-loop.sh:1049-1056`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three refusal returns and FGIT_NOTE's condition and form; "without running git" means without running the wrapped call (fgit's own `git config`/`ls-files` reads do run).

`[[ "$rc" -le 1 ]] || { FGIT_WHY="the filter drivers configured in $d could not be read (git config exit $rc)"; return 125; }` (`:1067`), the two `could not be listed` returns (`:1072`, `:1074`), `[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files ..."` (`:1085`). E4's shim, which logs every git call after the name read, logged none (`shimlog: ` empty) and fgit returned `rc=125`.

**Evidence:** `scripts/build-loop.sh:1058-1087`; `FC/probe3.txt`

---

## Claim 22: checkout_gate header: "a change git status shows (an unmerged path among them), read by fgit with no filter driver ... checkout conversions (autocrlf; filters, read raw)"

**Location:** `scripts/build-loop.sh:1702-1707`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the status call and its pin; does not establish autocrlf behaviour (unchanged by the branch).

`fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status"` (`:1719`); E1 cases 1-3.

**Evidence:** `scripts/build-loop.sh:1696-1722`; `FC/branch-bats.txt`

---

## Claim 23: wt_base: "fgit writes to a file, not $(...), so its FGIT_WHY and FGIT_NOTE survive." and the rc routing of FGIT_WHY into WT_BASE_WHY

**Location:** `scripts/build-loop.sh:2299-2305`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the FGIT_WHY path (E1 case 10) and, statically, the FGIT_NOTE path; no bats case exercises the note in wt_base.

`fgit "$MAINWT" -C "$MAINWT" status ... > "$GATE_TMP/wb" 2>/dev/null || rc=128` then `out="$(cat "$GATE_TMP/wb")"`, `if [[ "$rc" -gt 1 && -n "$FGIT_WHY" ]]; then WT_BASE_WHY="$FGIT_WHY"`, and the note only as `${out:+$FGIT_NOTE}` (`:2300-2305`). fgit runs in the current shell, and dispatch calls `! wt_base` in the current shell (`:2260`). E1 case 10 prints `refuse $B: GIT_DIR is set in the caller's environment, ...; give --dir`.

**Evidence:** `scripts/build-loop.sh:2281-2311,2260`; `test/scripts/build-loop-dispatch.bats:58-62`

---

## Claim 24: free_one: "fgit: remove's clean check is a git status in the worktree, run with these pairs." and "A failed fgit read ran no git: its reason prints on its own, not as git's."

**Location:** `scripts/build-loop.sh:2341-2346`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pinned clean check (E1 case 8) and the print branch; does not rest on a bats case for the failed-read line (static), and the relock runs on both branches.

E3 shows an unpinned `worktree remove` running the clean filter (`[worktree-remove] RAN: clean-ran`); E1 case 8 shows the pinned one running none and printing `freed feat/x $W`. `if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""; else ...` (`:2345`), with FGIT_WHY cleared at fgit's start (`:1062`), so a git refusal never carries a stale reason.

**Evidence:** `scripts/build-loop.sh:2314-2348`; `FC/probe1.txt` line 62; `test/scripts/build-loop-free.bats:55-63`

---

## Claim 25: The ten new or changed bats cases' names describe what they assert

**Location:** `test/scripts/build-loop-check.bats:988-1044`, `test/scripts/build-loop-merge.bats:74-107`, `test/scripts/build-loop-free.bats:55-63`, `test/scripts/build-loop-dispatch.bats:46-62`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each name against its assertions, the main-side failures (E2) and the full four suites at ce44ea99 (E7, 158/158); does not establish the `--prompt` or `--land-cycle` paths, which no case runs.

Each name matches its body (paraphrased — no quote available because the claim spans ten test bodies): case 2 plants a repo, submodule and include filter (one named `a=b.c`) by info/attributes and .gitattributes and asserts no `*-ran` file; case 6 asserts the `GIT_DIR is set in the caller's environment` refusal with `--approved Q-001`; cases 7 and 9 assert `content` written and `smudge-ran`, case 9 also `! -e clean-ran`. E7: 158 ok, 0 not ok.

**Evidence:** `FC/branch-bats.txt`, `FC/main-bats.txt`, `FC/bats-full.txt`

---

## Claim 26: Commit messages 80cadb08, 270999db, bb7bf9da: what each fixed and claimed

**Location:** commits 80cadb08, 270999db, bb7bf9da (bodies)
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each body's claims against the code at that commit and today; most-severe parts named below; the rest of each body is Verified.

80cadb08's "The three writes ... stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)" overstates for a global-config lfs, which no gate call reads (`GIT_CONFIG_GLOBAL=/dev/null`, `scripts/lib/dev-cycle-read.sh:370`); open item A7, corrected in 270999db's body ("a filter in global config no gate call reads"). Mechanism right, conclusion missing the repo-config qualifier: Mostly accurate. bb7bf9da's "--merge, --land-cycle, --start and --prompt did not refuse it" overstates for self-merge `--merge`, which `checkout_gate` already refused at 270999db (`x="$(stray_vars)"` at its `:1701`), as dad5f52e's body itself notes. 270999db's claims (`env -u GIT_CONFIG`, `grep -z` pre-filter, a bats case) hold: E2 shows its GIT_CONFIG case failing at main.

**Evidence:** `git show -s 80cadb08 270999db bb7bf9da`; `git show 270999db:scripts/build-loop.sh` (`:1014`, `:1119`, `:1701`); `scripts/build-loop.sh:1066,1072-1073`

---

## Claim 27: dad5f52e: "these fixes ... are wording plus one call-site change covered by the full suites (280 ok)"

**Location:** commit dad5f52e (Notes line)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only the count's provenance; the rest of dad5f52e's body is Verified (stray wording shared with caller_gate, wt_base to a file with a --start GIT_DIR case, the stray refusal moved from --free-worktrees to --merge into W, stray_vars comment) except its "hangs the raw-read note on the tracked-edits refusal", which Claim 12 rates Mostly accurate.

The four touched suites hold 158 cases (E7, all ok at ce44ea99) and the seven build-loop suites 251 at dad5f52e (paraphrased — no quote available because the counts come from `grep -c '^@test'` over `git show dad5f52e:<file>`); which suites make up 280 is not recorded in the commit or rubric (`covered by the full suites (280 ok)`, `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:87`). Verifying needs the suite list that run used.

**Evidence:** `git show -s dad5f52e`; `docs/reviews/code-review-rubric-2026-12-03-fix-gate-pin-filter-drivers.md:87`; `FC/bats-full.txt`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 8** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:49`): the 0.03 s per 100k figure is host-dependent; 0.047-0.052 s here.
- **Claim 12** (`scripts/build-loop.sh:614-616`): the raw-read parenthetical follows the questions.md clause, whose refusal carries no note; move it after "(WHY names each such PATH, a rename by its destination)".
- **Claim 14** (`scripts/build-loop.sh:746`): --worktree-base's list does not name the new fgit read-failure refusal it can now print.
- **Claim 26** (commits 80cadb08, bb7bf9da): A7's lfs overstatement (corrected by 270999db) and bb7bf9da's "--merge did not refuse" (self-merge did; noted by dad5f52e).

### Unverifiable
- **Claim 27** (commit dad5f52e): "280 ok" needs the suite list that run used; the four touched suites pass 158/158 at ce44ea99.

## Goal-Alignment Note

The goal is to confirm fix/gate-pin-filter-drivers is clean before it merges. On the claims that matter to that goal, the branch holds: every git call in build-loop.sh and its libs that could run a filter was enumerated, and outside the three documented writes none does (E3); fgit's pins, name sources, submodule depth, refusals and FGIT_WHY/FGIT_NOTE routing behave as commented (E3, E4, E1); the reproduction count is exact (9 of 10 failing at main); and the four touched suites pass whole after the main merge (158/158). Nothing found refutes a mechanism the gate relies on. The remaining items are wording: one usage-header parenthetical in a misleading position (Claim 12), one header list that does not name a new refusal (Claim 14), a host-dependent timing (Claim 8), two commit-body overstatements already corrected in later commits (Claim 26), and an unsourced test count (Claim 27). The caller's own `git -c filter.X.process=...` overriding the pins (Claims 4, 15, 20 scopes) is a caller-trust edge the existing comments already accept ("the caller's own git -c pairs still apply"), not a finding.

**Escalate:** nothing blocking.
