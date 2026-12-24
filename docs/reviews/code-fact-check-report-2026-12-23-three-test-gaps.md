# Code Fact-Check Report

Commit: 862d8779

**Commit:** 862d8779
**Replication:** k=3

**Repository:** /workspace/.worktrees/wt-2026-12-23-three-test-gaps (branch test/three-test-gaps)
**Scope:** `git diff main...HEAD` without docs/reviews/, plus the messages of the three branch commits
**Checked:** 2026-12-23
**Total claims checked:** 36 (merged; r1 checked 35, r2 39, r3 31; claim 16 is split in two)
**Summary:** 29 verified, 3 mostly accurate, 0 stale, 1 incorrect, 3 unverifiable

**Provenance for every `executed` claim.** `R1` = `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-three-test-gaps/r1`. All runs were on 2026-12-23, 11:53 to 11:59 -08:00. `R1/base` is a copy of devcontainer-config, scripts, test/hooks, test/lib and the three bats files at 862d8779. The versions from 9a8113e2 sit beside them as `*.old.bats`. Each fault is planted in its own copy, `R1/<fault>`. Unless a claim says otherwise:

- Working directory: `R1`.
- Command: `timeout 200 bats -f '<case regex>' R1/<fault>/test/<file>[.old].bats`.
- Output: `R1/logs/<fault>-<file>[.old].log`.

| Fault copy | Old test exit | New test exit | New test's message |
|---|---|---|---|
| base (cc-first-open, cc-isolated-functions, dev-cycle) | 0, 0, 0 | 0, 0, 0 | none |
| f_rec: records-loop check removed | 0 | 1 | `one file's records: 2 slow reads, expected 1` |
| f_files: matched-files check removed | 0 | 1 | `the matched files: 2 slow reads, expected 1` |
| f_named: named-scripts check removed | 0 | 1 | `the named scripts: 2 slow reads, expected 1` |
| s_1201, s_2000, s_2039: scrub stops after that many deletions | 0 | 1 | `U+009B left in the output` |
| s_2040: scrub stops after 2040 | 0 | 0 | none (all layers are gone by then) |
| s_short: stops after 1201, lines under 3000 bytes only | 0 | 1 | `U+009B left in the output` |
| f_drop: 600 of the 1200 lines dropped (`logs/drop*.log`) | 0 | 1 | `600 of 1200 lines came out clean` |
| e_all: any grant gives every profile | 1 | 1 | last `diff` lists the extra names |
| e_die: any grant fails with no output | 1 | 1 | last `diff` fails |
| e_exit3: `--print-domains` prints all, then exits 3 (`logs/exit3*.log`) | 1 | 1 | `failed with status 3` |
| e_scholar: `#scholar.google.com` loses its `#` | 0 | 1 | `< scholar.google.com` |
| e_word: first comment line of vscode.txt loses its `#` (`logs/word*.log`) | 0 | 1 | case fails |
| e_base56: `#` and blanks removed at base.txt:56 | 0 | 0 | none (duplicate name) |
| e_new: `egress/new.txt` added | 0 | 1 | `egress/new.txt has no list in this test` |

No claim matches an entry in `docs/reviews/hallucination-patterns.md` for a fabricated symbol. Claim 30 is the same class as its "85 tests" and "2481 ok" entries: a wrong count in a commit message.

---

## Claim 1: "no new assertion fails on the present code. Each new assertion was run against a copy with its fault planted: it fails there, and the test as it was before passes there."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:3`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all new assertions against the present code and planted faults; does not establish what the author actually ran.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (claim 9) · r3=Verified (claim 1)
**Replicate annotations:** r2: "does not establish which unrecorded runs the author made." · r3: "does not establish that the rest of each suite passes. The android-grant check is not a gap the old test missed (Claim 15)."

The base run passes, and the three gaps are closed as described. "Each" is too broad in two places:
- The restored android grant has the row `| any grant gives every profile | fails | fails: ...` (`:111`), so the old test did not pass there.
- The exact-count assertion `[ "$n" -eq 1200 ]` (`test/scripts/dev-cycle.bats:190`) has no row of its own. In every scrub row, `no_csi` fails first. My f_drop fault shows it can fail, and the old test passes there.

