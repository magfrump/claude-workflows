Commit: 3fa1b1bf

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-health-check-missing-tools (claude-workflows)
**Scope:** main...HEAD of fix/health-check-missing-tools (3fa1b1bf), docs/reviews/ left out; commit messages read as history
**Checked:** 2026-12-23
**Total claims checked:** 24
**Summary:** 19 verified, 4 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Order: claims that are not Verified come first, in full, as the brief asked. No claim matches a logged hallucination pattern.

**Execution provenance.** Base `F1=/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-health-check-missing-tools/f1`. All runs were on 2026-12-23, UTC-8. `gate` below means: source the worktree's script, repoint REPO_ROOT at a fixture, call one check.

| Log | Command (cwd F1 unless said) | Time | Exit |
|---|---|---|---|
| `F1/probe.log` | `bash probe.sh` (cases numbered `###`; per-case exits are in the log) | 10:57:30 | 0 |
| `F1/bats.log` | `bats -f 'gate 5: a missing bats\|gate 6\|gates 2, 4' hc-new.bats`, then the five new cases with `hc-old.bats` (script from 0e6c7173) | 10:56:26 | new: 1, old: not captured (the log's `exit` line is empty); all 5 cases read `not ok` |
| `F1/same.log` | old and new `check_shellcheck` with a passing stub, both roots, then `cmp` (cwd F1/same) | 10:56:37 | 0 each |
| `F1/lock.log` | `bats test/scripts/health-check-lock.bats` | 10:58:06 | 0 |
| `F1/r11.log` | `bash r11.sh` (check 11, new and old script) | 10:58:25 | 1 for each script's gate |

The new run's exit 1 comes from my copy, not the branch. The `-f` pattern also matched "gate 6: shellcheck linted the repo's scripts and flagged none", which needs the `setup_file` output I removed. The other 13 cases pass.

---

## Claim 1: "| 7, 8's wiring half, 9, 11, 12, 13 | no, only warn (but a `hooks/wiring.json` that is not JSON stops the run, non-zero) |"

**Location:** `docs/working/research-2026-12-23-health-check-missing-tools.md:74`
**Type:** Behavioral / Error-handling
**Legibility-target:** the dev cycle and the next author deciding which checks can turn a run red
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers check 11 with a spike doc that lacks its freshness fields, and the wiring.json exception; does not establish that checks 7, 9, 12 and 13 have no abort path (I read them and saw none, but did not probe them).

The row says check 11 only warns, and names wiring.json as the single exception. Check 11 also stops the run. Under `set -euo pipefail`, a `grep` with no match fails the plain assignment before the intended warning is reached:

```bash
# scripts/health-check.sh:830
last_verified="$(grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}' <<< "$raw_verified" | head -1)"
# scripts/health-check.sh:836-841
relevant_paths="$(_freshness_field "Relevant paths" "$doc" \
    | grep -oE '[A-Za-z0-9_.-]*[/.][A-Za-z0-9_./-]*[A-Za-z0-9_/]' | tr '\n' ' ')"

if [[ -z "$last_verified" || -z "$relevant_paths" ]]; then
    missing_fields=$((missing_fields + 1))
    warn "$relpath: missing freshness fields (Last verified / Relevant paths)"
```
(excerpt ends :841; enclosing check_doc_freshness() continues to :876 — read)

Three spike docs were tried: no fields, `Last verified` only, and `Last verified: soon` with a path. Each run printed the section header, no warning, and exited 1 (cases 9a to 9c). In `main`, that ends the run before checks 12 to 14 and before "Some checks failed.", with no message saying why. The old script does the same (`r11.log`), so the branch did not cause it. It fails closed.

The wiring.json exception itself is right: case 10a exits 4.

Precise version: "no, only warn (but a wiring.json that is not JSON, or a spike, onboarding or thoughts doc whose date or paths field does not parse, stops the run, non-zero)". It may also belong in "For the dev cycle", because the run stops without naming the doc.

**Evidence:** `scripts/health-check.sh:824-850`, `scripts/health-check.sh:692-719`, `F1/probe.log` (9a-9c, 10a), `F1/r11.log`

---

## Claim 2: "Without jq, check 8's wiring half warns: it never fails a run."

**Location:** `scripts/health-check.sh:13-14`
**Type:** Behavioral
**Legibility-target:** someone reading the script header
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers jq absent (warns, FAIL=0); does not hold for jq present with an unparseable wiring.json.

With no jq the check prints `⚠ jq not found — skipping wiring comparison` and leaves FAIL=0 (case 10b). The clause after the colon reads as a general rule, and that is too broad. With jq present and a non-JSON wiring.json, this line ends the run:

`want_deny=$(jq -r '.permissions.deny // [] | length' "$wiring")` (`scripts/health-check.sh:719`)

That run exits 4 (case 10a). The branch's own research doc says so at `:74`, so the header and the doc disagree. Precise version: "Without jq, check 8's wiring half only warns."

**Evidence:** `scripts/health-check.sh:676-727`, `F1/probe.log` (10a, 10b)

---

## Claim 3: "could not list every shell file in three tries, so some were not linted — make the paths below readable or remove them (if they are gone by now, just rerun):"

**Location:** `scripts/health-check.sh:544`
**Type:** Behavioral / Error-handling
**Legibility-target:** whoever reads a red health run
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message and its advice in the four cases below; does not establish what other `find` errors (I/O, out of space) print.

| Case | Advice right? | "some were not linted" right? |
|---|---|---|
| Unreadable directory (bats case) | yes, and the directory is named | yes |
| Readable but unsearchable directory (case 1) | yes in effect; the line says "gone or out of reach" and names the file | yes; the file also gets its own `✗ d/x.sh` |
| `find` missing (case 3) | no: the lines below are `find: command not found`, not paths, and the fix is to install `find` | "some" is really all; `✗ No shell files found` follows |
| `find` exits 1 with no message (case 4) | no paths are printed below | not shown: every file was linted |

"Some were not linted" is an inference from the failed listing. "May not have been linted" would be exact. The two wrong-advice cases are corner cases, and both still fail the check.

**Evidence:** `scripts/health-check.sh:533-554`, `F1/probe.log` (1, 3, 4), `F1/bats.log`

---

## Claim 4: "What it can get wrong is a listing in which something vanishes on all three tries, which fails the check, the closed side."

**Location:** `docs/working/research-2026-12-23-health-check-missing-tools.md:53` (the guard row at `:91`, "or a renamed file goes unlinted", leans the same way)
**Type:** Invariant
**Legibility-target:** a reviewer judging what risk option 1 leaves
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the failure it names, which is real and closed; does not cover renames during the listing, which can pass with a file unlinted.

This also answers the brief's question about a file that exists throughout. **Yes, one can go unlinted with the check passing, if it is renamed or moved during the walk.** Both cases gave FAIL=0:

- **Rename between the two finds (case 5).** `x.bats` becomes `x.sh` after the first `find` ends and before the second starts. The first looks only for .sh and .bash, the second only for .bats (`scripts/health-check.sh:485-486`), so neither lists it. No error is reported and no listed path is gone.
- **Move into a directory already read (case 6).** `d2/k.sh` moves to `d1/late.sh` after `find` has read `d1` and before it reads `d2`. `late.sh` is never listed.

I found no such path for a file that keeps its name. A mode-000 file is listed and fails (case 15), an unsearchable directory fails (case 1), and a silent `find` failure fails (case 4). A rename after the listing fails too, by the `-e` test or by shellcheck itself.

By reading, the old script has both windows as well, since it also ran two finds. The code comment at `:529-532` does not claim to close them (Claim 10). Only the doc's "what it can get wrong" leaves them out. Precise version: add "a file renamed during the walk, from a name not yet read to one already passed, is missed without an error, as before".

**Evidence:** `scripts/health-check.sh:481-546`, `F1/probe.log` (1, 4, 5, 6, 15)

---

## Claim 5: "A run without bats or shellcheck, or with a directory find could not read, warned or said nothing and could end "All checks passed."."

**Location:** commit d419440c, body
**Type:** Behavioral (history)
**Legibility-target:** git log readers
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the old script's two warnings and the unread `find` status; does not cover the final state, which is right.

The old warnings and the lost status are as described. "Said nothing" is loose for the unreadable directory: the old finds ran in `done < <(find "$REPO_ROOT" -type f …)` with no stderr redirect (0e6c7173, check_shellcheck), so `find`'s own "Permission denied" line still reached the terminal. The gate itself said nothing. History only, no fix needed.

This commit's note that a deleted file "is now a warning" is corrected by 3fa1b1bf, so it is not counted as a defect.

**Evidence:** `git show 0e6c7173:scripts/health-check.sh` (check_shellcheck), `docs/working/research-2026-12-23-parallel-shellcheck.md` ("prints only `find`'s error and passes")

---

# Verified claims (short form, as the brief asked)

Each line gives location · type · mode · confidence, then scope and evidence.

**scripts/health-check.sh**

- **Claim 6** Header: missing bats or shellcheck, or a directory check 6 cannot read, fails the run and says what went unchecked; `HEALTH_CHECK_SKIP_BATS=1` only warns. `:11-13` · Behavioral · executed · High. Legibility-target: header readers. Scope: each gate sets FAIL=1 or 0 as stated; no whole run was made. `F1/bats.log`.
- **Claim 7** Header: "shellcheck passes on all .sh/.bash/.bats files". `:60` · Configuration · static · High. Legibility-target: header readers. Scope: matches the name patterns at `:485-486`; the five skipped directories are not mentioned in that line.
- **Claim 8** `_list_shell_files`: NUL-separated, .bats last, non-zero when either find reported an error. `:481-482` · Behavioral · executed · High. Legibility-target: maintainers. Scope: a failure in both finds was run (case 4), and in the first alone (the race case logs `1 0`); the second alone is by reading (`|| rc=1` on each).
- **Claim 9** "find never enters a pruned directory, so nothing unreadable or short-lived in one can fail the listing"; prunes anchored at $REPO_ROOT. `:508-517` · Invariant · executed · High. Legibility-target: maintainers. Scope: `.git`, `.worktrees`, `external` and `archive` themselves at mode 000 gave FAIL=0 (case 2); `.claude` goes through the same loop and was only read; "short-lived" follows from never opening them.
- **Claim 10** find fails, or lists a path that is gone; a listing counts only when no error was reported and every listed file is still there; otherwise wait and list again. `:529-532` · Behavioral · executed · High. Legibility-target: maintainers. Scope: true as worded; does not establish that a counted listing is complete (Claim 4). Cases 1, 4, 7 and the race case.
- **Claim 11** The other new messages: bats and shellcheck missing, checks 2, 4 and 8 finding nothing. `:257, :373, :419, :494, :651` · Behavioral · executed · High. Legibility-target: whoever reads a red run. Scope: each prints, sets FAIL=1 and names what was not checked; the Dockerfile installs both tools (`devcontainer-config/Dockerfile:42,45`); the apt package names were not tried. For check 4, "fixtures" means `fixtures/` directories: an empty one with an empty verdicts file skips the message but still exits 1 (case 11a).

**test/scripts/health-check.bats**

- **Claim 12** The five new names match what they assert, and all pass here. · Behavioral · executed · High. Legibility-target: test readers. Scope: the five cases only. `F1/bats.log`.
- **Claim 13** Race case comments: the first call deletes `doomed/` after its name is read and before it is entered; the third call renames a listed file; three tries of two calls, `1 0 0 0 0 0`. · Behavioral · executed · High. Legibility-target: test readers. Scope: the exact sequence is asserted and passes, `f 99.sh` is linted, 20 verdicts; does not cover renames during a walk (Claim 4).
- **Claim 14** Helper and locked-directory comments: `dirname` is all the PATH needs; the locked directories are empty so `rm -rf` works, and find still fails on an empty one. · Behavioral · executed · High. Legibility-target: test readers. Scope: these two gates only. `F1/bats.log`, case 8.

**docs/working/research-2026-12-23-health-check-missing-tools.md**

- **Claim 15** "What exists" and "Invariants". · Behavioral · executed · High. Legibility-target: reviewers. Scope: old script read at 0e6c7173; the skip variable's warning and the file order were run.
- **Claim 16** Prior art and option 2: d2dc88c9 added `top_files`, tried up to three times, used only an error-free listing, and rejected parsing messages; afa1c15a5 removed it with its caller. · Reference · static · High. Legibility-target: reviewers. Scope: both commits read. d2dc88c9's stated reason is "parsing is locale- and quoting-dependent", which fits "rejected it for that".
- **Claim 17** Gotchas: findutils 4.9.0 exits 1 for both cases; `-ignore_readdir_race` does not change the vanished directory; a readable, unsearchable directory with no subdirectory lists without an error and `-e` is false; `bats -f` still runs `setup_file`; `rm -rf` on mode 000. · Behavioral · executed · High. Legibility-target: later authors. Scope: cases 1, 1b, 7, 8 on this filesystem; the `bats -f` line is by reading, not run.
- **Claim 18** Prior failures: FP-147, FP-174, FP-190 say what the doc says, and the quoted grep finds them; "a failed listing sets a failure even when it printed no error". · Reference / Behavioral · executed · High. Legibility-target: reviewers. Scope: those three entries, and case 4.
- **Claim 19** Decision table and one-line choices: up to three tries a second apart; option 3 does not cover directories; an unreadable directory fails every try; listed files are still linted after a failed listing. · Behavioral · executed · High. Legibility-target: reviewers. Scope: options 1 to 3 and the choices; options 4 to 6 are design rationale, not run; the "what it can get wrong" sentence is Claim 4.
- **Claim 20** "Other checks" table, rows 1 to 6, 8 and 14, and the flock line. · Behavioral · executed · High. Legibility-target: the dev cycle. Scope:
  - Rows 1 and 4: an unreadable directory is skipped silently (cases 12, 11b).
  - Row 2: fails when no references are found (bats case). Row 3 is by reading.
  - Row 14: a missing live or archive file fails, a missing `watching.md` passes (case 14).
  - No flock: exit 127 with "command not found", nothing checked (case 13).
  - The last row is Claim 1.
- **Claim 21** "Who runs it without the tools". · Architectural · executed · High. Legibility-target: the owner. Scope: `rg` over the repo, dot files included. The other hits (four bats files, `run-tests.sh`, three guides, the global instructions, two archived reports under `runs/`) only mention the script or read its text. There is no `.github`; I did not look for other CI systems. The lock suite uses an almost empty repo, never expects exit 0, and passes (`F1/lock.log`).
- **Claim 22** "Same files": identical output, order included, 402 here and 438 in /workspace, which has four of the five skipped directories plus `.git`. · Behavioral · executed · High. Legibility-target: reviewers. Scope: today's trees. `F1/same.log`.
- **Claim 23** "Tests": five new cases, all five fail on the old script. · Behavioral · executed · High. Legibility-target: reviewers. Scope: old means 0e6c7173. The race case fails there on the `find.log` sequence, its first assertion, so that failure alone does not show the old script missing a renamed file.
- **Claim 24** "For the dev cycle", the not-an-enforcement-file line, and the facts in commits f9051aae and 3fa1b1bf. · Reference · static · High. Legibility-target: the dev cycle. Scope:
  - The roadmap item exists (`docs/roadmap.md:56`).
  - No guide says a missing tool is skipped.
  - `scripts/run-tests.sh:258` reads `find` through a process substitution, so its status is lost.
  - `guides/subtraction-checklist.md:45` greps for "Workflow complexity", which no script prints.
  - `hooks/live-verify-gate.sh`'s patterns do not match this script.
  - Rubric row A13 says "Revisit when the header list is next edited"; pass 1's counts (1 Stale, 7 Mostly accurate) match its report.
  - "Not seen in practice" cannot be checked from the repo.

## Claims Requiring Attention

### Incorrect
- **Claim 1** (`docs/working/research-2026-12-23-health-check-missing-tools.md:74`): check 11 is listed as "only warn", but a spike, onboarding or thoughts doc with a missing or unparseable field ends the run with exit 1 and no message. Add it to the row's exception. The behaviour is older than this branch.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`scripts/health-check.sh:13-14`): "it never fails a run" is only true without jq; a non-JSON wiring.json exits 4.
- **Claim 3** (`scripts/health-check.sh:544`): "some were not linted" is an inference, and the advice does not fit a missing or silent `find`.
- **Claim 4** (`docs/working/research-2026-12-23-health-check-missing-tools.md:53`): leaves out that a file renamed during the walk can be missed with the check passing, as before.
- **Claim 5** (commit d419440c): `find`'s own error was still printed. History, no fix.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a report in the code-fact-check format, returned in the final message.
- **Answered:** all six areas of the brief. The behaviour the branch set out to fix works as described: missing tools and unreadable directories fail by name, the race cases pass, and the file lists are identical.
- **Deviation from the format:** Verified claims are condensed as the brief asked, so they do not carry the seven fields on separate lines.
- **Out of scope:** code quality, the files under docs/reviews/, whole runs of `health-check.sh` or `run-tests.sh`, and hermeticity or confinement runs.
- **Not run:** a first version of my probe script was refused by the write guard because its text named protected paths. I removed those fixtures, so check 3 with no references anywhere, and `.claude` as a mode-000 directory, rest on reading.
- **Escalate:**
  - Claim 1 needs a one-row doc fix. Whether to fix check 11's silent stop is a separate follow-up, since it is older than this branch.
  - Claim 4's rename windows are a judgment for the loop: record them as a known limit, or narrow the .bats/.sh one by listing with a single `find`, which would have to keep the current order.
- **State left behind:** the worktree is clean, no process of mine is running, and the scratch files are all in `F1` and removable.
