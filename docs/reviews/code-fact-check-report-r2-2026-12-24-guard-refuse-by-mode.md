Commit: 2299e1f5

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-24-guard-refuse-by-mode (branch feat/guard-refuse-by-mode)
**Scope:** `main...HEAD` without `docs/reviews/` and `runs/`; the three commit messages; other live text the change could make wrong
**Checked:** 2026-12-24 (runs stamped 2026-12-25 UTC)
**Total claims checked:** 24
**Summary:** 18 verified, 5 mostly accurate, 0 stale, 0 incorrect, 1 unverifiable

Nothing found would make a reader act wrongly on the guard, its refusal texts or the guides. The five loose claims are in the research doc (3), one test comment and one commit message.

`docs/reviews/hallucination-patterns.md` was read in part (long entries cut). No claim matched an entry read, and no new pattern was found.

**Provenance for executed claims.** `S` = `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/fc-p2/tmp.HgGNxa6Ejx`.

| Run | Command | cwd | Exit | UTC | Output |
|---|---|---|---|---|---|
| R1 | `timeout 115 python3 $S/cmp.py` (old and new guard on the same payloads, whole stdout, stderr and exit code compared) | worktree | 0 | 04:06:44 to 04:08:03 | `$S/cmp.out` |
| R2 | `bats new/test/hooks/guard-ask-modes.bats` (copy of HEAD) | `$S` | 0 | 04:08:25 | `$S/new-ask.txt` |
| R3 | the same with `guard-old.py` as the guard | `$S` | 1 | 04:08:25 | `$S/old-ask.txt` |
| R4 | the four older guard test files, with `plan` and `auto` taken off `ASK_MODES` | `$S` | 0 each | done by 04:12:36 | `$S/noauto-*.txt` |
| R5 | the four older guard test files on HEAD | `$S` | 0 each | done by 04:12:36 | `$S/new-guard-*.txt`, `$S/new-web-taint-mark.txt` |
| R6 | `timeout 60 python3 $S/guide.py` (the guide's own payload line, read from the guide) | worktree | 0 (each guard call; the script's own code was masked by a pipe) | 04:09:09 | `$S/guide.out` |

`guard-old.py` is byte-identical to `main:hooks/guard-trusted-writes.py` (`cmp`).

---

## Claim 1: "a subagent's Bash command is denied there instead of asked, and so is every such write in `bypassPermissions` or a permission mode the guard does not know or is not told"

**Location:** `README.md:160`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers soft writes the guard recognises in a marked session; does not establish anything for shell writes it does not recognise.

`if not can_ask or (bash and subagent):` leads to `emit("deny", …)` (`hooks/guard-trusted-writes.py:369-391`; `soft_gate` continues to :400, read). In R1 every old "ask" with `bypassPermissions` or no mode became "deny" (236 of 236).

**Evidence:** `hooks/guard-trusted-writes.py:359-400`, `$S/cmp.out`

---

## Claim 2: the plan's approach, steps and test table

**Location:** `docs/working/plan-2026-12-24-guard-refuse-by-mode.md:10-38`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the approach sentence and the six expected behaviours (R2 passes 11 of 11); does not establish the context-cost figures.

`can_ask = mode in ASK_MODES` (`hooks/guard-trusted-writes.py:368`) is the rule the plan states.

**Evidence:** `hooks/guard-trusted-writes.py:359-400`, `$S/new-ask.txt`

---

## Claim 3: the pre-mortem's bypass families (6 closed, 8 left) and "Checked before shipping: the subagent sends `auto`"

**Location:** `docs/working/pre-mortem-2026-12-24-guard-refuse-by-mode.md:9-38`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the code, the study's section 6 and the saved live check; does not establish that the list of open families is complete, nor families 9, 11 and 14 by a run here.