Precise version: "Each assertion for the three gaps ...; the last android check restores one the old case had."

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:102-113`, `R1/logs/drop.log`, `R1/logs/e_all-cc-isolated-functions.old.log`

---

## Claim 2: "`fo_due` ... is true once the check has failed or its reads are past the deadline. It is called at the top of three loops ... A last call after the loops sets the same error message"; both deadline tests "check that message and that settings stay off"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:12-13`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all call sites of `fo_due`; does not establish that a single slow read is itself bounded.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 10) · r3=Verified (claim 2)
**Replicate annotations:** r2: "does not cover the separate `timeout` limits on the walks." · r3: "does not establish that a single slow read is interrupted (it is not)."

`fo_due() { [ "$SECONDS" -le "${FO_END:-$SECONDS}" ] || FO_ERR="${FO_ERR:-reading the matched files took longer ...}"; [ -n "$FO_ERR" ]; }` (`devcontainer-config/cc-first-open.sh:215`). The loop calls are at `:160` (`fo_jq`), `:277` and `:312` (`fo_scan`). The last call is `fo_due || true` at `:317`. I read both functions whole.

**Evidence:** `devcontainer-config/cc-first-open.sh:160`, `:215`, `:277`, `:312`, `:317`

---

## Claim 3: "`init-firewall.sh --print-domains` prints ... every line of `base.txt` and the granted profiles that is neither blank nor a comment, sorted, without duplicates. `CC_EGRESS_DIR` points it at another directory."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:14`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the composition; does not establish that an entry is well formed, which `parse_entry` checks later.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 11) · r3=Verified (claim 4)
**Replicate annotations:** r2: "does not establish that the printed lines are valid entries, which only `--print-entries` checks." · r3: "does not establish entry validity, which `parse_entry` checks later."

`grep -hvE '^[[:space:]]*(#|$)' "${files[@]}" | sort -u` (`devcontainer-config/init-firewall.sh:75`, last line of `compose_domains`). `EGRESS_DIR="${CC_EGRESS_DIR:-$EGRESS_DIR_DEFAULT}"` (`:45`). The base run exercises both.

**Evidence:** `devcontainer-config/init-firewall.sh:45-84`, `R1/logs/base-cc-isolated-functions.log`

---

## Claim 4: "`test/cc-isolated-functions.bats` pinned the exact names of `android.txt` only. `test/init-firewall-rules.bats` pins those of `claude-config.txt`, and checks some of `scholar.txt`'s names ... `base` and the other six had no exact list."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:15`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the reading where "the other six" are dotnet, lean, llm, python, rust and vscode; does not spell out that scholar also had no exact list, which the sentence before implies.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 12) · r3=Verified (claim 5)
**Replicate annotations:** r2: "does not mean the six were untested, since `init-firewall-rules.bats` also checks the llm port scope." · r3: "does not establish that the other six had no partial checks (dotnet, python, lean and llm have some)."

- claude-config: `[ "$added" = "$(printf '%s\t443\n' docs.anthropic.com docs.claude.com json.schemastore.org www.schemastore.org)" ]` (`test/init-firewall-rules.bats:442`).
- scholar: three `grep -qE` checks and `run ! grep -qE 'scholar\.google\.com'` (`:418`).
- dotnet and llm have only substring or entry checks (`test/cc-isolated-functions.bats:760-773`, `test/init-firewall-rules.bats:393-400`).

**Evidence:** `test/init-firewall-rules.bats:393-444`, `test/cc-isolated-functions.bats:669-773`

---

## Claim 5: "two long-line runs: one 80 KB line beside a line of 1000 nested sequences (now 2040), and 1200 lines of 1300 nested sequences. The second checked only the exit status."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the test at 9a8113e2 and at HEAD; does not cover the scrub case's other inputs.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 13) · r3=Verified (claim 6)
**Replicate annotations:** r2: "does not cover the smaller nested fixtures earlier in the same test." · r3: "Covers the fixtures and old assertions of these two runs only."

The diff changes `"\xC2" x 1000, "\x9B" x 1000` to `x 2040` beside `"x" x 80000`. The other run is `"\xC2" x 1300, "\x9B" x 1300, ".\n" for 1 .. 1200` (`test/scripts/dev-cycle.bats:185`). It was followed only by the status check before this branch.

**Evidence:** `test/scripts/dev-cycle.bats:177-190`

---

## Claim 6: Invariants: "No file outside `test/` and `docs/` changes"; "no real sleep for the new assertions"; "limits (12 s of CPU ..., 300 s for a hang) stay as they are"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:20-22`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the branch diff; does not mean the deadline test never sleeps (its older first part has `sleep 0.1` polls).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 14) · r3=Verified (claim 7)
**Replicate annotations:** r2: "does not say the first deadline test is free of sleep, since its earlier clock check still uses `sleep 0.1`." · r3: "the first deadline test still has its older real-clock wait before the new assertions."

