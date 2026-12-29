Commit: cb15b987

# Code Fact-Check Report

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests)
**Commit:** cb15b987
**Scope:** `git diff main...HEAD`: the test change, its comment, both commit messages, the research doc and the rubric. The earlier fact-check report was not read.
**Checked:** 2026-12-29
**Total claims checked:** 20
**Summary:** 19 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Hallucination log: read; no claim matches a logged pattern, and nothing here qualifies for a new entry.

Short names used below:
- `RD` = `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md`
- `T` = `test/cc-isolated-functions.bats`
- `FC2` = `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/fc2` (scripts and captured output; all of my runs used it as cwd unless noted)

---

## Claim 1: "12 unsafe searches … All 12 now read a here-string"; "same pattern, options and text"; "Ten expect a match … Two expect no match"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:7-8`; commit 7ff7a8da
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the count, polarity, pattern, options and searched text of the 12 changed lines, including the two-list form; does not establish behavior when bash cannot create a here-string's temp file (see Claim 19).

- The diff replaces 12 lines and adds 2 comment lines (`git diff --numstat`: 14 added, 12 removed). Patterns and `-q`/`-qx` options match line for line.
- The two no-match searches are `T:1075`, `if grep -qx "$item" <<< "$enf"; then echo "in both lists: $item"; return 1; fi`, and `T:1083`-area, `if grep -qx "${copied%/}" <<< "$host"; then …` (excerpts from the PAYLOAD test, read whole).
- `cmp` on the real lists found `printf '%s\n%s\n' "$enf" "$host"` and `<<< "$enf"$'\n'"$host"` byte-identical. The one-list form was identical too.
- Provenance: `bash p1.sh $W > p1.txt`, exit 0, 2026-12-29T23:15:27Z.

**Evidence:** `test/cc-isolated-functions.bats:156-168`, `test/cc-isolated-functions.bats:1059-1092`, `FC2/p1.txt`

---

## Claim 2: "It turns pipefail on for every test here … a pipe into `grep -q` can report a match as a failure (FP-175)"

**Location:** `test/cc-isolated-functions.bats:32-33`; same cause at `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:14`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the option reaching test bodies through `setup()` and the 141 result with large trailing text; does not measure how often short text loses the race.

- `devcontainer-config/cc-isolated.sh:83` is `set -euo pipefail`. Sourcing it leaves `pipefail` on (`p1.txt`: "ON").
- The old padded tests fail with "failed with status 141" in the test body itself (Claim 4), so the option does reach the tests.
- FP-175 at `docs/failure-patterns.md:318` names "echo-pipe-grep-q-sigpipe-141-under-pipefail".

**Evidence:** `devcontainer-config/cc-isolated.sh:83`, `docs/failure-patterns.md:318`, `FC2/p1.txt`, `FC2/repro.txt`

---

## Claim 3: Reproduction setup: "seven of its tests … 30,000 filler lines (about 470 KB) … Two extra copies of the PAYLOAD test have a fault planted"; "The five runs agreed each time"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:22-24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the script's contents and the agreement of the author's ten saved logs; does not establish when those logs were made.

- `mk.py` builds five padded tests plus the PAYLOAD and rebuild-hint tests, then two planted copies. The padding is `printf 'zz-filler %s\\n' {1..30000}`, about 469 KB by arithmetic.
- The author's five "before" logs share one checksum, and so do the five "after" logs.
- Provenance: `bash p2.sh $W $D > p2.txt`, 2026-12-29T23:15:46Z. The script ended normally; per-step statuses are inside the file.

**Evidence:** `FC2/p2.txt`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/mk.py`

---

## Claim 4: The before/after table (nine rows), and "the first wrong search in a test hides those after it"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:18`, `:26-36`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all nine rows with text padded past a pipe's size; does not show the flake at the tests' real text size, which the doc does not claim. "Before" directly shows only the first search in the five-search test.

I rebuilt both files with `mk.py`: "before" from `git show main:test/cc-isolated-functions.bats`, "after" from the branch. Two runs each matched every row:
- **Before:** tests 1-5 fail with 141. Tests 6 and 8 fail with "PAYLOAD item not hashed: devcontainer.json". Tests 7 and 9 pass.
- **After:** tests 1-7 pass. Test 8 fails with "in both lists: cc-push.sh". Test 9 fails with "the image COPYs host tool init-firewall.sh".

