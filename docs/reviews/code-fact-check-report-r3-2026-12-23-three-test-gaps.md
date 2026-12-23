Commit: 862d8779

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-three-test-gaps (branch test/three-test-gaps)
**Scope:** `git diff main...HEAD` without docs/reviews/, plus the messages of the branch's three commits
**Checked:** 2026-12-23
**Total claims checked:** 31 (27 numbered; 8, 18 and 26 are split)
**Summary:** 25 verified, 2 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

**Provenance for every `executed` claim.** `$R3` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-three-test-gaps/r3`. Faults were planted in copies there. "Old" is the test file at 9a8113e2, "new" is HEAD's. Times are UTC on 2026-12-23.

| Log | Command (cwd) | Start | Exit |
|---|---|---|---|
| `$R3/deadline.log` | `bats -f 'reading the matched files past\|the deadline holds' DIR/test/cc-first-open[.old].bats` (`$R3`) | 19:53:04 | 0 unfaulted and old; 1 for new on each fault |
| `$R3/scrub.log` | `bats -f 'the scrub strips C0' DIR/test/scripts/dev-cycle[.old].bats` (`$R3`) | 19:54:08 | same pattern |
| `$R3/egress.log` | `bats -f 'every egress profile grants' …` / old: `bats -f 'the android profile adds exactly' …` (`$R3`) | 19:55:54 | per case, in the log |
| `$R3/sweep.log` | `bash sweep.sh $R3` (`$R3`): all 726 edits, using the real composer and the case's comparison | ended 19:57:13 | 0 |
| `$R3/checks.log` | `scripts/hermeticity-lint --root .`; `scripts/confine-tests.sh --probe` (worktree) | 19:57:14 | 0; 3 |
| `$R3/cpu.log`, `$R3/time.log` | `bash cpu.sh $R3`; the changed cases timed three times each (`$R3`) | about 19:58 (not stamped) | 0 |

The hallucination log was read. Claim 26b resembles its entries about wrong counts in commit messages. No claim names a symbol that does not exist.

---

## Claim 1: "All three gaps are closed by changes to tests only, and no new assertion fails on the present code … it fails there, and the test as it was before passes there"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:3`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the changed cases, unfaulted and with each planted fault; does not establish that the rest of each suite passes. The android-grant check is not a gap the old test missed (Claim 15).
**Legibility-target:** for-orchestrator-synthesis

The changed cases pass unfaulted. New fails and old passes on each gap's fault (paraphrased — no quote available because it summarises many bats runs).

**Evidence:** `$R3/deadline.log`, `$R3/scrub.log`, `$R3/egress.log`

---

## Claim 2: "`fo_due` … is true once the check has failed or its reads are past the deadline. It is called at the top of three loops … A last call after the loops sets the same error message."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:12`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the function and its four call sites; does not establish that a single slow read is interrupted (it is not).
**Legibility-target:** for-orchestrator-synthesis

`fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading the matched files took longer …}"; [ -n "$FO_ERR" ]; }`. The loop calls are `! fo_due || break` at `:160`, `:277` and `:312`. The final call is `fo_due || true  # an overrun in the last file…` at about `:317`.

**Evidence:** `devcontainer-config/cc-first-open.sh:160`, `devcontainer-config/cc-first-open.sh:277`, `devcontainer-config/cc-first-open.sh:312`

---

## Claim 3: "two deadline tests. Both check that message and that settings stay off, which is the same whichever check stops the reads"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:13`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old versions of the two tests; does not cover other tests in the file.
**Legibility-target:** for-orchestrator-synthesis

Both old tests report `ok` with each of the three loop checks removed in turn (paraphrased — no quote available because it summarises three runs).

**Evidence:** `$R3/deadline.log`

---

## Claim 4: "`--print-domains` prints … every line of `base.txt` and the granted profiles that is neither blank nor a comment, sorted, without duplicates. `CC_EGRESS_DIR` points it at another directory."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers composition; does not establish entry validity, which `parse_entry` checks later.
**Legibility-target:** for-orchestrator-synthesis

