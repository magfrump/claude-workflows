Commit: 391df3ad

# API Consistency Review: feat/loop-spend-approval

**Scope:** whole branch diff `main...HEAD` (loop pass 1), read against the vocabulary that scripts, records and the owner share
**Date:** 2026-12-28
**Based on:** `docs/reviews/code-fact-check-report-2026-12-28-_feat..loop-spend-approval.md` (0 Incorrect)

Everything here is static reading, apart from results cited from the fact-check.

### Baseline Conventions

- **Entry slugs** are `KIND-STEM-SUFFIX`: `merge-STEM-SHA12`, `blocked-STEM-N`, `stopped-STEM-N`, `capped-STEM-N`. The suffix lets a second entry be filed for the same brief. Once-only entries have a fixed slug and the guard "unless WT's questions files hold one with that slug, open or answered" (`constraints-doc-missing`, `build-loop-policy-unset`).
- **Options** are read by position: [1] keep, [2] drop, [3] done, anything else `unrecognized` (`scripts/lib/dev-cycle-read.sh:1168-1184`).
- **`Applied:`** holds `Q-NNN=ACTION`. An ID on that line is never read again.
- **Records**: each numbered line has a template in step 9. Later steps read some of them (`7.`, `10.`).
- **Counts**: `ask_class` splits judgment entries by slug prefix into merge, re-dispatch and real choice.
- **Per-repo settings** live in `docs/dev-cycle.md`; the skill text is shared by every repo.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `approve-STEM` | entry slug | `merge-STEM-SHA12`, `stopped-STEM-N`, `build-loop-policy-unset` | `skills/dev-cycle/SKILL.md:1108-1110`, `:1568` | Name consistent. No suffix, so no second entry can be filed (Finding 1); unknown to the counter (Finding 3) |
| `[1] go`, `[2] drop` | option | `[1] merge` / `[2] drop`, `[1] keep` / `[2] drop` | `skills/dev-cycle/SKILL.md` steps 7 and 10 | Consistent with keep / drop |
| `Q-NNN=go` | `Applied:` item | `redispatch`, `merged`, `drop`, `noted` | `skills/dev-cycle/SKILL.md:1190-1194` | Consistent |
| `STEM spent: TOKENS tokens, TOOLS tools, MINUTES min` | record text | `Nk tokens, M min` | `skills/dev-cycle/SKILL.md`, step 9 reader-test line | Consistent in kind; absent from the template (Finding 6) |
| `Spent today: N tokens`, `N+?` | record text | `Nk+?` | same | Consistent marker for an unknown part |
| `awaiting go: STEM` | record text | `STEM dispatched N, not started (REASON)` | `skills/dev-cycle/SKILL.md:1475` | Fits the template's "or why not" |

### Findings

#### 1. An answer other than [1] or [2] is consumed, and the brief can then never get its go

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1178-1179`, with `:1123`, `:1192-1194` and `:1270-1271`
**Move:** 3 (consumer contract), 9 (idempotency)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim; the first and third quotes are parts of longer sentences, read whole):
- `:1178-1179`: "Anything else / starts nothing: the record, and the final message, which asks for [1] or [2]."
- `:1123`: "of every brief's `Asked:` items, merge entries and `approve-STEM` entry, less those on its `Applied:` line."
- `:1192-1194`: "ACTION being `redispatch`, `merged`, `go`, `drop` / or `noted` (`unrecognized`, but `redispatch` on an entry offering [4]), so each answer is acted on once"
- `:1271`: "unless WT's questions files hold one with that slug, open or answered."

Followed as written, an `unrecognized` approve answer gets `Q-NNN=noted`. That takes its ID out of every later `--check-answer` call, so the [1] the final message asks for is never read. No replacement can be filed either, because the slug is already used. The brief stays `absent` and holds its slot; with one slot, the queue stops.

The likely trigger is natural: the owner commits `Q-NNN: go`. The fact-check's probe shows `go` reads `unrecognized`, although the same words count when said in session (`:1515`).

A related gap: "a note you cannot apply gets no item, and the final message asks about it" (`:1175-1176`) does not say how the owner's reply is recorded on an entry that already holds `[1]`. Until it is, each iteration reads the same `keep` and the same note.

**Recommendation:** In the approve bullet, say that an answer other than keep or drop gets no `Applied:` item, so the ID is read again. Say that the owner's later answer in session replaces the entry's answer line, landed with `--answered`, for the unusable note too. Except approve entries from `noted` at `:1193`.

#### 2. The final message does not list approve entries in the block that a batched answer needs

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1518` against `:1659-1661` and `:1665`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim excerpts; both paragraphs read whole):
- `:1518`: "The batch answers only entries of those two kinds that block listed, never a later one"
- `:1659-1660`: "(merge / entries marked, with their open points and anything not checked, if any; several open ones also as one block, offered as `Q-235..237: [1]`"
- `:1665`: "(a merge entry's [1] marked "merge approved in session: merges next iteration", a [4] "re-dispatch with ALT, in session")"