The saved output shows `HOOKSAW [('Agent', 'auto', False), ('Read', 'auto', True), ('Write', 'auto', True)]` (`live-check.txt`, part C). `TODO(N2)` and `TODO(A8)` exist (`hooks/guard-trusted-writes.py:747`, `:767`).

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`, `docs/working/research-2026-12-24-guard-ask-by-mode.md:231-240`

---

## Claim 4: "76,189 recorded calls went through the old and the new guard in each of the five: 380,945 answers, all the same to the byte, reasons included."

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:11`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the arithmetic and the saved counts; does not establish "reasons included" for the replay itself, since the saved file holds decisions and `diff: none` but not how answers were compared (Claim 18 shows byte identity on other inputs).

71,053 + 5,136 = 76,189, and five times that is 380,945. The `same:` rows divided by five give the table's 24, 820, 70,209, 162 and 4,974. The `off:` rows add up to the same totals.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/replay-counts.txt`

---

## Claim 5: "the 24 are refused, the rest the same"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:40`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers the "In `bypassPermissions`, or with no mode" cell for shell commands; does not question the decisions, which are the same.

The 820 hard denials keep their decision, but their text changes off the list: `only_clean = ("" if mode in ASK_MODES else ", but only if this session fetched no web content: …")` (`hooks/guard-trusted-writes.py:873-875`; `main()` continues to :947, read). Line 11 uses "the same" to mean "to the byte, reasons included", so the cell reads as more than is true. The doc's own Invariants section gets it right. Precise version: "the rest get the same decision (the 820 refusals gain one clause)".

**Evidence:** `hooks/guard-trusted-writes.py:861-887`, `$S/cmp.out` (last text printed), `replay-counts.txt`

---

## Claim 6: the live-check table and the notes below it

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:43-57`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement of every row with the saved output, and that the output is for this guard; does not repeat the live run, and `plan`, `auto` and the subagent rows cover Write only.

The saved header says `guard sha256 d4f78fbb79d76f79`, which is the first 16 digits of HEAD's guard. So "made with the guard as it is after review pass 1" is true. The mode switches, `manual` arriving as `default`, and the relative-path gap (`repo-skill:Bash LANDED hook=none`) are all there.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`

---

## Claim 7: "Eight of its eleven cases fail on the old guard. The three that pass there cover what must not change"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:59`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers which cases fail; does not establish that each failing case fails at every assertion.

R3: cases 2, 3, 4, 5, 8, 9, 10 and 11 fail. Cases 1 (the five modes), 6 (no answer) and 7 (hard rules) pass. R2: all 11 pass on HEAD.

**Evidence:** `$S/old-ask.txt`, `$S/new-ask.txt`

---

## Claim 8: "(a Claude Code release renamed a mode, or stopped sending it: then every such write is refused, and `ASK_MODES` needs the new name)"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:89`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the remedy named for the two causes; does not question that such writes are refused.

For a renamed mode the remedy is right. If the release stopped sending the field, there is no new name to add: `mode = data.get("permission_mode")` gives `None` (`hooks/guard-trusted-writes.py:854`), and the guard would need a decision on a missing mode. The refusal text says only that the list "needs fixing", which is loose enough to hold. Precise version: "…needs the new name; if the field is gone, the guard needs another way to tell the mode".

**Evidence:** `hooks/guard-trusted-writes.py:331`, `:368`, `:381-383`, `:854`

---

