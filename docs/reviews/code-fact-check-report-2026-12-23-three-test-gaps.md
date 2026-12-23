# Code Fact-Check Report

Commit: f08ccf43

**Repository:** /workspace (worktree /workspace/.worktrees/wt-2026-12-23-three-test-gaps)
**Scope:** branch diff `main...HEAD` (4 files) plus the commit message of f08ccf43
**Checked:** 2026-12-23
**Replication:** k=1 (loop pass, decision 031)
**Total claims checked:** 34 (split sub-claims counted separately)
**Summary:** 25 verified, 6 mostly accurate, 0 stale, 1 incorrect, 2 unverifiable

**Provenance for every `executed` claim.** All ran on 2026-12-23. cwd was `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-three-test-gaps/fc/` ("FC"). Faults were planted in copies there; the worktree is unchanged. "Old" is the 9a8113e2 test file run on the same copy.

| Log | Command | Time (UTC), exit |
|---|---|---|
| FC/logs/deadline.log | `bats -f 'past FO_TIMEOUT\|deadline holds'`, old and new file, on `clean`, `rec`, `files`, `named` | 19:29:44; old 0 everywhere; new 0 on clean, 1 on each fault |
| FC/logs/sweep.log, FC/sweep.out | `bash sweep.sh`: all 726 edits through the real `init-firewall.sh --print-domains`, compared with the unedited composition | 19:30:18; exit not captured, output complete |
| FC/logs/scrub.log | `bats -f 'strips C0'`, old and new, on `clean` and `scrub` (loop capped at 1201 deletions) | 19:30:31; new exits 1 on the fault, the other three 0 |
| FC/logs/scrub2.log | same, capped at 500 and 999 | 19:32:20; `not ok` for old and new (exit codes not captured) |
| FC/logs/egress.log | `bash eg.sh`: one bats run per planted egress edit | 19:31:23; exits recorded per case |
| FC/logs/android-del.log | `bats -f 'an android project gets\|every egress profile grants'` with android.txt gone | 19:32:54; exit 1 |
| FC/logs/entries.log | `--print-entries` on each comment line that loses its `#` | 19:32:30; exits shown per case |
| FC/logs/misc.log | `scripts/hermeticity-lint --root .`, `scripts/confine-tests.sh --probe` (cwd: worktree), `bats --count` | 19:32:08; 0, 3, 0 |

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged fabrication. Its recurring class is wrong test counts; the counts here are right (Claim 20a).

---

## Claim 1: "All three gaps are closed by changes to tests only, and no new assertion fails on the present code. Each new assertion was run against a copy with its fault planted: it fails there, and the test as it was before passes there."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the evidence table's faults, rerun; does not establish that every assertion is needed on its own (the first `no_csi`, after the 1000-nest line, was not seen to be the first to fail under any fault tried).

All four changed cases pass on the clean copy. Each planted fault fails the new case and passes the old one (paraphrased — no quote available because the evidence is run output). With the scrub capped at 500 or 999 deletions, old and new files both fail at the existing `[[ "$output" == *"if mn."* ...` line (`test/scripts/dev-cycle.bats:180`), before the first `no_csi`.

**Evidence:** FC/logs/deadline.log, FC/logs/scrub.log, FC/logs/scrub2.log, FC/logs/egress.log

---

## Claim 2: "`fo_due` in `devcontainer-config/cc-first-open.sh` is true once the reads are past the deadline."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:12`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers `fo_due`'s return value; does not establish how callers treat other errors.

It is also true after any earlier check failure, deadline or not. The code's own comment says so: `# fo_due: true, with FO_ERR set, once the check has failed or the reads are past FO_END.` (`devcontainer-config/cc-first-open.sh:214`). The function ends `[ -n "$FO_ERR" ]; }` (`:215`). Precise version: "true once the check has failed or the reads are past the deadline".

**Evidence:** `devcontainer-config/cc-first-open.sh:214-215`

---

