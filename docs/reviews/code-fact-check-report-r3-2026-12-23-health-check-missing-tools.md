Commit: 3fa1b1bf

# Code Fact-Check Report

**Repository:** /workspace, worktree `/workspace/.worktrees/wt-2026-12-23-health-check-missing-tools`
**Scope:** branch diff `main...HEAD` (d419440c, f9051aae, 3fa1b1bf), `docs/reviews/` left out
**Checked:** 2026-12-23 (18:56 to 18:59 UTC)
**Total claims checked:** 24
**Summary:** 18 verified, 5 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Order: claims that are not Verified come first, as the brief asks. "Doc" is `docs/working/research-2026-12-23-health-check-missing-tools.md`. No claim matches a logged hallucination pattern, and none is a fabrication for that log.

**Execution provenance** (GNU find 4.9.0, bash 5.2.15, uid 1000). Logs are under `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-missing-tools/f3/`. "Old script" is `git show 0e6c7173:scripts/health-check.sh` with its libs, in `f3/old/`.

| Tag | Command (cwd) | Exit | Time UTC | Output |
|---|---|---|---|---|
| E1 | `bats -f 'gate [2-8]\|gates' new/test/scripts/hc.bats` (f3); a copy with `setup_file` and `setup` removed and SCRIPT set to the worktree script | 1 | 18:56:23 | `logs/new.log` |
| E2 | `bats -f '<the five new cases>' old/test/scripts/hc.bats` (f3); same copy, SCRIPT set to the old script | 1 | after E1 | `logs/old.log` |
| E3 | `bash -c 'source "$1"; REPO_ROOT="$2"; check_shellcheck; …'` with an always-pass `shellcheck` stub; old and new script, on the worktree and on /workspace; then `cmp` (f3/lists) | 0 ×4 | 18:56:37 | `lists/{old,new}-*.txt` |
| E4 | the same source-and-call form on small race and fixture repos (f3/q) | per case | 18:58:04 | `logs/races.log` |
| E5 | `one.sh`: source the script, stub every check but one, run `main`, with a PATH lacking the tool (f3/m) | per case | 18:58:28 | `logs/main.log` |
| E6 | the source-and-call form for checks 1, 7, 8b, 9, 11, 12, 13, plus bare `find` probes (f3/p) | per case | 18:58:42 | `logs/probes.log` |

E1 exits 1 only because its filter also picked seven older cases that read the cached whole-run output I had removed. The other 28, including all five new ones, pass.

---

## Claim 1: "7, 8's wiring half, 9, 11, 12, 13 | no, only warn (but a `hooks/wiring.json` that is not JSON stops the run, non-zero)"

**Location:** Doc:74
**Type:** Error-handling
**Verdict:** Incorrect (the check 11 part carries it)
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a maintainer using the table to decide which checks can turn a run red
**Scope:** Covers check 11 on a doc without its freshness fields, 8b on a bad `wiring.json`, and 7, 9, 12 and 13 on an empty repo; does not establish that 7, 9, 12 and 13 never abort on other input.

Check 11 can also stop the run, with exit 1 and no message. The script runs under `set -euo pipefail`, and this assignment fails when `grep` matches nothing:

```bash
# scripts/health-check.sh:830
last_verified="$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' <<< "$raw_verified" | head -1)"
```
(excerpt of `check_doc_freshness`; whole function read)

The `relevant_paths="$(… | grep -oE … | tr …)"` assignment at :836 has the same shape. I ran three `docs/spikes/a.md` fixtures: no fields, a date but no Relevant paths, and a date that is not a date. Each printed only the section header and exited 1. So the `warn` lines for these cases are not reached, and checks 12 to 14 and the final verdict would not run.

The wiring exception is right: bad JSON exits 4. Checks 7, 9, 12 and 13 only warned.

This is existing script behaviour and it fails closed. Only the table row is new, and it names one exception where there are at least two. Precise version: add "and a freshness doc in check 11 without a dated `Last verified` or without `Relevant paths` stops it too".

**Evidence:** `scripts/health-check.sh:830`, `:836`, `:719`; `logs/probes.log`

---

## Claim 2: "Another session can delete or rename things while find walks the tree. find then fails, … or lists a path that is gone. So a listing counts only when find reported no error and every listed file is still there"

