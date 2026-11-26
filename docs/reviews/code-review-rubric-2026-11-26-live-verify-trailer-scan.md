Commit: 3570f9eb

# Code Review Rubric

**Scope:** feat/live-verify-trailer-scan, 7a8be113...3570f9eb (`scripts/live-verify-trailer-scan.sh`, its suite `test/scripts/live-verify-trailer-scan.bats`, one paragraph in `guides/devcontainer-setup.md`, one research doc; no hook, gate or lib changes) | **Reviewed:** 2026-11-26 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Fact-check runs: 1, 1

How the loop ran so far. The status line reads the rows below, all of which are closed; the loop itself is still open, and the final pass reviews the whole branch again.

- **Iteration 1 of 3** (loop pass, whole branch at b134acce). One code-fact-check run (opus, k=1): 52 claims, 38 Verified, 10 Mostly accurate, 4 Incorrect (two doc lines, one test-spec row, one test comment; none says the code behaves wrong, so the pass did not short-circuit), 0 Unverifiable. Security, performance and API-consistency critics (opus), in parallel: security 2 Medium, 2 Informational; performance 1 Low, 2 Informational; API consistency 3 Minor, 3 Informational. Fixes: da56d38e. The fix-drift check over b134acce..da56d38e reported no finding.
- **Iteration 2 of 3** (loop pass over the fix commits, b134acce..3570f9eb, with the earlier commits labelled as context). One code-fact-check run (k=1): 44 claims, 32 Verified, 6 Mostly accurate, 4 Incorrect (two on the reader's rule as a comment and the doc worded it, two on counts in commit messages, one of those already row A13), 2 Unverifiable; no behavioural red, no short-circuit. Security, performance and API-consistency critics on the same range: security 2 Medium, 1 Informational; performance 2 Informational; API consistency 2 Minor, 2 Informational. Fixes: 824fe633. The fix-drift check over 3570f9eb..824fe633 raised one "unverified claim" note (the doc's quotation of 3570f9eb's message), which the commit's own text confirms.

Stuck-loop signal, and the choice made. Iteration 2's second Medium (A15) is iteration 1's A1 come back: the same reader, the same failure (a spelling it does not know passes unseen), after a fix that claimed to close it. The deeper read: the reader decided by recognising ways of writing an assignment, so each fix added spellings and left others. The structural fix is in this unit's scope and was applied: the reader now lists what a line may say (the one pattern line, and `grep -E "$NAME"`) and refuses every other mention outside comments. The residue it names in the header is a name set through `eval`, a nameref or a sourced file.

Reports came back as the agents' final messages; the agents wrote no file in the repository. Every agent read the same shared block (rules, intent, the full diff, the commit messages) from one file. The critics' line numbers for the three new files were offsets into that block; the rows below give the files' own lines at the commit each iteration reviewed (b134acce for A1 to A12 and C1 to C10, 3570f9eb from A14 and C11 on). Endorsement claims the critics routed (security 2, performance 4) wait for the final pass's check; no Confirmed Good row is claimed from them. Tokens: iteration 1 about 578k (fact-check 198k, security 130k, performance 118k, API consistency 132k); iteration 2 about 518k (fact-check 173k, security 122k, performance 105k, API consistency 119k).

"Script" is `scripts/live-verify-trailer-scan.sh`, "suite" is `test/scripts/live-verify-trailer-scan.bats`, "doc" is `docs/working/research-2026-11-26-live-verify-trailer-scan.md`, "guide" is `guides/devcontainer-setup.md`, and "the hook" is `hooks/live-verify-gate.sh`.

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | | | | | | | |

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The pattern reader counted only lines starting `enforcement=` or `host_tools=` at column 0. A second assignment the hook would run (`enforcement+='…'`, an indented reassignment, `export enforcement=…`) was not counted, so the scan did not refuse, judged the range by the first line alone, exited 0 and moved the cursor past commits the wider pattern gates (script `:82-93`) | Detector, fail-open | Medium | Iteration 1: security 1 (executed) | for-author | — | ✅ Fixed in da56d38e | Exactly one line of the hook may assign each name, as `NAME='PATTERN'` at column 0, or the scan refuses; three new hook variants in the suite's refusal case. |
| A2 | The range was judged by the patterns at its own end. A commit narrowing a pattern needs no trailer (the hook does not gate itself), and after it an earlier untrailered commit to the dropped file was never listed, in that run or a later one (script `:79-80`, `:94-95`) | Detector | Medium | Iteration 1: security 2 (executed) | for-orchestrator-synthesis | — | ✅ Fixed in da56d38e | The cursor's patterns are read too; where they differ a file either end gates is judged and a fourth note prints. A pattern widened and narrowed again inside one range is still unseen, and the header says so. Whether the hook should gate itself is in the doc's "Seen, not acted on". |
| A3 | "`scripts/board.sh` and `scripts/d6.sh` source that lib from their own directory": `d6.sh` sources the image's copy at a fixed path (doc `:30`, `:91`) | Docs | Incorrect (high confidence, a doc line) | Iteration 1: fact-check claim 5 | for-author | — | ✅ Fixed in da56d38e | Only `board.sh` is named as the precedent. |
| A4 | The doc said the script differs from the hook for a name holding a newline, "which the hook's line-wise `grep` would gate". The hook reads names git has quoted, so it gates no such name; the real difference is that the script lists gated files whose names git quotes (non-ASCII, tab, quote), which the hook cannot match. The script header's list of over-reports lacked that case (doc `:93`; script `:35-43`) | Docs, header | Incorrect (high confidence, a doc line); Mostly accurate | Iteration 1: fact-check claims 12 (executed) and 34, and its escalation | for-author | — | ✅ Fixed in da56d38e | The doc states the difference the right way round and names it as the hook's second gap; the header lists it; the doc's reading guide for the watch says such a line is a real one. |
| A5 | The config case's comment said "each setting changes what a plain git prints here". `diff.renames true` is git's default and changed nothing, and all three asserted values followed from `diff.relative` alone; the doc's test table repeated the claim (suite `:189-191`; doc `:155`) | Tests, docs | Incorrect (high confidence, a test comment and a doc row) | Iteration 1: fact-check claims 47 (executed) and 21 | for-author | — | ✅ Fixed in da56d38e | The controls now show one setting at a time; `diff.renames` is no longer set, and the control shows git's default rename detection instead. |
| A6 | "bats' `run` sets a variable named `i` in its caller's scope": only when `run` is given a flag such as `--separate-stderr` (doc `:113`, `:219`) | Docs | Mostly accurate | Iteration 1: fact-check claim 18 (executed) | for-author | — | ✅ Fixed in da56d38e | Both places name the flag and the bats version. |
| A7 | "A failure prints the status, both output streams and the fixture's log": only the helpers `found`, `summary` and `refused` do (doc `:138`) | Docs | Mostly accurate | Iteration 1: fact-check claim 20 | for-author | — | ✅ Fixed in da56d38e | Reworded. |
| A8 | Rollback said "no … installed file changes": the script reaches the image at the next release, and the research doc is part of the change too (doc `:224`) | Docs | Mostly accurate | Iteration 1: fact-check claim 30 | for-author | — | ✅ Fixed in da56d38e | Rollback says when the image gains and loses the script. |
| A9 | "It is the check for the dev cycle's watch on that gap": the watch is not filed yet (guide `:269-270`; script `:4-6`) | Docs | Mostly accurate; Minor | Iteration 1: fact-check claim 33; API consistency 5 | for-author | — | ✅ Fixed in da56d38e | "Written as the check for a dev cycle watch", in the guide and the header. |
| A10 | "CURSOR is a commit (any name git resolves)": a name starting with `-` is refused as bad usage (script `:10-11`, `:62`) | Header | Mostly accurate; Minor | Iteration 1: fact-check claim 35; API consistency 5 | for-author | — | ✅ Fixed in da56d38e | The header adds "that does not start with -". |
| A11 | Three suite comments: `scan`'s "the fixture's first commit" is setup's commit, the repository's second; "no fixed order in git log" for same-second commits (the order depends on whether they share a second); "the script's first [git call] after it fixes the tip" (three other calls come first) (suite `:31`, `:36-37`, `:162`) | Test comments | Mostly accurate | Iteration 1: fact-check claims 45, 46, 49 | for-author | — | ✅ Fixed in da56d38e | Each reworded. |
| A12 | The doc's test table and commit f49da9a2's message said the three notes are checked exactly; the first case matched them by keyword (suite `:61`; doc `:142`) | Tests, docs, commit message | Mostly accurate | Iteration 1: fact-check claim 52b | for-author | — | ✅ Fixed in da56d38e | The suite now compares the three note lines, and the fourth, with their full text, so the doc's row is true. f49da9a2's message cannot be edited; what it said is true of the suite from da56d38e on. |
| A13 | da56d38e's commit message says "Size: 423 code lines against main"; the count at that commit is 422 | Commit message | Incorrect (a message only) | The author, after committing: the count was taken before a last rewrap of two header paragraphs | for-author | — | Accepted-immutable: commit da56d38e's message | `[auto: code-review]` the message cannot be edited without rewriting the branch, which the loop may not do; this row and the doc's review record give the right figure. |
| A14 | Iteration 1's fix joined the tip's and the cursor's patterns into one expression, each in its own group with an alternation bar between, and compiled only each half. A pattern holding a back-reference can fail to compile once joined, and at the place of use a pattern that does not compile reads as "no match": the scan exited 0 with `missing=0` and the fourth note while two gated, untrailered commits sat in the range. A joined back-reference can also compile and mean something else (script `:105-106`, `:113-114`, `:147-148`) | Detector, fail-open | Medium | Iteration 2: security 1 (executed; the critic rates an honest trigger unlikely) | for-author | — | ✅ Fixed in 824fe633 | The two ends' patterns are no longer joined: each is matched as it was compiled, so nothing is used that was not checked and no group is renumbered. |
| A15 | The reader still judged by less than the hook applies, with exit 0: it counted lines holding `NAME=` or `NAME+=`, so `printf -v NAME`, `read NAME` and `NAME[0]=` passed, and so did a `grep -E` given the pattern and an alternative beside it, widened where the hook uses the pattern. It also counted a comment or a string holding `NAME=` (a refusal, the safe direction), and its comment, its message ("has N lines that assign NAME", which could read "has 1 lines … needs exactly one") and the doc all called the count "lines that assign" (script `:89-102`; doc `:92`) | Detector, fail-open; comment, message, docs | Medium; Incorrect (high confidence, a comment and doc lines); Minor; Informational | Iteration 2: security 2 (executed) and 3; fact-check claims 4 and 28b (executed); API consistency 2. A1 returned: see "Stuck-loop signal" above | for-author | — | ✅ Fixed in 824fe633 | Outside comment lines each name may appear on one `NAME='PATTERN'` line at column 0 and elsewhere only as `grep -E "$NAME"`; any other mention refuses and names the line. Fourteen hook variants refuse in the suite, and one hook with the names in comments and in the allowed `grep` is read. The header names what is still unseen (`eval`, a nameref, a sourced file). |
| A16 | "Sources that lib … after dropping inherited `GIT_DIR`": in `board.sh` and in the script the lib is sourced before the `unset`; only the `git_harden` call follows it (doc `:30`, `:91`) | Docs | Mostly accurate | Iteration 2: fact-check claims 2, 3 | for-author | — | ✅ Fixed in 824fe633 | Both lines say which step comes after the `unset`. |
| A17 | "Controls, one setting at a time": the driver control ran with `diff.relative` and `log.showRoot=false` still set (suite `:216-222`; doc `:160`) | Tests, docs | Mostly accurate | Iteration 2: fact-check claims 11, 36 | for-author | — | ✅ Fixed in 824fe633 | Each control now runs with only its own setting changed; the three are set together only for the scan. |
| A18 | Rollback listed "this record" and left out the review rubric (doc `:241`) | Docs | Mostly accurate | Iteration 2: fact-check claim 19 | for-author | — | ✅ Fixed in 824fe633 | "Two records". |
| A19 | The header said a gated file whose name holds a non-ASCII byte cannot be matched by the hook; that holds under git's default `core.quotePath` only (script `:51-53`) | Header | Mostly accurate | Iteration 2: fact-check claim 26 (executed) | for-author | — | ✅ Fixed in 824fe633 | The header names the setting; the doc already did. |
| A20 | 3570f9eb's commit message says "three advisory rows are declined"; four were (C5, C6, C8, C9) | Commit message | Incorrect (high confidence, a message only) | Iteration 2: fact-check claim 41 | for-orchestrator-synthesis | — | Accepted-immutable: commit 3570f9eb's message | `[auto: code-review]` the message cannot be edited without rewriting the branch, which the loop may not do; this row and the doc's review record give the right count. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | "For the dev cycle" told the watch to run the checkout's copy and called `~/.claude/scripts` "the copy a loop cannot edit". The dev cycle's rule for its three scripts is the image copy through `d6.sh`, never `~/.claude/scripts` or a working-tree copy, and `d6.sh` runs no other script (doc `:206`, `:213`) | Iteration 1: API consistency 1 (Minor); security 4 (Informational) | Minor | for-orchestrator-synthesis | — | ✅ Fixed in da56d38e: the section names `/opt/claude-workflows/scripts/` as the root-owned copy, says the d6 rule names three scripts and does not bind a detector as written, and leaves the choice to the cycle when it files the watch |
| C2 | `missing=M` counts `missing` and `missing-merge` lines together, and nothing said so (script `:20`, `:137`) | Iteration 1: API consistency 4 | Minor | for-author | — | ✅ Fixed in da56d38e: the header and the doc's reading guide say it; a mutation that counts one kind fails the suite |
| C3 | "For the dev cycle" described only exit 2; before the next release a path that does not exist gives 127 from the shell (doc `:212`) | Iteration 1: API consistency 5 | Minor | for-author | — | ✅ Fixed in da56d38e: "any exit status but 0" means the watch was not checked |
| C4 | One status, 2, for bad usage and refusal follows `board.sh`; `build-loop.sh` and `d6.sh` split them (script `:52-62`) | Iteration 1: API consistency 2 | Informational | for-author | — | ✅ Fixed in da56d38e: the Exit paragraph names `board.sh` as the precedent, as the critic suggested; the status itself is kept |
| C5 | Refusals go to stderr with nothing on stdout; `build-loop.sh` and `d6.sh` print `refuse …` on stdout (script `:59-60`) | Iteration 1: API consistency 3 | Informational | for-orchestrator-synthesis | — | Won't-Fix: the critic asks for no change; an empty stdout on refusal is what lets the watch trust a `scanned` line, and the header and the doc both say where the reason goes (the override log is off this branch's paths, so the reason is here) |
| C6 | The suite's `refused` helper checks stderr; the helper of the same name in `build-loop-dispatch.bats` checks stdout (suite `:44-47`) | Iteration 1: API consistency 6 | Informational | for-author | — | Won't-Fix: the critic asks for no change; each helper is local to its suite and follows its script's refusal stream |
| C7 | A conflict resolved by taking one parent's file whole, undoing the other side's gated change, is not listed, though the hook would ask that merge for a trailer; documented, but pinned by no case (script `:104`, `:38-40`) | Iteration 1: security 3 (executed) | Informational | for-author | — | ✅ Fixed in da56d38e: a case pins the documented behaviour, with controls for the conflict and for the merge changing main's file |
| C8 | Memory grows with the range, about 10 to 12 kB a commit, since every body is held until git has exited: 26 MB for 2,075 commits, 52 MB for 4,980 (script `:103-105`, `:117`) | Iteration 1: performance 1 (measured) | Low | for-author | — | Won't-Fix: holding the output until the scan has succeeded is what keeps stdout empty on a refusal. Revisit if a first scan is ever pointed at a range of more than about 20,000 commits |
| C9 | bash compiles the two hook patterns again for every path, about 32 µs a path, the largest share of the 0.6 seconds for 2,075 commits (script `:127-128`) | Iteration 1: performance 2 (measured) | Informational | for-author | — | Won't-Fix: the critic recommends none; a `grep` pass would be a second way of applying the patterns. Revisit if a whole-history scan becomes routine |
| C10 | Two command-substitution forks per listed commit in `flush` (script `:115`) | Iteration 1: performance 3 (measured) | Informational | for-author | — | ✅ Fixed in da56d38e: `printf -v` and a local `IFS`, no fork |
| C11 | A refusal at the cursor (its commit has no hook the reader follows) repeats on every run, and the doc told the watch to keep the old cursor for every refusal; neither the message nor the doc said how to get out (script `:97-114`; doc `:228`) | Iteration 2: API consistency 1 | Minor | for-author | — | ✅ Fixed in 824fe633: the cursor's refusals end with a hint (start from a later commit whose hook the scan reads, and look at the commits between by hand); the header and the doc's reading guide say the same |
| C12 | The header's "What it reads" opened with the tip-only sentence and widened it a sentence later (script `:28-33`) | Iteration 2: API consistency 3 | Informational | for-author | — | ✅ Fixed in 824fe633: it opens with both ends |
| C13 | "It gives the same answer" of the image's copy holds only while both copies are the same version (doc `:229`) | Iteration 2: API consistency 4 | Informational | for-orchestrator-synthesis | — | ✅ Fixed in 824fe633: the clause says so |
| C14 | The joined expression about doubled the cost of matching a path, 39 to 58 µs against 83 to 118 µs, in a scan whose range spans a pattern change (script `:113-114`, `:147-148`) | Iteration 2: performance 1 (measured) | Informational | for-author | — | ✅ Fixed in 824fe633: there is no join; the cursor's pattern is tried only when it differs and the tip's did not match |
| C15 | Each end's hook was read and scanned once per name, four passes of a regex over about 220 lines, 30 to 50 ms a run more than before (script `:95-107`) | Iteration 2: performance 2 (measured) | Informational | for-author | — | ✅ Fixed in 824fe633: one read and one pass per end, for both names |
| C16 | The doc's failure-pattern skip line points to the ready marker for the one reusable shape; the marker did not exist when the pass ran (doc, section 5) | Iteration 2: fact-check claim 7 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the marker is the branch's last commit and names the shape (a reader of code that knows some spellings must list what it allows and refuse the rest). Reopen if the marker lands without it |