The generated files differ only in the 12 searches, their planted copies and the comment, so the table does prove what the doc says.

Provenance: `timeout 250 bats o{before,after}/test/padded.bats`, exit 1 in all four runs (expected, since each set holds failing tests), from 2026-12-29T23:15:17Z.

**Evidence:** `FC2/repro.txt`

---

## Claim 5: Searches still fail when the wanted text is absent (`cc-sni-proxy.py`, `claude-home/hooks/h.sh`, `claude-home/link`, `Next: cc-isolated`)

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:38`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all ten match-expecting searches, more than the four the doc names; the two no-match searches are covered by Claim 4.

I removed each search's text just before it ran. All ten mutated tests failed at the intended line, for example ``grep -q 'claude-home/link' <<< "$output"' failed``.

Provenance: `timeout 200 bats mut/test/m.bats` inside `p2.sh`, exit 1 (expected), 2026-12-29T23:15:46Z.

**Evidence:** `FC2/p2.txt`

---

## Claim 6: "`rg SHELLOPTS` finds nothing in the tests or the scripts"; "bats 1.8.2 sets it in its own launcher process, not in the shell that runs a test"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:42`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the installed bats and this repo's `test/`, `scripts/`, `hooks/` and `devcontainer-config/`; does not cover a caller who exports `SHELLOPTS`.

- `bats --version` prints "Bats 1.8.2" (exit 0).
- `/usr/bin/bats:3` has `set -euo pipefail` and `/usr/libexec/bats-core/bats:456` has `set -o pipefail execfail`. `bats-exec-test` has no `pipefail` line.
- No `SHELLOPTS` hit (paraphrased — no quote available because the claim covers an absence of matches).

**Evidence:** `/usr/bin/bats:3`, `/usr/libexec/bats-core/bats:456`, `FC2/p1.txt`

---

## Claim 7: "No unsafe place found in any other file under `test/`"; "only four test files turn `pipefail` on in the test's own shell"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:9`, `:44-58`, `:106`; commit 7ff7a8da
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers every file loaded into a test's own shell and every `-c` body that sets or loads `pipefail`; does not cover pipes inside the scripts under test, nor a full-suite run with the option logged.

My own method had three parts:
- **Loaded files.** I sourced each script and helper a test loads into a fresh shell and tested `[[ -o pipefail ]]`. Only `cc-isolated.sh` and `cc-push.sh` leave it on. Their own-shell loaders are `T:34`, `test/cc-memory.bats:12`, `test/cc-first-open.bats:22` and `test/cc-push.bats:681`, `:779`, which is four files.
- **Pipes in those files.** I listed every single `|`. The only early-stopping reader left is `head -1` at `T:441` and `T:467` (Claim 8). `cc-memory.bats` has no pipe, `cc-first-open.bats` pipes only into `tee`, and the two `cc-push.sh` tests have none.
- **Bodies.** A parser found 74 `-c` bodies that set or load something, 3 of them with a pipe: the two `run_pty` bodies (Claim 10) and `test/scripts/build-loop-orchestrator.bats:452`. The last has no `pipefail` and its readers, `grep "^GIT_" | sort`, read to the end.

Provenance: `bash p1.sh $W > p1.txt` and `python3 -I bodies2.py $W | tee bodies.txt`, both exit 0, about 2026-12-29T23:15Z.

**Evidence:** `FC2/p1.txt`, `FC2/bodies.txt`, `test/cc-push.bats:681`, `test/cc-push.bats:779`, `test/cc-first-open.bats:22`, `test/cc-memory.bats:12`

---

## Claim 8: `head -1` in `"$(…)"` inside `[ ]` or `[[ ]]` is safe: "the status of a `$(…)` inside `[ ]` or `[[ ]]` is dropped"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:53`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers both test forms under `set -euo pipefail` with 200,000 trailing lines; does not extend to a plain assignment, which does keep the 141.

Both forms succeeded. The control, `x="$(echo "$big" | head -1)"`, returned 141. The padded rebuild-hint test also passes on old and new code (Claim 4).

Provenance: `bash p1.sh $W > p1.txt`, exit 0, 2026-12-29T23:15:27Z.

**Evidence:** `test/cc-isolated-functions.bats:441`, `test/cc-isolated-functions.bats:467`, `FC2/p1.txt`

---

