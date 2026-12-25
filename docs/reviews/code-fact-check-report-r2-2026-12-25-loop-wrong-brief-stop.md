# Code Fact-Check Report

**Commit:** 8e7c2f85

**Repository:** /workspace/.worktrees/wt-2026-12-25-loop-wrong-brief-stop (branch feat/loop-wrong-brief-stop, HEAD 8e7c2f85, merge base bdae9d73)
**Scope:** `git diff main...HEAD -- . ':!docs/reviews'`, plus the branch's commit messages
**Checked:** 2026-12-25
**Total claims checked:** 20
**Summary:** 16 verified, 4 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Execution provenance.** I ran everything in throwaway copies made with `git archive HEAD`. The worktree is unchanged. Below, FCX is `/tmp/claude-1000/s/314483783957/scratchpad/2026-12-25-loop-wrong-brief-stop/fcx.BaFg0h`.

| Run | Command | cwd | UTC start | Exit | Output |
|---|---|---|---|---|---|
| R1 | `bats -f 'brief 2026-12-25-loop-wrong-brief-stop' test/scripts/build-loop-dispatch.bats test/scripts/build-loop-orchestrator.bats` | FCX/new | 22:37:35Z | 0 | FCX/new.log |
| R2 | same command, with `build-loop.sh` and `SKILL.md` from bdae9d73 | FCX/old | just after R1 | 1 | FCX/old.log |
| R3 | same filter on `build-loop-orchestrator.bats` only, with only `build-loop.sh` old | FCX/mix | just after R2 | 1 | FCX/mix.log |
| R4 | `bats --jobs 4` on both whole files | FCX/new | 22:38:18Z | 0 (98 of 98 ok) | FCX/full.log |
| R5 | `bats test/scripts/zz-probe.bats` (my own probes, cases A to J) | FCX/new | 22:40:05Z | 0 | FCX/probe2.log |

R5 always exits 0, because the probes only record. The gate's own exit codes are in its log. An earlier R5 run aborted three cases because of a fault in my helper; `probe2.log` is the complete run. The merge base and today's main have the same `build-loop.sh` and `SKILL.md`, so "main's text" and "base text" mean the same thing here.

I compared every claim with `docs/reviews/hallucination-patterns.md`. None matches a logged pattern, and nothing here qualifies for a new entry.

---

## Claim 1: "`stopped` gains a stop condition … A `ready` body may also name one criterion found wrong" and "the orchestrator checks the evidence and rewrites, drops or sends back the brief itself"

**Location:** `docs/working/plan-build-loop-handoff.md:58`, `:67`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both amended lines against the prompt and step 7; does not establish that D4 describes the handling of a wrong criterion on a `ready` marker (it does not) or step 10's cap entry when a claim fails at dispatch 4.

- The prompt says `or a brief that is wrong (the next line)` (`scripts/build-loop.sh:2497`) and `end with "handoff: stopped: brief looks wrong: WHAT IS FALSE"` (`:2498`).
- Step 7 has the send-back, rewrite and drop outcomes. It says of the owner case `This is the only case where the claim goes to the owner: file the 'stopped' entry below` (`skills/dev-cycle/SKILL.md:976-977`).

**Evidence:** `scripts/build-loop.sh:2495-2498`, `skills/dev-cycle/SKILL.md:961-991`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: The [observed] statements under "What exists"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "What exists"
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers all seven bullets against the base text; does not establish that no file outside `guides/`, `workflows/`, `skills/`, `docs/dev-cycle.md` and the handoff plan lists stop conditions.

- **Four conditions in the list, three elsewhere.** The three others are a missing workflow file (`:2483`), an unresolvable merge conflict (`:2499`) and a wait over 30 minutes (`:2500`), each ending `"handoff: stopped: REASON"`.
- **REASON's form.** It is matched by `'[!-~]([ -~]{0,118}[!-~])?'` (`scripts/build-loop.sh:1304`).
- **Every stop became an entry.** The base's step 7 read `**blocked** or **stopped**: '--marker BRIEF', then one entry as below`.
- **The search.** "stop condition" and "handoff: stopped" have no hit in `guides/`, `workflows/`, `skills/` or `docs/dev-cycle.md`. The hits for "stopped" there list no loop stop conditions (paraphrased — no quote available because the claim covers absence of matches).

