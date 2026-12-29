Commit: cb15b987

# Security Review

**Scope:** `git diff main...HEAD` on test/no-early-exit-pipes (`test/cc-isolated-functions.bats` and the research doc; the earlier reports under docs/reviews were not reviewed)
**Date:** 2026-12-29
**Based on:** the fact-check summary in shared4.md (three runs), plus my own probes in scratch copies. I grepped the earlier pass's security report and rubric only after I had my findings.

**Verdict:** no finding against the branch above Informational, and no changed assertion guards less than it did. I see no security reason to hold the merge.

## Trust Boundary Map

```
B1: [launcher trust lists: enforcement_files, host_tool_files, compute_manifest] → [bats searches: grep -q / -qx on a here-string] → [test verdict on a change to those lists]
B2: [Dockerfile COPY lines, install.sh PAYLOAD line] → [grep/awk extraction, then grep -qx] → [test verdict: hashed / disjoint / not in the image]
```

```
S1: output of the launcher's list and manifest functions — code-constant plus the test's temp config dir — trusted for exec (never executed); it is the thing being checked, so UNTRUSTED as a verdict
S2: Dockerfile and install.sh text in the repo — changes with a commit — used as a grep pattern only; no exec, eval or path sink
S3: temp-file space on the test host — environment — matters only to whether a large here-string can be set up
```

The diff adds, moves and removes no boundary. It changes how text reaches `grep`, not what is searched or for what. Every value stays a quoted argument or a quoted here-string, and no shell re-parses it. No file under `devcontainer-config/`, `scripts/` or `hooks/` changes, so H1 is unaffected.

## Findings

#### 1. A large here-string that cannot be written reads as "absent" in the two must-be-absent checks

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:1075`, `:1084`
**Boundary:** B1, B2
**Move:** #3 (error path)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
    if grep -qx "$item" <<< "$enf"; then echo "in both lists: $item"; return 1; fi
    if grep -qx "${copied%/}" <<< "$host"; then echo "the image COPYs host tool $copied"; return 1; fi
```

- **Mechanism:** if bash cannot create the here-string's temp file, the command fails and `if` takes that as "no match", so the check passes. I forced this with `ulimit -f 0` and 200 KB of text. Bash printed `cannot create temp file for here-document: File too large` and took the no-match branch.
- **Why it is not reachable today:** bash 5.2.15 backed here-strings of up to 60,000 bytes with a pipe, and used a temp file at 70,000. `host_tool_files` prints 70 bytes. `enforcement_files` printed 97 bytes with no config dir present. A small here-string still matched under the same limit.
- **Compared with before:** the old form passed wrongly on long text with no fault needed, so the new form is stronger.
- **Same as the rubric's row C1.**

**Recommendation:** no change. Look again only if either list nears 64 KB.

#### 2. The "no host tool in the image" check does not see `ADD` or a second `COPY` source (already on main)

**Severity:** Informational
**Location:** `test/cc-isolated-functions.bats:1083-1085`
**Boundary:** B2
**Move:** #11 (guardrail bypasses)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:**
```
  done < <(grep -E '^COPY ' "$CONFIG_SRC/Dockerfile" | awk '{print $2}')
```

- **Mechanism:** the loop reads only the first source of lines that start with `COPY`.
- **Tested on both main's test file and the branch's, with the same results:**

| Line added to a scratch Dockerfile | main | branch |
|---|---|---|
| `COPY init-firewall.sh cc-push.sh /usr/local/bin/` | passes (missed) | passes (missed) |
| `ADD cc-push.sh /usr/local/bin/` | passes (missed) | passes (missed) |
| `COPY --chmod=755 cc-push.sh /usr/local/bin/` | fails (caught) | fails (caught) |
| `COPY ./cc-push.sh /usr/local/bin/` | fails (caught) | fails (caught) |

- **Why Informational:** this is a gap in a regression test, not a live violation. All five `COPY` lines in the current Dockerfile have one source, and it has no `ADD` line. The branch neither causes nor widens the gap.

**Recommendation:** not in this branch. If someone next edits this test, have it reject `ADD` and multi-source `COPY` lines.

## Does any changed assertion guard less than it did?

No. I compared the two forms directly, then planted faults in scratch copies.

**Equivalence:** 420 combinations of text and pattern gave the same status in the old and new forms, including empty text, blank lines, trailing newlines and a backslash. This covers both the single-list search and the joined `"$enf"$'\n'"$host"` search.