## Claim 9: "take `auto` and `plan` out of `ASK_MODES`. No other code changes, and the four older test files still pass."

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:93` (the header says the same, `hooks/guard-trusted-writes.py:176-177`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers that one-line edit and the five guard test files; does not establish that the list of texts to change by hand is complete.

R4: 24, 11, 17 and 127 cases pass, none fail. In `guard-ask-modes.bats` only case 1 fails, which is the `ASKING` list the doc says to edit.

**Evidence:** `$S/noauto-*.txt`

---

## Claim 10: "four guard test files now carry their own copy of the same helpers, and one new input field cost edits in all four"

**Location:** `docs/working/research-2026-12-24-guard-refuse-by-mode.md:95`
**Type:** Architectural
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which files hold the helpers and which got the field; does not question the advice to share a helper.

Two different sets of four are merged.
- Files with their own `decide`: `guard-ask-modes.bats`, `guard-scratch-pass.bats`, `guard-subagent-deny.bats`, `guard-trusted-writes.bats`.
- Files edited to add `permission_mode`: the last three and `web-taint-mark.bats`. `guard-ask-modes.bats` is new and had the field from the start.

(paraphrased — no quote available because it is a comparison of definitions and diff hunks across five files.) `expect` is in three of the first four, not in `guard-trusted-writes.bats`. Precise version: "…cost edits in the three older ones and in `web-taint-mark.bats`".

**Evidence:** `test/hooks/guard-ask-modes.bats:49`, `test/hooks/guard-scratch-pass.bats:48`, `test/hooks/guard-subagent-deny.bats:35`, `test/hooks/guard-trusted-writes.bats:1365`, `test/hooks/web-taint-mark.bats:51-54`

---

## Claim 11: the bare-host guide's example: "ask"; "Without `permission_mode`, or with `bypassPermissions` there, the same call gives "deny""; "Then clear the mark, after which the guard says nothing"

**Location:** `guides/bare-host-hook-wiring.md:171-184`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the guide's payload line on this branch's guard, with a temp home and mark folder; does not run it against an installed `~/.claude/hooks/` copy or the literal `/tmp/cc-web-taint`.

R6: as given `ask`, no mode `deny`, bypass `deny`, cleared no output.

**Evidence:** `$S/guide.out`

---

## Claim 12: "In headless runs on Claude Code 2.1.347 to 2.1.358, a deny rule held against a hook "ask"", and the new gap entry on modes

**Location:** `guides/bare-host-hook-wiring.md:93-98`, and the "Known accepted gaps" bullet on permission modes
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers four measured versions (2.1.347, .348, .354, .358); does not establish the versions between them or the interactive screen.

The 2.1.348 and 2.1.354 re-runs mark P1 and P8 "Held". The study's section 5 covers 2.1.358. The gap entry matches `ASK_MODES` and the study's results.

**Evidence:** `docs/working/research-2026-12-15-probe-rerun-2-1-348.md:49-62`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md:57-70`, `docs/working/research-2026-12-24-guard-ask-by-mode.md:191-200`

---

## Claim 13: the new sentences in the two other guides

**Location:** `guides/cc-isolated-usage.md:204-211`, `guides/sandbox-tool-map.md:44-45`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the modes, both callers, and Bash on project settings being refused in every mode; does not establish that every Bash write to a listed file is seen (a relative `skills/…` path gets no answer), and "refused in every mode" also holds for a CLAUDE.md named beside a home or `.claude` reference, which the row does not say.

`echo x > .claude/settings.json` is denied in all ten mode values that case 7 of the new tests tries.

**Evidence:** `test/hooks/guard-ask-modes.bats:151-158`, `$S/new-ask.txt`, `$S/cmp.out`

---

## Claim 14: "It did not on 2.1.347, 2.1.348, 2.1.354 and 2.1.358 (headless). This hook still never asks on a HARD path"

**Location:** `hooks/guard-trusted-writes.py:16-19` (also `:628-629`, `:907-908`)
**Type:** Reference / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the versions and that no hard branch reaches an ask; does not establish later releases.

Only `soft_gate` holds an ask (`emit("ask", …)` at :393 and :399). `main` calls it only under `tier == "soft"` (:888, :942). The wordings match the study's section 5.

**Evidence:** `hooks/guard-trusted-writes.py:359-400`, `:832-947`

---

## Claim 15: the header's "Modes" part

**Location:** `hooks/guard-trusted-writes.py:162-178` (and `:63-64`)
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers agreement with the study's tables and the saved live check; does not establish what `auto` or `plan` do after an approval, which the text says itself.

The `.claude/worktrees/` note, "a prompt or a refusal" for `dontAsk`, "NOT PROVEN" for `auto` and `plan`, and "deny held in all six modes" each match a study result.

**Evidence:** `docs/working/research-2026-12-24-guard-ask-by-mode.md:55-87`, `live-check.txt`

---

