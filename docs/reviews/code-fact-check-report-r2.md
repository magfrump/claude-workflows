Commit: bb7bf9da

# Code Fact-Check Report

**Repository:** claude-workflows, worktree `/workspace/.worktrees/wt-2026-12-03-gate-pin-filter-drivers`
**Scope:** branch `fix/gate-pin-filter-drivers`, `git diff d76eb925..bb7bf9da` (`scripts/build-loop.sh`, `test/scripts/build-loop-{check,merge,free,dispatch}.bats`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md`) and the bodies of commits 80cadb08, 270999db, bb7bf9da. Final confirming pass (pass 3), replicate r2.
**Checked:** 2026-12-03 (executions ran 2026-12-04T01:58Z-02:01Z UTC)
**Total claims checked:** 39
**Summary:** 31 verified, 5 mostly accurate, 1 stale, 1 incorrect, 1 unverifiable

Hallucination log `docs/reviews/hallucination-patterns.md` read first. Claim 1 resembles the logged pattern "All 85 tests across the code-review suites pass ... but the suites hold 97" (a count in prose that drifted when cases were added); no other claim matches a logged pattern.

Execution provenance (all runs in the scratch dir `S=/tmp/claude-1000/s/002656775965/scratchpad/2026-12-03-gate-pin-filter-drivers/review3/fc2`, never in the worktree; git 2.39.5, bats from `/usr/bin/bats`, no git-lfs installed, no network):

- **E1 (branch):** cwd `$S/br` (a `git archive bb7bf9da` copy, `git init -q .` added), `timeout 1200 bats -f 'gate-pin-filter-drivers' test/scripts/build-loop-{check,merge,free,dispatch}.bats`, started 2026-12-04T01:58:16Z, exit 0, 9 of 9 ok. Output: `$S/logs/bats-br.txt`.
- **E2 (main):** cwd `$S/main` (a `git archive d76eb925` copy with bb7bf9da's four bats files copied in), same command, started 2026-12-04T01:58:16Z, exit 1: 8 of 9 not ok, only case 7 ("--merge into W in a git-lfs-shaped repository") ok. Output: `$S/logs/bats-main.txt`.
- **E3 (no GIT_CONFIG fix):** cwd `$S/nofix` (E1's copy with `env -u GIT_CONFIG` removed from fgit's config read), `timeout 600 bats -f 'GIT_CONFIG set' test/scripts/build-loop-check.bats`, started 2026-12-04T01:58:35Z, exit 1 ("the gate ran a filter"). Output: `$S/logs/bats-nofix.txt`.
- **P1 (git semantics):** cwd `$S/probe1`, a zsh script with `set -x`, started 2026-12-04T01:58:58Z, ran to its `done` line (exit 0). Output: `$S/logs/probe1.txt`.
- **P2 (submodules, GIT_DIR, racily clean):** cwd `$S/probe2`, started 2026-12-04T01:59:17Z, ran to `done` (exit 0). Output: `$S/logs/probe2.txt`.
- **P3 (-c against env pairs):** cwd `$S/probe3`, started 2026-12-04T02:00:46Z, the git call exited 0 (the wrapper's trailing `cat` of its own output file failed, exit 1; the log is complete). Output: `$S/logs/probe3.txt`.
- **P4 (cost):** cwd `$S/probe4/r`, a 100,000-entry index, then `git ls-files -z --stage` plus `LC_ALL=C grep -z '^160000 '` timed three times, started 2026-12-04T02:01:05Z, exit 0. Output: `$S/logs/probe4.txt`.

No probe process is still running (checked with `ps` before writing this report).

---

## Claim 1: "fails 6 of 7 cases (all but the lfs fast-forward case, which passes on both); on this branch all pass. The GIT_CONFIG case added after review pass 1 also fails without its fix."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`
**Type:** Behavioral
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reproduction command run against main's script with bb7bf9da's test files, and the GIT_CONFIG case without its fix; does not establish the counts at 80cadb08's or 270999db's test sets beyond the `@test` counts below.

The filter now selects 9 cases, not 7. At 80cadb08 it selected 7, at 270999db 8, at bb7bf9da 9 (paraphrased — no quote available because these are `git grep -h '@test.*gate-pin-filter-drivers' <commit> -- test/scripts/ | wc -l` counts, not file text). E2 shows main fails 8 of 9: besides the 6 cases the sentence names and the GIT_CONFIG case, the bb7bf9da case "--merge into W refuses with GIT_DIR set" also fails at main (`$S/logs/bats-main.txt`: `not ok 6 --merge into W refuses with GIT_DIR set ...`, status 0, `merged ...`). The lfs fast-forward case does pass on both (`ok 7` in E1 and E2). "On this branch all pass" holds (E1, 9 of 9). "The GIT_CONFIG case ... also fails without its fix" holds: E3 fails with `# the gate ran a filter`. The sentence was accurate at 270999db and was not updated when bb7bf9da added the GIT_DIR case. It should read "fails 8 of 9 (all but the lfs fast-forward case)".

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`, `test/scripts/build-loop-merge.bats:89`, `$S/logs/bats-main.txt`, `$S/logs/bats-br.txt`, `$S/logs/bats-nofix.txt`
**Legibility-target:** for-author

---

## Claim 2: "The design pass merged at ab327abf ... named five calls. This pass found seven" and the site table's "line at main" column

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:9-19`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the ab327abf reference and the seven line numbers at d76eb925; the "Confirmed at main by" column is covered by Claims 3 and 28-30 (E2); does not establish that no eighth site exists (Claim 15 covers that).

The design doc at ab327abf says `The gate does run a repository's filter drivers, in five calls (see the residual section below).` (`ab327abf:docs/working/research-2026-12-03-git-hooks-config-writes-design.md:64`). Each line number names the call at d76eb925: `1642:   git status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none`, `2038:     git -C "$w" status --porcelain=v1 -z --untracked-files=no`, `2063:     git -C "$w" checkout-index -f -q -- "$p"`, `2073:     GIT_REFLOG_ACTION="$msg" git -C "$w" -c gc.auto=0 ...` (the `merge --ff-only`), `2261:   if git -c status.showUntrackedFiles=normal worktree remove -- "$p"`, `2222:     out="$(git -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" ...`, `2187:     elif ! git worktree add -q --lock ...` (all `d76eb925:scripts/build-loop.sh` at those lines).

**Evidence:** `d76eb925:scripts/build-loop.sh:1642`, `:2038`, `:2063`, `:2073`, `:2187`, `:2222`, `:2261`; `ab327abf:docs/working/research-2026-12-03-git-hooks-config-writes-design.md:64`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "at main a planted clean filter that prints main's bytes hid an owner's edit from the W status, and the fast-forward then overwrote it"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the bats case's setup (a same-size edit, a clean filter that echoes `base`) at main; does not establish the outcome for an edit that changes the file's size (git sees that by stat alone).

E2's case 5 at main ends `status 0` with `merged docs/working/briefs/2026-10-01-x.md ...` and `path ... M shared.txt`. The failing assertion is the one requiring `[ "$(cat "$R/shared.txt")" = edit ]` (`test/scripts/build-loop-merge.bats:86`), so W's edit was overwritten. On the branch the same case refuses (E1 `ok 5`).

**Evidence:** `test/scripts/build-loop-merge.bats:74-87`, `$S/logs/bats-main.txt`, `$S/logs/bats-br.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "`-c` splits at the first `=`, so a driver named `a=b` would pin the wrong key (tested)"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers git 2.39.5's parsing of `-c`; does not establish behaviour of other git versions.

P1 step E: `git -c 'filter.a=b.c.clean=' config --list` prints `filter.a=b.c.clean=`, i.e. key `filter.a`, value `b.c.clean=` (`$S/logs/probe1.txt:60`).

**Evidence:** `$S/logs/probe1.txt:45-60`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: "Name source: `git config --name-only -z --get-regexp '^filter\.'`, run with `GIT_CONFIG` unset (git config alone reads that legacy variable's one file ...), at the call's own directory (includes ... counted ...), plus each populated submodule below it, since status recurses into submodules and git passes the pairs to that child"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers GIT_CONFIG's effect on `git config` versus `git status`, include counting, and the env pairs reaching a submodule's status; does not establish the `config.worktree` part (not probed; git reads it only with `extensions.worktreeConfig`).

P1 step F: with `GIT_CONFIG` set to an empty file, `git config --name-only --get-regexp '^filter\.'` exits 1 with no names, while `git status` under the same variable still ran the repository's clean filter (`clean-ran` appears; `$S/logs/probe1.txt:66-74`). A missing GIT_CONFIG file also gives exit 1 with no names (`:75-77`). Step G lists `filter.inc.clean` from an included file (`:83-84`). P2 J1: a pinned pair in the environment stopped the submodule's clean filter on a stat-stale file (`no marker`), and P2 J3's trace shows the child is `cd sub; unset GIT_PREFIX; GIT_DIR=.git git status --porcelain=2` (`$S/logs/probe2.txt`). The code: `rc=0; env -u GIT_CONFIG git -C "$d" config -z --name-only --get-regexp '^filter\.' > "$GATE_TMP/fk"` (`scripts/build-loop.sh:1065`). E1 case 2 (submodule, include, info/attributes) passes; E3 fails without `env -u`.

**Evidence:** `scripts/build-loop.sh:1057-1086`, `$S/logs/probe1.txt`, `$S/logs/probe2.txt`, `$S/logs/bats-br.txt`, `$S/logs/bats-nofix.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "`clean`, `smudge`, `process` empty (git treats an empty command as no filter) and `required=false`, without which `filter.lfs.required=true` makes status exit 128"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:40`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers clean and process pinned empty on a stat-stale file, and required true with an empty clean; does not separately probe an empty smudge (the gate's pinned calls only read, and E1 case 8 pins it on a remove).

P1 step B (empty clean) and step C (process only, pinned empty): `rc=0` and no marker file (`$S/logs/probe1.txt:19-32`). Step D: with `required true` and clean pinned empty, `fatal: a.txt: clean filter 'f' failed` and `rc=128`; adding `filter.f.required=false` gives `rc=0` (`:38-44`).

**Evidence:** `$S/logs/probe1.txt:18-44`, `scripts/build-loop.sh:1079-1083`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "In `wt_base` the call is inside `$(...)`, so a failed read surfaces as that function's existing 'git status or check-ignore failed' refusal."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:42`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fgit's 125 (a failed read or a stray_vars variable) inside wt_base; does not establish that the refusal's "give --dir" advice keeps the pin (with --dir, wt_base does not run).

```bash
# scripts/build-loop.sh:2298-2300
    out="$(fgit "$MAINWT" -C "$MAINWT" status --porcelain --untracked-files=normal -- "$WT_BASE_NAME" 2>/dev/null)" || rc=128
    [[ "$rc" -ne 0 ]] || GIT_LITERAL_PATHSPECS=0 git -C "$MAINWT" check-ignore -q -- "$WT_BASE_NAME/wt-x" 2>/dev/null || rc=$?
    if [[ "$rc" -gt 1 ]]; then WT_BASE_WHY="git could not say whether it ignores $b (git status or check-ignore failed)"
```

(excerpt ends :2300; enclosing wt_base() continues to :2305 — read). FGIT_WHY is set inside the command substitution's subshell and is lost; rc becomes 128, which takes the `-gt 1` branch. The caller appends `; give --dir` (`scripts/build-loop.sh:2261`: `x="$WT_BASE_WHY; give --dir"`).

**Evidence:** `scripts/build-loop.sh:2280-2305`, `scripts/build-loop.sh:2261`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8a: "fgit refuses when `GIT_DIR`, `GIT_WORK_TREE`, `GIT_INDEX_FILE`, `GIT_OBJECT_DIRECTORY` or `GIT_COMMON_DIR` is set (`stray_vars`, as the state gate): its name reads would follow the variable while a submodule's status drops it and runs its own filter unpinned"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers fgit's refusal and git's behaviour with an absolute GIT_DIR; "as the state gate" is read as --state's caller_gate (state_gate itself checks no variables); does not establish which modes now refuse (Claim 8b).

`k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY="${k%%$'\n'*} is set in the caller's environment, so the filter drivers in $d could not be read"; return 125; }` (`scripts/build-loop.sh:1062`). P2 J4: with `GIT_DIR` pointing at another repository, the name read in the submodule exits 1 with no names (it read the other repository). P2 J3: with `GIT_DIR` set, the superproject's status runs the submodule child with `GIT_DIR=.git` and the submodule's filter ran (`sub-clean-ran`). E1 case 6 passes; E2 case 6 at main merges.

**Evidence:** `scripts/build-loop.sh:1020-1024`, `scripts/build-loop.sh:1057-1062`, `$S/logs/probe2.txt`, `$S/logs/bats-br.txt`, `$S/logs/bats-main.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8b: "`--merge`, `--land-cycle`, `--start` and `--prompt` did not refuse these before."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:43`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers main's refusal of these variables per mode; does not establish that every one of the four modes refuses them now. It does not: only a call that reaches fgit refuses.

At main, a `--merge` of a self-merge brief already refused these variables through checkout_gate: `d76eb925:scripts/build-loop.sh:1637` has `x="$(stray_vars)"; v="${x%%$'\n'*}"` in checkout_gate, and check_line runs it for a self-merge (`co=""; if [[ -n "$sm" ]] && ! checkout_gate; then ...`, with `sm=1` unless `"$AUTH" == approved`). The sentence holds for `--merge --approved` and `--land-cycle`. It holds for `--start` and `--prompt`. After the fix, those two refuse only through wt_base: `--start` or `--prompt` with the default directory and no worktree holding the branch (`scripts/build-loop.sh:2259-2261`). With `--dir`, or a worktree that already has the branch, no fgit call runs (paraphrased — no quote available because the claim covers absence of a stray_vars check on dispatch's other paths, `scripts/build-loop.sh:2229-2276`). Precise version: "`--merge --approved`, `--land-cycle`, `--start` and `--prompt` did not refuse these before (a self-merge `--merge` did, in checkout_gate)".

**Evidence:** `d76eb925:scripts/build-loop.sh:1637`, check_line at d76eb925 (`sm=1`, `checkout_gate`), `scripts/build-loop.sh:1131`, `scripts/build-loop.sh:2229-2276`
**Legibility-target:** for-author

---

## Claim 9: "Cost: fgit lists the whole index ... about 0.03 s per 100k entries after the grep pre-filter"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:49`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers `ls-files -z --stage` plus the grep on a 100,000-entry index on this host; does not establish the cost of the filter-name read or of nested submodules, or timings on other hardware.

P4: three runs at 0.024 s, 0.028 s and 0.022 s (`$S/logs/probe4.txt:8-10`). The code: `git -C "$d" ls-files -z --stage > "$GATE_TMP/fs"` then `LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg"` (`scripts/build-loop.sh:1071-1072`).

**Evidence:** `$S/logs/probe4.txt`, `scripts/build-loop.sh:1069-1077`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "False refusal: under the pin git reads a filtered file whose stat changed (or is racily clean ...) raw ... In `wt_base` ... the note is lost and such a false refusal points at `.gitignore` instead"

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the raw re-hash for stat-changed and just-written files, the owner's status refreshing it, and the wt_base wording; does not establish how often this fires in real use.

P2 J5 (an lfs-shaped sed filter): just after checkout, a pinned status prints ` M a.t` while the owner's prints nothing; after a refresh with an old mtime, the pinned status is clean; after `touch -d 2001-01-01` it prints ` M a.t` again, and after the owner's `git status` it is clean (`$S/logs/probe2.txt`, J5 block). In wt_base, a non-empty `out` takes `elif [[ "$rc" -eq 1 || -n "$out" ]]; then WT_BASE_WHY="git does not ignore everything in $b in the main worktree (its .gitignore, ...` (`scripts/build-loop.sh:2301`), and FGIT_NOTE, set in the `$(...)` subshell, is not in scope there.

**Evidence:** `$S/logs/probe2.txt`, `scripts/build-loop.sh:2298-2302`, `scripts/build-loop.sh:1084`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "Other config families ...: `diff.*.textconv`/`diff.external` are kept off by `--no-textconv --no-ext-diff` in gate_repo's diffs; merge drivers do not run in a fast-forward; no transport ...; `log.showSignature` and `commit.gpgSign` pinned."

**Location:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:54`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the flags on gate_git's patch diffs, HARDEN's pins and GIT_ALLOW_PROTOCOL; does not establish that a `--name-only` diff (`scripts/build-loop.sh:2964`, no `--no-textconv`) never runs textconv (git does not use textconv for name-only output, not probed) or that no other config family exists.

`gate_git diff --numstat --diff-algorithm=minimal --no-ext-diff --no-textconv --text` (`scripts/build-loop.sh:1496`) and `gate_git diff -U0 ... --no-ext-diff --no-textconv --text` (`:1505`). `HARDEN=(... log.showSignature=false commit.gpgSign=false ...)` and `GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:360`, `:371`). A sweep of every git call in build-loop.sh and dev-cycle-read.sh found no diff that reads the work tree (paraphrased — no quote available because the claim covers absence of code (no matching grep results) across two files).

**Evidence:** `scripts/build-loop.sh:1496`, `:1505`, `:2964`, `scripts/lib/dev-cycle-read.sh:360-372`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: --check usage header: "or the filter drivers it pins off or the submodules it reads them from unreadable ... git status runs with no filter driver, so a filtered file it must hash again (its timestamps changed, or it was just written) reads as modified unless its raw bytes match, and the line then says so."

**Location:** `scripts/build-loop.sh:406-415`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the two fgit refusals and the FGIT_NOTE suffix on the "differ" line for a self-merge --check; does not establish that the note appears when no filter name is configured (it does not: FGIT_NOTE is set only when something was pinned).

checkout_gate: `|| { CHECKOUT_WHY="${FGIT_WHY:-git status failed or warned in the checkout}"; return 1; }` and `[[ ! -s "$GATE_TMP/status" ]] || { CHECKOUT_WHY="the checkout's index or tracked files differ from that commit (git status)$FGIT_NOTE"; return 1; }` (`scripts/build-loop.sh:1719-1720`). E1 case 4 refuses with `the filter drivers configured in . could not be read (git config exit 3)` and `the submodules in . could not be listed`; E1 case 1 refuses with `$STAT$FNOTE` after `touch -d '2001-01-01' a.bin` (`test/scripts/build-loop-check.bats:999`).

**Evidence:** `scripts/build-loop.sh:1710-1721`, `test/scripts/build-loop-check.bats:988-1043`, `$S/logs/bats-br.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: --merge usage header: "or git status fails or warns there (it runs with no filter driver: a filtered file it must hash again reads as modified unless its raw bytes match, and the line then says so)"

**Location:** `scripts/build-loop.sh:614-616`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which refusal line carries the note; does not establish anything beyond the W status path of land.

The parenthesis sits on the "git status fails or warns" refusal, but that line never carries the note: `|| { MERGE_WHY="${FGIT_WHY:-git status failed or warned in $in}"; return 1; }` (`scripts/build-loop.sh:2115`). The note goes on the tracked-edits refusal: `[[ -z "$bad" ]] || { MERGE_WHY="$in has tracked edits the land can neither carry nor restore:$bad$FGIT_NOTE"; return 1; }` (`scripts/build-loop.sh:2031`). That refusal fires only for a file read as modified at a path the merge changes whose raw bytes are not restorable. One at a path the merge leaves alone is carried with no line (`elif [[ -n "${CHANGED[${x:3}]-}" ]]; then`, `scripts/build-loop.sh:2025`). E1 case 5 shows the note on the tracked-edits line. Precise version: attach the parenthesis to the "has any other tracked edit at a path the merge changes" item.

**Evidence:** `scripts/build-loop.sh:2018-2033`, `scripts/build-loop.sh:2114-2116`, `test/scripts/build-loop-merge.bats:85`, `$S/logs/bats-br.txt`
**Legibility-target:** for-author

---

## Claim 14: --free-worktrees "kept" line: "the filter drivers it pins off or the submodules it reads them from unreadable (or a variable that points git elsewhere set)"

**Location:** `scripts/build-loop.sh:714-716`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "(or a variable that points git elsewhere set)" part only; the unreadable-drivers and unreadable-submodules parts are reachable through free_one's FGIT_WHY branch and hold.

--free-worktrees refuses such a variable at startup, before free_one runs: `if [[ "$MODE" == state || "$MODE" == free-worktrees || "$MODE" == worktree-base || "$MODE" == health-prep ]]; then caller_gate || exit 2; fi` (`scripts/build-loop.sh:1131`), and caller_gate prints a `refuse state $v: ...` line per variable (`scripts/build-loop.sh:1029-1035`). The same header section already says so further down: "or, as for --state, a refuse state line from ... a GIT_DIR-style variable set in the caller's environment". No variable is set between startup and free_one (paraphrased — no quote available because the claim covers absence of code (no export of GIT_DIR and the like in build-loop.sh)). fgit's stray_vars refusal therefore never produces a "kept" line, and the parenthesis describes an unreachable outcome. Fix: drop "(or a variable that points git elsewhere set)".

**Evidence:** `scripts/build-loop.sh:1131`, `scripts/build-loop.sh:1029-1035`, `scripts/build-loop.sh:2310-2345`, `scripts/build-loop.sh:719-724`
**Legibility-target:** for-author

---

## Claim 15: "A filter runs in three calls alone, the ones that write a checkout for the owner or a loop: land's checkout-index and merge --ff-only in W, and the worktree add of --start and --prompt."

**Location:** `scripts/build-loop.sh:988-990`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every git call in build-loop.sh and the libs it sources (dev-cycle-read.sh, the rubric lib, migrations.sh) that reads or writes a work tree; does not establish behaviour of a caller's own GIT_CONFIG_PARAMETERS filter keys, which override fgit's pins (P3), a caller-trusted input (callervar).

The only unpinned work-tree calls are `git -C "$w" checkout-index -f -q -- "$p"` (`scripts/build-loop.sh:2139`), `... git -C "$w" -c gc.auto=0 ... merge --ff-only -q "$NEW"` (`:2149`) and `git worktree add -q --lock --reason "$reason" "$DIR" "$br"` (`:2263`). The four reads go through fgit (`:1718`, `:2114`, `:2298`, `:2338`). Every other git call either uses gate_git (no repository attributes), reads no work tree (`diff-index --cached`, `ls-tree`, `git grep` on a commit, `check-ignore`, `ls-files` names only), or passes `--no-filters` (`hash-object`) (paraphrased — no quote available because the claim covers absence of code across a grep sweep of three files). E1 shows the smudge filter running in the ff (case 7) and in worktree add (case 9) and no filter in the reads (cases 1, 2, 5, 8, 9).

**Evidence:** `scripts/build-loop.sh:2139`, `:2149`, `:2263`, `:1718`, `:2114`, `:2298`, `:2338`, `$S/logs/bats-br.txt`, `$S/logs/probe3.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16a: "For a filter in the repository's own config ..., chosen by the repository's own attributes, each writes the content the owner's own git would" (the same filter command is chosen)

**Location:** `scripts/build-loop.sh:990-994`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three write calls choosing and running the repository's own filter command, as the owner's git would; does not establish identical output when the filter itself depends on the process environment (Claim 16b).

E1 case 7: the ff writes `content` through the smudge filter (`[ "$(cat "$R/b.bin")" = content ] && [ -e "$BATS_TEST_TMPDIR/smudge-ran" ]`, `test/scripts/build-loop-merge.bats:107`). E1 case 9 does the same for worktree add (`test/scripts/build-loop-dispatch.bats:55`). Neither call goes through fgit (`scripts/build-loop.sh:2139`, `:2149`, `:2263`).

**Evidence:** `test/scripts/build-loop-merge.bats:96-108`, `test/scripts/build-loop-dispatch.bats:46-56`, `$S/logs/bats-br.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16b: "each writes the content the owner's own git would" (end-to-end, for a real git-lfs smudge)

**Location:** `scripts/build-loop.sh:990-994`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers the filter process's inherited environment; does not establish whether git-lfs's smudge, run under that environment, fetches and writes the same content as under the owner's.

The filter command inherits git_harden's exports: `export GIT_CONFIG_COUNT="$c" ... GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_ALLOW_PROTOCOL=none` (`scripts/lib/dev-cycle-read.sh:371`). A smudge that reads git config itself, such as git-lfs fetching an object missing from the local store with a credential helper or `lfs.url` set in global config, reads no global config here. Whether its output still matches the owner's needs git-lfs and a remote. Neither is available (no git-lfs installed, no network). The research doc's residual on a failing smudge (`research...md:50`) covers the failure outcome, not a silent difference.

**Evidence:** `scripts/lib/dev-cycle-read.sh:362-372`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:50`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: "A filter in global or system config, or chosen by core.attributesFile, no gate call reads (git_harden), so content set up that way already arrives as pointers."

**Location:** `scripts/build-loop.sh:994-996`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the config and attributes sources git_harden switches off; does not re-probe the pointer outcome (prior pass's fact-check claim 9b probed it).

`HARDEN=(... core.attributesFile=/dev/null ...)` and `export ... GIT_ATTR_NOSYSTEM=1 GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 ...` (`scripts/lib/dev-cycle-read.sh:360`, `:371`). With no filter defined, git writes the blob as stored (the pointer).

**Evidence:** `scripts/lib/dev-cycle-read.sh:360-372`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 18: "The ff writes again (or deletes) every path the restore wrote, so a pin on the restore would not keep the filter off those paths."

**Location:** `scripts/build-loop.sh:996-997`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers RESTORE's membership; does not establish the window between the restore and a failed ff (the research doc's B' note covers it).

edits adds a path to RESTORE only on the branch `elif [[ -n "${CHANGED[${x:3}]-}" ]]; then if [[ "${x:0:1}" == " " ]] && recoverable "$1" "${x:3}"; then RESTORE+=("${x:3}")` (`scripts/build-loop.sh:2025-2026`), so every restored path is one the merge changes (A, M or D), which the fast-forward to NEW then writes or deletes.

**Evidence:** `scripts/build-loop.sh:2018-2033`, `scripts/build-loop.sh:2134-2151`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "stray_vars: the variables ... checkout_gate and caller_gate refuse them."

**Location:** `scripts/build-loop.sh:1020-1023`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers stray_vars' callers; does not establish more than the list of refusers.

The comment predates this branch and was not updated when bb7bf9da added a third caller that refuses on them: `k="$(stray_vars)"; [[ -z "$k" ]] || { FGIT_WHY=...; return 125; }` (`scripts/build-loop.sh:1062`). Precise version: "checkout_gate, caller_gate and fgit refuse them."

**Evidence:** `scripts/build-loop.sh:1020-1035`, `scripts/build-loop.sh:1062`, `scripts/build-loop.sh:1713`
**Legibility-target:** for-author

---

## Claim 20: fgit doc: "Pinned: clean, smudge and process empty, which git treats as no filter, and required false ... The names come from git config at DIR, includes counted (with GIT_CONFIG unset: git config alone reads that one file ...), and from each populated submodule below it at any depth, whose own status git runs with these pairs. ... They ride git_harden's GIT_CONFIG_KEY_n pairs, after its own: a -c pair would split a driver name holding '='."

**Location:** `scripts/build-loop.sh:1036-1048`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the pin values, name sources, the submodule walk and pair numbering; does not establish that a caller's own `git -c filter.X.*` (GIT_CONFIG_PARAMETERS) is overridden: P3 shows `-c` wins over an env pair (`CMD` printed), a caller-trusted input as callervar keeps it.

The pins: `for v in clean= smudge= process= required=false; do pin+=("GIT_CONFIG_KEY_$c=filter.${k#x}.${v%%=*}" "GIT_CONFIG_VALUE_$c=${v#*=}"); c=$((c + 1))` and `env "${pin[@]}" "GIT_CONFIG_COUNT=$c" git "$@"` (`scripts/build-loop.sh:1079-1085`). The count starts at `c="${GIT_CONFIG_COUNT:-0}"` (`:1058`), which git_harden exported past HARDEN's pairs (`scripts/lib/dev-cycle-read.sh:367-371`); unset, it starts at 0. The submodule walk queues `todo+=("$d/$p")` for a gitlink whose `.git` exists (`:1076`), and the `while [[ ${#todo[@]} -gt 0 ]]` loop (`:1063`) reads each queued path's own gitlinks, so any depth. A two-level key such as `filter.foo` is skipped (`[[ "$k" == *.* ]]`, `:1068`), and git ignores such a key. Executed: Claims 4, 5 and 6, and E1 cases 2 and 3.

**Evidence:** `scripts/build-loop.sh:1057-1086`, `scripts/lib/dev-cycle-read.sh:362-372`, `$S/logs/probe1.txt`, `$S/logs/probe2.txt`, `$S/logs/probe3.txt`, `$S/logs/bats-br.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "A read that fails, or a stray_vars variable set (the reads would follow it, a submodule's status would not), sets FGIT_WHY and returns 125 without running git (H2)."

**Location:** `scripts/build-loop.sh:1048-1050`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four refusal points in fgit and each caller's use of FGIT_WHY; does not establish that wt_base's message names the cause (Claim 7: it is lost in `$(...)`).

Each refusal point is `{ FGIT_WHY="..."; return 125; }` before the final `env ... git "$@"` (`scripts/build-loop.sh:1062`, `:1066`, `:1071`, `:1073`). Callers: `${FGIT_WHY:-git status failed or warned in the checkout}` (`:1719`), `${FGIT_WHY:-git status failed or warned in $in}` (`:2115`), `if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"` (`:2341`). E1 case 4 (a git shim failing the one read) refuses with fgit's own wording. The parenthesis is covered by Claim 8a (P2 J3, J4).

**Evidence:** `scripts/build-loop.sh:1057-1086`, `:1719`, `:2115`, `:2341`, `test/scripts/build-loop-check.bats:1036-1043`, `$S/logs/bats-br.txt`, `$S/logs/probe2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: "FGIT_NOTE, set when any driver was pinned, is the way forward for a status refusal: git reads a filtered file whose timestamps changed, or that is racily clean, raw, so it can show as modified until the owner's own git status (one that may write the index) refreshes it. It is a fragment starting '; '"

**Location:** `scripts/build-loop.sh:1050-1055`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers when the note is set, its shape and the refresh behaviour; does not establish that the gate's own status cannot refresh (git_harden exports `GIT_OPTIONAL_LOCKS=0`, which is why "one that may write the index" matters).

`[[ ${#pin[@]} -eq 0 ]] || FGIT_NOTE="; the gate reads tracked files without the repository's filter drivers, ...` (`scripts/build-loop.sh:1084`). P2 J5 shows a just-written file read as ` M` under the pin, and the owner's `git status` refreshing it so that a later pinned status is clean.

**Evidence:** `scripts/build-loop.sh:1084`, `scripts/lib/dev-cycle-read.sh:371`, `$S/logs/probe2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: "Gitlinks only (mode 160000), filtered by grep" and the grep exit handling (0/1 continue, 2+ refuse)

**Location:** `scripts/build-loop.sh:1070-1073`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers grep's exit codes for no match and for an error; does not establish behaviour on an index holding an unmerged gitlink (stage lines also start `160000 `, so a conflicted gitlink is queued once per stage, harmless).

```bash
# scripts/build-loop.sh:1071-1073
    git -C "$d" ls-files -z --stage > "$GATE_TMP/fs" 2>/dev/null || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
    rc=0; LC_ALL=C grep -z '^160000 ' "$GATE_TMP/fs" > "$GATE_TMP/fg" || rc=$?
    [[ "$rc" -le 1 ]] || { FGIT_WHY="the submodules in $d could not be listed"; return 125; }
```

(excerpt ends :1073; enclosing fgit() continues to :1086 — read). P1 step I: no match gives `rc=1`, a missing input gives `rc=2` (`$S/logs/probe1.txt:91-113`).

**Evidence:** `scripts/build-loop.sh:1057-1086`, `$S/logs/probe1.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 24: checkout_gate comment: "a change git status shows (an unmerged path among them), read by fgit with no filter driver. ... checkout conversions (autocrlf; filters, read raw) ... are allowed"

**Location:** `scripts/build-loop.sh:1703-1706`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the status call going through fgit and filtered files passing when their raw bytes match; does not establish behaviour for a stat-stale filtered file whose raw bytes differ (it refuses, Claim 12).

`fgit . status --porcelain=v1 -z --untracked-files=no --ignore-submodules=none > "$GATE_TMP/status"` (`scripts/build-loop.sh:1718`). E1 case 1 passes "honest" with a refreshed lfs-shaped file, and case 2 passes with planted filters and no marker.

**Evidence:** `scripts/build-loop.sh:1710-1721`, `$S/logs/bats-br.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 25: "fgit: remove's clean check is a git status in the worktree, run with these pairs."

**Location:** `scripts/build-loop.sh:2337`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the env pairs reaching worktree remove's child status; does not establish behaviour for a worktree holding submodules (git refuses to remove those anyway).

`if fgit "$p" -c status.showUntrackedFiles=normal worktree remove -- "$p" 2>"$GATE_TMP/err"; then` (`scripts/build-loop.sh:2338`). E1 case 8 frees the worktree with no marker. At main the same case fails (E2 `not ok 8`).

**Evidence:** `scripts/build-loop.sh:2310-2345`, `test/scripts/build-loop-free.bats:55-63`, `$S/logs/bats-br.txt`, `$S/logs/bats-main.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 26: "A failed fgit read ran no git: its reason prints on its own, not as git's."

**Location:** `scripts/build-loop.sh:2339`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "kept" line's shape for both outcomes; does not establish reachability of the stray_vars refusal here (Claim 14: unreachable).

```bash
# scripts/build-loop.sh:2340-2344
  local pre="git refused (" post=")"
  if [[ -n "$FGIT_WHY" ]]; then why="$FGIT_WHY"; pre=""; post=""; else why="$(head -n 1 "$GATE_TMP/err")$FGIT_NOTE"; fi
  git worktree lock --reason "${lk#locked }" "$p" 2>/dev/null || why+="; its lock could not be put back"
  echo "kept $b $p: $pre$why$post"
}
```

fgit empties FGIT_WHY on entry (`shift; FGIT_WHY=""; FGIT_NOTE=""`, `:1061`), so a git failure leaves it empty and takes the "git refused (...)" form, with FGIT_NOTE and any lock note inside the parentheses.

**Evidence:** `scripts/build-loop.sh:2310-2345`, `scripts/build-loop.sh:1061`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 27: "lfs_filter: filter.lfs as git lfs install --local writes it (required true; its process key left out, which fgit pins all the same)"

**Location:** `test/scripts/build-loop-check.bats:969-970`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers fgit pinning `process` for every name it sees; does not establish what a real `git lfs install --local` writes (git-lfs not installed).

fgit pins all four keys for every name seen, whatever keys were configured: `for v in clean= smudge= process= required=false; do` (`scripts/build-loop.sh:1080`).

**Evidence:** `test/scripts/build-loop-check.bats:969-976`, `scripts/build-loop.sh:1079-1083`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 28: build-loop-check.bats case names and comments (lfs honest setup "whose filter the gate does not run"; "runs no filter driver planted in the repository's config, a submodule's or an include ... whatever its name"; "pins ... with GIT_CONFIG set ..., which git config alone reads in place of the repository's config"; "refuses, naming the gap"; "Not racily clean (an entry as new as the index git hashes again, raw under the pin)")

**Location:** `test/scripts/build-loop-check.bats:988-1043`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four cases passing on the branch and failing at main, and the racy-clean remark; does not establish coverage of nested submodules deeper than one level.

E1 `ok 1`-`ok 4`; E2 `not ok 1`-`not ok 4`. The GIT_CONFIG remark is Claim 5 (P1 F). The racy-clean remark is Claim 10 (P2 J5).

**Evidence:** `test/scripts/build-loop-check.bats:988-1043`, `$S/logs/bats-br.txt`, `$S/logs/bats-main.txt`, `$S/logs/probe1.txt`, `$S/logs/probe2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 29: build-loop-merge.bats case names and comments ("a planted clean filter cannot hide an edit the fast-forward would overwrite; the way forward is named"; "the owner's own git status sees no edit of the same size (a size change alone shows as one)"; "refuses with GIT_DIR set ... (a submodule's status would drop it and run its own filter unpinned ...)"; the lfs case "no refusal, and the fast-forward writes W's new files through the smudge filter")

**Location:** `test/scripts/build-loop-merge.bats:74-108`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three cases on branch and main and the same-size precondition; does not establish the GIT_DIR refusal for `--merge` of a self-merge brief (checkout_gate refuses first there).

E1 `ok 5`-`ok 7`. E2: cases 5 and 6 merge at main, case 7 passes on both. The case's own precondition `[ -z "$(git -C "$R" status --porcelain --untracked-files=no)" ] && [ -e "$BATS_TEST_TMPDIR/clean-ran" ]` (`:82`) passes, so the owner's status hides the same-size edit. The submodule remark is P2 J3.

**Evidence:** `test/scripts/build-loop-merge.bats:74-108`, `$S/logs/bats-br.txt`, `$S/logs/bats-main.txt`, `$S/logs/probe2.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 30: free and dispatch case names ("worktree remove's clean check runs no filter driver, a git-lfs one with required true included"; "--start's base check runs no clean filter, and the loop's new worktree gets its lfs-shaped files through the smudge filter")

**Location:** `test/scripts/build-loop-free.bats:55`, `test/scripts/build-loop-dispatch.bats:46`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both cases on branch and main; does not establish --prompt's worktree add separately (same dispatch code path).

E1 `ok 8`, `ok 9`; E2 `not ok 8`, `not ok 9`.

**Evidence:** `test/scripts/build-loop-free.bats:55-63`, `test/scripts/build-loop-dispatch.bats:46-56`, `$S/logs/bats-br.txt`, `$S/logs/bats-main.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 31: 80cadb08 body: "The gate's git status calls (checkout_gate, land's W check, wt_base) and worktree remove's clean check ran any filter driver repository config named ...; at main a lying clean filter hid an owner's edit that the fast-forward then overwrote. fgit runs those calls with clean/smudge/process empty and required=false for every driver git config names (includes and submodules counted), as GIT_CONFIG_KEY_n pairs after HARDEN's."

**Location:** commit 80cadb08 (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers main's behaviour and fgit's mechanism as now shipped; does not establish fgit's state at 80cadb08 itself (later commits added `env -u GIT_CONFIG` and stray_vars).

E2: the four read cases fail at main (cases 1, 2, 5, 8, 9 leave markers or merge). The mechanism is Claim 20.

**Evidence:** `git log -1 80cadb08`, `scripts/build-loop.sh:1057-1086`, `$S/logs/bats-main.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 32: 80cadb08 body: "The three writes (restore, fast-forward, worktree add) stay unpinned so the owner's and loops' checkouts get the content their own git would (git-lfs)."

**Location:** commit 80cadb08 (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the qualifier on config scope; does not establish the git-lfs environment question (Claim 16b).

True for a filter in the repository's own config (Claim 16a). For one in global or system config, the gate reads no such config (`GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1`, `scripts/lib/dev-cycle-read.sh:371`) and writes pointers where the owner's git writes content. 270999db's body states the correction ("Correction to 80cadb08's body: ..."), and the history is immutable, so no edit is possible. This is listed for completeness, matching rubric A7.

**Evidence:** `git log -1 80cadb08`, `git log -1 270999db`, `scripts/lib/dev-cycle-read.sh:371`
**Legibility-target:** for-author

---

## Claim 33: 270999db: "security F1: git config alone honours GIT_CONFIG, which hid every driver name, so the call ran filters unpinned with no refusal; the read now runs under env -u GIT_CONFIG, with a bats case; performance F1: gitlinks are found with grep -z before bash reads them"

**Location:** commit 270999db (message body)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both fixes as now shipped; does not establish timing gains beyond Claim 9.

P1 F and E3 (the case fails without `env -u`). The code is at `scripts/build-loop.sh:1065` and `:1072`.

**Evidence:** `git log -1 270999db`, `scripts/build-loop.sh:1065-1077`, `$S/logs/probe1.txt`, `$S/logs/bats-nofix.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 34: 270999db: "Correction to 80cadb08's body: the unpinned writes give the content the owner's own git would only for a filter in the repository's own config; a filter in global config no gate call reads, so lfs set up that way already arrives as pointers (pre-existing, now a stated residual)."

**Location:** commit 270999db (message body)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the config-scope correction and the residual's presence; does not establish the filter-process environment question (Claim 16b).

See Claim 17. The residual is stated at `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47` ("Global lfs config (for the cycle, pre-existing at main)").

**Evidence:** `scripts/lib/dev-cycle-read.sh:371`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:47`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 35: 270999db Notes: "wt_base's whole-index scan (perf F3) and the enumeration window (security F2) are deferred residuals, named in the research doc."

**Location:** commit 270999db (message body)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the research doc at bb7bf9da; does not make the line true at 270999db itself (bb7bf9da added the cost residual, as its own body says).

`- Enumeration window: ...` and `- Cost: fgit lists the whole index ... for wt_base's status limited to .worktrees ...` (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48-49`).

**Evidence:** `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:48-49`, `git log -1 bb7bf9da`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 36: bb7bf9da: "with an absolute GIT_DIR set, fgit read the filter names from that repository while a submodule's status drops the variable and ran its own filter unpinned ... fgit now refuses when stray_vars prints anything, with a bats case on --merge --approved into W; free_one prints a failed fgit read on its own ...; usage headers name the submodule-listing refusal, the racily-clean case and, for --merge into W, the raw read; comments and research doc name --prompt and --land-cycle and the repository-attributes condition; research doc names the wt_base whole-index scan residual"

**Location:** commit bb7bf9da (message body)
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed change being present and behaving as described; does not cover the --merge header's placement of the raw-read note (Claim 13) or the unreachable "kept" variant (Claim 14).

P2 J3/J4 and E1 case 6 (the refusal). `scripts/build-loop.sh:2340-2344` (free_one). Headers at `:406-415`, `:614-618` and `:714-716`. The state_gate comment names "--start and --prompt" and "chosen by the repository's own attributes" (`:990-992`). The research table names `--land-cycle` and `--prompt` (`research...md:13-19`). The cost residual is at `research...md:49`.

**Evidence:** `git log -1 bb7bf9da`, `scripts/build-loop.sh:406-415`, `:614-618`, `:714-716`, `:986-997`, `:1062`, `:2337-2344`, `docs/working/research-2026-12-03-gate-pin-filter-drivers.md:13-19,49`, `$S/logs/probe2.txt`, `$S/logs/bats-br.txt`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 37: bb7bf9da: "--merge, --land-cycle, --start and --prompt did not refuse it."

**Location:** commit bb7bf9da (message body)
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 8b; does not establish that --start or --prompt refuse it now outside wt_base.

As Claim 8b: a self-merge `--merge` already refused it at main through checkout_gate (`d76eb925:scripts/build-loop.sh:1637`). Precise version: "--merge --approved, --land-cycle, --start and --prompt". The commit history is immutable, so this is for the record only.

**Evidence:** `d76eb925:scripts/build-loop.sh:1637`, `git log -1 bb7bf9da`
**Legibility-target:** for-author

---

## Claims Requiring Attention

### Incorrect
- **Claim 14** (`scripts/build-loop.sh:714-716`): the --free-worktrees "kept" line cannot come from a GIT_DIR-style variable, because caller_gate refuses that variable at startup (`:1131`). Drop "(or a variable that points git elsewhere set)".

### Stale
- **Claim 1** (`docs/working/research-2026-12-03-gate-pin-filter-drivers.md:5`): the reproduction count is from before the GIT_DIR case. With bb7bf9da's tests, main fails 8 of 9 (all but the lfs fast-forward case).

### Mostly Accurate
- **Claim 8b** (`research...md:43`) and **Claim 37** (bb7bf9da body): a self-merge `--merge` already refused these variables (checkout_gate). Say "--merge --approved".
- **Claim 13** (`scripts/build-loop.sh:614-616`): the raw-read parenthesis sits on the "git status fails or warns" item, but the note is appended to the "tracked edits ... can neither carry nor restore" refusal (`:2031`).
- **Claim 19** (`scripts/build-loop.sh:1022-1023`): fgit also refuses on stray_vars now.
- **Claim 32** (80cadb08 body): true only for repository-local filter config. 270999db already corrects it, and the history is immutable.

### Unverifiable
- **Claim 16b** (`scripts/build-loop.sh:990-994`): whether a real git-lfs smudge, run under git_harden's environment (no global config, `GIT_ALLOW_PROTOCOL=none`), writes the owner's content. This needs git-lfs, a remote and credentials.

---

## Goal-Alignment Note

**Success criterion (verbatim):** a code-fact-check report saved at the output path below, in the code-fact-check skill's format, first line `Commit: bb7bf9da`, every claim tagged with a Legibility-target, ending with a Goal-Alignment Note.

**Answered:** All nine brief items were checked. Items 1-3 (state_gate block, fgit doc and code) are Verified, with executed probes and the branch's bats cases (9/9 pass). Item 4: the --check header is accurate. The --merge header misplaces the raw-read note (Claim 13), and the --free-worktrees header has an unreachable "variable set" outcome (Claim 14). Item 5: the four call sites' FGIT_WHY/FGIT_NOTE wiring and wt_base's generic refusal are Verified. Item 6: the site table, the residuals and the cost figure are Verified, but the reproduction count is stale (Claim 1). Item 7: the commit messages are accurate except overbroad "did not refuse" lists and 80cadb08's known lfs wording. Item 8: the test names and comments are Verified. Item 9: the stray_vars refusal is correct and complete for fgit's own reads, with no legitimate caller broken. --free-worktrees and --worktree-base refuse earlier via caller_gate, a self-merge --check or --merge refuses earlier via checkout_gate, and the bats suites pass.

**Out of scope:** whether the design (pin the reads, leave the writes) is right. Also out of scope is security of a caller-supplied `git -c filter.*` (P3 shows it overrides fgit's pins; callervar treats caller pairs as trusted). Hostile-author filters are out of scope by the threat model.

**Escalate:** none blocking. Claims 1, 13 and 14 are wording fixes in files the branch owns. Claims 8b/37 and 32 sit partly in immutable commit history. Claim 16b is a stated-residual-shaped gap (filter-process environment) the author may want to name next to the existing "failing smudge" residual.

**Questions/Decisions:** none.