**Location:** `scripts/health-check.sh:529-532`
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a maintainer who reads this as "a rename cannot slip through"
**Scope:** Covers the acceptance rule, which the code implements exactly, and the outcomes of a rename; does not establish how often the third outcome happens.

The rule matches :536-541: `… || listed=""`, then `[[ -e "$f" ]] || { …; listed=""; }`. But a rename has a third outcome the comment leaves out: no error and no missing path, because the file was never listed. I ran two cases, each with a file that has a real SC2034 finding:

- **`g.bats` renamed to `g.sh` between the two finds.** The first find looks for `.sh` and `.bash`, the second for `.bats`, so neither lists it. Output: `✓ ok.sh`, `FAIL=0`.
- **`bad.sh` moved from a directory not yet read into one already read.** `FAIL=0`, and `d1/bad.sh` is never mentioned.

The first case behaves the same on the old script, so it is not a regression. The second I ran on the new script only. I found no way for a file whose own path never changes to go unlinted with the check passing.

Precise version: "find then fails, lists a path that is gone, or (a file moved to a place or suffix already searched) misses it without a sign; the last is not caught."

**Evidence:** `scripts/health-check.sh:483-488`, `:534-542`; `logs/races.log` (A[new], A[old], B)

---

## Claim 3: "The race makes the check flaky, or a renamed file goes unlinted | The case that deletes a directory and renames a file, with the real `find`"

**Location:** Doc:91
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of the failure and guard table
**Scope:** Covers a file renamed after it was listed; does not establish anything for a rename that keeps the file out of the listing (Claim 2).

The case exists, uses the real `find` and passes. It guards only the rename of an already listed file (`mv "$root/f 13.sh" "$root/f 99.sh"`, `test/scripts/health-check.bats:613-633`). Precise version: "a file renamed after it was listed goes unlinted".

**Evidence:** `test/scripts/health-check.bats:613-633`; `logs/new.log`; `logs/races.log`

---

## Claim 4: "could not list every shell file in three tries, so some were not linted — make the paths below readable or remove them (if they are gone by now, just rerun):"

**Location:** `scripts/health-check.sh:544`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the person or agent reading a red run
**Scope:** Covers an unreadable directory, a directory without search permission, and a find that fails silently; does not establish a full disk or a missing `find`.

It is right for the main cases (an unreadable directory, or something that vanished). It is loose in three:

- **Directory with read but no search permission (mode 444).** The line below names the file: `listed, but gone or out of reach: …/ro/a.sh`. Making that path readable does not help; its directory needs search permission.
- **"So some were not linted" is stated as fact but is only possible.** In the new bats case the locked directory is empty and all 20 files are linted. "May not have been" is exact.
- **A find that exits 1 without a message.** The check fails correctly, but nothing is printed under "the paths below".

**Evidence:** `scripts/health-check.sh:534-546`; `logs/probes.log`; `logs/races.log` (D); `logs/new.log`

---

## Claim 5: "Without jq, check 8's wiring half warns: it never fails a run."

**Location:** `scripts/health-check.sh:13-14`
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of the script header
**Scope:** Covers jq missing (true) and the broader reading "the wiring half never fails a run" (false for a bad `wiring.json`).

Without jq, `main` with only that check active printed `⚠ jq not found — skipping wiring comparison` and exited 0. If "it" means the wiring half, the sentence is too broad: with jq present and an unparseable `wiring.json`, `want_deny=$(jq -r … "$wiring")` (:719) ends the run with exit 4. Doc:74 says so itself. Precise version: "warns and does not fail the run".

**Evidence:** `scripts/health-check.sh:719`; `logs/main.log`; `logs/probes.log`

---

## Claim 6: "warned and returned when their tool was missing; only `fail` sets the exit status. [observed]"

**Location:** Doc:10
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a reader of "What exists"
**Scope:** Covers the old script's two tool branches and the `FAIL` variable; does not establish that no other path exits non-zero.

The first half is right: the old script printed `⚠ bats not installed, skipping` and ended "All checks passed.", exit 0. `fail` is the only check helper that sets `FAIL=1`, but `set -e` aborts (Claims 1 and 5) and `take_lock`'s own exits also decide the status. Precise version: "of `pass`, `warn` and `fail`, only `fail` sets the exit status".

**Evidence:** `scripts/health-check.sh`, the `fail()` helper and `take_lock`; `logs/main.log`

---

# Verified claims