## Claim 16: the comments on `ASK_MODES`, `NO_ASK_END`, `BASH_DENY`, `soft_gate`, `classify_path` and the hard Bash branch

**Location:** `hooks/guard-trusted-writes.py:328-343`, `:359-364`, `:656-657`, `:870-872`
**Type:** Behavioral / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each new or changed comment against the code beside it; does not assess the reasons given.

`NO_ASK_END` names exactly `default` and `acceptEdits`, both on the list. The hard Bash branch reads `mode` and never calls `taint_state`. `grep` finds no `SUBAGENT_BASH` or `subagent_bash` left in live code.

**Evidence:** `hooks/guard-trusted-writes.py:328-400`, `:858-895`

---

## Claim 17: every sentence of the refusal texts, for each reader

**Location:** `hooks/guard-trusted-writes.py:334-391`, `:873-887`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers main conversation and subagent, file tool and Bash, marked and unreadable mark, mode named, missing or not text; does not establish that an agent follows the text.

- **Off the list:** neither caller is told the main thread would be asked, or to use Edit or Write for the change. The scratch advice says the Write "can be refused too".
- **Subagent in a listed mode:** still pointed to Edit or Write, and the guard does ask there.
- **Unreadable mark:** the cause names the error and does not claim a page was fetched.
- **Hard Bash refusal off the list:** makes no claim about the mark. Its condition is true whichever way the mark stands.
- **Unmarked session:** never sees the soft texts.
- **Odd mode values:** all ten tried (`null`, 5, 0, `true`, a list, an object, empty, a lone surrogate, 100 characters, `bypassPermissions`) gave exit 0 and "deny", with nothing on stderr.

**Evidence:** `$S/cmp.out`, `$S/new-ask.txt`

---

## Claim 18: "every answer in the five modes stay as they were" (byte for byte)

**Location:** commit 1320fe61, commit 2299e1f5, `docs/working/research-2026-12-24-guard-refuse-by-mode.md:11`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 1,740 of my own payloads (29 calls × 6 session states × 2 callers × 5 modes); does not cover every possible input, or a job folder set by `CLAUDE_JOB_DIR`.

R1: `listed {'same': 1740} []`. The session states were an empty mark, a mark with a fetch log, unmarked, unreadable, own scratch and no session id. R5 also passes in full (24, 11, 17 and 127 cases).

**Evidence:** `$S/cmp.out`, `$S/new-*.txt`

---

## Claim 19: "one file and one command go through every mode, and every file, tool and command through one mode of each kind"

**Location:** `test/hooks/guard-ask-modes.bats:88-89`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers which tools the two file-tool cases send; does not question the guard, which asks for MultiEdit in a listed mode (`guard-subagent-deny.bats` covers it).

True for files and commands. For tools, the asking side sends Write, Bash and `expect '0 ask' default marked Edit "${SOFT[0]}"` (`:98`), but no MultiEdit. The refusing side has `for t in Edit MultiEdit; do` (`:106`). Fix: send MultiEdit in `default` too, or drop "tool" from the comment.

**Evidence:** `test/hooks/guard-ask-modes.bats:90-109`, `test/hooks/guard-subagent-deny.bats` (`for tool in Edit Write MultiEdit`)

---

## Claim 20: the other new or changed test comments and titles

**Location:** `test/hooks/guard-ask-modes.bats:1-211`, `test/hooks/guard-subagent-deny.bats:8-9`, `test/hooks/guard-trusted-writes.bats:13-18` and `:1385`, `test/link-claude-home-wiring.bats:281-284`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers titles against case bodies and pass results; does not establish the rest of `link-claude-home-wiring.bats`, where only the changed case was run (it passes).

The recorded scratch number matches `NUM=408617057420` (`test/hooks/guard-scratch-pass.bats:20`). The reworded #39344 comments match the study's section 5.

**Evidence:** `$S/new-ask.txt`, `$S/new-guard-*.txt`

---

## Claim 21: both `Live-verified:` trailers and the behaviour the messages describe