---

## ↩️ Considered Overrides

Rows lifted from `docs/reviews/override-log.md` that matched the current diff per the
Step 3.5 scan. Each row records how the current run treated the prior call.

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `feat/build-loop-u0b` / 2026-10-05 | `origin/HEAD` naming a branch a loop created locally is an untested candidate for `resolve_main` (security) | 🟢 Consider → Defer | "Unchanged by the move; resolve_main's candidate order is dev-cycle.sh's." | Inherited. The script takes its default branch from `resolve_main`; the security critic named a planted `origin/HEAD` once as out of scope (constraint S1) and filed nothing. |
| `feat/build-loop-u1b` / 2026-10-05 | An `origin/HEAD` symref pointing at a loop's branch makes a reader take that branch as the default (security) | 🟢 Consider → Defer | "Row 209's premise holds for every reader of resolve_main; a loop's shell can also plant any ref." | Inherited, as above. |
| `feat/build-loop-u0b` / 2026-10-05 | `resolve_main` returns 0 for the current-branch fallback, so a caller must check `main_by_name` (architecture) | 🟢 Consider → Defer | "Recorded for U3's --merge; the header states main_by_name's rule." | Honoured: the script refuses unless `main_by_name` holds, and a suite case and a mutation pin it. |

---

## ✅ Confirmed Good