All are High confidence. Each entry gives, in order: Location · Type · Verification mode · Legibility-target · Scope · Evidence.

## Claim 7: Header "Missing tools": without bats or shellcheck the run fails and says what went unchecked; so does an unreadable directory; SKIP_BATS=1 only warns
`scripts/health-check.sh:11-13` · Error-handling · executed · header reader · Covers `main`'s exit (1 with the new script, 0 with the old) for each missing tool, and check 6 alone for the directory; not a whole real run. · `logs/main.log`, `logs/new.log`

## Claim 8: "shellcheck passes on all .sh/.bash/.bats files"
`scripts/health-check.sh:60` · Configuration · executed · header reader · Covers the three suffixes outside the five skipped directories; the line does not mention those exclusions. · `:483-488`, `lists/`

## Claim 9: `_list_shell_files` comment (NUL-separated, .bats last, non-zero when either find errs)
`scripts/health-check.sh:481-482` · Behavioral · executed · maintainer · Covers a real error and a silent exit 1; not write errors. · `:483-488`, `logs/races.log` (D)

## Claim 10: "find never enters a pruned directory, so nothing unreadable or short-lived in one can fail the listing"
`scripts/health-check.sh:516-517`, Doc:57 · Invariant · executed · maintainer · Covers a locked directory in `.worktrees/` (passes); the other four use the same loop, by reading. A root path containing glob characters was not tried. · `logs/new.log`

## Claim 11: The missing-tool messages, and "nothing was linted" when there is no temporary directory
`scripts/health-check.sh:419`, `:494`, `:525` · Error-handling · executed · person at a red run · Covers what each names and that the devcontainer Dockerfile installs `bats` (:42) and `shellcheck` (:45) through apt; the apt commands were not run. · `logs/main.log`, `logs/new.log`

## Claim 12: The "none were checked" messages of checks 2, 4 and 8
`scripts/health-check.sh:257`, `:373`, `:651` · Error-handling · executed · person at a red run · Covers each firing with FAIL=1. Check 4 counts `fixtures/` directories, so an existing but empty one does not trigger its message. · `logs/new.log`

## Claim 13: Prior art: `top_files`, added in d2dc88c9, listed up to three times and used only an error-free listing; removed with its caller in afa1c15a5
Doc:20-22 · Reference · static · doc reader · Covers both commits; `git grep top_files` now hits only docs in the lines I viewed. · `git show d2dc88c9`, `git show afa1c15a5`

## Claim 14: Gotchas (find exits 1 for both cases; `-ignore_readdir_race` does not help a directory; read-without-search lists silently and `-e` is false; `bats -f` still runs `setup_file`; `rm -rf` on mode 000)
Doc:24-30 · Behavioral · executed, except `bats -f`, which was read · doc reader · Covers findutils 4.9.0 only. The directory was moved away rather than deleted, which gives the same "No such file or directory". The `rm` probe (empty: 0, non-empty: 1) was seen on screen and not saved to a log. · `logs/probes.log`, `test/scripts/health-check.bats` `setup_file`

## Claim 15: Prior failures FP-147, FP-174 and FP-190
Doc:32-38 · Reference · executed · doc reader · Covers that the quoted grep matches all three, the summaries fit, and a failed listing with no message still fails the check. · `docs/failure-patterns.md:289`, `:316`, `:332`; `logs/races.log` (D)

## Claim 16: Decision table and one-line choices
Doc:40-60 · Behavioral · executed for options 1 and 3 and for the "still linted" and "deleted during the lint still fails" lines, static for the rest · doc reader · d2dc88c9 did reject message parsing, as locale- and quoting-dependent. Does not establish the "unlikely" estimate, or options 4 to 6 by running them. · `logs/races.log` (C, D), `logs/probes.log`

## Claim 17: "Other checks" table, rows 1, 2, 3, 4, 5, 6, 8 and 14
Doc:66-73 · Error-handling · executed for 1, 4, 5, 6, 8, 14 and for 2's no-reference case; static for 3 and for 2's missing file · maintainer · Unreadable skill directories are skipped silently in checks 1 and 4. `questions.sh check` exits 1 without the live or the archive file, and 0 without `watching.md`. · `logs/races.log` (F, G), `logs/new.log`

## Claim 18: Without `flock` the script exits 127 with "command not found", having checked nothing
Doc:76 · Error-handling · executed · maintainer · Covers a run inside a git repository; outside one, or with `HEALTH_CHECK_LOCK_HELD=1`, no lock is tried and the checks run. · `logs/main.log`

