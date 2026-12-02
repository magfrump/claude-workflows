# Code Fact-Check Report

**Repository:** claude-workflows (branch feat/dev-cycle-one-decision-entries)
**Commit:** c17bcbb8
**Replication:** k=1 (loop pass, decision 031)
**Scope:** `git diff 5be5d979..c17bcbb8 -- skills/dev-cycle/SKILL.md test/scripts/build-loop-orchestrator.bats docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md` (commit dcb0cf3b's pass-1 fixes, plus that commit's message)
**Checked:** 2026-12-01
**Total claims checked:** 15
**Summary:** 13 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

Saved by the orchestrator from the agent's final message. Claims are kept with their verdicts and scope lines. Code excerpts are shortened to their cited lines.

---

## Claim 1: "`questions.sh index` takes ID, slug, route, Opened and Status from the heading and Needs lines, and its summary from the first prose line after them, which is the question in either order (it does not track fences)."

**Location:** `docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md:27`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers which fields `parse_entries` takes and that reordering the body does not change the summary. It does not establish that the summary is always the question: in an entry answered with a `Q-NNN:` line under Needs, the summary is that answer line.
**Legibility-target:** for-author

`scripts/questions.sh:246`: `want_summary && status != "" && /[^[:space:]]/ && !/^\*\*/ && !/^###/ && !/^</`. A `Q-NNN: [1]` answer line passes this filter, so it becomes the summary ahead of the question. A `**Answer:**` line does not. The conclusion that the order changes nothing holds.

**Evidence:** `scripts/questions.sh:213-262`

## Claim 2: "`--marker` prefixes every line with `> `, an empty one with a bare `>`, `scripts/build-loop.sh` lines 131, 1206, 1215"

**Location:** research doc `:29`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the documented prefix rule at the cited lines, not the implementation.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `scripts/build-loop.sh:129-133`, `:1203-1218`

## Claim 3: "So moving the table above the quoted material changes no key line and no key-line order: none of the three readers sees a difference."

**Location:** research doc `:31`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers every key-line pattern in ANSWER_AWK, QKEYS_AWK, ANSWERS_AWK and parse_entries, and FENCE_AWK's open rule, for lines starting `|` or `>`. It does not establish what happens to loop text the orchestrator writes at column 0 against the Rules.
**Legibility-target:** for-orchestrator-synthesis

Every reader anchors at column 0, after an optional `- ` at most (`scripts/lib/dev-cycle-read.sh:1183, 1198-1201`; `scripts/build-loop.sh:2195-2196, 2303-2313`). FENCE_AWK opens only on `` ` `` or `~` (`dev-cycle-read.sh:285-291`). An unclosed `<!--` is the one hazard, and the Rules (`SKILL.md:135`) and step 7 (`:951-953`) both replace it. ANSWERS_AWK classes a commit adding such lines as not answers-only (`:2198`). This is by design.

**Evidence:** `scripts/lib/dev-cycle-read.sh:277-300, 1173-1215`; `scripts/build-loop.sh:2180-2199, 2303-2313`

## Claim 4: "WHAT never saying parked or dropped (the digest reads those words before `Signal:`)"

**Location:** research doc `:48`; `skills/dev-cycle/SKILL.md:121-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The parked test applies only to Ideas items carrying reported friction. On an item with no `Signal:` the whole text is read.
**Legibility-target:** for-orchestrator-synthesis

`scripts/dev-cycle.sh:540-541`: `head = lt; if (index(head, "signal:")) head = substr(...)` / `parked = (head ~ /(^|[^a-z])(parked|dropped)([^a-z]|$)/)`.

**Evidence:** `scripts/dev-cycle.sh:517-549`

## Claim 5: "an `Asked:` item at TIP stops step 7 from merging the tip"

