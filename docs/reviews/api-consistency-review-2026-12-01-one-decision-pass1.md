Commit: 5be5d979

# API Consistency Review: feat/dev-cycle-one-decision-entries (loop pass 1)

**Scope:** `git diff 129b8036...HEAD` (skills/dev-cycle/SKILL.md, test/scripts/build-loop-orchestrator.bats, docs/working/research-2026-11-26-dev-cycle-one-decision-entries.md)
**Date:** 2026-12-01
**Based on:** docs/reviews/code-fact-check-report-one-decision-pass1.md (k=1); brief `639ad062:docs/working/briefs/2026-11-26-dev-cycle-one-decision-entries.md`

## Baseline Conventions

The consumer-facing surfaces here are prose contracts, read by the owner, by scripts, and by other repos.

- **Owner entries** follow the global instructions' "Running questions document" grammar (`global-instructions/CLAUDE.md`): question, Why it's yours, Read, options table, Blocks, Interim, If the answer differs. The skill adds `**If you say no:**` after the question (SKILL.md:110-112). Every `you: judgment` entry that step 7 files has a fixed slug and a reader. Merge entries use `merge-STEM-SHA12` or `merge-gate-STEM-SHA12` and are found by their heading. Blocked, stopped and capped entries use `blocked-STEM-N`, `stopped-STEM-N` or `capped-` and are found through the brief's `Asked:` line (SKILL.md:941-953). Answers are read only through `--check-answer`: entry answer lines, and `Q-NNN: ANSWER` lines in `docs/human-author/answers-*` (SKILL.md:955-967). No step reads an owner answer that carries no Q-ID.
- **Roadmap line shapes** the digest tells apart (SKILL.md:757-761; scripts/dev-cycle.sh:521-577) are `parked (Q-NNN [n])` and `Dropped DATE:`, both placed before `Signal:`. Section 5 reads only an item's text before `Signal:` for `parked|dropped`, plus Q-IDs and the friction shapes `F-NNN` and "owner report". Agent work is written `- **Agent: TITLE** (filed YYYY-MM-DD, step N).` (SKILL.md:134). `--cycle-diff` (scripts/build-loop.sh:2393-2410) does not judge roadmap item lines. migrations.sh fingerprints only the step 6 template block (scripts/lib/migrations.sh:95-99).
- **Brief key lines** are column-0 `Key: value` lines with a capitalised key (`Status:`, `Policy:`, `Paths:`, `Branch:`, `Asked:`, `Applied:`, `Dispatched:`, `Rider left out:`). The brief convention migrations.sh fingerprints runs from "For each, write `docs/working/briefs/" to "line a loop's merge changes." (scripts/lib/migrations.sh:101-103).
- **References to Rules bullets** quote the bullet's bold name: `the Rules' "Attention is the budget"` (SKILL.md:1009, 1254). One older form leaves the name unquoted: `the Rules' three homes` (SKILL.md:333).
- **Cycle record lines** are numbered by step (`6.`, `7.`, `8.`). Holds and reasons go on the line for the step that acts on them.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| Rules bullet **One decision per entry** | rule name | "Attention is the budget", "Three homes", "Undocumented is broken"; global "One judgment per entry" | `skills/dev-cycle/SKILL.md:106-138`, `global-instructions/CLAUDE.md:281` | Consistent bullet form. The name differs from the global rule's ("decision" vs "judgment"), but the bullet maps the two explicitly. See F9. |
| `Default DATE: WHAT` | roadmap line shape | `Dropped DATE:`, `parked (Q-NNN [n])`, `**Agent: TITLE** (filed YYYY-MM-DD, step N)` | `skills/dev-cycle/SKILL.md:134, 757-772` | The shape matches `Dropped DATE:`. No placement relative to `Signal:` is given, it is missing from step 6's list of shapes, and no reader acts on it. See F3. |
| tentative-pick `you: judgment` entry (no slug) | entry kind | `merge-STEM-SHA12`, `blocked-STEM-N`, `stopped-STEM-N`, `main-checkout-files` | `skills/dev-cycle/SKILL.md:881-953, 932-939` | Inconsistent: it is the only step 7 entry with no slug, no `Asked:` item and no reader. See F1. |
| "one line from you overrules any of them" | owner-facing promise | `Q-235..237: [1]`, `Q-NNN: ANSWER` in answers files | `skills/dev-cycle/SKILL.md:955-967, 1255-1256` | Inconsistent: no step reads a line that carries no ID. See F2. |
| `review by choice:` | brief token | `Policy: review`, `Paths:`, `Rider left out: IDEA` | `skills/dev-cycle/SKILL.md:1022-1045, 736-742` | Minor: key-like but lowercase, nothing reads it, and it sits outside the fingerprinted brief block. See F7. |
| "the Rules' one-screen order" | rule reference | `the Rules' "Attention is the budget"`, `the Rules' three homes` | `skills/dev-cycle/SKILL.md:333, 1009, 1254` | Minor: it names a sentence inside a bullet, not the bullet. See F8. |
| "(one decision per entry: the Rules)" | rule reference | `the Rules' "One decision per entry"` (the same diff, :682, :790, :904) | `skills/dev-cycle/SKILL.md:682, 790, 904` | Minor: a third reference form, used in one place. See F8. |