## Claim 3: "It is called at the top of three loops: over the walk's matched files and over the scripts they name (both in `fo_scan`), and over one settings file's records (`fo_jq`). A last call after the loops sets the same error message."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:12`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers all four call sites; does not establish that a single slow read is bounded.

- Records loop: `! fo_due || break; case "$k" in` (`cc-first-open.sh:160`).
- Matched files: `! fo_due || break` (`:277`), directly after `p="${p#./}"`.
- Named scripts: `for p in "${FO_NAMED[@]}"; do ! fo_due || break; fo_rec "$p" || true; done` (`:312`).
- Last call: `fo_due || true  # an overrun in the last file, record or script is reported too` (`:317`).

`fo_jq` also reads `.mcp.json` files, so the records loop covers those too.

**Evidence:** `devcontainer-config/cc-first-open.sh:112-176`, `:246-318`

---

## Claim 4: "two deadline tests. Both read only that message."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:13`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers what the old tests asserted; does not cover their setup.

The old tests also asserted `narrowed` (`FO_TIMEOUT=1 launch; narrowed`, a removed line in the diff), and the first asserted `[ -e "$TEST_TMPDIR/moved" ]` (`test/cc-first-open.bats:229`). The point stands: none of these tells the loops apart, and the old file passes with any one check removed. Precise version: "both read only the message and that settings stay off".

**Evidence:** `test/cc-first-open.bats:215-252`, FC/logs/deadline.log

---

## Claim 5: "`init-firewall.sh --print-domains` prints ... every line of `base.txt` and the granted profiles that is neither blank nor a comment, sorted, without duplicates. `CC_EGRESS_DIR` points it at another directory."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `compose_domains` and the hook; does not establish that a printed line is a valid entry (`parse_entry` checks that later).

`grep -hvE '^[[:space:]]*(#|$)' "${files[@]}" | sort -u` (`devcontainer-config/init-firewall.sh:75`), with `local profiles="base"` (`:56`) and `EGRESS_DIR="${CC_EGRESS_DIR:-$EGRESS_DIR_DEFAULT}"` (`:45`).

**Evidence:** `devcontainer-config/init-firewall.sh:40-84`, FC/logs/sweep.log

---

## Claim 6: "`test/cc-isolated-functions.bats` pinned the exact names of `android.txt` only"; the scrub test's "two long-line runs ... The second checked only the exit status."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:15-16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 9a8113e2 versions of these cases; does not cover presence and absence checks elsewhere, such as the dotnet case.

The inputs match: `"\xC2" x 1000, "\x9B" x 1000, "n.\n- ", "x" x 80000` (`test/scripts/dev-cycle.bats:177`) and `"\xC2" x 1300, "\x9B" x 1300, ".\n" for 1 .. 1200` (`:185`). The diff shows only the `status` line followed the second run. The old file passes with vscode.txt or scholar.txt corrupted.

**Evidence:** `test/scripts/dev-cycle.bats:177-190`, FC/logs/egress.log, FC/logs/scrub.log

---

## Claim 7: Invariants: "No file outside `test/` and `docs/` changes"; "no real sleep for the new assertions"; "The scrub test's limits (12 s of CPU for a process, 300 s for a hang) stay as they are."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this commit's diff; the first deadline test still has its earlier `sleep 0.1` wait, which the new assertion does not use.

`git diff --name-only main...HEAD` lists one `docs/` and three `test/` files (paraphrased — no quote available because the claim is about file layout). The limits are unchanged context: `timeout 300 bash -c 'ulimit -t 12 || exit 99; ...` (`test/scripts/dev-cycle.bats:173`). The new assertions use `hold_clock` and `slow`, which only do arithmetic (`test/cc-first-open.bats:57-58`).

**Evidence:** `test/scripts/dev-cycle.bats:173`, `test/cc-first-open.bats:57-59`

---

## Claim 8a: "Failure-pattern grep: no matches found (keywords `cc-first-open|FO_TIMEOUT|deadline|comment-line|scrub`."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:30-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers this keyword set against `docs/failure-patterns.md`; other keywords do match (8b).

