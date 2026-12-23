# Research: three places where a fault could enter and no test would fail

**All three gaps are closed by changes to tests only, and no new assertion fails on the present code.** Each was run against a copy with its fault planted: it fails there, and the test as it was before passes there. The one exception is the last egress check, which keeps something the replaced case already caught.

- **Goal**: Make a test fail when a deadline check inside a loop of `cc-first-open.sh` is removed, when a comment line in an egress profile loses its `#`, and when the digest's scrub stops part way through a long line.
- **Problem framing**: three existing tests look at a result that stays the same when the fault is present. Considered and discarded: "the scripts need a second safeguard"; each script is right today, and the brief rules script changes out.
- **Project state**: this branch delivers the three test changes · standalone, from three roadmap Ideas · not blocked (cite: docs/working/briefs/2026-12-23-three-test-gaps.md)
- **Task status**: complete

## What exists

- `fo_due` in `devcontainer-config/cc-first-open.sh` is true once the check has failed or its reads are past the deadline. It is called at the top of three loops: over the walk's matched files and over the scripts they name (both in `fo_scan`), and over one settings file's records (`fo_jq`). A last call after the loops sets the same error message. [observed]
- `test/cc-first-open.bats` has a held clock (`hold_clock`, `slow`) and two deadline tests. Both check that message and that settings stay off, which is the same whichever check stops the reads. [observed]
- `init-firewall.sh --print-domains` prints what the profiles compose to: every line of `base.txt` and the granted profiles that is neither blank nor a comment, sorted, without duplicates. `CC_EGRESS_DIR` points it at another directory. [observed]
- `test/cc-isolated-functions.bats` pinned the exact names of `android.txt` only. `test/init-firewall-rules.bats` pins those of `claude-config.txt`, and checks some of `scholar.txt`'s names and that `scholar.google.com` is not among them. The brief's "the other profiles have no such test" is therefore not quite right; `base` and the other six had no exact list. [observed]
- The scrub test in `test/scripts/dev-cycle.bats` has two long-line runs: one 80 KB line beside a line of 1000 nested sequences (now 2040), and 1200 lines of 1300 nested sequences. The second checked only the exit status. [observed]

## Invariants

- No file outside `test/` and `docs/` changes. [observed]
- The deadline tests use no real sleep for the new assertions. [observed]
- The scrub test's limits (12 s of CPU for a process, 300 s for a hang) stay as they are. [observed]

## Prior art

The `android.txt` case, which pinned a list of names, and the held clock. Both are reused.

## Gotchas

- Failure-pattern grep: no matches found
  (keywords `cc-first-open|FO_TIMEOUT|deadline|comment-line|scrub`. A wider grep on `egress|allowlist|vacuous` finds the general class, `cause:vacuous-assertion`, an assertion that cannot fail, but no entry for a lost `#` or for these tests. FP-139 and FP-140 are about the egress lists being too wide in other ways, and FP-142 about who can write a profile.)
- A test that greps for the timeout message passes with any one loop check gone, because the check after the loops prints the same message.
- The composer drops duplicates and always includes `base`. Composing `base` plus a profile therefore hides a stray name that `base` already grants, so the new test composes each profile alone.

## What changed

1. **Deadline checks.** `slow` now counts its calls, and `stopped` asserts exactly one. Each loop has a second item to read, so a loop that goes on past the deadline makes a second call.
2. **Egress profiles.** One case replaces the `android.txt` case. It walks `egress/*.txt`, composes each profile alone with the real composer, and compares the result with a list of names in the test. A profile with no list fails. A last check grants `android` for real and expects `base` and `android` and nothing else, as the replaced case did.
3. **Scrub.** Both long-line runs now assert that the two bytes of U+009B, the sequence the nests are built from, are not in the output. The 1200-line run also asserts that all 1200 lines are printed as exactly `> if .`, so output that lost the lines cannot pass. The single nested line went from 1000 to 2040 sequences, close to the most that fit before the scrub cuts a line at 4096 bytes, so a scrub that stops at any smaller count is seen.