## Findings

#### F1. A tentative-pick judgment entry has no slug, no `Asked:` item and no reader

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:901-910`, `:949-953`, `:955-958`
**Move:** 3 (consumer contract), 1 (baseline)
**Confidence:** High
**Legibility-target:** owner, orchestrator (future iteration)

Evidence:
> "else, if it needs the owner
>   by the Rules' test, it gets its own `you: judgment` entry, the loop's options with its pick
>   as the interim; else the pick stands"

> "this is for
> blocked, stopped and capped entries only, never a merge entry, which is found by its heading."

> "one call with the IDs (an `Asked:` item without its `@TIP`)
> of every brief's `Asked:` items and merge entries, less those on its `Applied:` line."

Every other `you: judgment` entry step 7 files has two things. It has a fixed slug, which `--cycle-diff` also requires for blocked and stopped entries (Q-141). It also has a reader: a merge entry is found by its heading, and blocked, stopped and capped entries are found through `Asked:`. The new entry gets neither. The `Asked:` rule names "blocked, stopped and capped entries only", and `--check-answer` is called only with `Asked:` items and merge entries. So an owner who answers this entry `[2]` is never read. The line "a different pick the user names becomes a roadmap item" has no step that carries it out. This matches the orchestrator's escalation in the fact-check.

**Recommendation:** Give the entry a slug, for example `pick-STEM-N`. Either add it to the `Asked:` rule (as `Q-NNN@TIP`) with an `Applied:` action for non-interim answers ("→ roadmap item", for example `noted`), or name the step that reads it.

#### F2. "One line from you overrules any of them" promises an answer path no step reads

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1255-1256`, `:119-122`, `:965-967`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** owner

Evidence:
> "each default the Rules' \"One decision per entry\" took, by where it is written, with the words \"one line from you overrules any of them\""

> "`--check-answer` also reads the owner's answers files on main (`docs/human-author/answers-*`,
> added on or after the entry's `Opened:` date; any other file there is not read), a line
> `Q-NNN: ANSWER` by the same option rule."

The owner's answer contract is a Q-ID line, written in an entry or in an answers file. A default has no ID by design, because it was not filed as an entry. Answers-file commits are classed `answers` (SKILL.md:384-388), but only their `Q-NNN:` lines are acted on. An owner who writes "overrule the default on X" in an answers file or a commit gets no reading step, and the final message has told them it works.

**Recommendation:** Name the path. Either "tell me in session, or file a line `Default ITEM: overruled, DO` in an answers file, which step 6 reads", with that step added, or reword the promise to match an existing reader ("answer in session; step 6 applies it").