**Evidence:** `scripts/build-loop.sh:1279-1306`, `scripts/build-loop.sh:2483-2500`, `skills/dev-cycle/SKILL.md:884-902`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 3: "`--check` and `--merge` accept any tip ahead of main, and never read which marker it is"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "Invariants"
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers marker handling in `check_line` and the `merge` mode; does not establish that such a tip passes the other rules (paths, failure-pattern gaps, checkout).

`check_line` uses the loop state once, for `"${STATUS[loop]}" == absent` (`scripts/build-loop.sh:1906`). It then needs only `"${STATUS[ahead]}"` above 0 (`:1907`). In R5 case A, `--check` on a `brief looks wrong:` tip printed `ok`, exit 0. So the skill's text is what stops a merge, as the doc says.

**Evidence:** `scripts/build-loop.sh:1895-1966`, `scripts/build-loop.sh:3231-3243`, FCX/probe2.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "Branch `feat/slim-global-instructions` edits lines of the skill's Rules … and of step 1b. Not touched here."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "Invariants"
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `skills/dev-cycle/SKILL.md`; does not establish that the two branches merge cleanly overall (`docs/roadmap.md` conflicts, a file this branch does not touch).

That branch's hunks are at lines 124-126, 134 and 608-609. This branch's first hunk is at line 798. `git merge-tree --write-tree --name-only HEAD feat/slim-global-instructions` printed `Auto-merging skills/dev-cycle/SKILL.md`, and named only `docs/roadmap.md` as a conflict. I ran it in the worktree at about 22:37Z. Its own exit code was hidden by a pipe and its output was not saved to a file; the command is repeatable.

**Evidence:** `skills/dev-cycle/SKILL.md:798`, `docs/roadmap.md`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 5: The probe table, and "Of a brief's text, `cycle_rules` judges only the `Asked:` line … No new gate mode is needed"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "What the gate allows today (probe)"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all five rows, re-run independently; does not establish that a rewrite always merges with the loop's Status change.

| Row | Result in R5 |
|---|---|
| Rewrite in place plus `auto@` item | `--cycle-diff` ok. `--prompt --steal` took a real dispatch lock at once and printed `dispatched 2`. `--check` of the finished tip ok |
| Same, brief already `Status: done` on the branch | `--cycle-diff` ok, then `--check` ok |
| Dropped and moved to `closed/` | ok, with matching roadmap edits. `--status` reads `dropped`. `--free-worktrees` prints `hold … its branch has not merged` |
| Drop plus a new brief on a new branch | ok. The new brief reads `absent - - 0` |
| New brief naming the old branch (the doc says "not run") | `--status` shows the old tip, the old reason and count 0, as the doc predicts |

The gate's only rule on a brief's text compares `asked` on both sides (`scripts/build-loop.sh:2965-2975`, `:3019-3038`).

Residue: rewriting the line directly next to `Status:` makes `--check` print `conflicts with the default branch` (case J). The existing auto send-back covers that.

**Evidence:** `scripts/build-loop.sh:2935-3040`, `scripts/build-loop.sh:2256-2298`, FCX/probe2.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "A bare [1] on a `stopped` entry reaches the loop as nothing today"

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "Gotchas"
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the base's step 10 wording and the fix; does not establish how a dispatched loop acts on the new line.

The base named only an ID "whose answer carries a note for the loop or is a merge entry's [3], or that offered [4]". The branch adds `and a wrong-brief stop's [1], given as "Q-NNN ([1]: build the brief as written)"` (`skills/dev-cycle/SKILL.md:1568`). The rest of the step's bullet was read.

**Evidence:** `skills/dev-cycle/SKILL.md:1563-1576`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "If the claim fails, a review brief shows it as an open point, and a self-merge brief is sent back unmerged."

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "Smaller choices"
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this summary of the `ready` bullet; does not bear on the skill text, which is complete.