Step 9 accepts a batch only for entries the block listed, but the block is defined for merge entries alone (fact-check claim 20). In a repo with several slots, "go on all three" has no listed block to refer to. If a session does list them, one mixed block would let "merge all three" sit beside entries whose [1] means go. The session-answer labels have the same gap: an in-session [2] on an approve entry takes effect next iteration, and nothing tells the owner so.

**Recommendation:** In the Final message, give open approve entries their own block (`Q-240..242: [1]` starts all three), separate from the merge block. Add labels for an in-session go ("starts this iteration") and drop ("closes next iteration").

#### 3. `questions.sh counts` files every approve entry under "real choice"

**Severity:** Inconsistent
**Location:** `scripts/questions.sh:949-951` (unchanged by the diff)
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

Precedent: a slug prefix gives a recurring loop entry its own class, used in `scripts/questions.sh:946-952`

Evidence (verbatim):
```
    elif [[ "$2" == merge-* ]]; then printf merge
    elif [[ "$2" == stopped-* || "$2" == blocked-* ]]; then printf re-dispatch
    else printf 'real choice'; fi
```

The weekly digest pastes this table as its ask counter. From this branch on, every brief adds one routine approval to "real choice", so that row's count, first-option share and waits stop describing real choices and cannot be compared with earlier weeks. The log row's own test for going back, "if briefs wait on the go longer than the quota they save is worth", needs the approve wait on its own. `capped-` already falls through the same way, but is rare.

**Recommendation:** Add an `approve` class (the function, the `classes` list, the first-option test on the row, and a test in `test/scripts/questions-counts.bats`). `questions.sh` is gate code, so if that is too much for this unit, file it as a roadmap item before the first weekly digest that would include approvals.

#### 4. A brainstorm request in an answers file is never read

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:746`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim excerpt; step 5 read whole): "it runs only when the user asks, in session or in an answers file."

Everywhere else an answers file means `docs/human-author/answers-*`, read by `--check-answer` as `Q-NNN: ANSWER` lines. That happens in step 7, after step 5. A brainstorm offer has no Q-ID, so no line form can carry the request, and no step says to open the file for free text (fact-check claim 12). The owner now has a documented route that silently does nothing; the automatic triggers that used to cover this are gone.

**Recommendation:** Either drop "or in an answers file", or have step 5 read the answers files changed by the `answers` commits step 0.2 listed, and name the line to write.

#### 5. A brief whose branch already exists starts its first loop with no go

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1584-1588`, with `:122`, `:1271` and `docs/dev-cycle.md:41`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility-target:** for-author

Evidence (verbatim excerpts; both bullets read whole):
- `:122`: "no build loop starts without their go"
- `:1587-1588`: "Any other: / `--prompt BRIEF --steal`"
- `scripts/build-loop.sh`, `status_fields`: `"ok "*) read -r _ _ sha ahead date <<<"$out"; loop=working ;;`

The go is tied to LOOP `absent`, which only means the branch does not exist. A hand-written brief that names an existing branch reads `working` with DISPATCHED 0. It gets no approve entry (step 8 files one only for `absent`) and goes to `--prompt`, which has no check for a first run. The guide that invites hand-written briefs (`guides/parallel-sessions.md:49`) asks for a `Branch: NAME` line without saying the branch must be new. Step 8 requires a new name only of briefs the cycle writes. This is an edge case, but it breaks an unqualified promise.

**Recommendation:** Tie the rule to a first run: DISPATCHED 0, whatever LOOP says, in both step 8's catch-up sentence and step 10. Or say in the guide and step 7 that a brief never dispatched whose branch exists is held.

#### 6. Neighbouring text still describes the old behavior

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:912`, `:1118-1119`, `:1470`, `:1472`; `guides/harness-feedback.md:143-144`; `scripts/dev-cycle.sh:713`
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

Evidence (verbatim; excerpts where a line runs on):
- `:912`: "- **absent**: not dispatched yet; step 10 takes it." No mention of the go.
- `:1118-1119`: "this is for / blocked, stopped and capped entries only, never a merge entry, which is found by its heading." Approve entries are also found by slug and are not named, so a session may add one to `Asked:`.
- `:1470`: "5. brainstorm: <ran: trigger / not due>". The only trigger is now a request, and `not due` must also carry the signals that hold.
- `:1472`: the `7.` template has no place for `STEM spent` or `Spent today`, which `:886-890` requires.
- `guides/harness-feedback.md:143-144`: "new seeds count toward the brainstorm / trigger, and the brainstorm moves surviving ideas to the roadmap's Ideas." Readers in other repos will expect their feedback to be picked up without a request (fact-check claim 9).
- `scripts/dev-cycle.sh:713`: "Step 5 (brainstorm triggers;". Counts only, so the least misleading.

**Recommendation:** Fix the four skill lines and the guide in this branch. The digest heading can wait for the next change to that script.

#### 7. The loop model is a setting kept in shared skill text

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1595`
**Move:** 1 (baseline conventions)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: owner-set loop settings as one key line each, used in `docs/dev-cycle.md` (`Build-loop policy:`, `Build-loop slots:`)

