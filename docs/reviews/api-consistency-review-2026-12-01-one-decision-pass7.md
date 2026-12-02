Commit: a5b40578

# API Consistency Review — feat/dev-cycle-one-decision-entries, pass 7

**Scope:** `git diff c6c5f843..HEAD -- skills test docs/working` (HEAD a5b40578): `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, the research doc
**Date:** 2026-12-01
**Based on:** `docs/reviews/code-fact-check-report-one-decision-pass7.md` (14 Verified, 1 Stale, 1 Mostly accurate, 0 Incorrect)

The contract under review: a merge entry's options, the answer words that select them, the `Applied:` items they record, and the steps of the skill that point at each other (step 7 collect, step 9 session answers, the final message, the wakeup rule).

## Baseline Conventions

- **Option labels.** An entry's options are numbered bold labels, each a short verb phrase: merge entry `**[1] merge**, **[2] drop**, **[3] changes needed**` (SKILL.md:898-899); stopped entry `**[1] re-dispatch** and **[2] drop**` (:991 area); policy entry `**[1] self-merge**`, `**[2] self-merge, with never globs**`, `**[3] review**` (:1217-1219). A blocked entry carries the loop's own numbers and may run past [3] (:980-981).
- **Answer words.** One rule, `OPTION_AWK` in `scripts/lib/dev-cycle-read.sh:1156-1170`, shared by entry answer lines and answers files. Leading token `[1]`, or bare `1`/`keep` followed by end, punctuation or a dash, reads `keep`; likewise 2/`drop`, 3/`done`; anything else is `unrecognized`. SKILL.md:963-966 restates it.
- **Session answers.** Step 9 writes every in-session answer as `Q-NNN: [N]`, translating a label such as "Q-NNN merge" to its number (SKILL.md:1166-1173). It lands them with `--answered`. The final message marks a merge entry's such ID "merge approved in session: merges next iteration" (:1269). The wakeup rule schedules one wakeup for "a merge entry's answer this iteration landed through `--answered` (step 7 merges it next)" (:1279-1280).
- **Applied actions.** `Q-NNN=ACTION`, ACTION one of `redispatch`, `merged`, `drop`, `noted` (:996-998). Merge `done` [3] and stopped `keep` both record `redispatch`.

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `[4] merge with ALT` | option label | `[1] merge`, `[3] changes needed`, `[2] self-merge, with never globs` | `skills/dev-cycle/SKILL.md:898-899, 1217-1219` | Consistent in shape (verb phrase, qualifier after a comma or "with"). It shares its leading word with `[1] merge`, which makes step 9's label route ambiguous (Finding 2). |
| `[4]` answer (read by hand) | answer token | `[1]`/`1`/`keep`, `[2]`/`2`/`drop`, `[3]`/`3`/`done` | `scripts/lib/dev-cycle-read.sh:1156-1170`; SKILL.md:963-966 | Inconsistent: only the bracketed form is read (Finding 3). |
| `Q-NNN=redispatch` for a [4] | Applied item | `Q-NNN=redispatch` (merge `done`, stopped `keep`, auto send-back after approval) | SKILL.md:984-998 | Consistent: reuses the existing action word and route. |
| `(Q-391)` citation | reference | `(Q-327)`, `(Q-152 [2])`, `Q-103 residual` | SKILL.md:115, 1272 | Consistent. |

## Findings

#### 1. A [4] answered in session is announced as a merge, and the wakeup reason says "merges"

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:992-994`, `:1268-1269`, `:1279-1280`
**Move:** 3 (consumer contract: documentation drift)
**Confidence:** High
**Legibility target:** the owner reading the final message; the cycle following step 7 and the wakeup rule

Evidence (:992-994): "An answer the user gave in session is read here once step 9 has landed it (as `--answered`), so it merges in the next iteration, like one they committed."
Evidence (:1268-1269): "the `--answered` IDs (a merge entry's marked \"merge approved in session: merges next iteration\")"

Under this range a merge entry's in-session answer can now be `[4]`. Step 9 writes it as `Q-NNN: [4]` (:1172, "N the number of that option in the entry's table"). Step 7 then re-dispatches the brief with ALT as the note and does not merge. The final message still tells the owner "merge approved in session: merges next iteration", and step 7 says "so it merges in the next iteration". The owner reads that the tip they declined in favour of ALT is about to land. The wakeup rule's parenthesis "(step 7 merges it next)" is wrong in the same way, although it still schedules the right wakeup. This mark already fit [2] and [3] loosely: the 2026-11-25 cycle record wrote "changes needed" by hand for Q-380, not the template's words. [4] is the first option whose label starts with "merge", though, so the template now reads as a plain claim that the merge goes ahead. The fact-check report flags the same lines as "Mostly accurate".