`git diff --numstat main...HEAD` lists only docs/ and three test files. All three `stopped` calls follow `hold_clock`. `bounded() { timeout 300 bash -c 'ulimit -t 12 || exit 99; ...` is an unchanged context line.

**Evidence:** `test/cc-first-open.bats:230-250`, `test/scripts/dev-cycle.bats:173`

---

## Claim 7: "Failure-pattern grep: no matches found ... FP-139, FP-140 and FP-142 are about the egress lists being too wide in other ways."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:30-31`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the narrow grep, the class name and the three entries; does not establish that every wider-grep hit was read.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (claim 15b) · r3=Mostly accurate (claim 8b)
**Replicate annotations:** r2: "does not cover the commits they cite." · r3: "does not cover the commits they reference."

The narrow grep does return nothing, and `cause:vacuous-assertion` exists (20 entries). FP-139 and FP-140 fit the description. FP-142 does not: `symptom:share-dir-chowned-to-node-agent-can-replace-egress-profile` (`docs/failure-patterns.md:284`). It is about who can write the profile directory, not a list that is too wide. Precise version: "FP-139 and FP-140 are about lists being too wide; FP-142 is about the agent being able to replace a profile."

**Evidence:** `docs/failure-patterns.md:281-284`

---

## Claim 8: "A test that greps for the timeout message passes with any one loop check gone"; "The composer drops duplicates and always includes `base`. Composing `base` plus a profile therefore hides a stray name that `base` already grants"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:32-33`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each check removed alone and the composer's deduplication; does not cover two checks removed together.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 16) · r3=Verified (claim 9)
**Replicate annotations:** r2: "does not cover removing several checks together." · r3: "does not cover removing two checks at once."

The old test exits 0 on f_rec, f_files and f_named. The composer starts from `local profiles="base" extra p f` (`devcontainer-config/init-firewall.sh:56`) and ends in `sort -u`.

**Evidence:** `R1/logs/f_rec-cc-first-open.old.log`, `R1/logs/f_files-cc-first-open.old.log`, `R1/logs/f_named-cc-first-open.old.log`, `devcontainer-config/init-firewall.sh:55-76`

---

## Claim 9: "What changed", items 1 to 3, and "counting calls was the way the earlier research doc proposed"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:37-41`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three items, including "a scrub that stops at any smaller count is seen"; does not extend to counts of 2040 to 2044, which could still fit in a line under the cut.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 4) · r3=Verified (claim 10)
**Replicate annotations:** r2: "does not cover a stop at 2040 to 2043, the few counts that could still matter on a line that fits." · r3: "does not cover stops from 2040 up to the 2044 that fit, or sequences other than U+009B."

- A scrub that stops after 2039 is caught.
- The digest line for 2040 layers is 4088 bytes. 2044 layers make exactly 4096, and 2045 are cut, so "close to the most that fit" holds.
- "As the replaced case did" holds for added names. The old case used `comm -13`, so it saw only additions; the new `diff` also sees missing names.
- The earlier doc says `Counting the slow calls would do it.` (`docs/working/research-2026-12-23-clock-step-tests.md:151`).

**Evidence:** `R1/logs/s_2039-dev-cycle.log`, `scripts/lib/dev-cycle-read.sh:114-131`, `docs/working/research-2026-12-23-clock-step-tests.md:151`

---

## Claim 10: Option 3: "a ban on comment lines whose whole text is a name, with one exception: `#scholar.google.com`"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:51` (repeated at `:78`)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how many present comment lines consist only of a valid entry; does not affect the choice of option 5, whose stated reasons do not rest on this count.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate (claim 19) · r3=Mostly accurate (claim 13)
**Replicate annotations:** r2: "does not affect the choice of option 5." · r3: "does not change the choice of option 5, since option 3 only gets slightly worse."

Two present comment lines hold only a valid entry, not one: `#scholar.google.com` (`devcontainer-config/egress/scholar.txt:71`) and `#   .frame.claudeusercontent.com` (`devcontainer-config/egress/base.txt:56`). The second matches `ZONE_RE`. The rule as written would fail on the present `base.txt` unless it had a second exception or treated zones as not names. The doc mentions the second line itself at `:122`.

Command: `python3 -I R1/sweep.py R1/base`, exit 0.

**Evidence:** `devcontainer-config/egress/base.txt:56`, `devcontainer-config/egress/scholar.txt:71`, `R1/logs/sweep.log`