`compose_domains` ends with `grep -hvE '^[[:space:]]*(#|$)' "${files[@]}" | sort -u`. The directory is `EGRESS_DIR="${CC_EGRESS_DIR:-$EGRESS_DIR_DEFAULT}"`.

**Evidence:** `devcontainer-config/init-firewall.sh` (`compose_domains`), `$R3/egress.log`

---

## Claim 5: "pinned the exact names of `android.txt` only. `test/init-firewall-rules.bats` pins those of `claude-config.txt`, and checks some of `scholar.txt`'s names and that `scholar.google.com` is not among them … `base` and the other six had no exact list"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:15`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers these two test files; does not establish that the other six had no partial checks (dotnet, python, lean and llm have some).
**Legibility-target:** for-orchestrator-synthesis

claude-config: `[ "$added" = "$(printf '%s\t443\n' docs.anthropic.com docs.claude.com json.schemastore.org www.schemastore.org)" ]`. scholar: `run ! grep -qE 'scholar\.google\.com' <<<"$admitted"`. There are ten profiles; without android, claude-config, scholar and base, six remain.

**Evidence:** `test/init-firewall-rules.bats:402-445`, `test/cc-isolated-functions.bats:669-785`

---

## Claim 6: "two long-line runs: one 80 KB line beside a line of 1000 nested sequences (now 2040), and 1200 lines of 1300 nested sequences. The second checked only the exit status."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the fixtures and old assertions of these two runs only.
**Legibility-target:** for-orchestrator-synthesis

The diff changes `"\xC2" x 1000` to `"\xC2" x 2040`. The second fixture is `"\xC2" x 1300, "\x9B" x 1300, ".\n" for 1 .. 1200`. Its only old check was `[ "$status" -eq 0 ]`.

**Evidence:** `test/scripts/dev-cycle.bats:177-190`

---

## Claim 7: Invariants: "No file outside `test/` and `docs/` changes"; "no real sleep for the new assertions"; "limits (12 s of CPU …, 300 s for a hang) stay as they are"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch diff; the first deadline test still has its older real-clock wait before the new assertions.
**Legibility-target:** for-orchestrator-synthesis

`git diff --stat` lists only docs/ and test/ paths. The new assertions run after `hold_clock`. `timeout 300 bash -c 'ulimit -t 12 …'` is an unchanged line.

**Evidence:** `test/cc-first-open.bats:230-249`, `test/scripts/dev-cycle.bats:173`

---

## Claim 8a: "Failure-pattern grep: no matches found" (five keywords); the wider grep finds the class `cause:vacuous-assertion` but no entry for a lost `#`

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:30-31`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the library at HEAD with those keywords; does not cover other wordings.
**Legibility-target:** for-orchestrator-synthesis

The narrow grep printed nothing. The wider one lists many `cause:vacuous-assertion` rows, none about a lost `#` (paraphrased — no quote available because the claim is about absent matches).

**Evidence:** `docs/failure-patterns.md:62`, `docs/failure-patterns.md:159-331`

---

## Claim 8b: "FP-139, FP-140 and FP-142 are about the egress lists being too wide in other ways"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:31`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three entries' text; does not cover the commits they reference.
**Legibility-target:** for-author

FP-139 (`base-egress-carried-telemetry-hosts…`) and FP-140 (`egress-allowlist-not-port-scoped…`) fit. FP-142 is `share-dir-chowned-to-node-agent-can-replace-egress-profile`: that is who can write the profile, not a list that is too wide. All three share `cause:boundary-too-wide`. Precise version: "are about the egress boundary being too wide in other ways".

**Evidence:** `docs/failure-patterns.md:281-284`

---