**Recommendation:** Key the mark to the option. For example, step 7: "so it is acted on in the next iteration"; final message: "marked with its option: [1] 'merge approved in session: merges next iteration', [4] 'sent back for ALT: re-dispatched next iteration'". At :1280, say "(step 7 acts on it next)".

#### 2. Step 9's label translation does not separate "merge" from "merge with ALT"

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1166-1173` (step 9), with `:913`
**Move:** 2 (naming against the grain)
**Confidence:** Medium
**Legibility target:** the cycle translating an owner's in-session words into `Q-NNN: [N]`

Precedent: option labels with distinct leading words, used in `skills/dev-cycle/SKILL.md:898-899` (merge / drop / changes needed) and `:991` (re-dispatch / drop); `:1217-1219` shares a leading word ("self-merge" / "self-merge, with never globs") but is not answered through a label route.

Evidence (:1167-1168): "A merge entry's answer counts only when the user's own message names its ID and an option (`Q-NNN: [1]`, or \"Q-NNN merge\", the option's label; ...)"

Step 9 accepts "Q-NNN merge" as a label for [1], but `[4] merge with ALT` also starts with "merge". Step 9 says nothing about which option an owner's "Q-NNN merge with the other one" or "Q-NNN merge, but use X" maps to. The batched route has the same gap ("merge all three", :1170). A cycle that matches the leading word writes `[1]` and merges the pick the owner just rejected. That is the one mistranslation here that cannot be undone.

**Recommendation:** In step 9, say that a label names an option only when it matches that option's whole label. "merge" alone is [1]. "merge with ..." is [4] only when ALT matches the entry's [4]. Otherwise the cycle asks again. A batched "merge all" never answers [4].

#### 3. A bare `4` is not read, unlike bare 1-3

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:963-966` and `:988-991`
**Move:** 7 (asymmetry)
**Confidence:** High
**Legibility target:** the owner answering in an answers file or committing an entry answer; the cycle reading it

Evidence (:963-964): "An answer starting `[1]`, or that is `1` or `keep` (any case) alone or before one of `.,;:!)*` or a blank and a dash, reads `keep`"
Evidence (:989-991): "one starting `[4]` where offered re-dispatches as `done`, [4]'s ALT its note ... any other goes to the record and the final message"

Every other option is read in its bracketed or bare form (`OPTION_AWK`, `scripts/lib/dev-cycle-read.sh:1156-1170`). For [4], the hand reading accepts only `[4]`. An owner who writes `Q-NNN: 4` in `docs/human-author/answers-*` gets `noted`, and their choice is not acted on. The owner's answers files on main use bare digits: `Q-236: [1]` appears beside plain-number forms in cycle records. The hand reading also does not say whether it skips the leading `*` and blanks that `OPTION_AWK` strips, so `**[4]**` is left undefined. Session answers are safe, because step 9 always writes `[4]`. The fact-check report raises the same point as an escalation.

**Recommendation:** Restate the option rule for 4: "one whose text after the label, read as the option rule reads [1]-[3] (`[4]`, or `4` alone or before punctuation or a blank and a dash), where offered, re-dispatches ...".