---

## Claim 11: The other rows of the match and decision tables, including "49 names" and option 2 "misses `#scholar.google.com`"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:72-94`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the name count, option 2's miss and the logic of the pruned rows; options other than 5 were not built, so their rows rest on reasoning.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 21) · r3=Verified (claim 14)
**Replicate annotations:** r2: "does not judge the soft-constraint marks. Option 3's exception count is Claim 19." · r3: "the cells for options 4 and 6 to 10 were checked by reasoning only."

- Names per profile are 7, 10, 4, 1, 3, 2, 2, 3, 14 and 3, which sum to 49 (paraphrased — no quote available because it is a count over ten files).
- `scholar.google.com` parses as a valid entry once its `#` is gone, so a shape rule passes it. No other comment line parses when only its `#` is removed.

**Evidence:** `R1/logs/sweep.log`, `devcontainer-config/init-firewall.sh:128-178`

---

## Claim 12: "What the pick does not catch: a lost `#` that leaves a blank line, and one that leaves an exact second copy of a name the same profile already lists. In both the allowlist is unchanged."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:96`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Complete for the present profiles; a future `##` comment that loses one `#` stays a comment and would also pass harmlessly (no such line exists now).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 22) · r3=Verified (claim 16)
**Replicate annotations:** r2: "does not cover a future `##` line, which would stay a comment after losing one `#` and also leave the allowlist unchanged." · r3: "bats itself was not run per edit, only on three representative edits."

e_base56 passes. The 31 bare lines compose to the same list.

**Evidence:** `R1/logs/e_base56-cc-isolated-functions.log`, `R1/logs/sweep.log`

---

## Claim 13: The planted-fault table, all ten rows

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:100-113`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every row reproduced with both versions of the test, on my own planting of each fault; only the affected cases were run, not the whole files.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 23) · r3=Verified (claim 15)
**Replicate annotations:** r2: "does not establish that the author's planted edits were identical." · r3: "'all pass' on the first row was not re-run for whole files."

Exit codes and messages match the doc in all ten rows (see the table at the top).

**Evidence:** `R1/logs/`, `R1/faults.py`

---

## Claim 14: The sweep: "363 in all", 332 with text and 31 bare; "all 332 fail", "331 fail, 1 passes", the one being `.frame.claudeusercontent.com` in `base.txt`

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:115-122`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** All 726 edits were checked with a model of the composer's filter, and three through the real case (e_scholar, e_base56, e_word); the author's own sweep was not rerun.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 24) · r3=Verified (claim 16)
**Replicate annotations:** r2: "does not establish that the author ran 726 bats runs, or their order against the last check." · r3: "bats itself was not run per edit, only on three representative edits."

`python3 -I R1/sweep.py R1/base` (exit 0) gives hash only: 332 fail, 31 bare pass. Hash and blanks: 331 fail, 1 passes (base.txt:56), 31 bare pass. The name is also listed at `devcontainer-config/egress/base.txt:79`.

**Evidence:** `R1/logs/sweep.log`, `devcontainer-config/egress/base.txt:56`, `:79`

---

## Claim 15: The time table, and "The changed cases take the same time as before"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:126-134`
**Type:** Performance
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the internal consistency of the table only; does not establish any figure.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable (claim 25) · r3=Unverifiable (claim 17)
**Replicate annotations:** r2: "does not establish the author's past figures or any whole-file time." · r3: "'the same time as before' was supported for the first two files."

These are past wall-clock measurements on a loaded machine. The old and new ranges for the changed cases overlap, so the sentence follows from the table. Verifying the figures would need timed reruns on a quiet machine.

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:128-134`

---

## Claim 16a: "27, 224 and 116 tests ... (one case was replaced, none added). `scripts/hermeticity-lint --root .` passes. `scripts/confine-tests.sh --probe` exits 3 with the first line ..."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:138`
**Type:** Configuration / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts, the lint and the probe's first line; my capture did not keep the probe's exit code, so "exits 3" is not independently confirmed.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 26a) · r3=Verified (claim 18a)
**Replicate annotations:** r2: "does not establish that the tests pass (Claim 26b)." · r3: "does not establish that the tests pass."

From the worktree at 11:53:
- `bats --count` gives 27, 224 and 116. 9a8113e2 has the same number of `@test` lines.
- The lint prints `144 test file(s) checked, no unstubbed network spawns.`, exit 0.
- The probe's first line matches the quoted text exactly.

**Evidence:** `R1/logs/lint.log`, `R1/logs/probe.log`