Zero matches, with and without `-i` (paraphrased — no quote available because the claim is an absence of grep results).

**Evidence:** `docs/failure-patterns.md`

---

## Claim 8b: "A wider grep on `egress|allowlist|vacuous` finds the general class, `cause:vacuous-assertion` ... but no entry for these files."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:31`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium (depends on what "these files" covers)
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers whether that grep returns entries about files this doc lists as read; does not claim any entry describes the lost-`#` fault.

The same grep returns entries about the egress profiles and the composer, both in the doc's "Files read":
- `FP-139 ... symptom:base-egress-carried-telemetry-hosts-nobody-opted-into` (`docs/failure-patterns.md:281`). Its ref b04090c changes `devcontainer-config/egress/base.txt`.
- `FP-140 ... symptom:egress-allowlist-not-port-scoped-bridge-24-too-wide` (`:282`). Its ref f1443c5 changes `base.txt`, `llm.txt` and `init-firewall.sh`.
- `FP-142 ... can-replace-egress-profile` (`:284`). Its ref 6eaa9a0 changes `init-firewall.sh` and `test/cc-isolated-functions.bats`.

All three are `cause:boundary-too-wide`. True version: "no entry for a lost `#` or for these tests; FP-139, FP-140 and FP-142 concern the egress lists being too wide". This is not a fabricated symbol, so it does not go in the hallucination log.

**Evidence:** `docs/failure-patterns.md:281-284`

---

## Claim 9: Gotchas: a test that greps for the timeout message "passes with any one loop check gone"; composing `base` plus a profile "hides a stray name that `base` already grants".

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers removing one check at a time and the old base-plus-profile method; does not cover removing several checks at once.

The old deadline tests pass in all three single-removal copies. With `api.anthropic.com` appended to `android.txt`, the old android case passes and the new case fails with `< api.anthropic.com` (paraphrased — no quote available because the evidence is run output).

**Evidence:** FC/logs/deadline.log, FC/logs/egress.log

---

## Claim 10: "What changed" items 1 to 3

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:37-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the described mechanics; "One case replaces the `android.txt` case" does not mean identical coverage (Claim 27).

- `stopped() { [ "$SLOW_READS" -eq 1 ] || ...` (`test/cc-first-open.bats:59`).
- The walk is `for f in "$CONFIG_SRC"/egress/*.txt` and each file is copied to `alone/base.txt` (`test/cc-isolated-functions.bats`, the "every egress profile" case).
- `no_csi` follows both long-line runs, and the 1200-line run adds `grep -cxF '> if .'` with `[ "$n" -eq 1200 ]` (`test/scripts/dev-cycle.bats:189-190`). Empty output gives 0 there, so it fails.

**Evidence:** `test/cc-first-open.bats:52-59`, `test/cc-isolated-functions.bats:717-754`, `test/scripts/dev-cycle.bats:174-190`

---

## Claim 11: "counting calls was the way the earlier research doc proposed for item 1, and nothing else visible in the output tells the loops apart."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:41`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers text printed by `fo_launch`; internal arrays such as `FO_REC` do differ but are not printed on this path.

The earlier doc says `Counting the slow calls would do it.` (`docs/working/research-2026-12-23-clock-step-tests.md:151`). When `FO_ERR` is set, `fo_launch` prints `OFF for this session (check incomplete: ...)` and one fixed line, then `return 0` (`devcontainer-config/cc-first-open.sh:371-396`, read whole).

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:151`, `devcontainer-config/cc-first-open.sh:371-396`

---

## Claim 12: "It is the only option that catches every widening edit to a profile"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:45`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers option 5's detection and the word "only"; option 6 was judged from its description, not built.

