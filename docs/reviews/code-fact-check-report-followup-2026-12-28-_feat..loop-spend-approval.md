# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-loop-spend-approval`)
**Commit:** 5ab545de
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff c4baf0bd..HEAD` (three commits) and its commit messages
**Checked:** 2026-12-28
**Total claims checked:** 25
**Summary:** 21 verified, 3 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

No claim matches a pattern in `docs/reviews/hallucination-patterns.md`. The raw outputs are in the session's scratch folder, because the brief allows no other new file in the repo.

---

## Claim 1: "Each brief gets an `approve-STEM` entry with `[1] go`, `[2] drop` and `[3] hold`; … `--check-answer` reads `[2]` as drop; a held brief leaves the queue, so it does not block the one slot"

**Location:** `docs/decisions/log.md:122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the options, the reader's mapping and the queue rule as written; does not establish that a session follows the instruction text.
**Legibility-target:** for-orchestrator-synthesis

The lib maps `if (substr(s, 1, 3) == "[2]") return "drop"` and `"[3]") return "done"` (`scripts/lib/dev-cycle-read.sh`, `OPTION_AWK`; excerpt, function read to its end). Step 8's queue reads `less those the owner holds (a` `hold` `item)` (`skills/dev-cycle/SKILL.md:1224`). Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.sh`, cwd a fresh `mktemp -d` under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:52:59Z. The log shows `done Q-130` for `[3]` and `drop Q-130` for `[2]`.

**Evidence:** `skills/dev-cycle/SKILL.md:1220-1227`, `skills/dev-cycle/SKILL.md:1286-1297`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.log`

---

## Claim 2: "The hold and the end-to-end go are the owner's answers of 2026-12-28, in session. … The proposal's `[2] hold` … `[3] for now` of 2026-12-22 … 8551227f … 71d9cbf3"

**Location:** `docs/decisions/log.md:122`
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers the row against the owner's words as quoted in the review brief, and the cited commits and files; does not establish the session transcript itself, which was not readable.
**Legibility-target:** for-orchestrator-synthesis

The brief quotes `One "go" answer should cover the brief end to end, outside of substantial surprising changes` and `I also may want to increase the slots again`. Proposal 6d147331 has `([1] go, [2] hold, [3] drop)`. `Q-493: [3] for now` entered main in ca257fe3, dated 2026-12-22. The diff of 71d9cbf3 is `-Build-loop slots: 3` / `+Build-loop slots: 1`, and 8551227f rewords the `S10:` line. The direction file says `brief approval (Q-493 [1])`.

**Evidence:** `docs/human-author/direction-12-28-26.txt:1`, `docs/working/questions-archive.md:16574`, `docs/constraints.md:31`

---

## Claim 3: "a brief waiting on that keeps its slot, and `[3] hold` sets it aside for the next work until you answer `[1]`. The queue counts open briefs whose loop is absent (not yet dispatched) or working, plus those sent back to a loop; a blocked, stopped, capped or ready-for-review one, or a stalled one held, waits on you and is not counted."

**Location:** `docs/dev-cycle.md:42-47`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers this settings doc against step 8's queue rule; does not establish any effect on the cycle, which follows the skill's text.
**Legibility-target:** for-author

The first sentence matches the skill. The second still defines the queue without the new exception. A held brief is open and its loop is usually absent, so read literally it is counted. The skill says `less those the owner holds (a` `hold` `item)` (`skills/dev-cycle/SKILL.md:1224`). Precise version: add the held brief to the list of those not counted.

**Evidence:** `docs/dev-cycle.md:42-47`, `skills/dev-cycle/SKILL.md:1220-1227`

---

## Claim 4: "such an entry's slug starts `approve-` or `reapprove-`). None exists so far"

**Location:** `docs/working/watching.md:417`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the two slug shapes, how `counts` classes them, and their absence in both questions files; does not re-check the listed N against M pairs, which this diff did not change.
**Legibility-target:** for-orchestrator-synthesis

`ask_class` ends `else printf 'real choice'; fi` (`scripts/questions.sh:951`) for any slug but `merge-`, `stopped-` and `blocked-`, so both shapes fall in N. Step 8 names `approve-STEM` and `reapprove-N-STEM` (`skills/dev-cycle/SKILL.md:1286`, `:1303`). No entry heading starts with either slug (paraphrased — no quote available because the claim is about absent grep results; the hits are all `auto-approve-…`).

**Evidence:** `scripts/questions.sh:945-952`, `skills/dev-cycle/SKILL.md:1286-1305`

---

## Claim 5: "A rewrite that is a substantial surprise asks the owner again (step 8, **The owner's go**)"

**Location:** `skills/dev-cycle/SKILL.md:999-1000`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that step 8 holds the rule and that step 10 enforces it on the rewritten brief; does not establish how a session judges what is substantial.
**Legibility-target:** for-orchestrator-synthesis

Step 8 says `Then file a new entry, slug` `reapprove-N-STEM` (`skills/dev-cycle/SKILL.md:1302-1303`). The same rewrite adds `auto@TIP12=redispatch`, but step 10's bullet covers `any run of a brief with a` `reapprove-` `entry` (`skills/dev-cycle/SKILL.md:1610-1611`), so the send-back does not start it.

**Evidence:** `skills/dev-cycle/SKILL.md:989-1000`, `skills/dev-cycle/SKILL.md:1299-1305`, `skills/dev-cycle/SKILL.md:1610-1614`

---

## Claim 6: "of a brief's several, only the newest, a `reapprove-` one included … `keep` is the go, item `Q-NNN=go`"

**Location:** `skills/dev-cycle/SKILL.md:1176-1177`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers agreement of steps 7, 8 and 10 on the newest entry and that the gate accepts a new `reapprove-` entry; does not establish the case of two surprises at one DISPATCHED count, which would give one slug twice (the IDs still differ).
**Legibility-target:** for-orchestrator-synthesis

Step 10 asks for its `newest` `approve-STEM` or `reapprove-` entry's `Q-NNN=go` (`skills/dev-cycle/SKILL.md:1612`), so an older `go` does not carry over. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.sh`, cwd a fresh `mktemp -d` under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:52:59Z. `--cycle-diff` printed `ok` for a new open entry headed `reapprove-1-2026-10-01-x`.

