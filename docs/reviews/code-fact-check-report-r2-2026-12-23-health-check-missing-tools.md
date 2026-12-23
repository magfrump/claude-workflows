Commit: 3fa1b1bf

# Code Fact-Check Report

**Repository:** /workspace, worktree `/workspace/.worktrees/wt-2026-12-23-health-check-missing-tools`, tip 3fa1b1bf
**Scope:** `main...HEAD` (main 89cc0beb), without docs/reviews/
**Checked:** 2026-12-23
**Total claims checked:** 28
**Summary:** 21 verified, 5 mostly accurate, 0 stale, 1 incorrect, 1 unverifiable

The branch does what it set out to do:
- All five new bats cases pass on the new script and fail on the old one.
- The old and new lint lists are byte-identical (402 and 438 files).
- One research-doc table cell is wrong (Claim 1).
- One way for a file to go unlinted while the check passes remains. The old script has it too, and the doc does not mention it (Claim 2).

**Provenance for "executed" claims.** The logs and scripts are in my scratch directory, `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-missing-tools/f2/` (called `F2/` below). I ran everything from there.

| Command | Exit | Time (UTC) | Output |
|---|---|---|---|
| `bats -f 'missing bats\|missing shellcheck\|cannot read\|while the listing\|gates 2, 4' new.bats` | 0 | from 18:56:32 | `F2/new.log` |
| The same on `old.bats` (`SCRIPT` = the 0e6c7173 script) | 1 | same run | `F2/old.log` |
| `bash p3.sh` | 0 | 18:58:21 | `F2/p3.log` |
| `bash t3.sh` | 0 | 18:58:25 | `F2/t3.log` |
| `bash u3.sh` | not captured; each probe's own rc is in the log | 18:59:01 | `F2/u3.log` |
| Old and new check 6 with a pass-all `shellcheck` stub, on both checkouts | 0 each | about 18:56 | `F2/same.*.{old,new}` |

`new.bats` and `old.bats` are copies of the suite without `setup_file` and `setup`, as the brief says.

Research doc below means `docs/working/research-2026-12-23-health-check-missing-tools.md`.

---

# Not Verified

## Claim 1: "| 7, 8's wiring half, 9, 11, 12, 13 | no, only warn (but a `hooks/wiring.json` that is not JSON stops the run, non-zero) |"

**Location:** research doc:74
**Type:** Behavioral / Error-handling
**Verdict:** Incorrect (carried by check 11)
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the dev cycle and later authors, who use this table to decide which checks can fail a run
**Scope:** Covers check 11 on a spike doc that lacks a "Last verified" date or "Relevant paths", and the `wiring.json` exception (true, rc=4). Checks 7, 9, 12 and 13 only warned on the sparse inputs I tried. Does not establish that no other input stops those four, or that the real repo has such a doc today.

Check 11 can end the whole run. It assigns from pipelines that fail when `grep` finds nothing, under `set -euo pipefail`:

```bash
# scripts/health-check.sh, check_doc_freshness
last_verified="$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' <<< "$raw_verified" | head -1)"
...
relevant_paths="$(_freshness_field "Relevant paths" "$doc" \
    | grep -oE '[A-Za-z0-9_.-]*[/.][A-Za-z0-9_./-]*[A-Za-z0-9_/]' | tr '\n' ' ')"
```
(excerpts; check_doc_freshness continues — read)

- I ran the whole script on a tiny repo whose `docs/spikes/a.md` has no fields. It exited 1 right after the "Document freshness" header.
- It printed no `✗`, no "missing freshness fields" warning, no later checks and no "Some checks failed."
- Without that file, the same run reached the end.
- A doc with a date but no paths stops it the same way (rc=1).

This fails closed but says nothing. The code is older than the branch; only the table's statement is new. Precise version: add "and a spike or onboarding doc without a date or paths stops the run at check 11, with no message".

**Evidence:** `scripts/health-check.sh` (`check_doc_freshness`), `F2/u3.log`, `F2/t3.log`

---

## Claim 2: "What it can get wrong is a listing in which something vanishes on all three tries, which fails the check, the closed side."

**Location:** research doc:53. The Plan section's guard row ("a renamed file goes unlinted" → the race case) has the same gap.
**Type:** Behavioral / Invariant
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the reviewer deciding whether check 6 can still pass with a file unlinted
**Scope:** The failure it names is real and closed. It is not the only one: there is also an open-side miss. Does not establish how often that happens (the file must move during the walk). It is not a regression, by reading: the old script's two `find` walks had the same gap.