Choices with fewer than three viable options: counting calls was the way the earlier research doc proposed for item 1, and nothing else visible in the output tells the loops apart. For item 3, the exact-line count is stricter than the brief's assertion and was added because an absence check alone passes on empty output.

## Design decision: how to cover every profile

**Decided: pin each profile's names in the test (option 5).** Of the options left after pruning, it is the only one that catches every widening edit to a profile, and it costs an edit to the test each time a name is added on purpose.

### Candidates

1. Do nothing: keep the `android.txt` case only.
2. A shape rule: every composed line must parse as an entry (`--print-entries`).
3. The shape rule, plus a ban on comment lines whose whole text is a name, with two exceptions that must stay comments: `#scholar.google.com` and the `.frame.claudeusercontent.com` line in `base.txt`.
4. Pin the number of names in each profile.
5. Pin the names of each profile, in one case that loops over the directory.
6. Pin a hash of each profile's composed names.
7. One case per profile, copied from the `android.txt` case.
8. Compare each profile with its version on the default branch.
9. A marker in each profile, such as `# names: 7`, that the test reads.
10. Ideal if effort were free: a structured profile format in which comments and names cannot be confused.

Health check: 4, 5, 6 and 7 all pin something. 2, 3, 8, 9 and 10 do not.

Prior pruning grep: no matches found for [egress, allowlist, profile] on how to test a profile's contents.

### Constraints

- Hard, brief criterion 2: a comment line that becomes a name fails the test. `success:` the sweep in the next section finds no such line that passes.
- Hard, brief criterion 2: a profile with no coverage fails. `success:` adding `egress/new.txt` fails the case.
- Hard, brief scope: no edit to a profile or script. `success:` `git diff --stat` lists only `test/` and `docs/`.
- Hard, repo H3 (tests need no network, Docker or host). `success:` `scripts/hermeticity-lint --root .` passes.
- Soft, repo S3 (one source of truth) and S8 (small units).

### Match

| # | Lost `#` caught | New profile caught | Tests only | No second copy | Result |
|---|---|---|---|---|---|
| 1 | ✗ | ✗ | ✓ | ✓ | pruned |
| 2 | ✗ misses `#scholar.google.com` | ✓ | ✓ | ✓ | pruned |
| 3 | ✓ with the exceptions | ✓ | ✓ | ~ a copy of the name grammar and two exceptions | survives |
| 4 | ✓ | ✓ | ✓ | ~ a number per profile | survives |
| 5 | ✓ | ✓ | ✓ | ✗ 49 names | survives |
| 6 | ✓ | ✓ | ✓ | ✗ | pruned: as 5, but a failure does not say which name |
| 7 | ✓ | ✗ | ✓ | ✗ | pruned |
| 8 | ✗ once merged | ✗ | ✓ | ✓ | pruned: also needs git history |
| 9, 10 | ✓ | ✓ | ✗ | ✓ | pruned: edits the profiles |

### Decision

| Option | Upkeep | What it misses |
|---|---|---|
| 3 | none when a name is added | a name added by mistake that was never a comment; it also stops authors from commenting a name out, the usual way to switch one off |
| 4 | an edit for every name added or removed | one name swapped for another; a failure shows a count, not the name |
| 5 | as 4, and also when a name or its port is replaced | nothing that changes the names a profile grants |

Option 5 beats 4 for a little more upkeep: it sees a swapped name, and its failure names the line. It beats 3 because these lists are the sandbox's network boundary, so a second, deliberate edit when one widens is a benefit, and because the repo already chose this form for `android.txt`. It is falsified if edits to the lists become a routine that nobody reads: several profile changes in which the test was edited to match a mistake.

**What the pick does not catch**: a lost `#` that leaves a blank line, and one that leaves an exact second copy of a name the same profile already lists. In both the allowlist is unchanged. It also cannot tell a wrong name from a right one when the profile and the list are changed together.