**Evidence:** `skills/dev-cycle/SKILL.md:1176-1184`, `skills/dev-cycle/SKILL.md:1610-1614`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.log`

---

## Claim 7: "`done` is **[3] hold**, item `Q-NNN=hold`, in place of a `go` one: the brief stays open and starts nothing, and it leaves the queue (step 8). An `OPEN` entry stays so, a hold given in session being written only as the item"

**Location:** `skills/dev-cycle/SKILL.md:1186-1188`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reader's output for [3] in session, archived and in an answers file, the item landing beside an OPEN entry, and that no script reads `Applied:`; does not establish which rule a session follows for a file [3], where the general rule above says to close the entry and this one says it stays OPEN (the gate accepts the close, and either way nothing starts).
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.sh`, cwd a fresh `mktemp -d` under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:52:59Z. It prints `done Q-130` for a recorded [3], also from the archive, and `done Q-130 from docs/human-author/answers-2026-12-28.txt:1` for a file. The test commits `Applied: Q-130=hold` with the entry OPEN after `cd_is ok` (`test/scripts/build-loop-orchestrator.bats:1931`). `rg -n Applied scripts hooks devcontainer-config` finds nothing, so `hold` breaks no reader (paraphrased — no quote available because the claim covers absent grep results). Executed: `timeout 500 bats -f 'starts no build loop before|settings' test/scripts/build-loop-orchestrator.bats test/scripts/build-loop-read.bats`, cwd the worktree, exit 0 (14 of 14), 2026-12-29T01:52:08Z.

**Evidence:** `skills/dev-cycle/SKILL.md:1176-1196`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.log`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/bl.log`