#### F3. `Default DATE: WHAT` is a roadmap line shape that section 5 and step 6 do not read, so a "left as it is" default on a friction Idea is not stable

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:119-122`, `:757-761`, `:783-795`; `scripts/dev-cycle.sh:521-535`, `:574-577`
**Move:** 3 (consumer contract), 2 (shape against neighbours)
**Confidence:** Medium
**Legibility-target:** orchestrator (next iteration's step 6), digest

Precedent: a status shape placed before `Signal:` and listed in step 6's Ideas bullet, used in `skills/dev-cycle/SKILL.md:757-761` (`"Dropped DATE:"`, "parked") and `scripts/dev-cycle.sh:521-535`

Evidence:
> "let each other take the default the proposal gives if it is a
>   move the cycle makes alone (agent work, Done, or left as it is), written on that item's
>   roadmap line as `Default DATE: WHAT`"

> "A parked item says \"parked\" and a dropped one opens
>   \"Dropped DATE:\" before any `Signal:`, with the answer behind it, which is how the digest
>   tells them apart."

> `elif [[ "$sec" == Ideas && "$parked" == 1 ]]; then echo "${pre}says parked or dropped · \"$title\""`
> `else echo "${pre}no open entry or watch names it · \"$title\""; fi`

Take a friction Idea (a step 6 "Ideas carrying reported friction" item) whose default is "left as it is". The next digest still prints it as "no open entry or watch names it". Step 6 must then move it to Now or file an entry (SKILL.md:783-790), so the default quietly lapses after one cycle. The new shape is also not listed among the shapes step 6's Ideas bullet says the digest tells apart, and its position relative to `Signal:` is not stated. A WHAT written before `Signal:` that contains "parked" or "dropped" (for example "not parked") would be read as parked by `head ~ /(parked|dropped)/`. `--cycle-diff` does not judge item lines, so nothing refuses it.

**Recommendation:** State where the `Default` goes (after `Signal:`, or with WHAT kept free of "parked" and "dropped"). Then either add it to step 6's list, with the rule that a friction Idea under a "left as it is" default stays (the `6.` line naming the default), or limit friction Ideas' defaults to "agent work" (→ Now). An optional bats case could pin the placement.

#### F4. Two different tests for "needs the owner"

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:122-127` against `:787-790`
**Move:** 1 (baseline), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** orchestrator

Evidence (Rules):
> "An item needs the owner
>   when acting on it would change what is theirs (an instruction file, `docs/constraints.md`,
>   `docs/decisions/`, `docs/dev-cycle.md`, their host), spend their time or quota, reorder
>   priorities they stated, or rest on a fact only they have, and no answer or decision of
>   theirs on record settles it"

Evidence (step 6, edited in this diff):
> "unless building it needs an
>   owner call (it would reorder their stated priorities, or the fix is a choice only they
>   can make); then it gets its own entry (the Rules' \"One decision per entry\")."

Step 7 points at "the Rules' test" (SKILL.md:907), but step 6 keeps its own narrower parenthetical in the same sentence it repointed at the Rules. A friction Idea whose fix edits an instruction file, or spends the owner's quota, passes step 6's test and moves to Now as agent work. Under the Rules' test it would need an entry. The two readings disagree on which items reach the owner.

**Recommendation:** Replace step 6's parenthetical with "(the Rules' test, under \"One decision per entry\")", as step 7 does.

#### F5. Blocked and stopped entries keep loop-quoted `> Reason:` above the table, against the Rules' one-screen order

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:944-949` against `:128-131`
**Move:** 1 (baseline)
**Confidence:** High (fact-check: mostly accurate)
**Legibility-target:** owner

Evidence:
> "then its `**If you say no:**` line, then the reason, if any, as a line
> `> Reason: REASON` (...), then the options table, then `--marker`'s lines verbatim"

> "One screen: the
>   question, its `**If you say no:**` line, the lines needed to decide and the options table
>   come first, then the grammar's closing lines; text quoted verbatim (gate lines, a marker
>   body) goes last."

REASON is the loop's text, quoted. The Rules put quoted text last with no exception, and step 7 puts it above the table. A reader following either rule gets a different entry. The order step 7 gives is probably the intended one (the reason is one line, and the owner needs it to decide), but the Rules do not say that.

**Recommendation:** Add the exception to the Rules ("a one-line quoted reason the decision rests on may sit above the table"). Alternatively, move the reason below the table.

#### F6. The merge entry's order is only partly placed against the Rules' order

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:887-891`
**Move:** 1 (baseline)
**Confidence:** Medium
**Legibility-target:** owner

Evidence:
> "Its body, in the Rules' one-screen order (the TIP and `--check`'s lines below the
>   table): the full TIP (row 673), `--check`'s lines as printed (...), the `**How it was reviewed:**` line (below), and a note on each path"