Option 5 caught every edit tried that changed a listed profile's names, a port added to a listed name (`< api.nuget.org:443,22`) included. "Only" holds among the options that survived pruning. The doc's own table says option 6 (a hash) detects the same edits: `pruned: as 5, but a failure does not say which name` (`:81`). Precise version: "the only surviving option that ...".

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:45`, `:74-84`, FC/logs/egress.log

---

## Claim 13: "Prior pruning grep: no matches found for [egress, allowlist, profile] on how to test a profile's contents."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium (the qualifier needs judgement)
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers `docs/decisions/` pruning lines and sections; the bare keywords do occur there on other subjects.

Records 014 and 017 have pruning lines with these words, and 039 has a pruned section on the egress resolver. None is about testing a profile's contents (paraphrased — no quote available because the claim is an absence across several files).

**Evidence:** `docs/decisions/014-secure-tool-guidance-layers.md:78`, `docs/decisions/017-polyglot-test-hermeticity.md:125`, `docs/decisions/039-pin-resolver-to-phase-a.md:37-39`

---

## Claim 14a: Match table, the other rows' reasons, including option 2 "misses `#scholar.google.com`"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:74-84`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (row 2 run; the rest judged from the option descriptions)
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the pruning reasons as stated; options 4 and 6 to 10 were not built.

Of all comment lines, only two still parse as entries once the `#` goes: `scholar.txt:71` (`scholar.google.com`) and, with its blanks also removed, `base.txt:56` (`.frame.claudeusercontent.com`). The second is a name `base.txt` already lists, so only the first is a miss that widens access. With it uncommented, `--print-entries` exits 0. The 49-name figure is right: 49 non-comment, non-blank lines across the ten profiles.

**Evidence:** FC/logs/entries.log, `devcontainer-config/egress/scholar.txt:71`, `devcontainer-config/egress/base.txt:56`

---

## Claim 14b: Option 3, lost `#` caught: "✓ with the exception"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:78`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium (the option was never built)
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the option as described at `:51`; does not affect the choice of option 5.

It is true only if the exception also requires the comment `#scholar.google.com` to be present. If the exception merely permits it, losing that `#` gives a line that parses and leaves no banned comment, so option 3 misses the same line option 2 does. The doc does not say which is meant.

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:51`, `:78`, FC/logs/entries.log

---

## Claim 15: Decision table: option 5's upkeep is "the same edits as 4"; "Option 5 beats 4 at the same upkeep"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:92-94`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers when each option needs a test edit; does not weigh the choice.

They match for names added or removed. Replacing one name, or changing a name's port, needs a test edit under option 5 and none under option 4. The table's own "one name swapped for another" miss for option 4 implies this. The case compares full lines: `[ "$got" = "$want" ]` (`test/cc-isolated-functions.bats:752`).

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:88-94`, `test/cc-isolated-functions.bats:752`

---

## Claim 16: "What the pick does not catch: a lost `#` that leaves a blank line, and one that leaves an exact second copy of a name the same profile already lists. In both the allowlist is unchanged."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Complete for a lost `#` in today's ten profiles; not a list of every edit the case passes (Claim 27).

The full sweep's only passes are the 31 bare lines under each edit, and `base.txt:56` with its blanks removed (paraphrased — no quote available because the evidence is run output). The composer's filter drops blank lines and its `sort -u` drops exact copies (`devcontainer-config/init-firewall.sh:75`).

**Evidence:** FC/logs/sweep.log, FC/logs/egress.log

---

## Claim 17: The evidence table (seven rows, Before and Now)

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:100-110`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the changed cases; the rest of each file was not run against the faults, so "exactly one test fails" holds among the two deadline tests only.

All rows reproduced, messages included:
- Records check removed: only "the deadline holds inside one file's records..." fails, `one file's records: 2 slow reads, expected 1`.
- Matched-files check removed: only "reading the matched files past FO_TIMEOUT..." fails, `the matched files: 2 slow reads, expected 1`.
- Named-scripts check removed: only "the deadline holds..." fails, `the named scripts: 2 slow reads, expected 1`.
- Scrub capped at 1201: `U+009B left in the output`, raised by the second `no_csi`.
- Scholar: `< scholar.google.com`. New file: `egress/new.txt has no list in this test: add an arm with its names`.

(paraphrased — no quote available because these are run outputs, not source lines)