---

## Claim 16b: "`scripts/run-tests.sh` on the three files: ... all pass"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:138`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The changed cases pass here; the rest of the three files was not run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable (claim 26b) · r3=Unverifiable (claim 18b)
**Replicate annotations:** r2: "does not establish the other cases in the three files." · r3: "the four changed cases do pass here."

Execution is required, but the review brief rules out whole-suite runs. The final test gate settles this.

**Evidence:** `R1/logs/base-cc-first-open.log`, `R1/logs/base-cc-isolated-functions.log`

---

## Claim 17: "the self-merge floor refuses an edit to docs/failure-patterns.md, and the class ... already has many entries"

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:142`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the floor's rule for that path; does not cover the owner-approved merge path.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 27) · r3=Verified (claim 19)
**Replicate annotations:** r2: "does not judge whether an entry was owed." · r3: "the floor was not run on a trial edit."

`truthrule` has `|| "$1" == docs/failure-patterns.md || ... then TRUTH_WHY="record"`, and `floor` refuses when `truthrule` returns 0 (`scripts/lib/dev-cycle-read.sh:1095`). The class has 20 entries.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1008-1019`, `:1091-1108`

---

## Claim 18: "stopped: slow ran once. Each loop has more to read, so a second call means it went on past the deadline"

**Location:** `test/cc-first-open.bats:55`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all three uses of `stopped`; does not establish a bound on the time of one read.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 29) · r3=Verified (claim 20)
**Replicate annotations:** r2: "does not apply to the later one-file launch in the first test, which has nothing more to read and makes no `stopped` call. The 'final check' sets the message; the launch report prints it." · r3: "the later single-file launch has nothing more to read and does not use `stopped`."

The fixtures give two settings files (`a`, `b`), two hook records, and one script named twice. `FO_NAMED+=("$FO_T")` (`devcontainer-config/cc-first-open.sh:77`) does not deduplicate. With each check removed, the count is 2 and the failure carries that loop's own label.

**Evidence:** `test/cc-first-open.bats:52-59`, `:216-251`, `R1/logs/f_rec-cc-first-open.log`, `R1/logs/f_files-cc-first-open.log`, `R1/logs/f_named-cc-first-open.log`

---

## Claim 19: "which the message in $OUT cannot show: the final check after the loops prints the same one"

**Location:** `test/cc-first-open.bats:55-56`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message text; strictly, the final check sets `FO_ERR` and `fo_launch` prints it, which does not change the point.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 29) · r3=Verified (claim 20)
**Replicate annotations:** r2: "does not apply to the later one-file launch in the first test, which has nothing more to read and makes no `stopped` call. The 'final check' sets the message; the launch report prints it." · r3: "the later single-file launch has nothing more to read and does not use `stopped`."

`fo_due || true  # an overrun in the last file, record or script is reported too` (`devcontainer-config/cc-first-open.sh:317`). The old tests, which grep only for the message, pass on all three faults.

**Evidence:** `devcontainer-config/cc-first-open.sh:215`, `:317`, `R1/logs/f_named-cc-first-open.old.log`

---

## Claim 20: "the script, named twice, slow to hash"

**Location:** `test/cc-first-open.bats:248`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `fo_rec` stand-in and the added `hold_clock` reset; does not exercise the real hashing.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 30) · r3=Verified (claim 20)
**Replicate annotations:** r2: "does not test the real `fo_cmd` or `fo_rec` under load." · r3: "the later single-file launch has nothing more to read and does not use `stopped`."

`fo_rec() { [[ "$1" != *a.sh ]] || slow; FO_REC+=(x); }` is slow only for `a.sh`, which the settings fixture names in two hooks. f_named counts 2.

**Evidence:** `test/cc-first-open.bats:237-250`, `R1/logs/f_named-cc-first-open.log`

---

## Claim 21: "each profile's names are pinned here: a deliberate change to a list changes this case with it, and a new profile needs an arm"

**Location:** `test/cc-isolated-functions.bats:719-721`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers files matched by `egress/*.txt`; does not cover a dot-named profile file, which the glob skips.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 31) · r3=Verified (claim 21)
**Replicate annotations:** r2: "does not cover hidden files or a future `##` line (see Claims 18 and 22)." · r3: "does not cover dot-named files, which `*.txt` skips, or real grants of profiles other than android."

e_new fails through the `*) echo "egress/$p.txt has no list in this test...` arm. e_scholar and e_word fail through `[ "$got" = "$want" ]`.