## Claim 9: "A test that greps for the timeout message passes with any one loop check gone"; "The composer drops duplicates and always includes `base`. Composing `base` plus a profile therefore hides a stray name that `base` already grants"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three single-check removals and the composer's dedup; does not cover removing two checks at once.
**Legibility-target:** for-orchestrator-synthesis

The old tests pass on all three removals. In the composer, `profiles="base"` is the starting value and the output goes through `sort -u`.

**Evidence:** `$R3/deadline.log`, `devcontainer-config/init-firewall.sh` (`compose_domains`)

---

## Claim 10: "What changed", items 1-3 (counting; walk, compose alone, fail without a list, real android grant; U+009B absent, 1200 lines exactly `> if .`, 2040 "close to the most that fit … a scrub that stops at any smaller count is seen")

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:37-39`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers stops at 1201, 2000 and 2039 deletions, and the line arithmetic; does not cover stops from 2040 up to the 2044 that fit, or sequences other than U+009B.
**Legibility-target:** for-orchestrator-synthesis

The printed line is `> if m` + 4080 + `n.` = 4088 bytes, against a cut at `length($_) > 4096`. 2044 layers fit exactly and 2045 are cut. A stop at 2039 fails new and passes old.

**Evidence:** `$R3/cpu.log`, `$R3/scrub.log`, `scripts/lib/dev-cycle-read.sh:114-131`

---

## Claim 11: "counting calls was the way the earlier research doc proposed for item 1"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:41`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the attribution only, not whether other approaches exist.
**Legibility-target:** for-orchestrator-synthesis

"Counting the slow calls would do it."

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:151`

---

## Claim 12: Option 5 "is the only one [left after pruning] that catches every widening edit to a profile"; it misses "nothing that changes the names a profile grants"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:45`, `docs/working/research-2026-12-23-three-test-gaps.md:92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers files matched by `egress/*.txt` when the test is not edited with them; does not cover a dot-named profile file, which the glob skips. Options 3 and 4 were judged by reasoning, not built.
**Legibility-target:** for-orchestrator-synthesis

The case compares whole sorted lists: `[ "$got" = "$want" ]`. Option 3 has no way to see an added well-formed name, and option 4 cannot see a one-for-one swap (paraphrased — no quote available because these options are not implemented).

**Evidence:** `test/cc-isolated-functions.bats:718-758`

---

## Claim 13: Option 3: "a ban on comment lines whose whole text is a name, with one exception: `#scholar.google.com`" (and "one exception" in the Match table)

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:51`, `docs/working/research-2026-12-23-three-test-gaps.md:78`
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which present comment lines parse as an entry once uncommented; does not change the choice of option 5, since option 3 only gets slightly worse.
**Legibility-target:** for-author

Two comment lines, not one, consist only of a valid entry: `#scholar.google.com` (`scholar.txt:71`) and `#   .frame.claudeusercontent.com` (`base.txt:56`), a zone entry the grammar accepts. The ban as worded would need two exceptions, or a rule that excludes zones or names already listed. The doc itself describes the second line in its sweep section. Precise version: "with two exceptions".

**Evidence:** `devcontainer-config/egress/base.txt:56`, `devcontainer-config/egress/scholar.txt:71`, `$R3/sweep.log`

---

## Claim 14: The other Match and Decision table cells, including "misses `#scholar.google.com`" and "49 names"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:74-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Option 2's miss and the count of 49 were run; the cells for options 4 and 6 to 10 were checked by reasoning only.
**Legibility-target:** for-orchestrator-synthesis

With its `#` gone, `scholar.txt:71` parses cleanly through `--print-entries`, so a shape rule passes it. The profiles hold 49 non-comment, non-blank lines, as does the test (7+10+4+1+3+2+2+3+14+3).

**Evidence:** `$R3/sweep.log`, `test/cc-isolated-functions.bats:731-745`

---

## Claim 15: The fault table (ten rows, before and now)

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:102-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all ten rows for the changed cases, with faults written independently; "all pass" on the first row was not re-run for whole files.
**Legibility-target:** for-orchestrator-synthesis

Every row reproduced, with the quoted messages, e.g. `# one file's records: 2 slow reads, expected 1`, `# U+009B left in the output`, `# < scholar.google.com`, `# egress/new.txt has no list in this test: …`. "Any grant gives every profile" fails both old and new. The fault limited to lines under 3000 bytes fails at the second `no_csi`, the 1200-line run.

**Evidence:** `$R3/deadline.log`, `$R3/scrub.log`, `$R3/egress.log`

---

## Claim 16: The sweep: 363 comment lines, 332 with text and 31 bare; 332 fail / 331 fail and 1 passes; bare lines pass; the one that passes is in `base.txt`, "which `base.txt` lists anyway"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:115-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 726 edits through the real composer with the case's comparison; bats itself was not run per edit, only on three representative edits.
**Legibility-target:** for-orchestrator-synthesis

Full re-run, not a sample: `332 text|s/#//|fail`, `331 text|s/#[[:space:]]*//|fail`, `1 text|…|pass`, `31 bare` pass for each edit. The passing line is `base.txt:56`; the same entry is live at `base.txt:79`.

**Evidence:** `$R3/sweep.log`, `$R3/egress.log`, `devcontainer-config/egress/base.txt:79`

---

## Claim 17: The timing table, and "earlier runs of nearly the same new files took 24, 44 to 117, and 137 seconds"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:126-134`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the author's past measurements, which cannot be recovered; "the same time as before" was supported for the first two files.
**Legibility-target:** for-orchestrator-synthesis

