Commit: a6310a79

# Security Review — fix/spend-figures-one-meaning

**Scope:** `git diff main...HEAD`; all of `scripts/loop-spend.py`; the changed parts of dev-cycle steps 7, 8 and 9
**Date:** 2026-12-29
**Based on:** fc-summary.md (merged fact-check at a6310a79)

No HALT pattern matched.

### Trust Boundary Map

```
B1: [task ID in a cycle record]       → [\w+ in the search; ID regex in main()] → [script argv, dict lookup]
B2: [session logs of every project]   → [find_tree / read_metas / read_log]     → [token total or `?`]   (widened: was one folder)
B3: [script output, old record lines] → [step 7 / step 8 text]                  → [cycle record, Size line the owner reads]   (widened: records of other sessions)
```

```
S1: task ID       — request-time    — UNTRUSTED for exec/path; constrained by \w+ and the ID regex
S2: log files     — runtime-mutable — same-uid input; UNTRUSTED for completeness of the total; reaches no exec or write
S3: cycle records — runtime-mutable — agent-written; read as data, no command built from free text
S4: CLAUDE_CONFIG_DIR — deploy-time — trusted
```

The script is read-only and starts no process. What matters here is integrity: a low or missing figure that feeds the owner's go. The script gates nothing by itself, so H1 is not engaged.

### Findings

#### 1. A momentary read failure becomes a build's permanent `?`

**Severity:** Low
**Location:** `skills/dev-cycle/SKILL.md:886-899`
**Evidence:** "Each run of a build loop gets one `spent:` line" (886); "For each / ended run with no line, run `/opt/claude-workflows/scripts/loop-spend.py TASKID`" (894-895); line 1310: "leave out a build with a run, from 1 to its last, that reads `?` or has no line"
**Boundary:** B2, B3
**Move:** 3 (error path), 4 (check to use)
**Confidence:** Medium (the script result was executed; the "no retry" part is my reading of the text)
**Legibility-target:** agent running step 7

`read_metas()` refuses the whole folder when any sibling's `.meta.json` is half written. Other agents of the same session may still be writing there. My probe gave `? agent-zz.meta.json is not a JSON object`. The old script did the same, but the "one line per run" rule now makes that `?` final: a run that has a line is never looked at again, and step 8 drops the build for good. This fails safe (nothing reads low), so the cost is a lost figure.

**Recommendation:** One clause in step 7: when the script prints `?`, run it once more before writing the line. No code change needed.

#### 2. One deeply nested, unrelated metadata file makes every build print `?`

**Severity:** Informational
**Location:** `scripts/loop-spend.py:240` (`find_tree`)
**Evidence:** "except (OSError, ValueError, AttributeError):"
**Boundary:** B2
**Move:** 3 (error path)
**Confidence:** High on the mechanism (executed), low on it ever occurring
**Legibility-target:** maintainer of the script

`find_tree` now parses the `.meta.json` of every project. An unreadable, unrelated one is meant to be skipped, but `RecursionError` is not in the tuple. In my probe such a file in another project gave `? a log that cannot be read: RecursionError`; the old script printed the total. It fails closed. Only a damaged or planted file has this shape, and a planted one is out of scope (constraints S1).

**Recommendation:** Add `RecursionError` to the tuple if that line is edited anyway; not worth a fix round.

#### 3. A session folder that cannot be listed is passed over without a mark

**Severity:** Informational
**Location:** `scripts/loop-spend.py:233` (`find_tree`)
**Evidence:** `for path in projects.glob("*/*/subagents/agent-*"):`
**Boundary:** B2
**Move:** 11 (guardrail bypass)
**Confidence:** High on the mechanism (executed), low on it occurring: the logs are the user's own files
**Legibility-target:** maintainer of the script

With the second folder at mode 0, both the old and new scripts printed a plain `spent 1.00M`; the true total was 2.00M. `glob` hides the permission error. This is not a regression. It belongs to the class the fact-check already reports (a folder never opened, so a plain low total).

**Recommendation:** Cover it with the same wording as that class: the `?` and `+` guarantees hold for folders the script can open and link to the build.