A listing counts when `find` reports no error and every listed path exists. Neither test sees a file that was never listed. Both runs below ended `FAIL=0` with a file that has a shellcheck finding (SC2034) present throughout and not linted:

1. **Between the two `find` calls:** `bad.bats` was renamed to `bad.sh` after the first call. The first call lists only .sh/.bash and the second only .bats, so neither listed it.
2. **Within one walk:** `bad.sh` moved from a directory not yet read into one already read.

A rerun with the real `find` linted the file and failed in both cases.

The code comment "a listing counts only when find reported no error and every listed file is still there" (`scripts/health-check.sh:531`) is literally true (Claim 12). d2dc88c9's own comment stated this limit: "A file renamed in during the listing may be missed, as with any directory read". Precise version: add that sentence's equivalent here.

**Evidence:** `scripts/health-check.sh:259-266`, `:317-334`, `F2/p3.log` (sections ".bats renamed to .sh" and "file moved within one walk")

---

## Claim 3: "Without jq, check 8's wiring half warns: it never fails a run."

**Location:** `scripts/health-check.sh:13-14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** a person reading the header to learn what fails a run
**Scope:** True without jq (`⚠ jq not found — skipping wiring comparison`, FAIL=0). Not true of the wiring half in general, which is the natural reading of "it".

With jq present and a `hooks/wiring.json` that is not JSON, `want_deny=$(jq -r '.permissions.deny // [] | length' "$wiring")` fails under `set -e` and the run stops with rc=4. The research doc says so itself (:74). Precise version: "without jq, check 8's wiring half only warns".

**Evidence:** `scripts/health-check.sh` (`check_hook_wiring`), `F2/t3.log`

---

## Claim 4: "only `fail` sets the exit status"

**Location:** research doc:10
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** readers of the research doc
**Scope:** True for `warn` against `fail` (`fail() { red   "  ✗ $*"; FAIL=1; }`, then `exit "$FAIL"`). It leaves out exits that bypass `fail`: `set -e` stops (Claims 1 and 3) and `take_lock`'s own exits (1, 75, 127).

**Evidence:** `scripts/health-check.sh` (`fail`, `warn`, `take_lock`, `main`), `F2/u3.log`, `F2/t3.log`

---

## Claim 5: "could not list every shell file in three tries, so some were not linted — make the paths below readable or remove them (if they are gone by now, just rerun):"

**Location:** `scripts/health-check.sh:332` (message)
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** the person or agent reading a failed run
**Scope:** The advice is right for an unreadable directory (named with "Permission denied") and for a vanished path. It is imprecise in the two cases below. The check fails correctly in both.

- **Directory with read but no search permission (mode 400):** the path printed is the file (`listed, but gone or out of reach: …/d/a.sh`). What needs changing is the directory's permission, and the directory is not named on its own.
- **`find` fails without printing anything:** the message ends in a colon and no path follows. "No shell files found — the discovery glob is broken" comes next.

An unreadable directory with no shell files in it also prints "some were not linted". The script cannot know that, so this is the cautious side.

**Evidence:** `scripts/health-check.sh:317-342`, `F2/p3.log` (sections "r-- dir" and "silent find failure")

---

## Claim 6: "The locked directories are empty, so rm -rf can remove them even when a killed run never gets to unlock them"

**Location:** `test/scripts/health-check.bats:596-597`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** maintainers of the bats suite
**Scope:** The directories are empty, and `find` does fail on an empty one (rc=1, `F2/p3.log`). The wording implies an unlock step, and there is none. Does not establish `rm -rf` behaviour (Claim 7).

The case runs `chmod 000` twice and never `chmod`s back, so no run, killed or not, unlocks them. Precise version: "so rm -rf can remove them although the test never unlocks them".

**Evidence:** `test/scripts/health-check.bats:596-611`

---

## Claim 7: "`rm -rf` removes an empty directory of mode 000, but not one with files in it"

**Location:** research doc:30
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** authors of later permission tests
**Scope:** Execution required. My probe contained `rm` in a `-c` script, the permission check refused it, and I did not try again. Indirect support for the first half: no `a repo/…locked` directory from this case remains under /tmp after my bats runs. The second half is untested here, though it matches ordinary POSIX permissions.

**Evidence:** paraphrased — no quote available because the claim is about `rm`, not repo code

---

# Verified

All are High confidence.

| # | Claim and location | Type | Mode | Legibility-target | Scope: what it covers; what it does not; evidence |
|---|---|---|---|---|---|
| 8 | Header "Missing tools": no bats, no shellcheck, or an unreadable directory fails and says what went unchecked; `HEALTH_CHECK_SKIP_BATS=1` only warns (`health-check.sh:11-13`) | Behavioral | executed | script users | Each case run on its own check. A missing `flock` also ends the run (127), which the header does not say. `F2/new.log` |
| 9 | Check 6 line: ".sh/.bash/.bats" (header) | Configuration | static | script users | Matches both `find` name tests in `_list_shell_files`. Not files without those extensions |
| 10 | `_list_shell_files`: ".bats last", "Non-zero when either find reported an error" (`:259-260`) | Behavioral | executed | maintainers | `\|\| rc=1` on both calls, `return "$rc"`. Not files moved during the walk (Claim 2). `F2/p3.log` |
| 11 | "find never enters a pruned directory, so nothing unreadable or short-lived in one can fail the listing" (`:516`) | Behavioral | executed | maintainers | A mode-000 directory in `.worktrees/` gives FAIL=0. Not true if the checkout's own path has glob characters: under `q[1]/`, `.worktrees/b.sh` was linted, because `-path` takes a pattern. The old `-not -path` used the same pattern. `F2/new.log`, `F2/p3.log` |
| 12 | "find then fails, as it does for a directory it cannot read, or lists a path that is gone. So a listing counts only when…" (`:528-532`) | Behavioral | executed | maintainers | The loop does exactly this, with a 1 s wait between tries. Does not mean every file was listed (Claim 2) |
| 13 | The other new messages: bats, shellcheck, no references, no fixtures, no hooks | Error-handling | executed | readers of a failed run | Each names what was not checked. `devcontainer-config/Dockerfile:42,45` lists both tools. The apt package names were not tried. An empty `fixtures/` with an empty verdicts file does not pass either, but stops silently (rc=1, older behaviour). `F2/new.log`, `F2/t3.log` |
| 14 | "What exists": both `find` calls read through process substitution, and walked the five skipped directories (doc:11); `SKIP_BATS=1` set for the suite's runs (doc:12) | Behavioral | static | doc readers | Matches the diff and the suite's top-level `export`. The gate 5 cases unset it on purpose |
| 15 | Prior art: `top_files` added in d2dc88c9, up to three tries, error-free listing only, gone with its caller in afa1c15a5 (doc:22) | Reference | static | doc readers | The caller `config_seeds` does the three tries, not `top_files`. Neither name is left in the lib at afa1c15a5 |
| 16 | Gotchas: `find` 4.9.0 exits 1 for unreadable and for vanished; `-ignore_readdir_race` does not help with a directory; a read-only directory lists its files but `-e` is false (doc:27-28) | Behavioral | executed | doc readers | For `-ignore_readdir_race` I renamed the directory away rather than deleting it (same ENOENT). A real deletion gave rc 1 in the race case. `F2/p3.log` |
| 17 | `bats -f` still runs one whole health check, in `setup_file` (doc:29) | Behavioral | static | test runners | `setup_file() { _run_and_cache; }`. Not run, by the ground rules |
| 18 | Prior failures: the grep, and what FP-147, FP-174 and FP-190 say | Reference | executed | doc readers | All three are matched and fairly summarised. I did not judge whether other hits also bear on the design |
| 19 | Decision table and one-line choices (doc:44-60) | Reference / Behavioral | executed | reviewers | d2dc88c9 rejected parsing `find`'s messages ("locale- and quoting-dependent"). A file renamed away as its lint starts fails the check. The still-there test and the 1 s wait are new here, not from the earlier review. Options 4 to 6 read, not run. `F2/p3.log` |
| 20 | "Other checks" rows 1 to 6 and 8 (doc:66-72) | Behavioral | executed | dev cycle | Unreadable skill directories are skipped silently by checks 1 and 4 (FAIL=0). The old checks 4 and 8 passed on nothing. Rows 3 and 5 partly by reading. `F2/t3.log`, `F2/u3.log` |
| 21 | Row 14: `questions.sh check` fails when the live or archive file is missing; `watching.md` is optional (doc:73) | Error-handling | executed | dev cycle | rc=1 with either or both missing, rc=0 with both present and no watching file. `F2/t3.log` |
| 22 | Without `flock` the script exits 127, having checked nothing | Error-handling | executed | dev cycle | "flock: command not found", rc=127, in a git repo. Outside one, no lock is taken. `F2/t3.log` |
| 23 | "Who runs it without the tools": the callers listed; no CI configuration; the lock suite never expects exit 0 | Architectural | static | reviewers | No other caller found. The other hits outside docs, archive and runs are mentions or a `grep` of the file (`build-loop-orchestrator.bats:1151`). Not callers outside the repo |
| 24 | "Same files": identical, order included, 402 and 438 | Behavioral | executed | reviewers | Reproduced with `cmp`, same counts. True of both trees as of the check. `F2/same.*` |
| 25 | "Five new cases; all five fail on the old script" | Behavioral | executed | reviewers | Reproduced. Case 5 stops at its gate 2 assertion on the old script, so it does not show gates 4 and 8 failing there. I ran those two on the old script separately: both FAIL=0. `F2/old.log`, `F2/u3.log` |
| 26 | Names and other comments of the new bats cases, including "Three tries of two calls: the deletion failed the first, the rename the second" and `find.log` = `1 0 0 0 0 0` | Behavioral | executed | test maintainers | Calls 1-2 are try 1 (deletion, rc 1). Call 3 lists `f 13.sh`, then renames it, so the still-there test fails try 2. Calls 5-6 are clean. Not a rename that is never listed (Claim 2). `F2/new.log` |
| 27 | "For the dev cycle": roadmap item exists; no guide says a missing tool is skipped; `run-tests.sh` ignores its `find` status; the checklist greps for a warning no longer printed. Also: not an enforcement file by `live-verify-gate.sh`'s patterns | Reference / Staleness | static | dev cycle | `docs/roadmap.md:56`; `run-tests.sh:258`; `subtraction-checklist.md:45` is the only "Workflow complexity" hit in guides, scripts, tests, skills and workflows; the hook's patterns cover only `devcontainer-config/` |
| 28 | Commit messages, as history | Reference | static | history readers | Row A13 exists. 3fa1b1bf's tallies (1 Stale, 7 Mostly accurate; security 1 Medium; performance 1 Low) match the review files. d419440c's note that a file deleted after the listing is a warning is corrected by 3fa1b1bf. On the old script `find`'s own "Permission denied" did reach the terminal; the check itself said nothing |

## Claims Requiring Attention

### Incorrect
- **Claim 1** (research doc:74): check 11 can stop the whole run, silently, on a spike or onboarding doc without a date or paths. Name it beside the `wiring.json` exception.

### Mostly Accurate
- **Claim 2** (research doc:53): say that a file moved or renamed during the walk can be missed with the check passing.
- **Claim 3** (`scripts/health-check.sh:13-14`): limit "never fails a run" to the case without jq.
- **Claim 4** (research doc:10): `set -e` and `take_lock` also set the exit status.
- **Claim 5** (`scripts/health-check.sh:332`): for a directory without search permission, the fix is on the directory, not the path printed.
- **Claim 6** (`test/scripts/health-check.bats:596-597`): the test has no unlock step.

### Unverifiable
- **Claim 7** (research doc:30): needs an `rm -rf` run on two mode-000 directories.

No Incorrect verdict is a fabricated symbol, so nothing qualifies for `docs/reviews/hallucination-patterns.md`. No claim matched a logged pattern.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned in the final message.
- **Answered:** all six claim groups in the brief. For the "file that exists throughout could go unlinted" question, the answer is yes, by two routes, both reproduced (Claim 2).
- **Out of scope:** the full health check and full test suite (ruled out by the ground rules), code quality, and the files under docs/reviews/ beyond the tallies the commit message quotes.
- **Escalate:**
  - Whether to document or close the gap in Claim 2 is the author's call. The gap is older than this branch.
  - The silent stop in check 11 (Claim 1) is also older than the branch. It suits the "For the dev cycle" list, since H2 asks a gate to fail loudly.
- **State left behind:** probe files only in `F2/`. No process from it is running, and I changed nothing in any checkout.