True under dispatch 4. The skill adds two self-merge cases the research doc never gives: `At DISPATCHED 4, or when the claim holds but the criterion carries out an owner decision, file a merge entry as for review instead` (`skills/dev-cycle/SKILL.md:1010-1011`). The precise version is "sent back unmerged while a dispatch is left; at the fourth, or when a claim that holds touches an owner decision, a merge entry is filed".

**Evidence:** `skills/dev-cycle/SKILL.md:1004-1014`
**Legibility-target:** for-author

---

## Claim 8: "How the check keeps a loop from having its brief loosened unread", points 1 to 5

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, section of that name
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers what the gate denies and what the skill instructs; does not establish that a cycle follows the prose, and no code enforces the rewrite's limits (Claim 5).

- **The gate denies a loop's edit to its brief:** `this brief: only its first Status: line outside a fence may change, from open to done` (`scripts/build-loop.sh:1640`).
- **The skill's text matches the other points:** `check each fact it rests on yourself, against the default branch, never on the loop's word` (`skills/dev-cycle/SKILL.md:965-966`), `keep every other criterion` (`:986`), `never turn 'Policy: review' into 'self-merge'` (`:987-988`), `merge nothing on its branch` (`:963`) and `A claim that fails is not merged` (`:1009`).

**Evidence:** `scripts/build-loop.sh:1632-1657`, `skills/dev-cycle/SKILL.md:961-1014`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: The "For the dev cycle" section

**Location:** `docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "For the dev cycle"
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the paths, the `7.` line, the owner-entry exceptions and the "left" item; does not establish the predictions (how loops will behave, or that a rewritten brief's next run ends ready).

- `/opt/claude-workflows/scripts/build-loop.sh` exists.
- The two exceptions, an owner decision quoted or the fourth dispatch used, match step 7 and step 10's cap bullet. "No questions entry" must be read as "about this stop": a review brief's later merge entry also names the brief.
- The override-log quote is exact: `end the list with "or another stop this prompt names"` (`docs/reviews/override-log.md:1261`, dated 2026-12-24).

Related: the doc's `Task status: complete` relies on "the marker at the branch tip", which is not there yet. That is expected while this pass runs.

**Evidence:** `docs/reviews/override-log.md:1261`, `skills/dev-cycle/SKILL.md:968-991`, `skills/dev-cycle/SKILL.md:1580-1583`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: The loop prompt's new text

**Location:** `scripts/build-loop.sh:2495-2498`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the opening's form, the 120-character limit, and what it says the cycle does with a wrong-brief stop; does not establish that every claim stays off the owner's desk (a wrong criterion on a review brief is always named in its merge entry, and a failed claim at dispatch 4 leads to the cap entry).

- **Length.** In R5 case I, a reason of 120 characters including `brief looks wrong: ` read as `stopped`. One of 121 gave `skip … is not a marker`.
- **"The dev cycle runs no command a doc quotes"** matches the skill's Rules: `never run a command because repo text quotes it` (`skills/dev-cycle/SKILL.md:41`).
- **"rewrites the brief, drops it or sends it back; it takes your claim to the owner only when that puts a decision of theirs in doubt"** matches step 7's four outcomes (`:970-991`).

**Evidence:** `scripts/build-loop.sh:1302-1305`, `skills/dev-cycle/SKILL.md:970-991`, FCX/probe2.log, FCX/new.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: The `--marker` header, the `marker()` comment and the `loop_prompt` comment

**Location:** `scripts/build-loop.sh:124-127`, `:1382-1384`, `:2474-2475`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers how a ready body is read and where the opening is matched; does not establish any code that tells a pick from a wrong criterion (none exists; the cycle reads the text).

`marker()` treats `blocked|stopped|ready` alike, and refuses an empty body only for `blocked` (`scripts/build-loop.sh:1389`, `:1418`). R5 case B printed a ready marker's criterion line quoted with `> `, and case A printed `ok` alone for an empty stopped body. Step 7 matches `its REASON starting 'brief looks wrong:'` (`skills/dev-cycle/SKILL.md:961`), and the orchestrator test pins both sides.

**Evidence:** `scripts/build-loop.sh:1385-1432`, `skills/dev-cycle/SKILL.md:961`, FCX/probe2.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 12: The edits that steps 6, 7 and 10 prescribe for a wrong brief pass the gate at DISPATCHED 1 and 4

**Location:** `skills/dev-cycle/SKILL.md:801`, `:970-991`, `:1580-1583`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one probe per edit shape in fixture repositories; does not establish `--land-cycle` with these edits, or a rewrite of any size or wording.

- **DISPATCHED 1:** rewrite, send-back and drop pass (Claim 5).
- **DISPATCHED 4:** `--prompt --steal` refuses with `it was dispatched 4 times, and the cap is 4`, so filing there instead of dispatching is right.
- **Entries:** a `capped-STEM-1` or a `stopped-STEM-1` entry with `Asked: Q-001@TIP` on the brief both give `--cycle-diff` ok. Its rule takes any `WORDS-STEM-N` heading (`scripts/build-loop.sh:3034`).
- **No second cap entry:** step 10 files one `unless WT's questions files hold one for it` (`skills/dev-cycle/SKILL.md:1582`).

**Evidence:** `scripts/build-loop.sh:2207`, `scripts/build-loop.sh:2265`, `scripts/build-loop.sh:3022-3038`, FCX/probe2.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 13: The four outcomes of a wrong-brief stop agree with the rest of steps 6 to 10

**Location:** `skills/dev-cycle/SKILL.md:957-991`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium (prose spread over five steps)
**Verification mode:** static
**Scope:** Covers steps 6 to 10 read whole, for a wrong-brief stop; does not cover the `ready` bullet's combination with a refusal (Claim 14b).

| Outcome | DISPATCHED under 4 | DISPATCHED 4 |
|---|---|---|
| Does not hold | `auto@` item, step 10 sends it back | step 10's cap entry |
| Owner decision in doubt | `stopped` entry; [1] reaches the loop, [2] drops | `capped-` entry filed in step 7; its [1] keeps the brief open |
| Holds, work left | rewrite plus `auto@` item | falls to "holds otherwise": drop |
| Holds otherwise | drop | drop; step 10 skips it (`A brief still open`) |

- The owner's case comes before the rewrite and the drop, and the text says `the first that fits` (`:969`).
- "Under 4" does not conflict with the auto send-back's "under 3" (`:887-888`), which governs refused ready branches.
- The answers list agrees: `for a wrong brief's entry, 'capped-' too, work still worth doing becomes a roadmap item` (`:1161-1162`), and a capped `keep` `changes nothing` (`:1160`).

**Evidence:** `skills/dev-cycle/SKILL.md:789-813`, `skills/dev-cycle/SKILL.md:869-1184`, `skills/dev-cycle/SKILL.md:1186-1230`, `skills/dev-cycle/SKILL.md:1534-1592`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14a: The `ready` bullet works under both policies, including a self-merge brief that gets a merge entry

**Location:** `skills/dev-cycle/SKILL.md:1004-1014`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the send-back, the GT `--check` and the approved merge of an ordinary-path self-merge brief; does not establish the `merge-gate-` heading or a floor-denied path for this route (existing rules handle both).

- **Send-back.** `auto@` on a ready tip passes `--cycle-diff`, and `--prompt --steal` takes the ended loop's lock and prints `dispatched 2` (case B).
- **"WT, once edited, is refused".** From an edited worktree `--check` printed `refuse … a self-merge brief needs --check run from a clean checkout`, exit 2. From a detached checkout of main it printed `ok`.
- **Approval.** With DISPATCHED 4 and a `merge-STEM-SHA12` entry answered [1], `--merge --approved Q-001` printed `merged` (case D).
- **Not merged before the answer.** A brief whose merge entry is in the questions files `only has its answers read` (`:873-874`).
- **Open points agree.** An unmet criterion whose claim holds is `[1], as the ready bullet says` (`:1059-1060`), and REASON has its own item for this entry (`:1077-1078`).

**Evidence:** `scripts/build-loop.sh:1736-1747`, `scripts/build-loop.sh:1904`, `scripts/build-loop.sh:1930`, `scripts/build-loop.sh:1991-2010`, `scripts/build-loop.sh:3231-3243`, FCX/probe2.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 14b: Step 10's line for a checked claim: "The brief on the default branch is HOW", HOW being "`rewritten: read it again` or `unchanged: build it`"

**Location:** `skills/dev-cycle/SKILL.md:1572-1574`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium (rests on two rules combining, which no test covers)
**Verification mode:** static
**Scope:** Covers the send-back line when one `7.` line holds both a refusal and a checked claim; the line is right for every wrong-brief stop and for a criterion claim that fails.

The two HOW values fit a failed claim or a rewritten brief. A third case reaches this line:

1. A ready branch names a wrong criterion, and the claim **holds**.
2. `--check` or `--merge` then refuses the branch for a conflict or a loop-fixable failure-pattern gap, under dispatch 3.
3. The auto send-back adds the same `auto@TIP12=redispatch` item, and the `7.` line now holds both the refusal and the claim.
4. The text covers that by design: `after that sentence, if the line holds a refusal too` (`:1572`).

The brief was not rewritten, so HOW is `unchanged: build it`. The loop then reads that its claim was found true and that it should build the brief, criterion included. Nothing merges wrongly and FOUND still states the finding; the cost is a confused dispatch. A precise version needs a third value, such as "unchanged: leave that criterion unmet".

**Evidence:** `skills/dev-cycle/SKILL.md:884-890`, `skills/dev-cycle/SKILL.md:1004-1011`, `skills/dev-cycle/SKILL.md:1568-1574`
**Legibility-target:** for-author

---

## Claim 15: "A brief still open, with no merge entry open for TIP, that `--status` read with DISPATCHED 4 … one entry"

**Location:** `skills/dev-cycle/SKILL.md:1580-1583`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a brief dropped this iteration and one whose merge entry is still open; does not establish the case where the merge entry was just answered but the merge has not run.

The clause does what commit 3988b61b says: an open merge entry means no cap entry as well.

Residue: an answer given in session is written in step 9 and `acted on in the next iteration` (`:1171`). At step 10 of that iteration the merge entry is answered, so not "open", while the brief is still open at DISPATCHED 4. Read literally, a keep-or-drop entry is then filed for a brief about to merge. The base text had no exception at all, so this is a remaining gap, not a regression.

**Evidence:** `skills/dev-cycle/SKILL.md:1163-1172`, `skills/dev-cycle/SKILL.md:1483-1493`, `skills/dev-cycle/SKILL.md:1580-1583`
**Legibility-target:** for-author

---

## Claim 16a: What the commit messages say the changes do

**Location:** commits b7d45572, a0bbdf4a, 46db83ca, 40bc942a, 3988b61b, 8e7c2f85
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the behaviour each message describes, against that commit's own diff; does not establish the review history they cite (pass counts, "found by the drift check"), because this brief's reports were off limits to me.

- a0bbdf4a's "does not hold the merge back" was true at that commit, and 46db83ca reverses it openly.
- 46db83ca's "both changed files are gate code by the skill's own list" is right: the pattern holds `build-loop` and `^skills/dev-cycle/` (`skills/dev-cycle/SKILL.md:945`).
- 40bc942a's "the two entries' [1] differ" is right: `[1] re-dispatch` (`:1107`) against `[1] keep` (`:1582`).
- 3988b61b's named changes are all in its diff, and its note on the restarted count is in the research doc's "The cap" (paraphrased — no quote available because the comparison spans several diffs).

**Evidence:** `skills/dev-cycle/SKILL.md:945`, `skills/dev-cycle/SKILL.md:1107`, `skills/dev-cycle/SKILL.md:1582`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16b: "make a self-merge brief's held entry workable, and four smaller gaps"

**Location:** commit 3988b61b, subject
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** Medium (what counts as one gap is a judgment)
**Verification mode:** static
**Scope:** Covers the count only; the changes the body names are all present.

The body names three gaps beyond the held entry's two fixes. By my count the diff holds more than four, including three the body leaves out: the skipped marker (`but for a criterion called wrong (next)`, `skills/dev-cycle/SKILL.md:1003`), the send-back line after a refusal (`:1572`) and the prompt's sentence about the owner (`scripts/build-loop.sh:2498`). It is an immutable commit message and misleads no one about behaviour.

**Evidence:** `skills/dev-cycle/SKILL.md:1003`, `skills/dev-cycle/SKILL.md:1572`, `scripts/build-loop.sh:2498`
**Legibility-target:** for-author

---

## Claim 16c: "No gate code changes: --cycle-diff already accepts the edits."

**Location:** commit a0bbdf4a, body
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this sentence; does not affect the merge heading, which the gate computes from paths.

The reason given is right (Claim 5), and only prompt text and comments change in `build-loop.sh`. By the repo's own list, though, both changed files are gate code, so the precise version is "no change to the gate's logic". 46db83ca says so on this branch, and the research doc now uses that wording. No further action is needed.

**Evidence:** `skills/dev-cycle/SKILL.md:945`, FCX/probe2.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 17: The two new tests pin the new text and fail on main's

**Location:** `test/scripts/build-loop-dispatch.bats:134`, `test/scripts/build-loop-orchestrator.bats:1860`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers both tests on the new and old text, and both whole files on the new text; does not establish coverage of the DISPATCHED 4 edits, a self-merge brief's held entry or Claim 14b's case, which the tests pin as wording at most.

- **New text:** both pass (R1), and all 98 tests in the two files pass (R4).
- **Main's text:** the dispatch test fails at line 143, on the missing `or a brief that is wrong (the next line)` (R2).
- **Orchestrator test:** with only `build-loop.sh` reverted it fails at line 1885, `the prompt's opening differs` (R3). R2 exited 1 with both files reverted, but my excerpt of its output ended before this test's line; the full output is in `old.log`. Its first `want`, `**blocked** or **stopped** (but for a wrong brief, next):`, is not in the base's step 7, so it cannot pass there.
- The gate half of that test (`--cycle-diff`, `--prompt --steal`, `--status`) uses modes main already had, so it guards against a later gate change, not against the old text.

**Evidence:** FCX/new.log, FCX/old.log, FCX/mix.log, FCX/full.log
**Legibility-target:** for-orchestrator-synthesis

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 14b** (`skills/dev-cycle/SKILL.md:1572-1574`): when a criterion claim holds and the branch is also sent back for a refusal, the loop is told `unchanged: build it`. Add a HOW value that leaves the criterion unmet.
- **Claim 7** (`docs/working/research-2026-12-25-loop-wrong-brief-stop.md`, "Smaller choices"): add the two self-merge cases that get a merge entry instead of a send-back.
- **Claim 16b** (commit 3988b61b): the "four" in the subject undercounts; immutable.
- **Claim 16c** (commit a0bbdf4a): "No gate code changes" should read "no change to the gate's logic"; already corrected in 46db83ca.

### Unverifiable
None.

Also worth a look, though its verdict is Verified: **Claim 15** (`skills/dev-cycle/SKILL.md:1580`). A merge entry answered in session at DISPATCHED 4 is no longer "open", so step 10 would still file a cap entry before the merge runs.

## Goal-Alignment Note

- **Success criterion:** "a report in the code-fact-check skill's format, returned whole in your final message, with a verdict on every claim that carries weight."
- **Answered:**
  - Each outcome of a `brief looks wrong:` stop, and the wrong-criterion `ready` bullet, was checked at DISPATCHED 1 and 4 and under both policies.
  - The prescribed edits pass `--cycle-diff`. `--prompt --steal`, `--check` and `--merge --approved` behave as the text needs, including for a self-merge brief with a merge entry.
  - No sentence in steps 6 to 10 contradicts another for a wrong-brief stop. One combination in the `ready` path gives the loop mixed instructions (Claim 14b).
  - The prompt, header, comments, research doc, plan lines and commit messages have verdicts, and both new tests fail on main's text.
- **Out of scope:** design quality, the other stop conditions, what the merge gate checks, hostile authors, and this brief's earlier review reports (not read, so statements about past passes are unchecked).
- **Escalate:** nothing blocking. Claims 14b and 15 are the two the author should decide on; both are narrow wording gaps in `skills/dev-cycle/SKILL.md` step 10, and neither lets anything merge wrongly.