#### 4. "The answer line itself" for an entry's own answer has no line number to read

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:988-989`
**Move:** 3 (consumer contract)
**Confidence:** Medium
**Legibility target:** the cycle performing step 7's hand reading

Evidence: "`unrecognized`: read the answer line itself at main's commit (the entry's, or the PATH:LINE printed)"

For an answers-file answer, `--check-answer` prints PATH:LINE. For the entry's own answer it prints only `unrecognized Q-NNN`, so the cycle must find "the entry's" answer line itself. `ANSWER_AWK` defines that line as the first line outside fences starting `Q-NNN:` or a bold `**Answer:`/`**Answer (`/`**Answered` label, with its text starting after the label (`dev-cycle-read.sh:1136-1142`). The skill does not point there. A cycle that takes any `[4]` it sees in the entry, for example the `**[4] merge with ALT**` options-table row, has misread it. The S3 "one rule" intent (`dev-cycle-read.sh:1153-1155`) suggests pointing at the same definition.

**Recommendation:** Add a few words: "(the entry's: the line `--check-answer` reads, its text after the `Q-NNN:` or `**Answer:**` label)".

#### 5. `docs/dev-cycle.md` still describes merge-entry approval as `[1] merge` only

**Severity:** Informational
**Location:** `docs/dev-cycle.md:29-30` (not in this branch's diff); the research doc's "For the dev cycle" bullet (diff lines 66-67)
**Move:** 3 (documentation drift)
**Confidence:** High
**Legibility target:** the owner reading the policy doc

Evidence: "the orchestrator files one merge entry ... holding `--check`'s output, and merges only on your `[1] merge`"

This is still true: [4] does not merge. The paragraph is now incomplete, though, and the file is one the cycle does not write. The research doc already hands the paragraph to the cycle. Nothing else in `skills/`, `scripts/` or `docs/dev-cycle.md` describes merge entries as [1]-[3] only: rg for `changes needed|\[1\] merge` outside reviews, questions files, research docs and archives finds only SKILL.md:898 (now with [4]) and docs/dev-cycle.md:30/34.

**Recommendation:** None in this branch. Keep the research doc's hand-off bullet so the owner's file is updated through their own route.

## What Looks Good

- [4] records `Q-NNN=redispatch`, reusing the action word that merge `done` [3] and stopped `keep` already use. The `Applied:` parenthesis states the exception in place (:998), so a restart does not re-act on it.
- `[4]` follows `[3] changes needed`'s route (ALT as the loop's note, like [3]'s note), and the new tip gets its own merge entry. The gate's one-approval-per-tip contract (`--approved` reads only [1]) is restated where [4] is defined (:990-991), not left implicit.
- The step 7 merge-entry options line (:898-899) points to [4]'s definition ("and [4] for a loop's pick (below)"), so no part of the text still lists merge options as [1]-[3] only.
- The `apply Q-NNN, STEM's pick` item is removed from every step that named it (3, 6, 7, 8). The test adds `! grep -nF "STEM's pick"` to pin its absence, and the pins for the new sentences quote them whole.
- The "read at main's commit" clause keeps D8: [4] is never read from a working tree or a loop's branch.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Session [4] marked "merge approved"; step 7 and the wakeup rule say "merges" | Inconsistent | `SKILL.md:992-994, 1269, 1280` | High |
| 2 | Step 9's "Q-NNN merge" label route does not separate [1] from [4] | Inconsistent | `SKILL.md:1166-1173` | Medium |
| 3 | Bare `4` not read; bare 1-3 are | Inconsistent | `SKILL.md:963-966, 988-991` | High |
| 4 | "The entry's" answer line is not defined for the hand reading | Minor | `SKILL.md:988-989` | Medium |
| 5 | `docs/dev-cycle.md` policy paragraph names `[1] merge` only | Informational | `docs/dev-cycle.md:29-30` | High |

## Overall Assessment

[4] fits step 7 well: its label shape, its `redispatch` action, its route through [3]'s re-dispatch, and the D8 read at main's commit all match the existing patterns. The inconsistencies are at the other end of the contract, in the steps that translate and report owner answers. Those steps were written when every merge-entry label that began "merge" meant [1], and when every recognized answer was bracketed or bare 1-3. Step 9's label translation (Finding 2) can turn an owner's [4] into a merge of the rejected pick, so fix it first. The final-message mark (Finding 1) tells the owner a declined tip will land. The bare-`4` gap (Finding 3) quietly drops a committed answer. All three can be fixed in place with a clause each, and none needs gate code.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved at docs/reviews/api-consistency-review-2026-12-01-one-decision-pass7.md in the worktree (first line `Commit: a5b40578`), structured per the api-consistency-reviewer skill."
- **Answered:** Is [4] consistent with how other options are named, answered, recorded and acted on? Named, recorded and acted on: yes. Answered: no, in three places (Findings 1-3), plus one undefined hand-read (Finding 4). Does anything still describe merge entries as [1]-[3] only? Only `docs/dev-cycle.md:30`, which is still true and outside the branch (Finding 5).
- **Out of scope:** gate code (`approval()`, `OPTION_AWK`), and whether [4] should approve plus file a follow-up. The research doc files that as a separate gate unit.
- **Escalate:** none beyond the fact-check's bare-`4` escalation, which Finding 3 restates.
- **Questions:** none.
- **Decisions:** none taken.