The Rules put gate lines "last", after the grammar's closing lines. This text says only "below the table". Two items are not placed at all: the `**How it was reviewed:**` line and the per-path notes, which the owner needs in order to decide and so belong above the table. The list still runs in the old order (TIP first), so a literal reading of the list contradicts the parenthetical. The gate readers are unaffected (fact-check: verified).

**Recommendation:** Rewrite the list in screen order: How it was reviewed, path notes, attacker line, table, closing lines, then TIP and `--check` lines.

#### F7. The `review by choice:` token looks like a key line but nothing reads it, and it sits outside the fingerprinted brief block

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1044-1045`; `scripts/lib/migrations.sh:101-103`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** loop, reviewer of a brief

Precedent: capitalised column-0 `Key: value` brief lines (`Policy: review`, `Paths:`, `Rider left out: IDEA`) used in `skills/dev-cycle/SKILL.md:1027-1036, 740-742`

Evidence:
> "A review brief the policy rules above would let self-merge says why in one sentence holding
> `review by choice:`."

> `s == 2 && /line a loop.s merge changes\./ { e = 1; exit }`

Every other colon-terminated token in a brief is a capitalised key that a reader greps for. This one is lowercase, can sit anywhere in a sentence, and has no reader (`grep -rn 'review by choice'` finds only the skill, the test and the research doc). The sentence comes after "line a loop's merge changes.", where migrations.sh's `brief` fingerprint stops. A later change to this rule therefore will not trip the convention registry, unlike every other brief rule in that paragraph.

**Recommendation:** Pick one of two. If it is meant to be greppable, make it a key line (`Review by choice: WHY`) and move the sentence inside the fingerprinted block (this needs a `mig` registry line). If it is meant as prose, drop the backticked colon form.

#### F8. Three forms of reference to the same Rules bullet

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:619-620`, `:887`
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** orchestrator

Precedent: `the Rules' "BULLET NAME"` used in `skills/dev-cycle/SKILL.md:1009, 1254` and in this diff at `:682, :790, :904, :1256`

Evidence:
> "only one stuck on a choice becomes `you: judgment` (one decision per
>   entry: the Rules)"

> "Its body, in the Rules' one-screen order"

Four of the new references use the quoted bullet name. One inverts the form, and one names a sentence ("One screen:") inside the bullet rather than the bullet. A reader grepping `the Rules' "One decision per entry"` to find every step that applies the rule misses both.

**Recommendation:** Use `(the Rules' "One decision per entry")` at :619. At :887, write `in the one-screen order of the Rules' "One decision per entry"`.

#### F9. The bullet name differs from the global rule it applies

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:116-117`
**Move:** 2 (naming)
**Confidence:** High
**Legibility-target:** owner, other repos' readers

Precedent: "One judgment per entry" used in `global-instructions/CLAUDE.md:281`

Evidence:
> "- **One decision per entry** (the global instructions' \"One judgment per entry\", applied at
>   every step that files an entry)."

The skill names the rule "decision" where the global grammar says "judgment". The bullet maps the two explicitly and the global grammar is unchanged (criterion 9 holds), so this is noted only because a grep for the global name will not find the skill's references.

**Recommendation:** No change is needed. Optionally, name the bullet "One judgment per entry" to match.

#### F10. The step 7 pick rule and the Rules disagree on where a standing pick is written

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:121-122` against `:908`
**Move:** 7 (asymmetry)
**Confidence:** Medium
**Legibility-target:** orchestrator, owner