**Evidence:** FC/logs/deadline.log, FC/logs/scrub.log, FC/logs/egress.log

---

## Claim 18: The sweep: "363 in all"; 332 with text, 31 bare; "all 332 fail"; "331 fail, 1 passes"; the one that passes is `.frame.claudeusercontent.com` in `base.txt`

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:112-119`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** All 726 edits rerun through the real composer; five lost-`#` edits also run through the bats case itself, which agreed each time.

Results: 332 text lines fail and 31 bare pass with the `#` removed; 331 fail, 1 passes and 31 bare pass with the blanks also removed. The pass is `base.txt:56`. Through bats, that line passes with its blanks removed and fails with only the `#` removed (paraphrased — no quote available because the evidence is run output).

**Evidence:** FC/logs/sweep.log, FC/sweep.out, FC/logs/egress.log

---

## Claim 19a: The time table's figures

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:121-129`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the recorded seconds; nothing here suggests they are wrong.

They are past measurements on a loaded machine with no log in the repo, and the review rules bar whole-suite runs. Verifying them needs the author's raw timing output.

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:121-129`

---

## Claim 19b: "they moved both ways, by a factor of up to 2.3."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:131`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers arithmetic on the table's own figures; the cause (load) was not tested.

2.3 is the largest before-to-now change (55 / 24 = 2.29). The table's largest swing is between two runs of the same unchanged file: `117, then 44`, a factor of 2.66. That pair is the better support for the sentence's point. Precise version: "up to 2.3 between before and now, and 2.7 between two runs of the same file".

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:125-131`

---

## Claim 20a: "27, 224 and 116 tests ... (one case was replaced, none added)"; the lint passes; the confinement probe exits 3 with the quoted first line

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:135`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers counts, lint and probe; does not establish that every test passes (20b).

`bats --count` gives 27, 224 and 116 on the branch and on main. The lint prints `144 test file(s) checked, no unstubbed network spawns.` and exits 0. The probe exits 3 with the exact first line quoted (paraphrased — no quote available because these are run outputs).

**Evidence:** FC/logs/misc.log

---

## Claim 20b: "all pass, as before the change"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:135`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three whole files; the four changed cases were run and pass on the clean copy.

Execution required but blocked: the review rules say not to run whole suites. `scripts/run-tests.sh` on the three files would settle it.

**Evidence:** FC/logs/deadline.log, FC/logs/scrub.log, FC/logs/egress.log

---

## Claim 21: "the self-merge floor refuses an edit to docs/failure-patterns.md, and the class ... already has many entries."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:139`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the floor's rule for that path and the entry count; the floor was not executed.

The rule includes `"$1" == docs/failure-patterns.md ... then TRUTH_WHY="record"` (`scripts/lib/dev-cycle-read.sh:1017`), and `floor()` acts on it: `if truthrule "$lp"; then FLOOR_WHY="$TRUTH_WHY"` (`:1095`). The file has 18 lines with `cause:vacuous-assertion` (paraphrased — no quote available because it is a grep count).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1017`, `:1091-1108`, `docs/failure-patterns.md`

---

## Claim 22: "A deliberate change to an egress profile now needs the same change in the test case ... Its failure prints the difference."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:144`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers changes to the granted names or ports; comment-only edits need no test change, and a new file prints the "no list" message, not a diff.

The failure line is `diff <(echo "$got") <(echo "$want"); return 1;` (`test/cc-isolated-functions.bats:752`), and its output appeared in every mismatch run.

**Evidence:** `test/cc-isolated-functions.bats:752`, FC/logs/egress.log

---

## Claim 23: "stopped: slow ran once. Each loop has more to read, so a second call means it went on past the deadline, which the message in $OUT cannot show: the final check after the loops prints the same one."