Evidence (verbatim excerpt; bullet read whole): "`model: opus` whatever this session runs on; the owner edits this line to change it"

Policy, slots, never globs and health copies are per-repo lines. The model is changed by editing the skill, which is gate code, applies to every repo that uses it, and takes effect only once the image is released. An owner who follows this sentence in another repo finds no such file there. The proposal had the same design, so this may be deliberate.

**Recommendation:** Keep the default. Say where the line is edited ("in claude-workflows, then a release; it applies to every repo"), or file a roadmap item for a `Build-loop model:` settings line.

#### 8. Other repos get the approval step with no setting and no notice

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1269-1279`; `docs/decisions/log.md:122`; `workflows/codebase-onboarding.md:453`
**Move:** 6 (versioning impact)
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Evidence (verbatim excerpt of the log row): "No build loop starts before the owner's go on its brief, one loop runs at a time, loops run on `opus`"

One slot is this repo's setting only; the skill's template still says `Build-loop slots: 3`. The go, the model and the brainstorm rule reach every repo at the next release. There, a `review` repo asks twice per unit (approve, then merge), and a repo with three slots can hold three approve entries at once. The mechanics handle this: undispatched briefs get their entry at the first iteration, and running loops continue. But the log row reads as if all five parts had one scope, and onboarding explains the merge policy without saying each loop also waits for a go.

**Recommendation:** Say in the log row that the slot count is this repo's and the rest applies everywhere. Add half a sentence on the go to the onboarding step, or file it (`workflows/` is on the never line).

### What Looks Good

- [1] and [2] keep their keep / drop meaning. Leaving out hold avoids a real misread by the shared option rule.
- `go` as its own `Applied:` action cannot be mistaken for a re-dispatch or a merge.
- Step 10's double condition (item on main, and answer still `keep`) means a changed mind stops an unstarted loop.
- Slots, queue counting, the fix-brief order and the Wait paragraph agree with each other and with `docs/dev-cycle.md`. Slots above 1 work: a brief waiting for its go does not block a later one that has it.
- Briefs written before the rule are covered, and the once-per-brief guard copies an existing form.
- The answer rule for merge entries is extended to approve entries, not written a second time.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Unusable approve answer is consumed; brief stuck | Inconsistent | `skills/dev-cycle/SKILL.md:1178` | High |
| 2 | Final message block omits approve entries | Inconsistent | `skills/dev-cycle/SKILL.md:1518`, `:1659` | High |
| 3 | Counter files approvals under "real choice" | Inconsistent | `scripts/questions.sh:949` | High |
| 4 | Brainstorm request in an answers file is never read | Inconsistent | `skills/dev-cycle/SKILL.md:746` | High |
| 5 | Existing branch: first loop starts with no go | Inconsistent | `skills/dev-cycle/SKILL.md:1584` | Medium |
| 6 | Neighbouring text describes old behavior | Minor | `skills/dev-cycle/SKILL.md:912` and others | High |
| 7 | Loop model set in shared skill text | Minor | `skills/dev-cycle/SKILL.md:1595` | Medium |
| 8 | Other repos get the step with no notice | Informational | `docs/decisions/log.md:122` | Medium |

### Overall Assessment

The new vocabulary fits the existing one, and nothing breaks a script or an existing record. The main path (brief, entry, go, start) and the drop path have no dead end. The problems are at the edges: an answer that is neither option strands the brief (1), a promised route is not read (4), and one kind of brief avoids the rule (5). Findings 1, 2, 4, 5 and 6 are wording fixes in this branch. Finding 3 is a small code change that can be filed instead.

## Goal-Alignment Note

**Success criterion (verbatim):** a report saved to docs/reviews/api-consistency-review-2026-12-28-_feat..loop-spend-approval.md, structured per the api-consistency-reviewer skill.

**Answered:** agreement of the new text with entry slugs, option numbering, `Applied:` items, record lines 5., 7., 8. and 10., the counts classes, the owner-questions guide (no conflict found), the settings doc, and repos with more slots or `review` policy; dead ends on each new branch (1, 4, 5); the same thing said in two places in different words (2, 6).

**Out of scope:** whether asking before each loop is the right design; test coverage gaps (fact-check claim 25); whether `--start` should enforce the go in code (fact-check claim 11).

**Escalate:** nothing needs the owner before a fix round. Finding 7's settings line is a design choice; the wording fix does not depend on it.
