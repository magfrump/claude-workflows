Commit: 7ff7a8da

# Security Review — test/no-early-exit-pipes

**Scope:** `git diff main...HEAD` (`test/cc-isolated-functions.bats`, one research doc)
**Date:** 2026-12-29
**Based on:** the fact-check summary in `shared2.md`; threat model S1 and H1 from `docs/constraints.md` on main

**Answer to the caller's question:** no changed assertion guards less than it did. For each of the 12 searches I planted the fault it exists to catch. The old and new test files both failed, each at that search. With long text, the new form is stricter. There is one Informational finding, with no action needed. A fault that was there before this branch, in the launcher itself, is under Escalate.

## Trust Boundary Map

```
B1: [launcher trust lists: enforcement_files, host_tool_files, compute_manifest] → [bats searches, grep -q/-qx on a here-string] → [test verdict that gates a change to the lists]
B2: [install.sh PAYLOAD, Dockerfile COPY lines] → [word split / awk, then used as a grep pattern] → [same test verdict]
```

```
S1: output of enforcement_files / host_tool_files / compute_manifest / bless_manifest — fixed at commit time (repo code), run on a throwaway config dir — trusted for exec; input to the check as searched text
S2: PAYLOAD items and COPY sources — fixed at commit time (repo files) — trusted for exec; used as grep patterns, so an odd value could be misread as an option or a regex
S3: literal patterns in the tests — code-constant — trusted (all sinks)
S4: TMPDIR / disk state of the test host — environment — trusted for exec; relevant only to whether a here-string can be set up
```

The diff adds, moves and removes no boundary. It changes only how text reaches `grep`. Nothing is evaluated by a second shell: every value is a quoted argument or a quoted here-string. The change touches no enforcement file, and under H1 it does not alter where any gate's logic comes from.

## Findings

#### 1. If a large here-string cannot be set up, the two "must be absent" checks read it as "absent"

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:1075` and `:1084`
**Boundary:** B1
**Move:** 3 (error path)
**Confidence:** High on the mechanism; High that today's inputs do not reach it
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    if grep -qx "$item" <<< "$enf"; then echo "in both lists: $item"; return 1; fi
    if grep -qx "${copied%/}" <<< "$host"; then echo "the image COPYs host tool $copied"; return 1; fi
```

Bash writes a large here-string to a temp file. If that write fails, the command's status is non-zero, and an `if` takes that as "no match". I forced this with `ulimit -f 0` and about 300 KB of text. Bash 5.2.15 printed `cannot create temp file for here-document: File too large` and took the no-match branch, although the text matched. A short here-string still matched under the same limit.

Today `enforcement_files` printed 97 bytes in my run (with no config dir present, so without the egress and claude-home entries), and `host_tool_files` prints 70. An unusable `TMPDIR` alone did not trigger it. The old pipe form failed the same way for long text on a healthy machine, so this is a net improvement.

**Recommendation:** None for this branch. A guard here would cost more than the risk it removes (S1).

## Untested bypass candidates

None. The candidates for the guard were tested:
- **Item in both lists:** caught at line 1075.
- **Host tool COPYed into the image:** caught at line 1084.
- **PAYLOAD item in neither list:** caught at line 1081, for four items.
- **Match followed by text longer than a pipe holds:** the old form gave 141, the new form 0.
- **Text that `echo` would alter:** backslashes, blank lines, glob characters and the empty string gave the same bytes in both forms. The one difference is the text `-n`, which `echo` swallows and a here-string keeps, so the new form is the more faithful.

By reading only: a `COPY --flag …` line would hand `grep` an option-like pattern at line 1084, before and after this change. The next loop would then fail the test, because the flag is not in PAYLOAD. The Dockerfile's five COPY lines have no flags.

## Endorsement Claims