## Claim 9: "Every place looked at" (the two audit tables as a full list)

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:40-70`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether each file that `rg -l pipefail test` returns appears in the doc; the omission does not affect the "no unsafe place" result in Claim 7.

Of the 13 files that `rg -l pipefail test` returns, 12 are named and one is not: `test/scripts/dev-cycle-runtime-log.bats`. Its body at `:180` is:

```bash
bash -c 'set -eu; source "$1"; rt_section; echo AFTER; shopt -qo pipefail || echo NOPIPEFAIL' _ "$REPO_ROOT/scripts/lib/runtime-log.sh"
```

That library sets the option inside `rt_section`, at `scripts/lib/runtime-log.sh:50-51`: `local - own=0 pfd lfd` then `set -o pipefail` (excerpt ends :51; the function continues, not needed for the option's scope). The place is safe: the body has no pipe and the option stays in the function. The `dev-cycle-read.sh` row's "and others" does not cover it, because it loads a different library.

Precise version: add `scripts/dev-cycle-runtime-log.bats` (loads `scripts/lib/runtime-log.sh`, same `local -` form) to that row.

**Evidence:** `test/scripts/dev-cycle-runtime-log.bats:178-180`, `scripts/lib/runtime-log.sh:47-51`

---

## Claim 10: `run_pty` / `run_pty_feed`: "The writer sends a few short answers, at once or at a prompt, and `tr` reads to the end"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (the timing of a pty run is read from the code, not forced)
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the writers send and that neither pipe is a search; does not establish that a feed could never write after `install.sh` has exited.

- `test/install-host.bats:188` is `printf "%b" "$1" | env -u CLAUDECODE script -qec "$2" /dev/null | tr -d "\r"`. `:196` is the same with `{ eval "$1"; }` as writer.
- Every `run_pty` call passes an empty string or two one-letter answers. Each feed ends in one or two short `printf` answers after a wait.

**Evidence:** `test/install-host.bats:185-198`, `test/install-host.bats:207-209`, `test/install-host.bats:501`, `test/install-host.bats:838`

---

## Claim 11: The remaining "body or script" rows, including "no pipe in any body" and the comment-only files

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:64-70`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the files each row names; the row list's completeness is Claim 9.

- No body in the named files holds a pipe (the parser in Claim 7). The `$probe` body at `test/scripts/dev-cycle-landings.bats:178-180`, passed as a variable, was read by hand and has none.
- In `init-firewall-rules.bats`, `confine-tests.bats`, `board.bats` and `health-check.bats` every hit is a comment or searched text, e.g. `test/scripts/board.bats:104`: "# A pipe into grep -m1 under pipefail lost that match".
- `generate-reports.bash:332-333` has the one shell pipe, `printf '%s' "$stdin_text" \| claude "${claude_args[@]}"`.
- `test/lib/` and `test/hooks/hermetic-git.bash` have no `pipefail` line.

**Evidence:** `test/scripts/dev-cycle-landings.bats:178-180`, `test/scripts/board.bats:104`, `test/scripts/health-check.bats:201-203`, `test/scripts/confine-tests.bats:280`, `test/init-firewall-rules.bats:296`, `test/skills/generate-reports.bash:332-333`, `FC2/bodies.txt`

---

## Claim 12: `dev-cycle-read.sh` "sets `pipefail` only inside functions, with `local -`"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:67`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all eight `set -o pipefail` lines in that file; does not cover other libraries.

- Each one follows a `local -` in the same function. Six are on one line, e.g. `:445`, `local - out l; set -o pipefail`. In `walk_core` (`:908-909`) and `answers_index` (`:1335-1337`) the `local -` is a line or two above.
- Sourcing the file leaves the option off (`p1.txt`, provenance as Claim 1).

**Evidence:** `scripts/lib/dev-cycle-read.sh:445`, `:861`, `:877`, `:908-909`, `:1328`, `:1335-1337`, `:1565`, `:1576`, `FC2/p1.txt`

---