**Location:** `test/cc-first-open.bats:55-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three `stopped` calls; the later single-file launch has no second item and rightly does not call `stopped`.

- The deadline is 100 + 1 = 101 and one `slow` moves the clock to 102, so `[ "$SECONDS" -le "${FO_END:-$SECONDS}" ]` (`cc-first-open.sh:215`) is false at the next check.
- Each fixture has two items: files `a` and `b`, two hook records, and two `FO_NAMED` entries.
- Removing each check gives exactly 2 calls, while the message still prints (the old tests pass).

**Evidence:** `test/cc-first-open.bats:52-59`, `:215-252`, `devcontainer-config/cc-first-open.sh:215`, `:274-317`, FC/logs/deadline.log

---

## Claim 24: "the script, named twice, slow to hash"

**Location:** `test/cc-first-open.bats:248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the named-scripts step; the stub simulates the slow hash.

The fixture has two identical commands, and `FO_NAMED+=("$FO_T")` (`devcontainer-config/cc-first-open.sh:77`) does not remove duplicates, so `a.sh` is queued twice. The stub slows only on `*a.sh`, so the earlier `fo_rec` call on `settings.json` is not counted.

**Evidence:** `devcontainer-config/cc-first-open.sh:68-78`, `:312`, `test/cc-first-open.bats:240-251`, FC/logs/deadline.log

---

## Claim 25: "A comment line that lost its `#` in an edit would be composed as an allowlist entry ... Each profile is composed alone, standing in for base, so a name base also grants still shows."

**Location:** `test/cc-isolated-functions.bats:719-722`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers what the composer prints; prose lines so composed would then be rejected by `parse_entry`, so only a name-like line would actually widen access.

The profile is copied to `alone/base.txt` and run with `CC_EGRESS_PROFILE_FILE=/dev/null`, so `compose_domains` reads that one file (`local profiles="base"`, `devcontainer-config/init-firewall.sh:56`). A base name added to `android.txt` fails the new case and passed the old one.

**Evidence:** `devcontainer-config/init-firewall.sh:55-76`, `:180-194`, FC/logs/egress.log

---

## Claim 26: "Not caught, because the allowlist stays the same: a lost `#` that leaves a blank line or an exact second copy of a name the same profile lists."

**Location:** `test/cc-isolated-functions.bats:723-724`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Complete for a lost `#` in today's profiles; files the glob does not see are outside it (Claim 27).

The sweep found no other lost-`#` pass. No other widening edit tried on a listed profile passed: an added port, a base name, or a name on a last line with no newline. An appended exact copy (`pypi.org` twice) passes, as stated. Near-copies are caught because `sort -u` keeps them: `base.txt:56` with leading blanks fails.

**Evidence:** FC/logs/sweep.log, FC/logs/egress.log

---

## Claim 27: "every egress profile grants exactly the names listed here, and no comment text" / "a new profile needs an arm"

**Location:** `test/cc-isolated-functions.bats:717`, `:721`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers files matching `egress/*.txt`; does not establish that every listed profile exists, that dotfiles or subdirectories are covered, or that two profiles compose together exactly.

- **New profile:** `egress/new.txt` fails with the "no list" message.
- **Files the glob misses:** `egress/.hid.txt` and `egress/sub/x.txt` pass the case. `--register` cannot grant either: it builds its names from the same glob, `for avail in "$(config_dir)"/egress/*.txt` (`devcontainer-config/cc-isolated.sh:463`), and needs an exact match. From reading, not running, a hand-written `projects/<id>.profile` could name them: `project_profile` returns the file's text unchecked, and the composer only tests `$EGRESS_DIR/$p.txt` for readability (`init-firewall.sh:68-69`).
- **Coverage of the replaced android case:**
  - Name changes: all still caught, and more.
  - Deleting `android.txt`: the old case failed, the new one passes. The separate case "an android project gets Google Maven..." still fails on it, so the file as a whole keeps that coverage.
  - Deleting `vscode.txt`: passes the new case, as it passed the old one.
  - The exact result of base plus android composed together is no longer pinned. Other cases check a two-file composition by presence only.

**Evidence:** `test/cc-isolated-functions.bats:680-754`, `devcontainer-config/cc-isolated.sh:406-413`, `:455-480`, `devcontainer-config/init-firewall.sh:55-76`, FC/logs/egress.log, FC/logs/android-del.log