**Location:** commits 1320fe61 and 2299e1f5
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers 2299e1f5's "with this exact file, in all six modes, for subagents, and across mode switches" by hash and saved rows; does not establish 1320fe61's own run, because the saved output is for the later file.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/live-check.txt`

---

## Claim 22: "Size: 378 code lines against main"

**Location:** commit 1320fe61 (message body)
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the count for that commit; does not change the gate's outcome, since both numbers are under 400.

`git diff --shortstat 1320fe61^ 1320fe61` gives 331 insertions and 59 deletions, which is 390, and none of those files is under `docs/` or `runs/`. This is already recorded in `docs/reviews/override-log.md` as accepted, because the message cannot be changed. No action.

**Evidence:** commit 1320fe61, `workflows/pr-prep.md:91`

---

## Claim 23: "the same to the byte (660 own payloads …)"

**Location:** commit 2299e1f5 (message body)
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers only the count of 660; the property itself is Verified in Claim 18.

No saved output under `runs/` holds this run (paraphrased — no quote available because the claim is about a missing record). The script or its output would settle it.

**Evidence:** `runs/guard-refuse-by-mode-2026-12-24/`

---

## Claim 24: no other live text is made wrong by the change

**Location:** repo-wide search: `hooks/`, `guides/`, `scripts/`, `skills/`, `workflows/`, `global-instructions/`, `devcontainer-config/`, `docs/working/watching.md`, `docs/roadmap.md`
**Type:** Staleness
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers texts found by searching for the guard's name, #39344, taint and `bypassPermissions`; does not cover dated records, or texts that describe the ask in other words.

- `hooks/web-taint-mark.py:85-86` ("will ask for review or be refused") is still true.
- `hooks/wiring.json:40-43` is true, and the study leaves it for its next edit.
- `docs/roadmap.md:346-352` still states the #39344 premise, but a dated note there corrects it, and the file is out of the brief's scope.
- Watch Q-535 (`docs/working/watching.md:508`) says the guard "asks" without naming a mode. The research doc warns about it, and that file is out of scope too.

**Evidence:** the locations above

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 5** (`docs/working/research-2026-12-24-guard-refuse-by-mode.md:40`): off the list, the 820 hard refusals keep their decision but gain a clause; say "same decision".
- **Claim 8** (same file, `:89`): if Claude Code stops sending the mode, there is no "new name" to add to `ASK_MODES`.
- **Claim 10** (same file, `:95`): the four files with copied helpers are not the four that needed the new field; `web-taint-mark.bats` got it, `guard-ask-modes.bats` did not.
- **Claim 19** (`test/hooks/guard-ask-modes.bats:88-89`): "every … tool" is not true on the asking side, where MultiEdit is not sent.
- **Claim 22** (commit 1320fe61): 378 should be 390; already logged as accepted.

### Unverifiable
- **Claim 23** (commit 2299e1f5): the 660-payload run left no saved output.

## Goal-Alignment Note

**Success criterion (restated):** a markdown report structured per the code-fact-check skill, returned in full, that checks the claims this diff adds or changes.

**Answered:** the guard's header, comments and refusal texts for each reader; byte identity in the five modes on my own inputs; which new cases fail on the old guard; the guides and README, with the bare-host example run; the research doc, plan and pre-mortem against the saved runs and the study; the three commit messages; a search for other text made wrong.

**Out of scope:** code quality; whether the question reaches the owner in `auto` (Q-538); repeating the live check or the replay; the full test suite; the reports under `docs/reviews/`. I opened only the TD5 parts of the tech-debt review and this branch's override-log rows, to check references to them. I did not open the fact-check reports there.

**Escalate:** nothing blocks the merge on factual grounds. Claims 5, 8, 10 and 19 are one-line text fixes. One process point, not a claim: step 1a's size count for the branch is now 409 lines. That is above the ~400 entry figure and below the ~800 limit that applies once the review loop has started. Commit 2299e1f5 carries no `Size:` line, which `workflows/review-fix-loop.md:83` asks for.

Nothing in the worktree was changed, and no process of mine is still running.