## Claim 13: `test/skills/`: "45 files there use `| grep -q`"; only `generate-reports.bash` sets `pipefail`, "nothing loads that script", and no outside file loaded there sets it

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:72-74`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers static loads in the folder and the option state each loaded file leaves; does not evaluate the 45 files' assertions.

- `rg -l '\| *grep -q' test/skills | wc -l` gives 45: 42 `.bats` and 3 `.bash`.
- `rg pipefail test/skills` hits only `generate-reports.bash:127` (`set -euo pipefail`) and its comment at `:328`.
- No `source` or `load` of that script exists in the repo's tests or scripts; tests copy it and run it (paraphrased — no quote available because the claim covers an absence of matches).
- From outside, tests there load `../lib/hermetic-env` and `../hooks/hermetic-git` into their own shell. Both leave the option off, as do the folder's own helpers and all `runner.bash` files. `code-review-report-names.bats` loads `dev-cycle-read.sh`, but only in a child `bash -c`.
- Provenance: `bash p1.sh $W > p1.txt`, exit 0, 2026-12-29T23:15:27Z.

**Evidence:** `test/skills/generate-reports.bash:127`, `test/skills/code-review-report-names.bats:17`, `FC2/p1.txt`

---

## Claim 14: Design note and gotcha: here-string is "the form used at the earlier FP-175 fixes"; "`yes | head` in a test of this file ends in 141 too"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:78-86`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the prior form and the `yes | head` status under `pipefail`; the author's discarded first script was not seen.

- `docs/working/research-2026-10-29-skill-frontmatter-flake.md:82` records option "**A. Here-string** | `grep -qE '^name:' <<<"$yaml"`", chosen at `:89`.
- `bash -c 'set -o pipefail; yes | head -1 >/dev/null; echo "yes|head $?"'` printed `yes|head 141`. It ran in the worktree at 2026-12-29T23:16:02Z, and the shell exited 0. The output was read in the session and not saved to a file.

**Evidence:** `docs/working/research-2026-10-29-skill-frontmatter-flake.md:82-89`

---

## Claim 15: The FP-009, FP-129, FP-175 and FP-182 descriptions

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:84-92`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the match between the doc and the four library entries; does not re-check the entries against their old commits.

The entries' symptoms match:
- FP-009: "sigpipe-exit-141-no-output-jq-sort-head"
- FP-129: "fail-open-else-unreachable-grep-exit-1-under-pipefail"
- FP-175: as in Claim 2
- FP-182: "optional-read-under-pipefail-and-set-e-ends-the-script"

**Evidence:** `docs/failure-patterns.md:152`, `:272`, `:318`, `:325`

---

## Claim 16: Stated test results: `--probe` exits 3 with the quoted line; 224 of 224 pass; lint "151 files, no unstubbed network call"

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:98-102`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** The probe, the lint and the seven affected tests were re-run; the 224 total rests on the author's log plus `bats --count`, not on a full re-run.

- `scripts/confine-tests.sh --probe` exited 3 and printed "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."
- `scripts/hermeticity-lint --root .` printed "151 test file(s) checked, no unstubbed network spawns." I read its output through `tail`, so its own exit code was not recorded.
- The author's `t1.txt` has 224 `ok` lines, 0 `not ok` and `rc=0`; `bats --count` gives 224.
- My run, `bats -f '<the six changed tests and rebuild_hint names>' test/cc-isolated-functions.bats > real.txt`, exited 0 with 7 of 7 ok.
- The author's `hc.txt` ends "All checks passed." with `rc=0`.
- cwd for these was the worktree, 2026-12-29 between about 23:14Z and 23:16Z. The probe and lint output was read in the session and not saved to a file.

**Evidence:** `FC2/real.txt`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/t1.txt`, `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/hc.txt`

---

## Claim 17: `memory_review` ends in 141 on a large change, before it takes the answer; the start call precedes Claude, and the exit call precedes `git_exit_scan`

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:107-110`; commit 7ff7a8da
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the real function with a real git store, and the call order in `main`; does not establish a full launch, which the doc says was not tried.

- The pipe is `devcontainer-config/cc-isolated.sh:906`: `mgit "$r" diff --cached HEAD --text --no-textconv --no-ext-diff -- | cat -v | head -c 200000`. The answer is read later in the same function (`memory_review`, read whole).
- With a 40,000-line memory file and answer "keep", the run ended with status 141 and 200,194 bytes printed. There was no "memory: kept", and a stub scan called next did not run. With 50 lines it gave status 0, "memory: kept." and "SCAN RAN".
- In `main`: `:1163` is `memory_review "$pid" start`, then the `claude` exec, then `:1169` `memory_review "$pid" exit`, then `:1172` `git_exit_scan "$ws" "$git_before" "$lws" || scan=$?`. None of the `memory_review` calls is guarded, so `set -e` ends the launcher there.
- "The security review saw that order with the scan stubbed" matches that report's line 118, which adds that `mgit` and `memory_root` were stubbed too. My run used the real ones.
- Provenance: `timeout 60 bash memt/run.sh $W $PWD/memt/store` inside `p2.sh`, exit 141, 2026-12-29T23:15:46Z.