No row is claimed. The critics' routed endorsement claims have no fact-check verdict yet (a loop pass skips that stage).

---

## ⚠️ Unverified Findings

| # | Finding | Source | Cited location | Why unverified |
|---|---|---|---|---|
| U1 | "About 578k tokens" in the doc's review record is recorded nowhere it could be checked against ("no token figure appears in the rubric") | Iteration 2: fact-check claim 15b (Unverifiable) | this rubric | The cited evidence does not hold: this file's paragraph on how the loop ran has carried "Tokens: iteration 1 about 578k (fact-check 198k, security 130k, performance 118k, API consistency 132k)" since 3570f9eb. The figure is the sum of the four agents' reported totals. |

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | script `:10-11` | fact-check 35, API consistency 5 | distinct defects: each fragment states the whole finding (the same one); one row, A10 |
| 2 | guide `:269-270` | fact-check 33, API consistency 5 | distinct defects: each fragment states the whole finding (the same one); one row, A9 |

| 3 | script `:89-102` (iteration 2) | fact-check 28b, security 2 and 3, API consistency 2, performance 2 | composed → A15: no fragment alone names the root, which is that the reader recognised spellings of an assignment instead of listing what a line may say; the row carries each fragment's source and the one fix. Performance 2 (the cost of the same loop) is a distinct defect, row C15 |
| 4 | script `:113-114`, `:147-148` (iteration 2) | security 1, performance 1 | distinct defects: one is whether the joined expression is right, the other what it costs; rows A14 and C14 |
| 5 | doc `:228` (iteration 2) | fact-check 4, API consistency 1 | distinct defects: two different statements in one bullet; rows A15 and C11 |

The doc's lines on which copy runs (`:206-213` in iteration 1) drew API consistency 1, security 4 and a Verified fact-check claim; no fragment there is red or amber, so the cluster does not qualify. The row is C1.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
