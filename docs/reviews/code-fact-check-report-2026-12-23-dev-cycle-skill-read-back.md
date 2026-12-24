**Commit:** 26e12c37

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-23-dev-cycle-skill-read-back
**Scope:** branch diff main...HEAD (025837a9..26e12c37, 3 files, 158 insertions) and the commit message
**Replication:** k=1 (loop pass, decision 031)
**Checked:** 2026-12-23 (runs at 2026-12-24T03:59Z to 04:03Z)
**Total claims checked:** 32
**Summary:** 25 verified, 6 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

Abbreviations:
- `RD` = `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md`
- `DS` = `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md`
- `SK` = `skills/dev-cycle/SKILL.md`
- `BT` = `test/scripts/build-loop-orchestrator.bats`
- `W` = the worktree
- `F` = `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-dev-cycle-skill-read-back/fc1` (raw output)

The three design scripts one level above `F` are byte-identical to the design's appendix blocks (compared by script). No claim matches a pattern in `docs/reviews/hallucination-patterns.md`, and none qualifies for a new entry there.

---

## Claim 1: "`skills/dev-cycle/SKILL.md` is 133,843 bytes (133,767 characters) at 025837a9, and the image's copy ... has the same size"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:12`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the size and byte identity of the two files; does not mean the image holds the new rule (it does not until a release).
**Legibility-target:** the cycle filing the watch

`wc` gives 133767 characters and 133843 bytes for both, and `cmp` finds them identical (paraphrased — no quote available because the claim is about file size, not a snippet).

**Evidence:** `skills/dev-cycle/SKILL.md:1`, `/opt/claude-workflows/skills/dev-cycle/SKILL.md:1`

---

## Claim 2: "A summary puts back its first 60,000 characters, which now end inside step 4 ... On older Claude Code versions it was 20,000."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers cuts seen in transcripts from 2026-12-02 on and the current file's offsets; does not establish where a future version cuts.
**Legibility-target:** the cycle filing the watch

Cuts were 20000 on 2.1.334 to 2.1.337 and 60000 on 2.1.347 to 2.1.357. At 025837a9, `### 4. Claim spot-check` starts at character 57,986 and `### 4b.` at 60,513. At HEAD they start at 58,981 and 61,508, so the cut is still in step 4 (paraphrased — no quote available because these are computed offsets). The day's logged cuts show `## Done` as the last heading, because those sessions held an older, shorter copy.

**Evidence:** `skills/dev-cycle/SKILL.md:685-719`; `python3 -I ctx2.py W 2026-11-20`, cwd `F`, exit 0, 2026-12-24T04:02Z, `F/ctx2-all.log`, `F/more.log`

---

## Claim 3: "The Rules ... start at character 1,323. The Wait paragraph is the file's last, and its last sentence occurs once"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:13` (also `:20`)
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** 1,323 is the offset before this branch (HEAD: 2,318); covers exact-text occurrences, not paraphrases of the sentence.
**Legibility-target:** reviewers

The file ends ``"Answer, then start `/loop /dev-cycle` again." Never poll for an answer.`` (`skills/dev-cycle/SKILL.md:1603`). A whitespace-normalised search finds that sentence once, before and after the change.

**Evidence:** `skills/dev-cycle/SKILL.md:32`, `skills/dev-cycle/SKILL.md:1589-1603`

---