## Evidence: each fault planted in a copy

"Before" is the test file at 9a8113e2 and "now" is this branch's, both run on the same copy. [observed] for every row.

| Fault | Before | Now |
|---|---|---|
| none | all pass | all pass |
| the check in the records loop removed | passes | fails: `one file's records: 2 slow reads, expected 1` |
| the check in the matched-files loop removed | passes | fails: `the matched files: 2 slow reads, expected 1` |
| the check in the named-scripts loop removed | passes | fails: `the named scripts: 2 slow reads, expected 1` |
| the scrub stops after 1201 deletions in a line | passes | fails: `U+009B left in the output` |
| the scrub stops after 2000 deletions in a line | passes | fails: `U+009B left in the output` |
| the scrub stops after 1201 deletions, on lines under 3000 bytes only, so only the 1200-line run is hit | passes | fails: `U+009B left in the output` |
| the scrub drops every second line it cleans | passes | fails: `600 of 1200 lines came out clean` |
| any grant gives every profile | fails | fails: the last check lists the extra names |
| `#scholar.google.com` loses its `#` | passes | fails: `< scholar.google.com` |
| a new `egress/new.txt` | passes | fails: `egress/new.txt has no list in this test` |

**The sweep.** Every comment line of every profile, 363 in all, was changed one at a time and the new case run on each.

| Edit to the line | Lines with text (332) | Bare `#` lines (31) |
|---|---|---|
| only the `#` removed | all 332 fail | pass: the line is blank |
| the `#` and the blanks after it removed | 331 fail, 1 passes | pass: the line is blank |

The sweep ran before the case got its last check, which can only add failures. The one that passes is a comment line in `base.txt` holding only `.frame.claudeusercontent.com`, which `base.txt` lists anyway.

## Time

Seconds, on a machine other sessions were also using. The changed cases were run three times each, old and new in turn; the whole files once each.

| File | Changed cases before | Now | Whole file before | Whole file now |
|---|---|---|---|---|
| `test/cc-first-open.bats` | 1.7 to 2.1 | 1.7 to 2.1 | 55 | 29 |
| `test/cc-isolated-functions.bats` | 1.6 to 1.8 | 1.6 to 1.9 | 156 | 240 |
| `test/scripts/dev-cycle.bats` | 9.5 to 9.8 | 9.6 to 10.0 | 61 | 64 |

The changed cases take the same time as before. The whole-file times follow the machine's load: earlier runs of nearly the same new files took 24, 44 to 117, and 137 seconds, in the table's order.

## Test runs

`scripts/run-tests.sh` on the three files: 27, 224 and 116 tests, all pass, as before the change (one case was replaced, none added). `scripts/hermeticity-lint --root .` passes. `scripts/confine-tests.sh --probe` exits 3 with the first line `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.`, so the tests were not also run confined; the brief says to rely on the two checks above then.

## Failure-pattern entry

Failure-pattern skip: the self-merge floor refuses an edit to docs/failure-patterns.md, and the class (an assertion that cannot fail) already has many entries.

## For the dev cycle

1. **The three roadmap Ideas this brief came from can close.**
2. **A deliberate change to an egress profile now needs the same change in the test case "every egress profile grants exactly the names listed here, and no comment text".** Its failure prints the difference.

## Files read

Last verified: 2026-12-23
docs/working/briefs/2026-12-23-three-test-gaps.md
docs/working/research-2026-12-22-scrub-test-load-flake.md
docs/working/research-2026-12-23-clock-step-tests.md
docs/failure-patterns.md
docs/decisions/
devcontainer-config/cc-first-open.sh
devcontainer-config/init-firewall.sh
devcontainer-config/egress/
scripts/lib/dev-cycle-read.sh
test/cc-first-open.bats
test/cc-isolated-functions.bats
test/scripts/dev-cycle.bats