## Claim 19: "Who runs it without the tools"
Doc:78-80 · Architectural · static · maintainer · The callers match my own `rg --hidden`: `skills/dev-cycle/SKILL.md:496`, `workflows/pr-prep.md:315`, `guides/subtraction-checklist.md:45` and the two bats suites. No CI configuration found, and `health-check-lock.bats` never expects exit 0. Does not cover people or tools outside the repo. · those files

## Claim 20: "Same files": identical output, order included, 402 files in the worktree and 438 in the main checkout
Doc:95-97 · Behavioral · executed · reviewer · Covers both checkouts today: `cmp` reports each pair identical, with those same counts. Main does have shell files in the skipped `.claude`, `.worktrees`, `external` and `archive`. · `lists/`

## Claim 21: "Five new cases; all five fail on the old script"
Doc:99-101 · Behavioral · executed · reviewer · E2: 5 of 5 fail, each on the assertion for the new behaviour. The race case fails on the find.log sequence. · `logs/old.log`

## Claim 22: Plan notes and "For the dev cycle"
Doc:82-93, Doc:117-122 · Reference / Staleness · static · dev-cycle agent · Covers: the script is not in `live-verify-gate.sh`'s patterns (all under `devcontainer-config/`); the roadmap item exists (`docs/roadmap.md:56`); no guide says a missing tool is skipped; `run-tests.sh:258` reads `find` through a process substitution; "Workflow complexity" is no longer printed. Guard row 91 is Claim 3. Does not establish "Not seen in practice". · as listed

## Claim 23: Names and comments of the new bats cases
`test/scripts/health-check.bats:283-290`, `:382`, `:587-643` · Behavioral · executed · test maintainer · Covers all five passing against their assertions, `dirname` being the only command needed on PATH, and the find.log sequence `1 0 0 0 0 0`: try 1 fails on the deletion, try 2 on the rename through the `-e` test, try 3 is clean. "A file renamed" means one already listed (Claim 2). · `logs/new.log`

## Claim 24: Commit messages
d419440c, f9051aae, 3fa1b1bf · Reference · executed in part · history reader · Covers: runs could end "All checks passed."; rubric row A13 did ask for the header edit; the pass-1 counts (1 Stale, 7 Mostly accurate, 1 security Medium, 1 performance Low) match the review files; tries are a second apart. d419440c's "is now a warning" is corrected by 3fa1b1bf, so it is not a defect. · `logs/main.log`, `docs/reviews/`

---

## Claims Requiring Attention

### Incorrect
- **Claim 1** (Doc:74): check 11 is listed as "only warn", but a freshness doc without a dated `Last verified` or without `Relevant paths` ends the run with exit 1 and no message. Add it as a second exception.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`scripts/health-check.sh:529-532`): name the third outcome, a file moved or re-suffixed to a place already searched, which is missed with the check passing.
- **Claim 3** (Doc:91): say "a file renamed after it was listed".
- **Claim 4** (`scripts/health-check.sh:544`): "some may not have been linted"; for "out of reach" lines it is the directory that needs search permission.
- **Claim 5** (`scripts/health-check.sh:14`): "does not fail the run" instead of "it never fails a run".
- **Claim 6** (Doc:10): `set -e` aborts and `take_lock` also set the exit status.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned in the final message.
- **Answered:** all six claim groups in the brief. The branch does what it says: a missing bats or shellcheck and an unreadable directory now fail and are named, the linted files and their order are unchanged, and all five new cases fail on the old script. The one Incorrect claim is a doc table row, not a defect in the changed code.
- **Out of scope:** the full health check and `run-tests.sh` were not run, as the brief orders. Code quality was not assessed.
- **Escalate:**
  1. The remaining unlinted-rename window (Claim 2). The `.bats` to `.sh` case is the same on main. Whether to close it (for example with one `find` for all three suffixes, which would change the order) or only document it is the caller's call.
  2. Check 11's silent abort is an older defect outside this diff, suited to a roadmap note.
- **Process note:** permission checks refused three of my probe scripts. One wrote a scratch `settings.json`, and two were flagged for scripted removals. I dropped those steps and moved files aside instead. No checkout was edited and no probe process should be left running. The scratch files remain in `f3/`.