**Evidence:** `test/cc-isolated-functions.bats:718-758`, `R1/logs/e_new-cc-isolated-functions.log`, `R1/logs/word.log`

---

## Claim 22: "Each profile is composed alone, standing in for base, so a name base also grants still shows"

**Location:** `test/cc-isolated-functions.bats:721-722`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the composition and a non-zero composer exit; does not check that names are valid entries.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 31) · r3=Verified (claim 21)
**Replicate annotations:** r2: "does not cover hidden files or a future `##` line (see Claims 18 and 22)." · r3: "does not cover dot-named files, which `*.txt` skips, or real grants of profiles other than android."

`cp "$f" "$TEST_TMPDIR/alone/base.txt"`, then `CC_EGRESS_DIR="$TEST_TMPDIR/alone" CC_EGRESS_PROFILE_FILE=/dev/null`. The real `base.txt` is not in that directory. A composer that prints everything but exits 3 also fails the case (`failed with status 3`), because the sourced `cc-isolated.sh` sets `pipefail` (`devcontainer-config/cc-isolated.sh:83`).

**Evidence:** `test/cc-isolated-functions.bats:748-753`, `R1/logs/exit3.log`

---

## Claim 23: "Not caught, because the allowlist stays the same: a lost `#` that leaves a blank line or an exact second copy of a name the same profile lists"

**Location:** `test/cc-isolated-functions.bats:723-724`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Same as claim 12: complete for the present profiles, with the harmless `##` case as the residue.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 22) · r3=Verified (claim 21)
**Replicate annotations:** r2: "does not cover a future `##` line, which would stay a comment after losing one `#` and also leave the allowlist unchanged." · r3: "does not cover dot-named files, which `*.txt` skips, or real grants of profiles other than android."

`sort -u` drops an exact copy, and the `grep -v` pattern drops blank lines (`devcontainer-config/init-firewall.sh:75`). e_base56 passes.

**Evidence:** `R1/logs/e_base56-cc-isolated-functions.log`, `R1/logs/sweep.log`

---

## Claim 24: "Last, one real grant: base plus android gives those two lists and nothing else"

**Location:** `test/cc-isolated-functions.bats:725`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers extra or missing names for the android grant, and a composer that fails with no output; a non-zero exit after full output on this grant alone would be lost in the process substitution. Other profiles' real grants are not compared exactly.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 32) · r3=Verified (claim 21)
**Replicate annotations:** r2: "does not detect a non-zero exit from this last `firewall` call when its output is right, because a process substitution's status is lost, and does not cover other profiles' real grants." · r3: "does not cover dot-named files, which `*.txt` skips, or real grants of profiles other than android."

`diff <(firewall | LC_ALL=C sort) <(LC_ALL=C sort -u "$TEST_TMPDIR"/alone/{base,android}.names)` is the last command, so its status decides the test. e_all and e_die both fail it.

**Evidence:** `test/cc-isolated-functions.bats:756-757`, `R1/logs/e_all-cc-isolated-functions.log`, `R1/logs/e_die-cc-isolated-functions.log`

---

## Claim 25: "2040 nested layers, about as many as fit inside the cut, are removed entirely; a 80 KB line is cut"

**Location:** `test/scripts/dev-cycle.bats:167`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this line's shape with its `> if m` prefix; a longer prefix would lower how many layers fit.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 33) · r3=Verified (claim 22)
**Replicate annotations:** r2: "does not cover other nested sequence types at that depth." · r3: "does not cover nests on lines longer than the cut."

The cut is `substr($_, 0, 4096) ... if length($_) > 4096` (`scripts/lib/dev-cycle-read.sh:119`). 2040 layers make 4088 bytes and scrub to `> if mn.`. The most that fit is 2044.

Command: `bash scrub.sh < in.2040`, cwd `R1/p`, 11:57. The input files are kept there; the scrub output was not saved to a file, but the base bats log confirms the result.

**Evidence:** `scripts/lib/dev-cycle-read.sh:114-131`, `R1/logs/base-dev-cycle.log`

---

## Claim 26: "the run stays fast"; "On these 1200 lines the scrub took 1.2 to 1.4 s of CPU on a quiet machine"

**Location:** `test/scripts/dev-cycle.bats:168-172` and `:182-184`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the present scrub at 2040 layers and on the 1200 lines; the older figures (4.7 s busy, 50 s and 109 s for the old algorithm) are unchanged text and were not rerun.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 35) · r3=Verified (claim 24)
**Replicate annotations:** r2: "does not re-establish the unchanged comment's '1.2 to 1.4 s' quiet figure or its 50 s and 109 s figures." · r3: "does not establish the 50 s and 109 s figures for the older restart-per-layer algorithm (text this branch does not change)."