**Evidence:** `devcontainer-config/cc-isolated.sh:896-937`, `devcontainer-config/cc-isolated.sh:1163-1172`, `docs/reviews/security-review-2026-12-29-no-early-exit-pipes-in-tests.md:117-118`, `FC2/p2.txt`

---

## Claim 18: Other early-stopping readers in `devcontainer-config/` "read a line or a few, or their status is not used"; the 2026-11-20 doc judged `grep -q`/`-m` and left the `| head` ones

**Location:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:112`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium (input sizes are read from the code, not measured)
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the `head`, `grep -q/-m/-l` and `awk … exit` readers my search found; does not bound a tampered record file or an unusual route table.

- **A line or a few:** `cc-verify.sh:145` and `:215` (`sed -n 's/^T8=…/p' … | head -1` on a record file); `init-firewall.sh:721` (`ip -4 route get … | awk … exit`).
- **Status dropped:** `init-firewall.sh:714` and `cc-first-open.sh:300` end in `|| true`.
- **2026-11-20 doc:** its table judges the `grep -q` and `grep -m` sites. Its last section says of `| head` readers "these are left for the cycle to weigh".

**Evidence:** `devcontainer-config/cc-verify.sh:145`, `:215`, `devcontainer-config/init-firewall.sh:714-721`, `devcontainer-config/cc-first-open.sh:300`, `docs/working/research-2026-11-20-pipefail-grep-q.md`

---

## Claim 19: Rubric rows A1-A4 "Fixed", C1, and the two Confirmed Good rows

**Location:** `docs/reviews/code-review-rubric-2026-12-29-no-early-exit-pipes-in-tests.md`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the rows' statements about the change; does not check the override scan's "167 of 1205 rows" or the review process.

- **A1-A4:** `git diff 7ff7a8da cb15b987 -- docs/working` shows each fix as described: `cc-host-tool-sources.bats` added, "at once or at a prompt", the load list removed, and the 2026-11-20 wording split.
- **C1:** with `ulimit -f 0` and 349 KB, bash printed "cannot create temp file for here-document: File too large" and the search read as no match. A short here-string still matched. The real lists are 276 bytes (`enf`) and 69 bytes (`host`), so "about 100 bytes" is right in order of magnitude and far under 64 KB.
- **Confirmed Good:** both rows agree with Claims 1, 4 and 5.
- Provenance: `bash p2.sh $W $D > p2.txt`, 2026-12-29T23:15:46Z.

**Evidence:** `FC2/p2.txt`, `FC2/p1.txt`

---

## Claim 20: Commit cb15b987: "Four wording gaps … No verdict changes … Size: 26 code lines against main"

**Location:** commit cb15b987
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the doc diff between the two commits and the line count; does not cover the added `docs/reviews/` files.

- The `docs/working` diff changes the four places in A1-A4 and also adds one sentence on the security review's scan order. No row's safe/fixed verdict changes.
- `git diff --numstat main...HEAD -- test` gives 14 and 12, a total of 26.

**Evidence:** `docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:65-66`, `:74`, `:110-112`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-29-no-early-exit-pipes-in-tests.md:67`): the "Every place looked at" tables leave out `test/scripts/dev-cycle-runtime-log.bats:180`, which loads `scripts/lib/runtime-log.sh` (sets `pipefail` in a function, with `local -`). It is safe; add it to the `dev-cycle-read.sh` row.

### Unverifiable
None.

## Goal-Alignment Note
- Success criterion (restated verbatim): a complete code-fact-check report returned as your final message, structured per the code-fact-check skill.
- Answered: all eight items in the brief. The 12 searches, the before/after table, the mutations and the `memory_review` failure were re-run here. The audit of `test/` was repeated by a separate method and found no unsafe place.
- Out of scope: a full 224-test re-run (author's log used), a full launcher run, the rubric's override-scan count, and fixing `memory_review`.
- Escalate: orchestrator, for the one-line table addition in Claim 9. The `memory_review` fault is real and already named in the doc for the dev cycle; nothing further for security-reviewer or performance-reviewer.