- **Claim:** Each of the 12 changed searches still fails the test when the fault it guards against is present, as the old form did.
  **Location:** `test/cc-isolated-functions.bats:161-165, 1075, 1081, 1084, 1317, 1331, 1339, 1485`
  **Evidence:** executed
  **Verified:** in a scratch copy, I ran main's test file and the branch's against the same planted faults:
  - dropped each of the four named files from `enforcement_files`
  - removed the egress glob
  - removed the claude-home walk
  - put `cc-push.sh` in both lists
  - added `COPY cc-push.sh`
  - added a trailing comment to the "Next:" line

  Both versions failed every time, at the matching search.
  **Not verified:** dropping `Dockerfile` or `init-firewall.sh`, which go through the same lookup at line 1081.
  **route: code-fact-check**

- **Claim:** The lookup at line 1081 searches the same bytes as the old `printf '%s\n%s\n' "$enf" "$host"`.
  **Location:** `test/cc-isolated-functions.bats:1081`
  **Evidence:** executed
  **Verified:** `cmp` on the two forms with two-line sample values reported no difference.
  **Not verified:** the comparison was not repeated on the live output of the two list functions.
  **route: code-fact-check**

- **Claim:** With about 1 MB of text after the match and `pipefail` on, the old form returns 141 and the new form returns 0.
  **Location:** `test/cc-isolated-functions.bats:1075` (the form used by all 12)
  **Evidence:** executed
  **Verified:** a direct run of both forms in bash 5.2.15.
  **Not verified:** other bash versions, such as the host's.
  **route: code-fact-check**

- **Claim:** The six changed tests pass on the unmodified branch.
  **Location:** `test/cc-isolated-functions.bats`
  **Evidence:** executed
  **Verified:** a filtered bats run in a scratch copy: 6 of 6 ok.
  **Not verified:** the full 224-test file was not rerun.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds no exec of data, `eval`, fetch, deserialization or path construction. The `bash -euo pipefail -c` body near line 1330 is unchanged, is static, and takes its path as `$1`.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A failed large here-string reads as "absent" | Informational | B1 | `test/cc-isolated-functions.bats:1075`, `:1084` | High |

## Overall Assessment

The change strengthens the tests that guard the launcher's trust lists. It removes a way for the two "must be absent" checks to pass wrongly on long text, and planted faults show that no assertion lost its ability to fail. Nothing here needs rework, and I see no security reason to hold the merge. That rests on executed checks, with the unverified steps named above. The most important item is outside the diff: the `memory_review` fault below.

## Goal-Alignment Note
- Success criterion (restated verbatim): "a security review returned as your final message, structured per the security-reviewer skill."
- Answered: whether the diff introduces a security flaw (one Informational note), and whether any changed assertion guards less than before (no, by planted faults on all 12).
- Out of scope: `memory_review` and the other scripts under test; the audit of the other test files, for which I relied on the fact-check; a hostile branch author (S1).
- Escalate: **`memory_review` can skip the session-exit scan** (`devcontainer-config/cc-isolated.sh:906`, already on main; Legibility-target: for-orchestrator-synthesis).
  - **Cause:** the line `mgit "$r" diff --cached HEAD --text --no-textconv --no-ext-diff -- | cat -v | head -c 200000` ends in 141 on a large memory change, and `set -e` then stops the launcher. After a session, `memory_review "$pid" exit` (line 1169) runs before `git_exit_scan` (line 1172).
  - **Tested:** I called the real `memory_review` and then a stub scan, with `mgit` and `memory_root` also stubbed. A small diff gave status 0 and the scan ran. A diff of about 2.7 MB gave status 141 and the scan did not run. The research doc lists this step as "Read from the code, not tested"; this confirms the ordering, though not in a live container.
  - **Why it matters:** the check of the checkout for planted git settings is lost without a message naming it; the only sign is exit status 141. A session needs no hostile intent to cause this, only a large memory change. I would rate it Medium.
  - **Next step:** give it its own prioritized fix. As an enforcement file it needs a `Live-verified:` trailer.