---

## Claim 8: "one that already holds an answer line gets [3] in its place, else the old [1] would read as a go again"

**Location:** `skills/dev-cycle/SKILL.md:1188-1189`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers an answer line in the entry itself; does not cover an answers file that still reads [1], where the reader skips and nothing starts.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.sh`, cwd a fresh `mktemp -d` under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:52:59Z. The entry reads `keep Q-130` while its [1] stands. Replacing the line passes `--cycle-diff --answered Q-130` (`ok`), is refused without `--answered`, and then reads `done Q-130`.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.log`

---

## Claim 9: "A hold after a run started lets that run finish and starts no later one"

**Location:** `skills/dev-cycle/SKILL.md:1189-1190`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the text of steps 7, 8 and 10; does not say whether the finished run merges (a self-merge brief's does, since no step 7 rule holds it back).
**Legibility-target:** for-orchestrator-synthesis

Step 7's `working` bullet lets a loop this session started run on: `One whose subagent this session started still runs on`. Step 10 blocks `any run of a brief with` … `a` `hold` `item` without a newer go (`skills/dev-cycle/SKILL.md:1610-1613`), whatever DISPATCHED is. Only `drop` says `stop the loop's task` (`skills/dev-cycle/SKILL.md:1185`).

**Evidence:** `skills/dev-cycle/SKILL.md:915-918`, `skills/dev-cycle/SKILL.md:1184-1190`, `skills/dev-cycle/SKILL.md:1610-1614`

---

## Claim 10: "the final message asks for a plain [1], [2] or [3]. Given in session, that replaces any answer line the entry holds; an answers file's line that reads another option still makes `--check-answer` skip"

**Location:** `skills/dev-cycle/SKILL.md:1192-1195`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the skip and the two-place remedy; does not cover a second answers file, which also skips.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.sh`, cwd a fresh `mktemp -d` under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:52:59Z. With a file [3] and a later in-session [1] it prints `skip Q-130: its entry in docs/working/questions.md reads keep but docs/human-author/answers-2026-12-28.txt:1 reads done`. With the file's line changed to [1] as well it prints `keep Q-130`.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.log`

---

## Claim 11: "ACTION being `redispatch`, `merged`, `go`, `hold`, `drop` or `noted` … An `approve-STEM` answer that is none of [1] to [3] gets no item (above)"

**Location:** `skills/dev-cycle/SKILL.md:1207-1210`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with the bullet above; does not restate its other no-item case, a [1] with a note the cycle cannot apply.
**Legibility-target:** for-orchestrator-synthesis

The bullet gives items for `keep`, `done` and `drop`, then `Any other answer, or a note you cannot apply,` / `starts nothing and gets no` `Applied:` `item` (`skills/dev-cycle/SKILL.md:1190-1191`).

**Evidence:** `skills/dev-cycle/SKILL.md:1176-1196`, `skills/dev-cycle/SKILL.md:1207-1211`

---

## Claim 12: "a [2] or a [3] frees the brief's slot, and no answer keeps it, so with every slot kept that way no other work is offered"

**Location:** `skills/dev-cycle/SKILL.md:1290-1292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers step 8's queue count, step 10's slot fill and the Wait paragraph; does not cover the Rules' separate "holds a slot", which keeps a held brief's branch out of cleanup.
**Legibility-target:** for-orchestrator-synthesis

The queue counts `one waiting on its go included` and is `less those the owner holds` (`skills/dev-cycle/SKILL.md:1224`). A dropped brief is no longer open. Step 7 runs before step 8, so the freed slot can be briefed in the same iteration. Step 10 fills `slots` `less the loops this session runs`, so a held brief whose loop still runs cannot cause a second loop above the limit. With nothing running, the Wait paragraph ends the loop and the final message lists the held briefs, so none is lost from sight.

**Evidence:** `skills/dev-cycle/SKILL.md:1220-1230`, `skills/dev-cycle/SKILL.md:1606-1614`, `skills/dev-cycle/SKILL.md:1693`, `skills/dev-cycle/SKILL.md:1699-1711`

---

## Claim 13: "**[3] hold** (worth doing, but not while tokens are short: the next work is offered instead, and a later [1] starts it)"

**Location:** `skills/dev-cycle/SKILL.md:1294-1295`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers a later [1] after each way a hold can be given; the same words are in the final message's "[1] starts it" (:1693) and in commit 5ab545de. Does not establish any start without a go: every failing case starts nothing.
**Legibility-target:** for-author

True when the hold was given in session. When the hold came from an answers file, a later [1] alone does not start it. Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.sh`, cwd a fresh `mktemp -d` under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:52:59Z. A newer answers file with [1] gives `skip Q-130: docs/human-author/answers-2026-12-28.txt:1 reads done but docs/human-author/answers-2026-12-30.txt:1 reads keep`, and an in-session [1] also skips. The owner must also change the old file's line, which step 7 covers for the in-session case (`ask the owner for the same option in both places`, `skills/dev-cycle/SKILL.md:1194-1195`), so the brief is delayed and not stranded. Precise version: "a later [1] starts it (after a hold in an answers file, change that line too)".

**Evidence:** `skills/dev-cycle/SKILL.md:1192-1196`, `skills/dev-cycle/SKILL.md:1294-1295`, `skills/dev-cycle/SKILL.md:1693`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.log`

---

## Claim 14: "One go covers the brief end to end: every run up to the cap (a send-back, an answered block, a wrong brief rewritten in place), unless … a substantial surprise … no further run starts before its own go"

**Location:** `skills/dev-cycle/SKILL.md:1299-1304`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the match between this rule and step 10's start condition; does not establish that the loop already running stops, or that finished work waits.
**Legibility-target:** for-orchestrator-synthesis

Step 10 gates only `a brief's first run (DISPATCHED 0, absent or not), and any run of a brief with a` `reapprove-` `entry or a` `hold` `item` (`skills/dev-cycle/SKILL.md:1610-1611`), so later runs of an ordinary brief need no new go, and a surprise does. The cap is `DISPATCHED 4 (the cap, D1)`.

**Evidence:** `skills/dev-cycle/SKILL.md:1299-1305`, `skills/dev-cycle/SKILL.md:1610-1614`, `skills/dev-cycle/SKILL.md:1639-1642`

---

## Claim 15: "any run of a brief with a `reapprove-` entry or a `hold` item, starts only when, on the default branch, its `Applied:` line holds its newest … entry's `Q-NNN=go` and `--check-answer Q-NNN` prints `keep`"

**Location:** `skills/dev-cycle/SKILL.md:1610-1614`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the reader's half (`keep` only for a landed [1]) and that go, hold and drop items land; does not establish enforcement, since `build-loop.sh` does not read the item and the session applies the rule.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 500 bats -f 'starts no build loop before|settings' test/scripts/build-loop-orchestrator.bats test/scripts/build-loop-read.bats`, cwd the worktree, exit 0 (14 of 14), 2026-12-29T01:52:08Z. That test lands `Applied: Q-130=hold`, then `=go` with `ANSWERED [1]`, and reads `keep Q-130` only after main moves (`test/scripts/build-loop-orchestrator.bats:1930-1937`).

**Evidence:** `skills/dev-cycle/SKILL.md:1610-1614`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/bl.log`

---

## Claim 16: "its [3] "held"), … the held briefs in roadmap order, each with its ID and "[1] starts it""

**Location:** `skills/dev-cycle/SKILL.md:1693`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers that the final message has a place for what steps 7 and 8 hand it; the truth of "[1] starts it" is Claim 13's.
**Legibility-target:** for-orchestrator-synthesis

Step 7 gives the item `Q-NNN=hold` (`skills/dev-cycle/SKILL.md:1186`), which marks the briefs this list needs, and step 10 records `held: STEM` (`skills/dev-cycle/SKILL.md:1614`). An OPEN held entry is also in the message's `each answer still` `open` list.

**Evidence:** `skills/dev-cycle/SKILL.md:1186-1196`, `skills/dev-cycle/SKILL.md:1614`, `skills/dev-cycle/SKILL.md:1682-1693`

---

## Claim 17: "the gate reads the entry's options as keep, drop and done and takes the edits, a hold included … A hold lands as the brief's item alone, its entry still open; the go then takes its place."

**Location:** `test/scripts/build-loop-orchestrator.bats:1902-1930`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the test asserts, and that it fails when the main wording is removed; does not cover five phrases whose removal leaves it green: the definition of a substantial surprise, "In doubt, it is not one", "A hold after a run started …", "or `held: STEM`" and `hold` in the ACTION list.
**Legibility-target:** for-orchestrator-synthesis

Executed: `timeout 500 bats -f 'starts no build loop before|settings' test/scripts/build-loop-orchestrator.bats test/scripts/build-loop-read.bats`, cwd the worktree, exit 0 (14 of 14), 2026-12-29T01:52:08Z. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.sh`, cwd a fresh `mktemp -d` copy of HEAD under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:53:00Z. The test failed for 8 of 13 removals, among them the [3] option, the queue exception, the step 10 gate, the newest-entry rule and the `reapprove-N-STEM` slug.

**Evidence:** `test/scripts/build-loop-orchestrator.bats:1902-1960`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/bl.log`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.log`

---

## Claim 18: "the slots line (U5), whose number the owner tunes by hand"

**Location:** `test/scripts/build-loop-read.bats:79`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the number's source and the glob `[1-9]`; does not pin which number is set.
**Legibility-target:** for-orchestrator-synthesis

`docs/dev-cycle.md:6` says `Change either by editing this file`, and 71d9cbf3 is the owner's own commit. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.sh`, cwd a fresh `mktemp -d` copy of HEAD under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:53:00Z. The test passed with slots 1, 3 and 9 and failed with 0, 10 and x, for which `--settings` prints `slots 3 default`.

**Evidence:** `test/scripts/build-loop-read.bats:79-81`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.log`

---

## Claim 19: "The test pinned 3 slots; the owner set 1 at 71d9cbf3, so the fast suites failed on main. … the test now checks that the line is read as set, 1 to 9."

**Location:** commit c1595c8d
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old test failing with the setting at 1 and the new range; does not establish that this was the failure a full run on main showed first, since the missing tag (Claim 21) stopped such a run before any test.
**Legibility-target:** for-orchestrator-synthesis

The old line was `== "slots 3 set: line "*` and the file is tagged `# @category fast`. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.sh`, cwd a fresh `mktemp -d` copy of HEAD under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:53:00Z. The version from c1595c8d^ exits 1 with `slots 1 set: line 9`, and the new one accepts 1 to 9 only.

**Evidence:** `test/scripts/build-loop-read.bats:81`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.log`

---

## Claim 20: "found by the full health check, after the last review pass"

**Location:** commit c1595c8d
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Scope:** Covers only what the repo records; does not suggest the statement is false.
**Legibility-target:** for-author

No committed file names that run (paraphrased — no quote available because the claim covers absent grep results in the branch's review files). The run's own log, or the author's word, would settle it.

**Evidence:** commit c1595c8d

---

## Claim 21: "run-tests.sh refuses the whole run when a file has no "@category" line, so the health check could not pass on main since 11420039"

**Location:** commit 1ff33c9f
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the refusal, the file's origin and the health check's use of the runner; does not include a full health-check run at either commit.
**Legibility-target:** for-orchestrator-synthesis

`scripts/run-tests.sh:3-4` says a file with no tag `fails the run before a test starts`. The file was added by 11420039 with no tag. Executed: `timeout 590 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.sh`, cwd a fresh `mktemp -d` copy of HEAD under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:53:00Z. Beside a tagged file, the untagged version gives `ERROR: no "# @category fast|slow" tag in …/test/cc-memory.bats`, exit 1, with no test run. The health check's `BATS tests pass: run-tests.sh --fast` gate calls that runner.

**Evidence:** `scripts/run-tests.sh:1-5`, `scripts/run-tests.sh:388-413`, `scripts/health-check.sh:60`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/mut.log`

---

## Claim 22: "Asked for by the owner in session."

**Location:** commit 1ff33c9f
**Type:** Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers a match with the background note this checker was given; does not establish that note's author, which it says is not established.
**Legibility-target:** for-orchestrator-synthesis

The note reads `Add the missing tag, yes.`

**Evidence:** commit 1ff33c9f

---

## Claim 23: "fast, as its sibling cc-*.bats files are"

**Location:** commit 1ff33c9f
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the tags of `test/cc-*.bats`; does not question the choice of `fast`.
**Legibility-target:** for-author

Five of the six siblings are fast. `test/cc-sni-proxy-unittest.bats:2` is `# @category slow`. Precise version: "as most of its sibling files are".

**Evidence:** `test/cc-sni-proxy-unittest.bats:2`, `test/cc-push.bats:2`, `test/cc-verify.bats:2`

---

## Claim 24: "the 13 tests take 1.3 s"

**Location:** commit 1ff33c9f
**Type:** Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the count and the time on this machine; does not establish the time elsewhere.
**Legibility-target:** for-orchestrator-synthesis

The plan line is `1..13` and all pass. Executed: `timeout 300 bats test/cc-memory.bats`, cwd the worktree, exit 0, 2026-12-29T01:52:07Z. Three further timed runs, 01:53Z, took 1.79, 1.46 and 1.32 s.

**Evidence:** `/tmp/claude-1000/s/733115392223/scratchpad/fcf/ccmem.log`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/time.log`

---

## Claim 25: "hold is option 3 because --check-answer reads [2] as drop. What counts as a substantial surprise is defined in step 8; in doubt the cycle goes on and names the change. … takes it out of the queue, so with one slot it does not block the next work"

**Location:** commit 5ab545de
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the message's statements but one: its "a later [1] starts it" carries Claim 13's qualifier, and its "owner's answers" is Claim 2's.
**Legibility-target:** for-orchestrator-synthesis

Step 8 has `it changes what the owner would get or for whom` … `clearly larger than the question said` and `In doubt, it is not` / `one: name the change in the final message and go on` (`skills/dev-cycle/SKILL.md:1301-1305`). Executed: `timeout 300 bash /tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.sh`, cwd a fresh `mktemp -d` under `/tmp/claude-1000/s/733115392223/scratchpad/fcf`, exit 0, 2026-12-29T01:52:59Z. [2] reads `drop Q-130`.

**Evidence:** `skills/dev-cycle/SKILL.md:1220-1227`, `skills/dev-cycle/SKILL.md:1299-1305`, `/tmp/claude-1000/s/733115392223/scratchpad/fcf/probe.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 3** (`docs/dev-cycle.md:42-47`): the queue definition omits the held brief from those not counted; add it.
- **Claim 13** (`skills/dev-cycle/SKILL.md:1294-1295`, also `:1693` and commit 5ab545de): after a hold given in an answers file, a later [1] alone makes `--check-answer` skip; the old file's line must change too.
- **Claim 23** (commit 1ff33c9f): one sibling, `test/cc-sni-proxy-unittest.bats`, is slow; "as most of its siblings are".

### Unverifiable
- **Claim 20** (commit c1595c8d): "found by the full health check, after the last review pass" needs that run's log.

## Goal-Alignment Note

- Success criterion (restated verbatim): a report in the code-fact-check format at the path below with a verdict on every checkable claim.
- Answered: yes. 25 claims, each with a verdict.
- Out of scope: commits before c4baf0bd, the full test suite and a full health check, and whether a session follows the instruction text.
- Escalate: nothing. No path was found where a loop starts without a go.
- Decisions I made: evidence logs stay in the scratch folder; the owner's in-session words were checked against the quotes supplied to this checker, not a transcript.