My runs of the changed cases, old against new: first-open 1.74-1.76 s against 1.77-1.85 s; egress 1.10-1.23 s against 1.13-1.34 s. The scrub case ran once each at load 9 to 14 and was too noisy to compare (21.6 s old, 10.7 s new). Whole files were not run, by instruction. Verifying would need the author's logs.

**Evidence:** `$R3/time.log`, `$R3/scrub.log`

---

## Claim 18a: "27, 224 and 116 tests … (one case was replaced, none added)"; the lint passes; `--probe` exits 3 with the quoted first line

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:138`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the lint and the probe; does not establish that the tests pass.
**Legibility-target:** for-orchestrator-synthesis

`grep -c '^@test'` gives 27, 224 and 116 at both 9a8113e2 and HEAD. The lint printed `144 test file(s) checked, no unstubbed network spawns.` and exited 0. The probe exited 3 with exactly the quoted line.

**Evidence:** `$R3/checks.log`

---

## Claim 18b: "`scripts/run-tests.sh` on the three files: … all pass, as before the change"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:138`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the whole-suite result only; the four changed cases do pass here.
**Legibility-target:** for-orchestrator-synthesis

Execution required, but this pass was told not to run the whole suites (paraphrased — no quote available because nothing was run). The final test gate's output would settle it.

**Evidence:** `test/cc-first-open.bats:1`, `test/cc-isolated-functions.bats:1`, `test/scripts/dev-cycle.bats:1`

---

## Claim 19: "the self-merge floor refuses an edit to docs/failure-patterns.md"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:142`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the path rule; the floor was not run on a trial edit.
**Legibility-target:** for-orchestrator-synthesis

`elif [[ … || "$1" == docs/failure-patterns.md || … ]]; then TRUTH_WHY="record"` (excerpt is one branch of the enclosing rule function; I did not read the rest of that function in full).

**Evidence:** `scripts/lib/dev-cycle-read.sh:1017`

---

## Claim 20: "stopped: slow ran once. Each loop has more to read, so a second call means it went on past the deadline, which the message in $OUT cannot show: the final check after the loops prints the same one." (with the comments "the script, named twice" and "one slow record: the next one must not be modelled")