**Planted faults on the branch's file (all six affected tests pass unmodified):**

| Fault | Result |
|---|---|
| `cc-sni-proxy.py` dropped from `enforcement_files` | manifest test and PAYLOAD test fail ("PAYLOAD item not hashed: cc-sni-proxy.py") |
| `cc-push.sh` in both lists | PAYLOAD test fails ("in both lists: cc-push.sh") |
| image COPYs `cc-push.sh` | PAYLOAD test fails ("the image COPYs host tool cc-push.sh") |
| `claude-home` walk removed | all three claude-home tests fail |
| symlinks left out of the walk | the symlink test fails |
| trailing comment on the `Next:` line | the fresh-bless test fails |

I did not plant a separate fault for the `devcontainer.json`, `cc-isolated.sh`, `link-claude-home.sh` or `egress/base.txt` searches. They have the same form as the `cc-sni-proxy.py` one.

## Endorsement Claims

- **Claim:** the changed searches return the same status as the old ones on short text.
  **Location:** `test/cc-isolated-functions.bats:161-165, 1075, 1081, 1084, 1317, 1331, 1339, 1485`
  **Evidence:** executed
  **Verified:** the 420-case comparison above.
  **Not verified:** the text `-n`, which `echo` would swallow. I did not test it.
  **route: code-fact-check**
- **Claim:** the "in both lists" and "image COPYs host tool" checks fail when a single-source `COPY` or a list entry breaks the rule.
  **Location:** `test/cc-isolated-functions.bats:1074-1085`
  **Evidence:** executed
  **Verified:** the planted faults above.
  **Not verified:** `ADD` and multi-source `COPY` were tested and are missed (Finding 2).
  **route: code-fact-check**
- **Claim:** the whole test file passes at cb15b987.
  **Location:** `test/cc-isolated-functions.bats`
  **Evidence:** executed
  **Verified:** one full run with plain `bats`, exit 0, 224 of 224 ok.
  **Not verified:** a run under `scripts/confine-tests.sh`. I did not try one; the research doc says no confinement primitive is available here.
  **route: code-fact-check**

## Untested bypass candidates

None left untested for the changed checks. The candidates I tried were: a failed here-string, `ADD`, multi-source `COPY`, `COPY` with a flag, and `COPY` with a `./` prefix.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The changed lines add no exec, eval, fetch or path construction.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | A large here-string that cannot be written reads as "absent" | Informational | B1, B2 | `test/cc-isolated-functions.bats:1075`, `:1084` | High |
| 2 | `ADD` and a second `COPY` source are not checked (already on main) | Informational | B2 | `test/cc-isolated-functions.bats:1083-1085` | High |

## Overall Assessment

The change strengthens the tests that guard the launcher's trust lists: it removes a way for two must-be-absent checks to pass wrongly on long text. The planted faults show that the affected tests still fail when they should. Neither finding needs work on this branch. This rests on executed checks, with the unverified steps named above. The most important item is outside the diff: the `memory_review` fault below.

## Goal-Alignment Note
- Success criterion (restated verbatim): a security review returned as your final message, structured per the security-reviewer skill.
- Answered: the security review of the branch diff at cb15b987, and whether any changed assertion guards less (none does).
- Out of scope: fixing the scripts under test; the audit of the other test files, for which I relied on the fact-check; a hostile branch author (S1).
- Escalate: **`memory_review` can skip the session-exit scan** (`devcontainer-config/cc-isolated.sh:906`, same line on main; Legibility-target: for-orchestrator-synthesis).
  - **Cause:** `mgit "$r" diff --cached HEAD --text --no-textconv --no-ext-diff -- | cat -v | head -c 200000` can end in 141 on a large memory change, and `set -e` then stops the launcher. After a session, `memory_review "$pid" exit` (line 1169) runs before `git_exit_scan` (line 1172).
  - **Why it matters:** the session writes that memory, so a session turned by outside text could plant git settings and also stop the check that looks for them. I would rate it Medium at least, as its own unit of work. It is an enforcement file, so the fix needs a `Live-verified:` trailer.
  - **Basis:** I read the order in the code and did not run it. The fact-check summary lists the 141 and the skipped scan as verified.

**State left behind:** I wrote nothing in the repository. The worktree already had one modified and three untracked fact-check reports in docs/reviews when I started. I began a second full test run that I did not need and stopped it by its task id; a process check afterwards showed none left.