Evidence:
> "written on that item's
>   roadmap line as `Default DATE: WHAT` (a loop's pick: step 7)"

> "else the pick stands, the `7.` line and the final message saying so."

The Rules say defaults are written on roadmap lines and point at step 7 for a loop's pick. Step 7 writes a standing pick on the record's `7.` line instead, and the brief's roadmap line has moved to Done by then. The final message's "each default ... by where it is written" therefore has two homes to cite.

**Recommendation:** In the Rules, say "(a loop's pick: step 7, on the `7.` line)".

#### F11. A re-ranking entry is still "one" entry and does not point at the new rule

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:801-802` (unchanged)
**Move:** 1 (baseline)
**Confidence:** Low
**Legibility-target:** orchestrator

Evidence:
> "Re-ranking is proposed to the user as one `you: judgment` entry, not done, when it would
> reorder their stated priorities."

A re-rank is a single ordering decision, so it may correctly stay one entry. It is listed only because the brief's goal was to repoint every bundling sentence. The other bundling sentences (step 6 Ideas, step 4 deep audit, the step 1 stuck items) were all repointed.

**Recommendation:** Optionally add "(one decision: the order)" so a later reader does not split it.

## What Looks Good

- The global questions grammar is unchanged (criterion 9). The one-screen order keeps the global order (question, deciding lines, table, then Blocks, Interim, If the answer differs) and only places the skill's own additions. `migrations.sh check` exits 0 (rc=0, run in this review).
- New entries, including the split ones, pass `--cycle-diff` (new entries are free; scripts/build-loop.sh:213-224), and roadmap item lines are not judged, so no new line trips the gate.
- `Default DATE:` reuses the `Dropped DATE:` shape rather than inventing a new date format.
- Moving the tentative pick off the merge entry's [1] removes a real two-axis entry. `--check-answer`'s keep/drop/done mapping on merge entries now means only the merge.
- Four of six new Rules references use the established quoted form, and the old bundling sentences ("never one entry per Idea", "so [1] accepts the pick") are removed and pinned absent by the new bats case.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Tentative-pick entry: no slug, no `Asked:`, no reader | Inconsistent | `skills/dev-cycle/SKILL.md:901-910, 949-958` | High |
| 2 | "One line from you overrules" has no read path | Inconsistent | `skills/dev-cycle/SKILL.md:1255-1256, 965-967` | High |
| 3 | `Default DATE: WHAT` unread by section 5 and step 6; placement unstated | Inconsistent | `skills/dev-cycle/SKILL.md:119-122, 757-761, 783-795`; `scripts/dev-cycle.sh:521-577` | Medium |
| 4 | Two "needs the owner" tests (Rules vs step 6) | Inconsistent | `skills/dev-cycle/SKILL.md:122-127, 787-790` | High |
| 5 | `> Reason:` above the table, against "verbatim goes last" | Minor | `skills/dev-cycle/SKILL.md:944-949, 128-131` | High |
| 6 | Merge entry order only partly placed | Minor | `skills/dev-cycle/SKILL.md:887-891` | Medium |
| 7 | `review by choice:`: key-like, unread, outside the fingerprint | Minor | `skills/dev-cycle/SKILL.md:1044-1045` | Medium |
| 8 | Three reference forms for the same Rules bullet | Minor | `skills/dev-cycle/SKILL.md:619-620, 887` | High |
| 10 | Standing pick: roadmap line vs `7.` line | Minor | `skills/dev-cycle/SKILL.md:121-122, 908` | Medium |
| 9 | Bullet name differs from the global rule | Informational | `skills/dev-cycle/SKILL.md:116-117` | High |
| 11 | Re-ranking entry not pointed at the rule | Informational | `skills/dev-cycle/SKILL.md:801-802` | Low |

## Overall Assessment

The change keeps every machine contract intact. The global grammar, the merge gate's readers, `--cycle-diff`'s rules and the migration fingerprints are all unaffected. The inconsistencies are in the new owner-facing contracts the diff adds. F1 adds an entry kind with no reader, F2 promises an override with no read path, and F3 adds a roadmap shape the digest does not read. All three let an owner's answer, or a default, silently lapse. F4 leaves two definitions of the test the whole rule rests on. Each is fixable in place with a sentence or two. F1 also needs a slug and `Asked:` wiring, and F7, if acted on, needs a `mig` line. The rest are wording alignments.

## Goal-Alignment Note
- Success criterion (restated verbatim): a markdown report saved to docs/reviews/api-consistency-review-2026-12-01-one-decision-pass1.md in that checkout, structured per the api-consistency-reviewer skill, with "Commit: 5be5d979" at the top.
- Answered: report saved at that path with the skill's sections. Every finding with a location carries Evidence and a Legibility-target tag, and naming findings carry Precedent lines.
- Out of scope: security and performance; the bats case's overclaiming comments (a fact-check finding, not a contract); the research doc's line-count claim (fact-check, Incorrect).
- Escalate: F1 (the tentative-pick entry has no reader) restates the orchestrator's escalation with the contract evidence. F2 has the same shape: an owner-facing promise with no step that reads it.