**Location:** `test/cc-first-open.bats:55-59`, `test/cc-first-open.bats:242-248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three `stopped` calls; the later single-file launch has nothing more to read and does not use `stopped`.
**Legibility-target:** for-orchestrator-synthesis

The fixtures give two settings files, two hook records and one script named twice. Removing each check makes the matching test fail with its own label and `2 slow reads, expected 1`; the message grep alone still passes.

**Evidence:** `$R3/deadline.log`, `test/cc-first-open.bats:216-251`

---

## Claim 21: The egress case's comment: pinned names, "a new profile needs an arm", "composed alone, standing in for base", the "Not caught" list, "one real grant: base plus android gives those two lists and nothing else"

**Location:** `test/cc-isolated-functions.bats:718-757`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every comparison's ability to fail, including a failure inside the process substitution; does not cover dot-named files, which `*.txt` skips, or real grants of profiles other than android.
**Legibility-target:** for-orchestrator-synthesis

Each profile is copied to `alone/base.txt` and composed with an empty grant. A stray name, a missing arm and an over-wide grant each fail the case. A composer that errors on any grant leaves `firewall`'s output empty inside `<(…)`, and the final `diff`, the test's last command, then fails. The two "Not caught" edits do pass, and the full sweep found no other passing edit.

**Evidence:** `$R3/egress.log`, `$R3/sweep.log`

---

## Claim 22: "2040 nested layers, about as many as fit inside the cut, are removed entirely; a 80 KB line is cut"

**Location:** `test/scripts/dev-cycle.bats:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this fixture with its `> ` prefix; does not cover nests on lines longer than the cut.
**Legibility-target:** for-orchestrator-synthesis

`scrub` prints `> if mn.` for the 2040-layer line. The most that fit is 2044.

**Evidence:** `$R3/cpu.log`, `scripts/lib/dev-cycle-read.sh:114-131`

---

## Claim 23: "A scrub that gives up part way leaves the middle of a nest, the two bytes of U+009B" and "each line printed, with nothing left in it"