## Claim 4: the suite pins the skill by section through `sect`; `ctx2.py`'s marker words are unchanged; no record field and no reference file is added

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:14,21-22`
**Type:** Architectural / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this diff only; not every pinned sentence goes through `sect` (the new Wait checks use `awk`).
**Legibility-target:** reviewers

`sect() { awk -v h="$1" '$0 == h { on = 1; next } ...` is at `BT:24`. `SK:11` still reads "The outer loop. The inner loop". The diff touches three files, with no `references/` path and no record-template line (paraphrased — no quote available because it concerns absence).

**Evidence:** `test/scripts/build-loop-orchestrator.bats:24`, `skills/dev-cycle/SKILL.md:11`

---

## Claim 5: "run over 2026-12-23 alone, found 8 summaries that cut the skill and were followed by an iteration on the cut copy. Part of the file was read back after 2 of them."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:16`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the local-date record day 2026-12-23 as of 03:59Z (the eighth summary is stamped 2026-12-24T02:45 UTC); does not establish that either read-back was complete.
**Legibility-target:** the cycle filing the watch

Output: `compactions that cut the skill: 14 ; with an iteration starting on the cut copy: 8 ; of those, part of the file read back: 2` (`F/ctx2-2026-12-23.log`). The two first reads came at 0.0 and 26.9 minutes.

**Evidence:** `python3 -I ctx2.py W 2026-12-23`, cwd `F`, exit 0, 2026-12-24T03:59Z, `F/ctx2-2026-12-23.log`

---

## Claim 6: "The commits since the design's last reading (ecc696df) changed only the merge entry's "Open points" line and its neighbours in step 7."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26`
**Type:** Staleness / Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the "changed only ... in step 7" half; the sentence before it ("Yes, all of them" still exist) is Verified in Claim 7.
**Legibility-target:** the author

`git diff ecc696df 025837a9 -- skills/dev-cycle/SKILL.md` has four hunks, and two are outside step 7:
- **Step 10's dispatch bullet**, which now reads "whose answer carries a note for the loop or is a merge entry's [3]" and "a bare [3] asks for what its row says".
- **The Final message paragraph**, which now reads "entries marked, with their open points and anything not checked, if any".

Step 10 is one of the steps the rule names. Neither change moves an occasion, so the conclusion holds. Precise version: "changed step 7's merge entry (the Open points line and its neighbours), one dispatch bullet in step 10 and the final message's list; no step the rule names moved."

**Evidence:** commits cbab1902d..eaa51de48; `skills/dev-cycle/SKILL.md:1521-1522`, `skills/dev-cycle/SKILL.md:1580`

---

## Claim 7: the table of steps, and "the rule sits between the intro and `## Rules`, and ends at character 2,316"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26-36`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers existence and order; the step 10 wait happens only when the `1.` line reads `running at`.
**Legibility-target:** reviewers

- **Headings:** they stand at `SK:866`, `:1223` and `:1488`.
- **Step 9:** "A run still going 2700 s (45 minutes)" (`SK:1301`) comes before "Then land WT's branch" (`SK:1421`).
- **Step 10:** "now wait for the check inside this iteration" (`SK:1547`) and "Land as step 9 does (1 to 4), always".
- **The rule:** it spans characters 1,323 to 2,316.

**Evidence:** `skills/dev-cycle/SKILL.md:20-32`, `:1301`, `:1421`, `:1546-1575`

---

## Claim 8: the list of changes from the design's text (failed read-back is a stop; the stop points to the Rules; "a summary's own mention" is new; the wakeup sentence gives its reason), with the reasons citing H2 and S3

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:38-44`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers completeness against section 6's quoted rule and wakeup bullet; two details of the list are Claims 9 and 10.
**Legibility-target:** the owner reading the merge entry

A phrase-by-phrase comparison finds no unlisted change to the rule or the wakeup sentence. The design ends "If the file cannot be read, stop." (`DS`, section 6). The skill adds "or the last sentence did not come", "(the Rules)" and "the final message says that the skill's text was cut" (`SK:29-30`). H2 reads "fails closed and loudly" (`docs/constraints.md:6`), and S3 reads "one source of truth per rule ... never restated" (`:17`).

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` section 6 (from line 285), `skills/dev-cycle/SKILL.md:20-30`, `docs/constraints.md:6,17`

---

## Claim 9: "The design had them in one of about 75 words. The occasions are the same."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:43`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the word count of the design's sentence; the six occasions are indeed identical.
**Legibility-target:** the author

The design's sentence "Before your first action after any summary, ... since the last summary." is 63 words by a whitespace split (paraphrased — no quote available because it is a computed count). Precise version: "about 60 words".

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` section 6, `F/more.log`

---

## Claim 10: "The rule says "as line ranges" and gives no size", listed under "What I changed from the design's text"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers whether this is a change; the bullet's statements about the rule and the design's expectation are true.
**Legibility-target:** the owner reading the merge entry

It is not a change. The design's rule already reads "as line ranges with no gap between them, all in one message", also with no size, and the skill keeps those words (`SK:26`). What differs is the design's stated reason: "about 26,000 tokens, over what one Read returns". Precise version: "Kept from the design: ...; its reason did not hold here."

**Evidence:** `docs/working/research-2026-12-22-dev-cycle-skill-split-design.md` section 6, `skills/dev-cycle/SKILL.md:26`

---

## Claim 11: "29 of 29 in the design"; "no such wakeup has been seen after 2.1.337"; "`wake.py` ... still shows none since 2026-12-10"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:44`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers transcripts on this machine as of 03:59Z; does not establish what `/loop /dev-cycle` adds on the current version.
**Legibility-target:** the cycle filing the watch

At the design's cutoff: 6 + 7 scheduled + 16 typed = 29, all `FULL dev-cycle`. Now it is 46 of 46. `scheduled /loop ('2026-11-25', '2.1.332') ('2026-12-10', '2.1.337')` is the last-seen line.

**Evidence:** `python3 -I wake.py` (`F/wake.log`) and `python3 -I wake.py 2026-12-23T08:00:00` (`F/more.log`), cwd `F`, exit 0, 03:59Z and 04:02Z; `DS:35`

---

## Claim 12: "one Read of the installed copy from step 4b's heading (line 707) returned everything to the last sentence"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Reproduced in this reviewer's session, not observed in the author's; other models, versions or a longer file may page.
**Legibility-target:** reviewers

`### 4b.` is line 707 of the installed file. My single Read from offset 707 with no limit returned lines 707 to the end, "Never poll for an answer." included. Medium only because the author's own Read was not seen.

**Evidence:** Read tool, `/opt/claude-workflows/skills/dev-cycle/SKILL.md:707-1589`, 2026-12-24T04:00Z (tool call with no exit code; output not saved to a file)

---

## Claim 13a: the searches and "Nothing gives bare `/dev-cycle` as a wakeup's prompt ... decision log row 72 already say `/loop /dev-cycle`"; the skill's other "wakeup" uses name no prompt

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:51-54`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the repeated `git grep` with the stated exclusions; the excluded directories were not searched. "Other uses" means those outside the Wait paragraph.
**Legibility-target:** reviewers

No instruction gives the bare form. The design and its brief mention it only as an observed fact, and `docs/roadmap.md:139` proposes `claude -p "/dev-cycle"` from host cron, which is not a wakeup. Row 72 has "one full cycle per iteration under `/loop /dev-cycle`" (`docs/decisions/log.md:95`). `SK:1295` and `SK:1547` both say "never by a wakeup".

**Evidence:** `docs/decisions/log.md:95`, `skills/dev-cycle/SKILL.md:4`, `:1295`, `:1547`, `:1602-1603`

---

## Claim 13b: "The skill is the only place that describes this behaviour"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:55`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers descriptions of wakeup loading and the cut; the skill is the only place that *instructs* the prompt.
**Legibility-target:** the author

The roadmap's Done line also describes it: "a `/loop` wakeup adds no copy, and after a summary only its first 60,000 characters return" (`docs/roadmap.md:532`). It agrees with the new form, so "nothing else changed" stands. Precise version: "the only place that tells a session what to do".

**Evidence:** `docs/roadmap.md:532`, `docs/working/idea-log.md:549`

---

## Claim 14: the FP-082, FP-106, FP-152, FP-156 and FP-163 descriptions; "whether the image holds the file is the installer's own test"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:59-62`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The installer tests cover the `skills` directory and the image copy with stubs; none names `skills/dev-cycle/SKILL.md`.
**Legibility-target:** reviewers

FP-082, FP-106 and FP-156 carry `cause:vacuous-assertion`. FP-152 is `sed-range-runs-past-file-into-concatenated-siblings-heading`, and FP-163 is `all-tests-relocate-the-subject-so-real-default-is-untested`. The installer side is `[ -d "$root/devcontainer-config/claude-home/skills" ]` (`test/cc-isolated-functions.bats:940`).

**Evidence:** `docs/failure-patterns.md:225,249,295,299,306`, `test/cc-isolated-functions.bats:826-840,939-962`

---

## Claim 15: "`scripts/confine-tests.sh --probe` exits 3 here. Its first line: ..."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:64`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the probe and the hermeticity lint (exit 0, "146 test file(s) checked, no unstubbed network spawns"); I did not rerun the full `scripts/run-tests.sh`.
**Legibility-target:** reviewers

Exit 3; the first line is word for word as quoted.

**Evidence:** `scripts/confine-tests.sh --probe` and `scripts/hermeticity-lint --root .`, cwd `W`, exits 3 and 0, 2026-12-24T04:01Z (about), `F/probe.log`, `F/lint.log`

---

## Claim 16: "about 40 lines. The skill is not an enforcement file by `hooks/live-verify-gate.sh`'s patterns"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:68`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this hook's two patterns; the skill is still gate code for the merge gate.
**Legibility-target:** reviewers

14 + 27 = 41 lines outside the research doc. The patterns begin `enforcement='^devcontainer-config/(` (`hooks/live-verify-gate.sh:116`) and `host_tools='^devcontainer-config/(`.

**Evidence:** `hooks/live-verify-gate.sh:116-124`

---

## Claim 17: "Each change below was made to the skill by a script, and the test named went red"

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:70-78`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Every listed change was reproduced, each of the six occasions and the three step headings separately; four clauses the table does not list can go with both tests green (Claim 28).
**Legibility-target:** reviewers

In a scratch clone at 26e12c37 the unchanged file passes both tests. Each listed change turned exactly the named test red, with a message naming its subject.

**Evidence:** `timeout 550 python3 ../mut.py` (runs `bats -f 'brief 2026-12-23-dev-cycle-skill-read-back' test/scripts/build-loop-orchestrator.bats` per change), cwd `F/c1`, exit 0, 2026-12-24T04:00:24Z to 04:01:14Z, `F/mut.log`

---

## Claim 18: the restated "It did not work if" test and steps 1 to 4 for running it

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:82-89`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement with the design's test, the command, the list's position and fields; does not establish that the 6-summary threshold is well chosen.
**Legibility-target:** the cycle filing the watch

The condition matches the design's: first 6, on a cut copy, within 5 minutes of the first response, last heading to end. The command runs as written. `print(sorted(ev))` is followed by exactly two more prints, so "last but two" is right, and its tuples hold the six fields in the order given. `other` is the script's fallback for a command with no `N,Mp` range.

**Evidence:** `DS` section 6 and Appendix B; `python3 -I ctx2.py W 2026-12-23`, cwd `F`, exit 0, 2026-12-24T03:59Z, `F/ctx2-2026-12-23.log`

---

## Claim 19: "The script prints counts, times and headings only."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:91`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what is printed; the intended point, that no conversation text is printed, holds in all my runs.
**Legibility-target:** the cycle filing the watch

It also prints read ranges (which step 3 of the same list relies on), Claude Code versions, model names and iteration names. It writes `ctx2.json` to the current directory too: `json.dump(out,open('ctx2.json','w'))`. Precise version: "no conversation text: only counts, times, headings, line ranges, versions and iteration names".

**Evidence:** `DS` Appendix B, `F/ctx2-2026-12-23.log`, `F/ctx2-all.log` (runs as in Claims 5 and 2)

---

## Claim 20: "If it says "cannot tell", the test has no result and the script needs repair."

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:91` (repeated at `:114`)
**Type:** Error-handling
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** "No result" holds for all three "cannot tell" exits; "needs repair" holds for two of them.
**Legibility-target:** the cycle filing the watch

The third exit is `if not days: sys.exit('cannot tell: no cycle record on or after that day')`. It fires on a healthy script whenever DAY has no record yet. That is the normal state when the watch is filed on release day with DAY set to the day after. I reproduced it with DAY 2026-12-24. Followed literally, line 114 would file a false repair item. Missing qualifier: "unless it says 'no cycle record on or after that day', which means run it again later". The design's own watch text has the same gap.

**Evidence:** `DS` Appendix B; `python3 -I ctx2.py W 2026-12-24`, cwd `F`, exit 1, 2026-12-24T04:03Z (about), `F/day24.log`

---

## Claim 21: "about 9 days"; the "For the dev cycle" outcomes, option 10, and the interim

**Location:** `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:91,109-117`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the design; does not predict the actual rate.
**Legibility-target:** the cycle filing the watch

The design has "Six such compactions take about 56 iterations, or 9 days", "If it fails, build option 10, the hook ... and do not build unit 2", and the same interim and the same two facts to note in its own "For the dev cycle" items 2 and 3.

**Evidence:** `DS` section 6 and "For the dev cycle" (from line 328)

---

## Claim 22: "A long conversation is summarized without warning, and then only the first part of this skill comes back."

**Location:** `skills/dev-cycle/SKILL.md:20-21`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every skill put-back seen since 2026-12-02 (31 cuts, all at 20,000 or 60,000); "without warning" was not separately tested.
**Legibility-target:** the orchestrator session

See Claim 2. The file is 134,897 characters, well over either cut.

**Evidence:** `F/more.log` (run as in Claim 2)

---

## Claim 23: the named occasions, and "this skill's last sentence, the end of its Wait paragraph"

**Location:** `skills/dev-cycle/SKILL.md:21-24`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that each occasion exists where named; the steps themselves carry no reminder, so following the rule depends on the reader.
**Legibility-target:** the orchestrator session

- **Start of iteration:** "Start every iteration in this order" (`SK:296`).
- **Step 7:** `SK:866`.
- **Step 9's land:** "Then land WT's branch" (`SK:1421`).
- **Step 10:** `SK:1488`, with its health-check wait at `SK:1547`.
- **Last sentence:** `SK:1603`, inside the paragraph that opens "Wait (D12, Q-152 [2])" (`SK:1589`).

**Evidence:** `skills/dev-cycle/SKILL.md:296,866,1223,1421,1488,1547,1589-1603`

---

## Claim 24: "that is a stop (the Rules), and the final message says that the skill's text was cut"

**Location:** `skills/dev-cycle/SKILL.md:29-30`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the Rules' definition; the Rules' worktree clean-up points to step 0.3, which a 20,000-character cut would not include.
**Legibility-target:** the orchestrator session

The Rules say "Each stop ends the iteration there ... and is filed once ... either way also in the final message" (`SK:88-94`). The Rules section ends at character 14,437, inside both cuts.

**Evidence:** `skills/dev-cycle/SKILL.md:82-98`

---

## Claim 25: "Read `/opt/claude-workflows/skills/dev-cycle/SKILL.md` ... Only that file counts"

**Location:** `skills/dev-cycle/SKILL.md:24-29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the path is the real image path, root-owned and readable; does not prove a resumed session's copy and the disk come from one release.
**Legibility-target:** the orchestrator session

`ls -l` shows `-r--r--r-- 1 root root 133843`. The Dockerfile has `COPY claude-home/ /opt/claude-workflows/` (`devcontainer-config/Dockerfile:516`), and `skills` is in `CLAUDE_HOME_SRC` (`devcontainer-config/install.sh:146`).

**Evidence:** `devcontainer-config/Dockerfile:516,533-535`, `devcontainer-config/install.sh:146`

---

## Claim 26: "never bare `/dev-cycle`, which adds this whole skill to the conversation again each time"

**Location:** `skills/dev-cycle/SKILL.md:1596-1597`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers bare `/dev-cycle` as a prompt; the sentence makes no claim that `/loop /dev-cycle` adds nothing, which is untested after 2.1.337.
**Legibility-target:** the orchestrator session

All 27 scheduled bare wakeups, up to 2.1.356, added `FULL dev-cycle`. 12 of them came with a full copy already present. The design's section 1 says "the whole text, every time, even when a full copy is already there (29 of 29)" (`DS:35`).

**Evidence:** `F/wake.log` (run as in Claim 11), `DS:35`

---

## Claim 27: "read from the first 20,000 bytes alone (never more than 20,000 characters), the smallest copy a summary has left"; the blank line must be there too

**Location:** `test/scripts/build-loop-orchestrator.bats:1834-1837`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** "Smallest" covers cuts recorded in this machine's transcripts since 2026-12-02; the docs' 5,000-token figure is not a measured cut.
**Legibility-target:** test maintainers

The minimum observed cut is 20,000. A UTF-8 character takes at least one byte, so 20,000 bytes hold at most 20,000 characters. Moving the rule past the mark gives "the rule is not whole in the first 20,000 bytes".

**Evidence:** `F/more.log` (as in Claim 2), `F/mut.log` (as in Claim 17)

---

## Claim 28: "When to look, where to look, what to read, and a stop when that fails (H2)" and "What the rule names is where it says: the steps, step 10's wait, and the last sentence"

**Location:** `test/scripts/build-loop-orchestrator.bats:1838,1844`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the subjects the comments name, each red when removed; does not cover the clauses listed below.
**Legibility-target:** test maintainers

Removing any one occasion, the where-to-look sentence, the path, "Only that file counts", the stop, a step heading or the step 10 wait turns the first test red. Both new tests stay green when any one of these is removed:
- "a summary's own mention of it does not count"
- "as line ranges with no gap ... and check that the last sentence came"
- "the final message says that the skill's text was cut"
- step 9's "Then land WT's branch" text (only the step 9 heading is checked)

The second test also stays green without the wakeup sentence's reason. The comments do not claim any of these.

**Evidence:** `F/mut.log` (run as in Claim 17), `test/scripts/build-loop-orchestrator.bats:1838-1849`

---

## Claim 29: "the last sentence at the end of the Wait paragraph and nowhere else, so neither the rule nor any other text in a cut copy can pass for it"

**Location:** `test/scripts/build-loop-orchestrator.bats:1844-1845`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the exact sentence in the skill, wrapped lines included; does not cover text outside the skill, such as a diff or a summary that quotes it (the rule's prose handles those).
**Legibility-target:** test maintainers

These changes each turn the first test red: quoting the sentence in the rule, planting it elsewhere across a line break, removing it, or adding text after it. The messages are "the last sentence is in the skill 2 times" and "the file does not end with the Wait paragraph and its last sentence".

**Evidence:** `F/mut.log` (run as in Claim 17), `test/scripts/build-loop-orchestrator.bats:1848-1850`

---

## Claim 30: "the Wait paragraph gives every wakeup the prompt that does not load the skill again"

**Location:** `test/scripts/build-loop-orchestrator.bats:1853`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the title's statement about `/loop /dev-cycle`; the assertion itself pins the right words and goes red for a bare prompt.
**Legibility-target:** test maintainers

The title states as fact what the research doc declines to claim: "It does not claim that `/loop /dev-cycle` adds none on today's Claude Code" (`RD:44`). The evidence is 61 of 61 wakeups, all on 2.1.332 to 2.1.337; the current version is 2.1.357. Precise version: "gives every wakeup the prompt `/loop /dev-cycle`, never bare `/dev-cycle`".

**Evidence:** `F/wake.log` (run as in Claim 11), `docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:44`

---

## Claim 31: the commit message

**Location:** commit 26e12c37
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers each statement in the body; "the research doc lists the changes" is subject to Claim 10 (one listed item is not a change).
**Legibility-target:** readers of `git log`

- **The 60,000 cut:** Claim 2.
- **The rule inside 20,000 characters:** Claim 7.
- **When, which file, and stop:** Claims 23 to 25.
- **The wakeup prompt and reason:** Claim 26.
- **Unit 1 of the design:** section 6 of `DS` is headed "The units, in order" and defines it.

Paraphrased — no quote available because each part is quoted in the claim named.

**Evidence:** `skills/dev-cycle/SKILL.md:20-30`, `skills/dev-cycle/SKILL.md:1596-1597`

---

## Claims Requiring Attention

### Incorrect
- **Claim 6** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:26`): the commits since ecc696df also changed step 10's dispatch bullet and the final message paragraph, not only step 7. The conclusion that no named step moved still holds.

### Stale
None.

### Mostly Accurate
- **Claim 20** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:91,114`): "cannot tell: no cycle record on or after that day" means DAY has no record yet, not that the script needs repair. As written, the watch can file a false repair item.
- **Claim 30** (`test/scripts/build-loop-orchestrator.bats:1853`): the title says the prompt "does not load the skill again", which was seen only up to 2.1.337.
- **Claim 10** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:45`): "as line ranges", with no size, is the design's own wording, not a change from it.
- **Claim 13b** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:55`): `docs/roadmap.md:532` also describes the behaviour; the skill is the only place that instructs it.
- **Claim 19** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:91`): the script also prints read ranges, versions, model names and iteration names.
- **Claim 9** (`docs/working/research-2026-12-23-dev-cycle-skill-read-back.md:43`): the design's sentence is 63 words, not about 75.

### Unverifiable
None.

## Goal-Alignment Note

**Success criterion (verbatim):** "a report in the code-fact-check format covering every checkable claim in the diff, returned as your final message."

**Answered:** all five areas you listed. The skill's rule and wakeup sentence hold as written. The test comments hold, and only the second test's title overstates. The commit message holds. The research doc has one incorrect sentence and five imprecise ones.

**Out of scope:** whether the rule will be followed, whether the 6-summary threshold is right, code quality, and the full `scripts/run-tests.sh` run, which I did not repeat. Reading "every claim" literally, I did not check that the author read each file under "Files read", or that divergent design had fewer than three options.

**Escalate:** nothing needs the owner. Claims 6 and 20 are worth fixing before landing, since a later cycle acts on line 114. The brief still reads `Status: open` on this branch; its criterion 9 asks for that line to change in the change that merges the work.

No worktree file was changed, and none of my probes is still running.