The scrub alone used about 0.01 s of CPU on the 2040-layer line. It used 1.35 s user plus 0.02 s system on the 1200 lines, at load average 15.7. Both are far under the 12 s limit. The timings were printed to the terminal, not saved to a file.

**Evidence:** `scripts/lib/dev-cycle-read.sh:122-129`, `R1/logs/base-dev-cycle.log`

---

## Claim 27: "A scrub that gives up part way leaves the middle of a nest, the two bytes of U+009B"

**Location:** `test/scripts/dev-cycle.bats:174`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers nests of U+009B, which both runs use; does not cover leftovers of other control sequences.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 34) · r3=Verified (claim 23)
**Replicate annotations:** r2: "does not make `no_csi` a check for other control sequences." · r3: "`no_csi` does not look for other control sequences."

Deletion works from the inside out, so any `\xC2`×k `\x9B`×k remainder with k ≥ 1 holds `\xC2\x9B` in its middle. Stops at 1201, 2000 and 2039 are all reported.

**Evidence:** `R1/logs/s_1201-dev-cycle.log`, `R1/logs/s_2000-dev-cycle.log`, `R1/logs/s_2039-dev-cycle.log`

---

## Claim 28: "each line printed, with nothing left in it"

**Location:** `test/scripts/dev-cycle.bats:189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count of exact `> if .` lines; does not check their order or place in the digest.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 36) · r3=Verified (claim 23)
**Replicate annotations:** r2: "does not check their order or what else the digest prints." · r3: "`no_csi` does not look for other control sequences."

`grep -cxF '> if .'` matches whole lines. The base run counts 1200. With 600 lines dropped, the case fails with `600 of 1200 lines came out clean`.

**Evidence:** `test/scripts/dev-cycle.bats:185-190`, `R1/logs/drop.log`

---

## Claim 29: Commit f08ccf43: the three bullets, and "Each was seen to fail on a copy with its fault planted, where the old test passed"

**Location:** commit `f08ccf43` (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the three gaps, with "each" read as the three places; the tests were run at HEAD, not at f08ccf43 itself.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 2) · r3=Verified (claim 25)
**Replicate annotations:** r2: "does not establish what the author ran, or the base-plus-android check added in the next commit." · r3: "f08ccf43's own tree was not run."

All three places reproduce: old exit 0, new exit 1.

**Evidence:** `R1/logs/`

---

## Claim 30: Commit 8c42039d: "Size: 366 code lines against main"

**Location:** commit `8c42039d` (message)
**Type:** Configuration
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count at that commit by the documented command; does not establish where 366 came from.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Incorrect · r2=Incorrect (claim 5) · r3=Incorrect (claim 26b)
**Replicate annotations:** r2: "does not suggest the size gate was breached, since both figures are under 400." · r3: "the conclusion that the unit is under the ~400 cap still holds."

pr-prep step 1a's command leaves out docs/: `git diff --numstat "$BASE"...HEAD -- ':(top)' ':(top,exclude)docs/' ...` (`workflows/pr-prep.md:91`). It gives **82** at 8c42039d and at HEAD, and 76 at f08ccf43. Other ways of counting do not give 366 either: 245 with docs but without docs/reviews, and 1179 with everything. The unit is well under the 400-line cap, so no gate result changes. The message is in history; the right number can go in the next commit or the merge message.

Command run from the worktree at about 11:57, exit 0. Its output was not saved to a file; the command above reproduces it.

**Evidence:** `workflows/pr-prep.md:86-92`

---

## Claim 31: Commit 8c42039d: "The egress case again checks what base plus android composes to ... and the single nested line goes from 1000 to 2040 sequences, so a scrub that stops at any smaller count is seen"

**Location:** commit `8c42039d` (message)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both behaviours; does not cover the pass and rubric references (claim 32).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 3) · r3=Verified (claim 26a)
**Replicate annotations:** r2: "does not establish an exit-status check on that last call, which the old case had (`[ '$status' -eq 0 ]`)." · r3: "the floor rule was read, not run."

A stop at 2039 fails the case, and e_all fails the restored check.

**Evidence:** `R1/logs/s_2039-dev-cycle.log`, `R1/logs/e_all-cc-isolated-functions.log`

---

## Claim 32: Commit 8c42039d: "Review pass 1 (rubric A1-A7, C1, C2, C4)"; "C3 (hidden profile files) declined in the rubric"

**Location:** commit `8c42039d` (message)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Scope:** Nothing checked beyond the rubric file being in the diff.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable (claim 6b) · r3=Unverifiable (claim 26c)
**Replicate annotations:** r2: "does not establish anything about its rows." · r3: "the rubric file exists on the branch."

My instructions bar opening the earlier pass's reports. The orchestrator can check these IDs against `docs/reviews/code-review-rubric-2026-12-23-three-test-gaps.md`.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-23-three-test-gaps.md`