**Fact-check items, severity from this domain:** unchanged. I reproduced two of them. The unreadable nested record alone in another folder prints a plain low total in both scripts. The empty log beside a finished one prints a plain total in the new script, where the old printed `?`. Both affect an advisory figure and expose no data or privilege.

### Bypass candidates for the `?`/`+` guard (all executed, old and new script)

| Input | New script |
|---|---|
| Second folder mode 0 | plain low total (finding 3) |
| Second folder's `.meta.json` or log unreadable | `?` |
| Nested agent's record malformed, alone in another folder | plain low total (fact-check) |
| Second folder's log empty, both finished | plain total (fact-check) |
| Second folder's log cut mid-line | `?` |
| Half-written record, unrelated folder | total unaffected |
| Half-written record, same folder | `?` (finding 1) |

## Untested bypass candidates

- A session folder deleted by log clean-up while the script runs: timing-dependent, not reproduced.

### Endorsement Claims

- **Claim:** `main()` rejects with exit 2 the IDs `../x`, `ro*t`, `[r]oot`, `a/b`, `-h x`, the empty string and `root` plus a newline.
  **Location:** `scripts/loop-spend.py:316`
  **Evidence:** executed
  **Verified:** each passed as one argv element to both scripts; all printed the usage line.
  **Not verified:** how a session quotes TASKID when it types the step 7 command.
  **route: code-fact-check**
- **Claim:** When a log or `.meta.json` cannot be opened, the printed reason holds the file's base name and not its directory path.
  **Location:** `scripts/loop-spend.py:325-326`
  **Evidence:** executed
  **Verified:** mode-0 cases printed `? agent-root.jsonl: Permission denied` and `? agent-root.meta.json: Permission denied`.
  **Not verified:** an OSError raised inside `read_compactions()`.
  **route: code-fact-check**

### Primitive sweep

Primitive: file open or listing by constructed path (no exec, eval, network, write or unsafe deserialization in the script; JSON only)

| Call site (`scripts/loop-spend.py`) | Source | Guard | Disposition |
|---|---|---|---|
| `:124` `read_log` | S2 | name built from the matched ID and a globbed folder | cleared, read-only |
| `:163`, `:165` `read_compactions` | S2 | fixed file name | cleared |
| `:207`, `:209`, `:223` `read_metas` | S2 | fixed pattern, unknown files refused | finding 1 |
| `:233`, `:239` `find_tree` | S2, S4 | fixed pattern; the ID no longer enters a glob | findings 2, 3 |

The step 7 pipeline (`rg`, `awk`, `tail`) is a static command with no value spliced in: cleared.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Momentary failure becomes a permanent `?` | Low | B2, B3 | `skills/dev-cycle/SKILL.md:886-899` | Medium |
| 2 | Unrelated nested metadata stops every count | Informational | B2 | `scripts/loop-spend.py:240` | High |
| 3 | Unlistable folder passed over unmarked | Informational | B2 | `scripts/loop-spend.py:233` | High |

### Overall Assessment

I found nothing that blocks the merge from the security side. The change widens what the script reads (every project's agent metadata) but not what it can do, and its errors print no directory path in the cases run. The remaining weakness is integrity: some layouts still print a plain low figure. The most important step is to settle the fact-check's escalated question, code or wording, for folders the script never opens; finding 3 can share that answer. No findings above Low within the code paths read; endorsement claims pending execution verification.

### Goal-Alignment Note

- **Success criterion:** "a critique structured per the security-reviewer skill, each finding with severity, location, verbatim evidence, confidence and a Legibility-target tag."
- **Answered:** yes. Probes used made-up logs only; I did not re-run over real logs, which the fact-check covered.
- **Out of scope:** planted files by a hostile same-uid loop (constraints S1); the cost of the wider scan (performance critic).
- **Escalate:** nothing new; the fact-check's open question on unlinked folders stands.

No probe process is left running, and no repo file was edited. The probe is /tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-spend-figures-one-meaning/sec/probe.py.