**Location:** `test/scripts/dev-cycle.bats:174`, `test/scripts/dev-cycle.bats:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers nests of `\xC2…\x9B…` as in these fixtures; `no_csi` does not look for other control sequences.
**Legibility-target:** for-orchestrator-synthesis

Each deletion removes the innermost pair, so a partial stop leaves `C2 9B` in the middle. All four planted stops gave `U+009B left in the output`. The real scrub yields `1200 > if .`, and `grep -cxF '> if .'` matches whole lines only.

**Evidence:** `$R3/scrub.log`, `$R3/cpu.log`

---

## Claim 24: "the run stays fast" still holds with 2040 layers; the 1200 lines take "1.2 to 1.4 s of CPU on a quiet machine and up to 4.7 s on a busy one"

**Location:** `test/scripts/dev-cycle.bats:167-173`, `test/scripts/dev-cycle.bats:183-185`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the present scrub's CPU use; does not establish the 50 s and 109 s figures for the older restart-per-layer algorithm (text this branch does not change).
**Legibility-target:** for-orchestrator-synthesis

The 2040-layer line took 0.003 s. The 1200 lines took 1.45 s user plus 0.04 s system on a loaded machine, inside the stated range and far below the 12 s limit.

**Evidence:** `$R3/cpu.log`

---

## Claim 25: Commit f08ccf43: the three changes as described; "Each was seen to fail on a copy with its fault planted, where the old test passed"

**Location:** commit `f08ccf43`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the described behaviour as it stands at HEAD; f08ccf43's own tree was not run.
**Legibility-target:** for-orchestrator-synthesis

The three descriptions match the diff, and the fail/pass pattern reproduced (Claim 15). The research doc it cites exists.

**Evidence:** `$R3/deadline.log`, `$R3/scrub.log`, `$R3/egress.log`

---

## Claim 26a: Commit 8c42039d: "The egress case again checks what base plus android composes to, which the replaced case did, and the single nested line goes from 1000 to 2040 …"; "the override log is on the self-merge floor"

**Location:** commit `8c42039d`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the content claims; the floor rule was read, not run.
**Legibility-target:** for-orchestrator-synthesis

Old and new both fail when any grant gives every profile. For the floor: `elif [[ "$lp" == docs/reviews/* ]] && ! ownfile "$lp" "$2" "$3"; then FLOOR_WHY=review`, and `override-log.md` does not carry the branch's stem (excerpt is one branch of the floor function; the rest was not read in full).

**Evidence:** `$R3/egress.log`, `$R3/scrub.log`, `scripts/lib/dev-cycle-read.sh:1098`

---

## Claim 26b: Commit 8c42039d: "Size: 366 code lines against main"

**Location:** commit `8c42039d`
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the number under the repo's own definition of code lines; the conclusion that the unit is under the ~400 cap still holds.
**Legibility-target:** for-author

`workflows/pr-prep.md` step 1a counts added plus removed lines "leaving out `docs/`". By that count the branch is **82** lines at 8c42039d and at HEAD, and 76 at f08ccf43. No other count I tried gives 366: tests plus the research doc is 245, and everything outside docs/reviews/ is also 245. Correct figure: 82.

**Evidence:** `workflows/pr-prep.md:86-93`; `git diff --numstat main...8c42039d -- ':!docs'` (worktree)

---

## Claim 26c: Commit 8c42039d: "Review pass 1 (rubric A1-A7, C1, C2, C4)"; "C3 (hidden profile files) declined in the rubric"

**Location:** commit `8c42039d`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Covers only the row IDs and the C3 disposition; the rubric file exists on the branch.
**Legibility-target:** for-orchestrator-synthesis

Checking needs the earlier pass's rubric, which this pass was told not to open (paraphrased — no quote available because the file was deliberately not read). The orchestrator can check it directly.

**Evidence:** the branch's code-review rubric under docs/reviews/ (listed by `git diff --stat`, not opened)

---

## Claim 27: Commit 862d8779: "correct two counts … in the research doc"

**Location:** commit `862d8779`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what changed; the first corrected count is confirmed by Claim 5, the second is the timing range in Claim 17.
**Legibility-target:** for-orchestrator-synthesis

The commit changes two lines: "base and the other seven had none" to "`base` and the other six had no exact list", and "from 24 to 117 seconds" to "24, 44 to 117, and 137 seconds".

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:15`, `docs/working/research-2026-12-23-three-test-gaps.md:134`

---

## Claims Requiring Attention

### Incorrect
- **Claim 26b** (commit `8c42039d`): the message says 366 code lines; pr-prep's own count gives 82. The cap is met either way. It sits in a commit message, so correcting it means a note in a later commit or the merge message, or a history rewrite.

### Stale
- None.

### Mostly Accurate
- **Claim 8b** (`docs/working/research-2026-12-23-three-test-gaps.md:31`): FP-142 is about who can replace a profile, not a list that is too wide; say "egress boundary".
- **Claim 13** (`docs/working/research-2026-12-23-three-test-gaps.md:51`, also `:78`): option 3 would need two exceptions; `base.txt:56` (`#   .frame.claudeusercontent.com`) is also a comment that is only an entry.

### Unverifiable
- **Claim 17** (`docs/working/research-2026-12-23-three-test-gaps.md:126-134`): needs the author's timing logs.
- **Claim 18b** (`docs/working/research-2026-12-23-three-test-gaps.md:138`): needs a full run of the three suites (the final gate).
- **Claim 26c** (commit `8c42039d`): needs the earlier rubric, which was off limits here.

## Goal-Alignment Note

- **Success criterion:** A code-fact-check report, structured per the skill, that gives every checkable claim in the diff a verdict.
- **Answered:** yes; related claims are grouped under one verdict where they agree.
- **Out of scope:** whole-suite runs, the earlier pass's reports in docs/reviews/, code quality. The hallucination log was not edited (the worktree is read-only for this pass, and no claim qualifies).
- **Escalate:** nothing blocking. The wrong size in 8c42039d (366, should be 82) needs the author's choice of where to correct it.