---

## Claim 33: Commit 8c42039d: "the override log is on the self-merge floor"

**Location:** commit `8c42039d` (message)
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the floor's rule for the path; `build-loop.sh --check` was not run.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 6a) · r3=Verified (claim 26a)
**Replicate annotations:** r2: "does not establish that this branch passes the floor." · r3: "the floor rule was read, not run."

`elif [[ "$lp" == docs/reviews/* ]] && ! ownfile "$lp" "$2" "$3"; then FLOOR_WHY=review` (`scripts/lib/dev-cycle-read.sh:1098`). Its sentence is `only an added review named STEM.md or NAME-STEM.md lands` (`:1122`), so an edit to `override-log.md` is refused.

**Evidence:** `scripts/lib/dev-cycle-read.sh:1091-1128`

---

## Claim 34: Commit 862d8779: "correct two counts ... in the research doc"

**Location:** commit `862d8779` (message)
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the commit changes; does not establish that a fix-drift check found them.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Verified · r2=Verified (claim 7) · r3=Verified (claim 27)
**Replicate annotations:** r2: "does not establish the timing figures (Claim 25)." · r3: "the first corrected count is confirmed by Claim 5, the second is the timing range in Claim 17."

The commit changes two lines: "base and the other seven had none" to "`base` and the other six had no exact list", and "from 24 to 117 seconds" to "24, 44 to 117, and 137 seconds".

**Evidence:** `docs/working/research-2026-12-23-three-test-gaps.md:15`, `:134`

---

## Claim 35: "A deliberate change to an egress profile now needs the same change in the test case … Its failure prints the difference."

**Location:** `docs/working/research-2026-12-23-three-test-gaps.md:147`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers changes to the names a profile grants; does not apply to comment-only edits, which need no test change, or to a new profile, whose failure prints a "has no list" message.
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=— · r2=Verified (claim 28) · r3=— · single-replicate detection
**Replicate annotations:** none

The failure prints `egress/scholar.txt (< grants, > listed here):` and then `< scholar.google.com`.

**Evidence:** `test/cc-isolated-functions.bats:753`, `$S/probe.out` (e1)

---

## Claims Requiring Attention

### Incorrect
- **Claim 30** (commit `8c42039d`): "Size: 366 code lines against main" is wrong. pr-prep step 1a's command gives 82. Put the right number in the next commit or the merge message.

### Stale
- None.

### Mostly Accurate
- **Claim 1** (`docs/working/research-2026-12-23-three-test-gaps.md:3`): "Each new assertion ... the test as it was before passes there" does not hold for the restored android grant (the doc's own table says "fails"). The 1200-line count also has no fault row of its own.
- **Claim 7** (`docs/working/research-2026-12-23-three-test-gaps.md:31`): FP-142 is about the agent being able to replace a profile, not a list that is too wide.
- **Claim 10** (`docs/working/research-2026-12-23-three-test-gaps.md:51`, `:78`): option 3 needs two exceptions, since `base.txt:56` is also a comment line holding only a valid entry. The decision is unaffected.

### Unverifiable
- **Claim 15** (`docs/working/research-2026-12-23-three-test-gaps.md:126-134`): past timings; needs timed reruns on a quiet machine.
- **Claim 16b** (`docs/working/research-2026-12-23-three-test-gaps.md:138`): "all pass" for the whole files; needs the final test gate.
- **Claim 32** (commit `8c42039d`): rubric IDs; needs a look at the pass-1 rubric, which I was told not to open.

## Escalations

None blocking. r1, r2 and r3 each found the wrong size in commit 8c42039d's message (claim 30) and left its correction to the author.

## Verdict stability

- Clusters: 36. The text, evidence and numbering of claims 1 to 34 are r1's; each names the matching claims of r2 and r3.
- All reporting replicates agreed: 35.
- Disagreed: 1
- Claim 1: r1=Mostly accurate · r2=Mostly accurate · r3=Verified
- Agreement rate: 97%.