---

## Claim 28: "A scrub that gives up part way leaves the middle of a nest, the two bytes of U+009B."

**Location:** `test/scripts/dev-cycle.bats:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a scrub that stops deleting inside these nests; does not cover other sequences the scrub removes.

Each deletion takes the innermost pair, `substr($_, $s, $+[0] - $s) = "";`, and the search then backs up 3 bytes: `$i = $s > 3 ? $s - 3 : 0;` (`scripts/lib/dev-cycle-read.sh`, in `scrub()`, lines 114-131, read whole). After k deletions of an n-deep nest, n-k `C2` bytes meet n-k `9B` bytes, so `C2 9B` remains whenever k < n. The cap at 1201 on the 1300-deep nests triggers `no_csi`.

**Evidence:** `scripts/lib/dev-cycle-read.sh:100-131`, `test/scripts/dev-cycle.bats:174-190`, FC/logs/scrub.log

---

## Claim 29: "each line printed, with nothing left in it"

**Location:** `test/scripts/dev-cycle.bats:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the 1200 nested lines; does not cover the 1000-nest line, which the `if mn.` match checks.

`grep -cxF '> if .'` under `LC_ALL=C` matches whole lines byte for byte, so any leftover byte drops the count. The clean run reaches 1200, since the case passes. The inputs are 2604 bytes, under the 4096-byte cut, so none is truncated.

**Evidence:** `test/scripts/dev-cycle.bats:185-190`, `scripts/lib/dev-cycle-read.sh:119`, FC/logs/scrub.log

---

## Claim 30: Commit message: three gaps, what each change does, "Each was seen to fail on a copy with its fault planted, where the old test passed", the research doc path

**Location:** commit f08ccf43
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the message's factual statements, reproduced here; does not cover its `Confidence: high` rating.

The message matches the diff, the cited doc exists, and each fault was reproduced failing with the new test and passing with the old (paraphrased — no quote available because the evidence is run output).

**Evidence:** FC/logs/deadline.log, FC/logs/scrub.log, FC/logs/egress.log, `docs/working/research-2026-12-23-three-test-gaps.md`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`docs/working/research-2026-12-23-three-test-gaps.md:31`): the wider grep does return entries about these files. FP-139, FP-140 and FP-142 concern the egress profiles and composer. Say "no entry for a lost `#`" and name them.

### Stale
- None.

### Mostly Accurate
- **Claim 2** (`research doc:12`): `fo_due` is also true after any earlier check failure.
- **Claim 4** (`research doc:13`): the old tests also asserted that settings stay off.
- **Claim 12** (`research doc:45`): "only option" holds among the surviving options; option 6 detects the same edits by the doc's own table.
- **Claim 14b** (`research doc:78`): option 3 catches `#scholar.google.com` only if the exception requires that comment to be present.
- **Claim 15** (`research doc:92-94`): replacing a name or changing a port needs a test edit under option 5 but not under 4.
- **Claim 19b** (`research doc:131`): 2.3 is the before-to-now maximum; the same file's two runs, 117 and 44, differ by 2.7.

### Unverifiable
- **Claim 19a** (`research doc:121-129`): needs the author's raw timings.
- **Claim 20b** (`research doc:135`): needs a whole-suite run, which this stage's rules exclude.

All comments added in the three test files, and the commit message, are Verified. Every item above is in the research doc.

One probe was not run: a direct call of `scrub()` through `bash -c` was refused by a safety check. The capped-scrub bats runs cover the same question.

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report, structured per the skill, that gives every checkable claim in the diff a verdict.
- Answered: yes, with two claims left Unverifiable (past timings, and whole-suite passes)
- Out of scope: whole-suite runs; code quality; writing the report file (left to the orchestrator)
- Escalate: Claim 8b for a wording fix. For the critics to weigh, from Claim 27: the new case passes when a profile file is deleted, and it does not see `egress/.x.txt` or `egress/sub/x.txt`, which `--register` cannot grant but a hand-written `.profile` could name.
