Commit: 862d8779

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-three-test-gaps
**Scope:** `git diff main...HEAD` without docs/reviews/, plus the messages of the branch's three commits
**Checked:** 2026-12-23
**Total claims checked:** 39 (36 numbers; 6, 15 and 26 are split in two)
**Summary:** 32 verified, 3 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

**Execution provenance (applies to every `executed` claim).** Faults were planted in copies under `$S` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-three-test-gaps/r2/`; the worktree was not changed. All runs were 2026-12-23, 19:53 to 19:58 UTC.

| Log | Command | Working directory | Exit code |
|---|---|---|---|
| `$S/probe.out` | `bash probe.sh`, which runs `timeout 400 bats -f REGEX test/FILE` with new and 9a8113e2 test files on the same copy | `$S/<copy>` | not captured (bats was piped through a filter); results are its `ok` / `not ok` lines |
| `$S/extra.out` | two more planted faults, same method | `$S/x` | not captured, as above |
| `$S/sweep.out` | 11 sampled comment-line edits, same method | `$S/sw` | not captured, as above |
| `$S/static.out` | `bats --count`, `scripts/hermeticity-lint --root .`, `scripts/confine-tests.sh --probe`, all-lines sweep simulation | worktree | lint 0, probe 3 |
| `$S/scrub.out` | `scrub` run directly on built lines | worktree | not captured |
| `$S/size.out` | pr-prep step 1a's size count, two-dot and three-dot | worktree | not captured |

Note on `probe.out`: its last four `sw` runs planted nothing, because of a variable clash in my script. Ignore them; `sweep.out` replaces them.

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern closely. Claim 5 is a wrong count, not a fabrication, so there is nothing to append.

---

## Claim 1: "the slow stand-in now counts its calls, and each loop must stop after one … one case pins the names of every profile … and fails on a profile it has no list for … all 1200 lines must come out clean"

**Location:** commit f08ccf43 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three described test changes being present and effective; does not establish that no other fault in these scripts escapes.
**Legibility-target:** for-orchestrator-synthesis

`stopped() { [ "$SLOW_READS" -eq 1 ] || …` (`test/cc-first-open.bats:59`) does the counting. Planted faults fail each part (Claims 23 and 36).

**Evidence:** `test/cc-first-open.bats:57-59`, `$S/probe.out`, `$S/extra.out`

---

## Claim 2: "Each was seen to fail on a copy with its fault planted, where the old test passed."

**Location:** commit f08ccf43 (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three gaps the message lists, reproduced with HEAD's tests; does not establish what the author ran, or the base-plus-android check added in the next commit.
**Legibility-target:** for-orchestrator-synthesis

For each fault, the new case printed `not ok` and the 9a8113e2 case printed `ok` (paraphrased — no quote available because the result spans many runs in the log).

**Evidence:** `$S/probe.out`

---

## Claim 3: "The egress case again checks what base plus android composes to, which the replaced case did"

**Location:** commit 8c42039d (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the composed set for base plus android; does not establish an exit-status check on that last call, which the old case had (`[ "$status" -eq 0 ]`).
**Legibility-target:** for-orchestrator-synthesis

The last line is `diff <(firewall | LC_ALL=C sort) <(LC_ALL=C sort -u "$TEST_TMPDIR"/alone/{base,android}.names)` (`test/cc-isolated-functions.bats:757`). With every profile granted, both versions fail. The status residue has little effect: a composer that prints the right output but exits 3 still fails the new case earlier, at the `got=` pipeline (`failed with status 3`).

**Evidence:** `test/cc-isolated-functions.bats:757`, `$S/probe.out` (e3, e4), `$S/extra.out`

---

## Claim 4: "the single nested line goes from 1000 to 2040 sequences, so a scrub that stops at any smaller count is seen"

**Location:** commit 8c42039d (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers per-line stop counts below 2040, tested at 1201, 2000 and 2039; does not cover a stop at 2040 to 2043, the few counts that could still matter on a line that fits.
**Legibility-target:** for-orchestrator-synthesis

A scrub stopped after 2039 deletions fails with `U+009B left in the output`. The old test passes on the same copy.

**Evidence:** `test/scripts/dev-cycle.bats:177-180`, `$S/probe.out` (s1201, s2000, s2039)

---

## Claim 5: "Size: 366 code lines against main"

**Location:** commit 8c42039d (message)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the figure as the size of this branch's change; does not suggest the size gate was breached, since both figures are under 400.
**Legibility-target:** for-author

The repo's rule counts with three dots: `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' …` (`workflows/pr-prep.md`, step 1a). That gives **82** (56 added, 26 removed, all in the three test files). A two-dot `git diff main HEAD` gives exactly 366. It also counts main's later edits to `scripts/health-check.sh`, `test/install-host.bats` and `test/scripts/health-check.bats`, which are not in this branch.

**Evidence:** `workflows/pr-prep.md:86-91`, `$S/size.out`

---

## Claim 6a: "the override log is on the self-merge floor"

**Location:** commit 8c42039d (message)
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the floor rule for `docs/reviews/override-log.md`; does not establish that this branch passes the floor.
**Legibility-target:** for-orchestrator-synthesis

`elif [[ "$lp" == docs/reviews/* ]] && ! ownfile "$lp" "$2" "$3"; then FLOOR_WHY=review` (`scripts/lib/dev-cycle-read.sh:1098`; excerpt ends inside `floor()`, which continues to :1108 — read). The log's name does not carry the brief's stem.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1091-1108`

---

## Claim 6b: "Review pass 1 (rubric A1-A7, C1, C2, C4) … C3 (hidden profile files) declined in the rubric"

**Location:** commit 8c42039d (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only that the rubric was not opened; does not establish anything about its rows.
**Legibility-target:** for-orchestrator-synthesis

The brief bars opening the earlier pass's reports (paraphrased — no quote available because the source was deliberately not read). To verify, compare the row IDs with the branch's rubric file.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-three-test-gaps.md` (exists, not opened)

---

## Claim 7: "correct two counts the fix-drift check found in the research doc"

**Location:** commit 862d8779 (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that two number statements changed and that the profile count is now right; does not establish the timing figures (Claim 25).
**Legibility-target:** for-orchestrator-synthesis

The diff changes "base and the other seven had none" to "`base` and the other six had no exact list", and rewrites the timing sentence. Nothing else changes.

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:15`, `:134`

---

## Claim 8: "All three gaps are closed by changes to tests only, and no new assertion fails on the present code."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed cases on an unmodified copy and the list of changed files; does not establish that the whole test files pass (Claim 26b).
**Legibility-target:** for-orchestrator-synthesis

All four changed cases print `ok` with no fault planted. The three-dot diff touches only `test/` and `docs/`.

**Evidence:** `$S/probe.out` (copy `none`), `$S/size.out`

---

## Claim 9: "Each new assertion was run against a copy with its fault planted: it fails there, and the test as it was before passes there."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:3`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the sentence against the doc's own evidence table and my reruns; does not establish which unrecorded runs the author made.
**Legibility-target:** for-author

There are two exceptions to "each":
- The last egress check (base plus android). The doc's own row reads `any grant gives every profile | fails | fails`, so the old test did not pass there. I reproduced that.
- The exact-count assertion `[ "$n" -eq 1200 ]`. No table row shows it failing. It does work: a scrub that drops those lines gives `0 of 1200 lines came out clean`, and the old test passes.

A precise version would say the old test passes on every fault except the all-profiles grant, which it also caught, and would add a row for the count.

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:100-113`, `$S/probe.out` (e3), `$S/extra.out`

---

## Claim 10: "`fo_due` … is true once the check has failed or its reads are past the deadline. It is called at the top of three loops … A last call after the loops sets the same error message."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:12`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers `fo_due` and its four call sites; does not cover the separate `timeout` limits on the walks.
**Legibility-target:** for-orchestrator-synthesis

- `:160` `! fo_due || break; case "$k" in` (records loop, `fo_jq`)
- `:277` `! fo_due || break` (matched files, `fo_scan`)
- `:312` `for p in "${FO_NAMED[@]}"; do ! fo_due || break; …` (named scripts, `fo_scan`)
- `:317` `fo_due || true` (after the loops)

The function sets FO_ERR when past FO_END, then returns `[ -n "$FO_ERR" ]` (`:215`). In the matched-files loop only the path trim `p="${p#./}"` comes first.

**Evidence:** `devcontainer-config/cc-first-open.sh:160`, `:215`, `:277`, `:312`, `:317`

---

## Claim 11: "`test/cc-first-open.bats` has a held clock … and two deadline tests. Both check that message …" and "`--print-domains` prints … every line … neither blank nor a comment, sorted, without duplicates. `CC_EGRESS_DIR` points it at another directory."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:13-14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two tests and `compose_domains`; does not establish that the printed lines are valid entries, which only `--print-entries` checks.
**Legibility-target:** for-orchestrator-synthesis

`grep -hvE '^[[:space:]]*(#|$)' "${files[@]}" | sort -u` ends `compose_domains`, and `EGRESS_DIR="${CC_EGRESS_DIR:-$EGRESS_DIR_DEFAULT}"` sets the directory (both in `devcontainer-config/init-firewall.sh`).

**Evidence:** `devcontainer-config/init-firewall.sh:46-90`, `test/cc-first-open.bats:216-250`

---

## Claim 12: "`cc-isolated-functions.bats` pinned the exact names of `android.txt` only. `init-firewall-rules.bats` pins those of `claude-config.txt`, and checks some of `scholar.txt`'s names and that `scholar.google.com` is not among them … `base` and the other six had no exact list."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:15`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers exact-list pins before this branch; does not mean the six were untested, since `init-firewall-rules.bats` also checks the llm port scope.
**Legibility-target:** for-orchestrator-synthesis

- claude-config: `[ "$added" = "$(printf '%s\t443\n' docs.anthropic.com docs.claude.com json.schemastore.org www.schemastore.org)" ]`
- scholar: `run ! grep -qE 'scholar\.google\.com' <<<"$admitted"`

There are ten profiles. Setting aside android, claude-config and scholar leaves base plus six: dotnet, lean, llm, python, rust and vscode. Scholar has no exact list either, as the sentence implies.

**Evidence:** `test/init-firewall-rules.bats:393-444`

---

## Claim 13: "two long-line runs: one 80 KB line beside a line of 1000 nested sequences (now 2040), and 1200 lines of 1300 nested sequences. The second checked only the exit status."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:16`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixture sizes and the old assertions; does not cover the smaller nested fixtures earlier in the same test.
**Legibility-target:** for-orchestrator-synthesis

`"\xC2" x 2040, "\x9B" x 2040, "n.\n- ", "x" x 80000` and `"\xC2" x 1300, "\x9B" x 1300, ".\n" for 1 .. 1200`. The diff shows the old value 1000, and a bare status check after the second run.

**Evidence:** `test/scripts/dev-cycle.bats:177-190`

---

## Claim 14: Invariants: "No file outside `test/` and `docs/` changes", "no real sleep for the new assertions", "limits (12 s of CPU …, 300 s …) stay as they are"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three-dot diff and the new assertions; does not say the first deadline test is free of sleep, since its earlier clock check still uses `sleep 0.1`.
**Legibility-target:** for-orchestrator-synthesis

`timeout 300 bash -c 'ulimit -t 12 || exit 99; …` is unchanged. Each `stopped` call runs under `hold_clock`.

**Evidence:** `test/scripts/dev-cycle.bats:173`, `test/cc-first-open.bats:230-249`

---

## Claim 15a: "Failure-pattern grep: no matches found (keywords …). A wider grep on `egress|allowlist|vacuous` finds the general class … but no entry for a lost `#` or for these tests."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:30-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the literal greps on `docs/failure-patterns.md`, case-insensitive; does not rule out an entry worded differently.
**Legibility-target:** for-orchestrator-synthesis

The first grep returns 0 lines. The class is defined as `the assertion could not fail — it passed without examining anything` (`docs/failure-patterns.md:62`).

**Evidence:** `docs/failure-patterns.md:62`, `$S/static.out`

---

## Claim 15b: "FP-139, FP-140 and FP-142 are about the egress lists being too wide in other ways."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:31`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three entries' symptom and cause fields; does not cover the commits they cite.
**Legibility-target:** for-author

All three carry `cause:boundary-too-wide`, but only two are about the list:
- FP-139: `base-egress-carried-telemetry-hosts-nobody-opted-into`
- FP-140: `egress-allowlist-not-port-scoped-bridge-24-too-wide`
- FP-142: `share-dir-chowned-to-node-agent-can-replace-egress-profile`, which is about who can write the profile directory, not a list that is too wide.

**Evidence:** `docs/failure-patterns.md:281-284`

---

## Claim 16: "A test that greps for the timeout message passes with any one loop check gone" and "The composer drops duplicates and always includes `base`. Composing `base` plus a profile therefore hides a stray name that `base` already grants"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers removal of one check at a time and de-duplication in `compose_domains`; does not cover removing several checks together.
**Legibility-target:** for-orchestrator-synthesis

The 9a8113e2 tests print `ok` with each check removed. `local profiles="base" …`, later `profiles="base,$extra"`, then `sort -u`, give the composer behaviour.

**Evidence:** `devcontainer-config/init-firewall.sh:59-90`, `$S/probe.out` (f1, f2, f3)

---

## Claim 17: "counting calls was the way the earlier research doc proposed for item 1"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution; does not establish the same sentence's "nothing else visible in the output tells the loops apart", which was not searched exhaustively.
**Legibility-target:** for-orchestrator-synthesis

The earlier doc says: "Counting the slow calls would do it."

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:151`

---

## Claim 18: "Of the options left after pruning, it is the only one that catches every widening edit to a profile" / option 5 misses "nothing that changes the names a profile grants"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:45`, `:92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers edits to a `*.txt` profile matched by the test's glob; does not cover hidden files such as `.x.txt`, or a profile and its list changed together (the doc states the latter).
**Legibility-target:** for-orchestrator-synthesis

The comparison is exact on the whole composed set: `[ "$got" = "$want" ]` (`test/cc-isolated-functions.bats:753`). Option 3 passes a new valid name and option 4 passes a swap, as the doc says.

**Evidence:** `test/cc-isolated-functions.bats:728-757`

---

## Claim 19: Option 3: "a ban on comment lines whose whole text is a name, with one exception: `#scholar.google.com`"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:51`, `:78`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers which present comment lines parse as an entry once the `#` and following blanks go; does not affect the choice of option 5.
**Legibility-target:** for-author

Under the repo's own grammar, which includes zones, two present lines qualify, not one: `scholar.txt:71` `#scholar.google.com` and `base.txt:56` `#   .frame.claudeusercontent.com`. The doc mentions the second line itself under the sweep. "One exception" holds only if a zone does not count as a name, or if blanks after the `#` disqualify a line. Confidence is Medium because the doc does not define "name".

**Evidence:** `devcontainer-config/egress/base.txt:56`, `devcontainer-config/egress/scholar.txt:71`, `devcontainer-config/init-firewall.sh` (`HOST_RE`, `ZONE_RE`), `$S/static.out`

---

## Claim 20: "Prior pruning grep: no matches found for [egress, allowlist, profile] on how to test a profile's contents."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers "prun" lines naming those keywords in `docs/decisions/` and `docs/working/dd-*`; does not mean the keywords have no hits, since many records mention them for other reasons.
**Legibility-target:** for-orchestrator-synthesis

The hits concern isolation designs, denylists and resolvers, not tests of profile contents (paraphrased — no quote available because the claim covers absence across many files).

**Evidence:** `docs/decisions/014-secure-tool-guidance-layers.md:78`, `docs/working/dd-egress-pin-resolver.md:14`

---

## Claim 21: Match table: option 2 "misses `#scholar.google.com`"; option 5 "49 names"; options 6 to 10 as marked

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:74-84`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the count and the pass/fail logic of the rows; does not judge the soft-constraint marks. Option 3's exception count is Claim 19.
**Legibility-target:** for-orchestrator-synthesis

The names are 7+10+4+1+3+2+2+3+14+3 = 49, in the test's order, and each list matches its profile. `scholar.google.com` satisfies `HOST_RE`, so a shape rule accepts it.

**Evidence:** `test/cc-isolated-functions.bats:731-745`, `devcontainer-config/egress/`

---

## Claim 22: "What the pick does not catch: a lost `#` that leaves a blank line, and one that leaves an exact second copy of a name the same profile already lists. In both the allowlist is unchanged."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every present comment line; does not cover a future `##` line, which would stay a comment after losing one `#` and also leave the allowlist unchanged.
**Legibility-target:** for-orchestrator-synthesis

Across all lines, only the 31 bare `#` lines and `base.txt:56` escape. The real test prints `ok` with `base.txt:56` uncommented.

**Evidence:** `$S/static.out`, `$S/sweep.out`

---

## Claim 23: Evidence table, "each fault planted in a copy" (all ten rows)

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:98-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every row's before and now result and quoted message, with my own version of each fault; does not establish that the author's planted edits were identical.
**Legibility-target:** for-orchestrator-synthesis

| Fault | Before | Now |
|---|---|---|
| none | ok | ok |
| records-loop check removed | ok | `one file's records: 2 slow reads, expected 1` |
| matched-files check removed | ok | `the matched files: 2 slow reads, expected 1` |
| named-scripts check removed | ok | `the named scripts: 2 slow reads, expected 1` |
| scrub stops at 1201 | ok | `U+009B left in the output` |
| scrub stops at 2000 | ok | `U+009B left in the output` |
| stops at 1201, lines under 3000 bytes only | ok | `U+009B left in the output`, at the second `no_csi` (line 188) |
| any grant gives every profile | not ok | not ok, last check lists the extra names |
| `#scholar.google.com` uncommented | ok | `< scholar.google.com` |
| new `egress/new.txt` | ok | `egress/new.txt has no list in this test` |

**Evidence:** `$S/probe.out`

---

## Claim 24: "Every comment line of every profile, 363 in all …" with the sweep table (332 / 31; 331 fail, 1 passes), and "The one that passes is a comment line in `base.txt` holding only `.frame.claudeusercontent.com`"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:115-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 726 edits through a reimplementation of the composer's filter, and 11 edits through the real test; does not establish that the author ran 726 bats runs, or their order against the last check.
**Legibility-target:** for-orchestrator-synthesis

The simulation gives 332 of 332 caught for `#` only and 331 of 332 for `#` plus blanks; all 31 bare lines pass. The one escape is `base.txt:56`. Ten sampled lines fail the real test and `base.txt:56` passes it, as claimed.

**Evidence:** `$S/static.out`, `$S/sweep.out`

---

## Claim 25: The time table and "The changed cases take the same time as before."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:124-134`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers one spot check of the changed cases; does not establish the author's past figures or any whole-file time.
**Legibility-target:** for-orchestrator-synthesis

These are past measurements on a loaded machine. My single unfaulted runs, new against old, were 1.8 / 1.8 s, 1.9 / 1.7 s and 10.0 / 17.3 s, which fits "no slower" and shows how much load moves them. Confirming would need repeated runs on a quiet machine.

**Evidence:** `$S/probe.out` (copy `none`)

---

## Claim 26a: "27, 224 and 116 tests … (one case was replaced, none added). `hermeticity-lint --root .` passes. `confine-tests.sh --probe` exits 3 with the first line `…refusing to run.`"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:138`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the lint and the probe; does not establish that the tests pass (Claim 26b).
**Legibility-target:** for-orchestrator-synthesis

`bats --count` gives 27, 224 and 116, and the 9a8113e2 files hold the same numbers. The lint exits 0. The probe exits 3 and its first line matches the quote word for word.

**Evidence:** `$S/static.out`

---

## Claim 26b: "`scripts/run-tests.sh` on the three files: … all pass, as before the change"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:138`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers only the four changed cases, which pass; does not establish the other cases in the three files.
**Legibility-target:** for-orchestrator-synthesis

Execution is required, and the review brief bars running the whole suites. To verify, run `scripts/run-tests.sh` on the three files, or read the final gate's log.

**Evidence:** `$S/probe.out` (copy `none`)

---

## Claim 27: "the self-merge floor refuses an edit to docs/failure-patterns.md, and the class … already has many entries"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:142`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the floor rule and the class's use; does not judge whether an entry was owed.
**Legibility-target:** for-orchestrator-synthesis

`"$1" == docs/failure-patterns.md … TRUTH_WHY="record"` (`scripts/lib/dev-cycle-read.sh:1017`), which `floor()` returns as a refusal. 20 lines of the library name `vacuous-assertion`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1017`, `:1095`

---

## Claim 28: "A deliberate change to an egress profile now needs the same change in the test case … Its failure prints the difference."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changes to the names a profile grants; does not apply to comment-only edits, which need no test change, or to a new profile, whose failure prints a "has no list" message.
**Legibility-target:** for-orchestrator-synthesis

The failure prints `egress/scholar.txt (< grants, > listed here):` and then `< scholar.google.com`.

**Evidence:** `test/cc-isolated-functions.bats:753`, `$S/probe.out` (e1)

---

## Claim 29: "stopped: slow ran once. Each loop has more to read, so a second call means it went on past the deadline, which the message in $OUT cannot show: the final check after the loops prints the same one."

**Location:** `test/cc-first-open.bats:55-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three `stopped` uses; does not apply to the later one-file launch in the first test, which has nothing more to read and makes no `stopped` call. The "final check" sets the message; the launch report prints it.
**Legibility-target:** for-orchestrator-synthesis

Each loop has two items: files `a` and `b`, two hook records, and the script named twice (`FO_NAMED+=("$FO_T")` does not drop duplicates, `devcontainer-config/cc-first-open.sh:77`). Removing each check gives exactly 2 calls and fails under that loop's own label.

**Evidence:** `devcontainer-config/cc-first-open.sh:77`, `:312-317`, `$S/probe.out` (f1, f2, f3)

---

## Claim 30: "one slow record: the next one must not be modelled" and "the script, named twice, slow to hash"

**Location:** `test/cc-first-open.bats:242`, `:248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the stubs as used here; does not test the real `fo_cmd` or `fo_rec` under load.
**Legibility-target:** for-orchestrator-synthesis

The fixture has two identical commands naming `a.sh`. The stub `fo_rec() { [[ "$1" != *a.sh ]] || slow; …` is slow only for that script, so hashing `settings.json` does not count.

**Evidence:** `test/cc-first-open.bats:239-249`, `$S/probe.out` (f1, f3)

---

## Claim 31: "a new profile needs an arm. Each profile is composed alone, standing in for base, so a name base also grants still shows. Not caught, because the allowlist stays the same: …"

**Location:** `test/cc-isolated-functions.bats:719-724`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers profiles matched by `egress/*.txt`; does not cover hidden files or a future `##` line (see Claims 18 and 22).
**Legibility-target:** for-orchestrator-synthesis

`cp "$f" "$TEST_TMPDIR/alone/base.txt"` with `CC_EGRESS_PROFILE_FILE=/dev/null` composes one profile only. The comparison can fail the test: it ends in `return 1`, and a failing composer is caught too (`failed with status 3`).

**Evidence:** `test/cc-isolated-functions.bats:728-755`, `$S/probe.out` (e1, e2), `$S/extra.out`

---

## Claim 32: "Last, one real grant: base plus android gives those two lists and nothing else."

**Location:** `test/cc-isolated-functions.bats:725`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers extra and missing names for the android grant; does not detect a non-zero exit from this last `firewall` call when its output is right, because a process substitution's status is lost, and does not cover other profiles' real grants.
**Legibility-target:** for-orchestrator-synthesis

`diff` is the case's last command, so its status decides the result. Granting every profile fails it. A composer that errors on a real grant also fails it, because the output is then empty (`0a1,17`).

**Evidence:** `test/cc-isolated-functions.bats:756-757`, `$S/probe.out` (e3, e4)

---

## Claim 33: "2040 nested layers, about as many as fit inside the cut, are removed entirely; a 80 KB line is cut (which is what bounds the scrub's work)"

**Location:** `test/scripts/dev-cycle.bats:167-168`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this fixture's line as the digest prints it; does not cover other nested sequence types at that depth.
**Legibility-target:** for-orchestrator-synthesis

The scrub cuts when `length($_) > 4096` (`scripts/lib/dev-cycle-read.sh:119`). The printed line is `> if m` (6) + 2×2040 + `n.` (2) = 4088 bytes. The most that fits is 2044 layers (4096 bytes), and 2045 is cut. The output at 2040 is exactly `> if mn.`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:114-131`, `$S/scrub.out`

---

## Claim 34: "A scrub that gives up part way leaves the middle of a nest, the two bytes of U+009B."

**Location:** `test/scripts/dev-cycle.bats:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers these C2/9B nests; does not make `no_csi` a check for other control sequences.
**Legibility-target:** for-orchestrator-synthesis

After k deletions the nest is C2 repeated n−k times, then 9B repeated n−k times, so `C2 9B` stays in the middle. Even a stop one short of the end (2039) is caught.

**Evidence:** `test/scripts/dev-cycle.bats:175`, `$S/probe.out` (s1201, s2000, s2039)

---

## Claim 35: "and the run stays fast" (with 2040 layers, under the 12 s CPU limit)

**Location:** `test/scripts/dev-cycle.bats:168-172`
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers scrub CPU for this change on a busy machine; does not re-establish the unchanged comment's "1.2 to 1.4 s" quiet figure or its 50 s and 109 s figures.
**Legibility-target:** for-orchestrator-synthesis

One line of 2040 layers took about 0.016 s of CPU, against 0.014 s for 1000. The 1200-line input took about 3.2 s, inside the comment's "up to 4.7 s on a busy one".

**Evidence:** `$S/scrub.out`

---

## Claim 36: "each line printed, with nothing left in it"

**Location:** `test/scripts/dev-cycle.bats:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 1200 fixture lines matching `> if .` exactly; does not check their order or what else the digest prints.
**Legibility-target:** for-orchestrator-synthesis

`grep -cxF '> if .'` matches whole lines only, and the count must be 1200. With a scrub that drops those lines, the test fails with `0 of 1200 lines came out clean`.

**Evidence:** `test/scripts/dev-cycle.bats:189-190`, `$S/extra.out`

---

## Claims Requiring Attention

### Incorrect
- **Claim 5** (commit 8c42039d message): "366 code lines against main" is a two-dot count that includes main's later changes; the branch changes 82 lines by pr-prep's own three-dot command. The gate result is the same (under 400). Correcting the message would mean rewriting history, so a note elsewhere may be the cheaper fix.

### Stale
- None.

### Mostly Accurate
- **Claim 9** (`docs/working/research-2026-12-23-three-test-gaps.md:3`): the old test also fails on the all-profiles grant, as the doc's own table says, and the 1200-line count has no evidence row. Qualify the sentence and add a row.
- **Claim 15b** (`docs/working/research-2026-12-23-three-test-gaps.md:31`): FP-142 is about a writable profile directory, not a list that is too wide.
- **Claim 19** (`docs/working/research-2026-12-23-three-test-gaps.md:51`, `:78`): option 3 needs a second exception, `base.txt:56`, if a zone counts as a name.

### Unverifiable
- **Claim 6b** (commit 8c42039d message): needs the earlier rubric, which this pass was told not to open.
- **Claim 25** (`docs/working/research-2026-12-23-three-test-gaps.md:124-134`): past timings; needs repeated runs on a quiet machine.
- **Claim 26b** (`docs/working/research-2026-12-23-three-test-gaps.md:138`): needs a whole-file run of the three suites, or the gate log.

## Goal-Alignment Note

- **Success criterion:** A code-fact-check report, structured per the skill, that gives every checkable claim in the diff a verdict.
- **Answered:** yes; every checkable claim has a verdict, three of them Unverifiable for the reasons given.
- **Out of scope:** the earlier pass's reports in docs/reviews/, whole-suite runs, and code quality. The unchanged timing figures in the dev-cycle.bats comment were compared with one run only.
- **Escalate:** nothing blocking. No comment in the three test files was found wrong; the one Incorrect is a size figure in a commit message.