**Location:** research doc `:54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the skill's step 7 rule (`SKILL.md:819-824`, `:958`). It does not establish enforcement in `scripts/build-loop.sh`, which reads `Asked:` only in `--cycle-diff`.
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `skills/dev-cycle/SKILL.md:813-828, 955-962`; `scripts/build-loop.sh:2495-2660`

## Claim 6: "The release entry's count rule keys on what the installer reads (`devcontainer-config/` and `CLAUDE_HOME_SRC`) … keyed on the image, `global-instructions/CLAUDE.md` … would have been counted"

**Location:** research doc `:56`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers CLAUDE_HOME_SRC and the image's COPY source. The installer stages named PAYLOAD items inside `devcontainer-config/`, not the whole directory.
**Legibility-target:** for-orchestrator-synthesis

`devcontainer-config/install.sh:146`: `CLAUDE_HOME_SRC=(global-instructions/CLAUDE.md skills workflows guides patterns hooks scripts)`. Entries are staged under their basename (`:144-145`), via `COPY claude-home/ /opt/claude-workflows/` (`Dockerfile:508`). Listed: `devcontainer-config/`, `global-instructions/CLAUDE.md`, `skills/`, `workflows/`, `guides/`, `patterns/`, `hooks/`, `scripts/`. Counted: `docs/`, `test/`, `archive/`, `runs/`, `templates/`, `profiles/`.

**Evidence:** `devcontainer-config/install.sh:121, 139-146`; `devcontainer-config/Dockerfile:508`

## Claim 7: "`skills/dev-cycle/SKILL.md` goes from 1250 to 1279 lines: net +29 after review pass 1 (+24 before it) … (49 lines added, 20 removed)"

**Location:** research doc `:65`
**Type:** Configuration (counts)
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts against base 129b8036 (the same against main), and the bullet's length (20 lines, `SKILL.md:116-135`).
**Legibility-target:** for-orchestrator-synthesis

Run 2026-12-02T00:17:14Z, exit 0: `git show 129b8036:skills/dev-cycle/SKILL.md | wc -l` → 1250; `wc -l` → 1279; numstat → `49 20`; at 5be5d979 → 1274.

## Claim 8: "written after the signal on that item's roadmap line as `Default DATE: WHAT` …"

**Location:** `skills/dev-cycle/SKILL.md:120-122`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** It does not establish where a Default goes on Now and Next lines, which carry a motive rather than a `Signal:`.
**Legibility-target:** for-orchestrator-synthesis

## Claim 9: owner words only from the default branch's questions files, answers files or `docs/decisions/`, quoted with PATH:LINE

**Location:** `skills/dev-cycle/SKILL.md:127-130`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Step 7's pick clause (`:908-910`) relies on the Rules pointer and does not restate the limit. No script enforces it; it is prose only.
**Legibility-target:** for-orchestrator-synthesis

## Claim 10: "text quoted verbatim (… not step 7's one-line reason) goes last. Loop text and quoted owner words sit in table cells or on `> ` lines …"

**Location:** `skills/dev-cycle/SKILL.md:133-135`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Matches step 7's order (`:950-954`) and its `<!--` replacement. Compliance is prose only.
**Legibility-target:** for-orchestrator-synthesis

## Claim 11: the step 0.1 count rule names `devcontainer-config/` and CLAUDE_HOME_SRC, `global-instructions/CLAUDE.md` among them

**Location:** `skills/dev-cycle/SKILL.md:303-306`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Same as Claim 6. It does not establish how a hypothetical second file under `global-instructions/` would be treated.
**Legibility-target:** for-orchestrator-synthesis

## Claim 12: step 6 "unless building it needs an owner call (the Rules' "One decision per entry" says when)"

**Location:** `skills/dev-cycle/SKILL.md:793-794`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** The pointer's target is the test at `:122-127`.
**Legibility-target:** for-orchestrator-synthesis

## Claim 13: "a Now item `- **Agent: apply Q-NNN, STEM's pick**` that step 6 acts on once it is answered" (research doc `:54`: "step 6's existing reading of items an open entry holds takes it up once answered")

**Location:** `skills/dev-cycle/SKILL.md:911-913`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the surfacing: the digest stops listing the item as held once Q-NNN is ANSWERED (`scripts/dev-cycle.sh:566-567`), and step 6 acts on items "no open entry or watch names" (`SKILL.md:761-763`). It does not establish that any step 6 outcome applies an answer that differs from the pick.
**Legibility-target:** for-author

Step 6's outcomes are Done ("its hold was answered and nothing follows", `:764-765`), parked to Ideas, an outside hold that stays, and filing an entry (`:766-772`). None says "apply the answer". If the owner names a different pick, something follows, and only step 3's stale-agent-work rule (`:621-625`) would do it. The research doc's "items an open entry holds" inverts the digest's category.

**Evidence:** `scripts/dev-cycle.sh:498-578`; `skills/dev-cycle/SKILL.md:621-628, 759-776, 906-915`

## Claim 14: the final message's "one line from you, in session, overrules any of them"

**Location:** `skills/dev-cycle/SKILL.md:1261`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers presence and the pin (`test/scripts/build-loop-orchestrator.bats:500`). It does not establish that "in session" is a channel the gate reads.
**Legibility-target:** for-orchestrator-synthesis

## Claim 15: the bats case pins the Rules phrases against the bullet alone and pins the step 3, 4b and 6 pointers

**Location:** `test/scripts/build-loop-orchestrator.bats:494-513`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** The case passes at c17bcbb8. A mutation probe that moved a phrase out of the bullet made the bullet extract miss it while the whole-file string still had it. The final-message and rider pins are file-wide on purpose. Step 8 is not pinned (the research doc says why).
**Legibility-target:** for-orchestrator-synthesis

Runs: `timeout 300 bats test/scripts/build-loop-orchestrator.bats -f 'one decision per owner entry'` → ok, exit 0. The mutation probe ran on a scratch copy and was deleted.

---

## Claims Requiring Attention

### Incorrect
(none)

### Stale
(none)

### Mostly Accurate
- **Claim 1** (research doc `:27`): answered entries index the `Q-NNN:` answer line. The "either order" conclusion holds.
- **Claim 13** (`SKILL.md:911-913`, research doc `:54`): step 6 surfaces the item once it is answered, but none of its outcomes applies a different pick.

### Unverifiable
(none)

## Escalations

- `skills/dev-cycle/SKILL.md:911-913`, raised by r1, addressee: orchestrator. Claim 13's gap is a behavioral hole in the A1 fix: no step 6 outcome applies a different pick.

---

## Goal-Alignment Note
- Success criterion (restated verbatim): a fact-check report in the code-fact-check skill's format, returned in full as your final message.
- Answered: yes. All 8 brief items are covered.
- Out of scope: commits 5be5d979 and 7c31d0b7 (context only), the merge's other paths, and design judgments.
- Escalate: Claim 13's gap (no step 6 outcome applies a different pick).
