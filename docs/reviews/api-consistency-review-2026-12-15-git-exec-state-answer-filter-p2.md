Commit: 2b75de53

# API Consistency Review — feat/git-exec-state-answer-filter, pass 2 (fix round c74f03ff..HEAD)

**Scope:** `git diff c74f03ff..HEAD` (commits b1c37eac, 7397ff0e, 2b75de53), with the enclosing files read in full where the fix round depends on them. Partial scope: the unit's first six commits are context only.
**Date:** 2026-12-15
**Based on:** the pass-2 code fact-check (66 claims; summary in the shared review context), and pass 1's `docs/reviews/api-consistency-review-2026-12-15-git-exec-state-answer-filter-p1.md`.

## Baseline Conventions

- **`dev-cycle.sh` modes** (`scripts/dev-cycle.sh:8-15, 91-93`). Every mode prints one line per argument and exits 0 on an answer. Read modes use `--check-*` names and print `ok …` or `skip …: WHY`. `--git-exec-baseline` is the only writer, and it prints exactly one of four prefixes: `baseline written:`, `declined:`, `changed again:` or `refuse baseline:`. The skill routes each prefix to an action.
- **The answer reader** (`scripts/lib/dev-cycle-read.sh:1155-1156, 1168-1182`). It has one option rule. `[1]`, `[2]` and `[3]` are read by prefix. A bare `1`, `2`, `3`, `keep`, `drop` or `done` counts only when it stands alone or is followed by punctuation or a dash. Anything else is `unrecognized`. The skill states the same rule exactly at step 7 (`SKILL.md:994-995`).
- **`check_answer`'s printed shapes** (table rows 1-22, `dev-cycle-read.sh:1344-1365`). It prints `keep|drop|done|unrecognized ID` for an entry marked ANSWERED, `open ID`, `OPTION ID from PATH:LINE` for an open entry that an answers file answers, or `skip ID: WHY`. A caller that matches the line whole first strips the suffix with `answer_word` (`:1413-1415`).
- **How a file answer is closed** (step 7, `SKILL.md:1003-1021`). The cycle closes only a `keep`, `drop` or `done` reading, and only when the ID goes on a brief's `Applied:` line. It writes exactly `Q-NNN: [N] (from PATH:LINE)` and lands it with `--file-answered`. An `unrecognized` reading or a `skip` stays open, and a skip goes to the record and the final message (`:1023-1024`).
- **Owner entries** (`SKILL.md:109-124`, global "Running questions document"). A `you: judgment` entry has a one-line question, an `**If you say no:**` line, and an options table with four columns, then `Blocks:`, `Interim:` and `If the answer differs`. Each entry holds one decision. A merge entry is `### Q-NNN · merge-STEM-SHA12` with options **[1] merge**, **[2] drop** and **[3] changes needed** (`SKILL.md:913-926`). `you: fyi` is answered `seen` (`scripts/questions.sh:186`).
- **Digest sections.** Each section is a `## N. Title` heading (`dev-cycle.sh:307-816`). A failure is a bold `NOT checked` or `NOT read` line. Until this round no section printed its own run time.

## Name-Pattern Audit

| New or changed public text | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Section 7c took N s.` | digest output line | bold `**… NOT checked**` / `NOT read` status lines; no timing lines | `scripts/dev-cycle.sh:307-816`, `scripts/lib/runtime-log.sh` | New category: the first per-section timing line (Finding 6) |
| `refuse baseline: … an answers file answers it (OPTION from P:L), and the cycle closes the entry first` | outcome text | step 7's file-answer close; `approval()`'s acceptance of `keep ID from` | `skills/dev-cycle/SKILL.md:1003-1013`, `scripts/build-loop.sh` `approval()` | Inconsistent: promises a close the skill forbids for text after the option, and does not list for `done` (Finding 1) |
| `refuse baseline: … picks no option, so the cycle leaves the entry open: a line that leads with [1], 1 or keep accepts` | outcome text | step 7's `unrecognized` stays open | `SKILL.md:1012` | Matches the skill's routing. The accept hint is imprecise (Finding 2) |
| `declined: …, so the state is not accepted` (dropped "revert or explain the change") | outcome text | the other prefixes, which state a fact and leave the action to the skill | `scripts/lib/git-exec-state.sh:122-153` | Consistent: the tool states the fact and the skill routes it |
| `[1] accept`, `[2] not accepted` | entry options | merge entry `[1] merge`, `[2] drop`; Q-434's options | `SKILL.md:925`, `docs/working/questions-archive.md` (Q-434) | Consistent in shape: `[2]` reads `drop`, as a merge entry's does. Departs from the owner's Q-434 route (Finding 3) |
| `--git-exec-baseline Q-NNN   (the one mode that writes: section 7c's baseline)` | usage line | the `--check-*` usage lines; header line 110, "Read-only but for --git-exec-baseline" | `scripts/dev-cycle.sh:9-15, 110` | Consistent with the header's own marker, and resolves pass 1's F5 as its second option |
| check_answer contract comment "A line ends ' from PATH:LINE' exactly when the entry is open" | contract text | table rows 13, 21, 22 | `scripts/lib/dev-cycle-read.sh:1356-1365` | Only one direction holds (Finding 5) |

## Findings

#### 1. The refusal for an open entry that an answers file answers with an option says "the cycle closes the entry first", including in two cases where the skill says the cycle does not close it

**Severity:** Inconsistent
**Location:** `scripts/lib/git-exec-state.sh:141`; `skills/dev-cycle/SKILL.md:447`
**Move:** 3 (consumer contract), 4 (error consistency)
**Confidence:** High (fact-check claim 49 ran the `[1], but revert it` case)
**Legibility-target:** for-author

**Evidence:**
```
        "keep $1"|"drop $1"|"done $1") ges_refuse "$b: an answers file answers it (${out/ "$1" / }), and the cycle closes the entry first" ;;
```
(`git-exec-state.sh:141`; the excerpt ends inside `ges_baseline()`, which continues to `:154`; read in full.) From the skill, an excerpt of line 447:
```
an answer that says more than its option (`[1], but revert the hook first`), in session or in an answers file, is not recorded or closed, and the mode is not run on it.
```
```
When `--check-answer` reads the open entry from an answers file as an option alone (`keep Q-NNN from PATH:LINE`, or `drop`), close it as step 7 closes a file answer
```

The arm prints the same sentence for every `keep|drop|done ID from P:L`. `check_answer` prints `keep ID from P:L` both for `Q-001: [1]` and for `Q-001: [1], but revert it`. For the second, the tool tells the cycle "the cycle closes the entry first", while the skill says that answer "is not recorded or closed". The recorded residual names the skill sentence as the only thing between such an answer and the baseline. In exactly that case, the tool's output points the reader toward the action the sentence forbids. `done ID from` is the second case: the tool says the cycle closes it, but the skill's close list names only `keep` and `drop`. The OPEN branch ("act on a `from PATH:LINE` reading as below, and otherwise wait") then waits on a `done` reading every iteration, with no final-message line. Step 7 would close a `done` (`SKILL.md:1008`), so the skill's own two passages disagree on `done` as well. The tool cannot see the text after the option, so its sentence cannot be made exact. It should therefore not promise the action.

**Recommendation:** Word the arm as a condition the skill decides, for example "…an answers file answers it (OPTION from P:L); the mode runs once the entry is closed on main (the skill's 7c line says when the cycle closes it)". In the skill, either add `done` to the close list, or say that a file `done`, a non-option on a two-option entry, stays open and goes in the final message.

#### 2. Three outcome texts and the skill restate the accept rule as "leads with [1], 1 or keep", which is wrong for `1`/`keep` followed by a word, and which the skill's own detector contradicts

**Severity:** Minor
**Location:** `scripts/lib/git-exec-state.sh:134`, `:142`; `skills/dev-cycle/SKILL.md:447`
**Move:** 4 (error consistency), 7 (asymmetry between two statements of one grammar)
**Confidence:** High (fact-check claims 47, 50b, 55)
**Legibility-target:** for-author

**Evidence:**
```
      ges_decline "$1's answer on the default branch reads ${out% "$1"} to --check-answer, not keep (an answer that leads with [1], 1 or keep accepts; seen or prose picks no option)"; return ;;
```
```
        *) ges_refuse "$b, and its answers file line (${out/ "$1" / }) picks no option, so the cycle leaves the entry open: a line that leads with [1], 1 or keep accepts" ;;
```
The precise statement it should match (`skills/dev-cycle/SKILL.md:994-995`):
```
An answer starting `[1]`, or that is `1` or `keep` (any case) alone or before one of
`.,;:!)*` or a blank and a dash, reads `keep`; likewise 2 or `drop`, 3 or `done`; anything else, `unrecognized`
```

Precedent: the option rule is stated once in `scripts/lib/dev-cycle-read.sh:1155-1156` and restated exactly in `skills/dev-cycle/SKILL.md:994-995`.

`Q-001: 1 yes` and `Q-001: keep it` read `unrecognized`. Line 142 prints "a line that leads with [1], 1 or keep accepts" for exactly such a line (claim 50b), so the hint the owner reads in the final message describes an answer that was just refused. The hint also points the other way. A line "leading with [1]" and saying more, such as `[1], but …`, is what the skill's 7c sentence says the cycle will not close. Taking the hint at its word produces the one answer shape the skill guards against. All of these fail safe, because nothing writes. The cost is a second round trip with the owner and a third, drifting statement of the grammar, which is the A20 pattern the unit doc's candidate c rejected.

**Recommendation:** Name the accept answer as the option alone: "(the answer `[1]` or `keep`, alone)", or "(`[1]`, `1` or `keep` by the cycle's option rule)". That matches what the skill asks the owner to write and what the cycle closes. Apply the same change to the parenthetical on `SKILL.md:447` ("its answer leading with `[1]`, `1` or `keep`") and to the lib comment at `git-exec-state.sh:121`.

#### 3. The 7c entry's route changed from the owner's ratified `you: fyi` to `you: judgment` without an owner question, and the unit doc's live instructions still say `you: fyi`

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:446`; `docs/working/research-2026-12-07-git-exec-state-c2.md:133`, `:210`
**Move:** 3 (consumer contract: the owner is the entry's consumer), documentation drift
**Confidence:** Medium (that the owner is told is fact-check claim 62b, unverifiable until the handoff marker exists)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** (`SKILL.md:446`, excerpt)
```
None: file one `you: judgment` entry under that heading (Q-NNN the new ID), quoting the records and the hash line, with two options: `[1] accept` (this state becomes the baseline) and `[2] not accepted` (the cycle finds what made the change, then reverts it or reports why it stands).
```
`docs/working/research-2026-12-07-git-exec-state-c2.md:133`:
```
- Once this merges, it takes effect at the next image release (scripts, the skill and the staged scan ship together). The first digest after it prints "no baseline" with a hash line: file the `you: fyi` entry and, once answered, run the baseline mode with its ID (the skill's step 0.4 lines).
```
`docs/working/research-2026-12-07-git-exec-state-c2.md:210`:
```
- `[1]` accepts whatever option 1 says: 7c entries are `you: fyi` with no options table, so `[1]` means acknowledgement (the owner's own word list, Q-434 [2]). Revisit if a 7c entry is ever filed with options (security pass 1, F3).
```

The new entry has the shape of a merge entry: two options, `[2]` read as `drop`, and a one-line answer. It is consistent with the questions grammar, because the skill's general rules (`SKILL.md:109-124`) supply the `**If you say no:**` line and the four-column table. It does depart from two ratified sources. The 2026-12-07 brief's criterion 6 says "file one `you: fyi` entry". The owner's Q-434 was answered [2], an fyi entry with accept words, over [3], "A judgment entry". Unit doc section 9 argues that the cost that separated [2] from [3] is gone, and says going back is "one word and one sentence". That argument is reasonable. Pass 1's F2 recommended escalating the choice, though, and this round decided it instead. The owner learns of it only if the handoff marker or merge entry says so. Separately, line 133 is the unit's live "For the dev cycle" bullet, which the 12-15 doc says is "Unchanged", and it still tells the cycle to file `you: fyi` (fact-check claim 20). Line 210 sits in section 8, which is marked as history. Section 8's new note covers its last residual but not this one.

**Recommendation:** Change line 133 to say `you: judgment` with `[1] accept` and `[2] not accepted`, or to point at section 9. Have the merge entry name the route change against Q-434 [2], with the cheap alternative as its own option ("merge with the fyi route"), so the owner ratifies it without a separate stop.

#### 4. The skill borrows step 7's file-answer close, but step 7's close is conditioned on an `Applied:` line that a 7c entry never has, and the `declined:` gloss omits `done`

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:447`, `:1008-1011`
**Move:** 3 (consumer contract: the skill is the cycle's instruction set)
**Confidence:** Medium (fact-check claims 56, 58)
**Legibility-target:** for-author

**Evidence:**
```
its file and line. When OPTION is `keep`, `drop` or `done` and the ID goes on an `Applied:`
line below, close the entry in WT: its `Status` OPEN to ANSWERED and, under its `**Needs:**`
```
(`SKILL.md:1008-1009`), and from `:447`:
```
`declined:` with any other reading (an entry closed on `seen` or prose): revert nothing, quote the answer in the final message, and file a new entry under the same heading that asks again.
```

"Close it as step 7 closes a file answer" sends the reader to a procedure whose trigger, an ID on a brief's `Applied:` line, never holds for a 7c entry. A literal reader could conclude that the close never applies. The intended meaning is the mechanics: Status, the `Q-NNN: [N] (from PATH:LINE)` line, the image guard and `--file-answered`. The `declined:` branch routes `done` correctly ("any other reading"), but its gloss names only `seen` and prose, so a reader of an entry closed on `[3]` or `3` has to infer that it belongs there.

**Recommendation:** Spell out the borrowed mechanics: "close it in WT as step 7 writes a file close (Status to ANSWERED, `Q-NNN: [N] (from PATH:LINE)` under `**Needs:**`; no `Applied:` line), under the same image guard". Gloss the other branch as "(any answer but `[1]` or `[2]`: `seen`, prose or `[3]`)".

#### 5. `check_answer`'s new contract line says "exactly when", but only one direction holds

**Severity:** Minor
**Location:** `scripts/lib/dev-cycle-read.sh:1368-1371`
**Move:** 3 (a contract other callers may now rely on)
**Confidence:** High (rows 13 and 22 of the same table; fact-check claim 39)
**Legibility-target:** for-author

**Evidence:**
```
# A line ends " from PATH:LINE" exactly when the entry is open (row 21); a bare
# "keep ID", "drop ID" or "done ID" is an entry marked ANSWERED (row 22).
# lib/git-exec-state.sh's ges_baseline relies on that to refuse an open entry
# (git-exec-state.bats, "an open entry a file answers"): change them together.
```

An open entry with no file line prints `open ID` (row 13, and row 22 with H open). So "open implies ` from `" is false, and only "` from ` implies open" holds. `ges_baseline` needs only that direction, together with the second sentence, which is true. A later caller reading "exactly when" might treat the absence of the suffix as "answered" and skip the `open ID` arm. The placement is right: the line sits directly under the table and above the test legend, where a reader of the table will find it, and it names its dependent and the test that pins it.

**Recommendation:** Replace "exactly when the entry is open" with "only when the entry is open (an open entry with no file line prints `open ID`)".

#### 6. `Section 7c took N s.` is the digest's first per-section timing line

**Severity:** Informational (floor: Minor downgraded once for no precedent)
**Location:** `scripts/dev-cycle.sh:812-814`
**Move:** 2 (new convention), 3 (consumers of the section's last line)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

No existing precedent in `scripts/dev-cycle.sh`, `scripts/lib/*.sh` and `skills/dev-cycle/SKILL.md` (grep for `took`, `SECONDS` and ` s\.`). The only `SECONDS` users there are this line and none in the digest; `runtime-log.sh` reports counts, not times.

**Evidence:**
```
else rec=0; ges_t=$SECONDS; ges_recorded && rec=1; ges_run ges_section "$rec" || true
  # The scan walks the whole checkout, about 0.1 s per repository or worktree in it: most of a digest's time, so it is shown.
  echo "Section 7c took $((SECONDS - ges_t)) s."; fi
```

Nothing found reads the section's last line or counts its lines. The skill's 7c line changed "ends with an `Entry heading:` line" to "prints", the `ges_tail` comment now says the time follows it (`git-exec-state.sh:81`), the cycle copies the hash line by prefix, and the test matches `Entry heading:` with newlines on both sides. No caller diffs whole digests (searched `scripts/d6.sh`, `scripts/build-loop.sh`), so the varying line breaks nothing. Two small notes. The line also prints after a `NOT checked` result, which is useful. It follows the `Entry heading:` line with no blank line, where the hash line has one before it.

**Recommendation:** None required. If other sections later report time, use this sentence's shape and keep it last in the section.

#### 7. A conflict skip on a 7c entry, such as the owner's later file `[2]` against a recorded `[1]`, goes to a generic agent work item, while step 7 sends a skip to the record and the final message

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:447` (last sentence), `:1023-1024`; `scripts/lib/git-exec-state.sh:136`
**Move:** 3, 4 (equivalent conditions routed differently)
**Confidence:** Medium (traced, not run; the corpus case "the file line changed after the close" refuses)
**Legibility-target:** for-author

**Evidence:**
```
A `refuse baseline:` line that says an answers file line picks no option goes in the final message with its file and line (a `[1]` or `keep` there accepts); any other is one agent work item unless an entry already names it.
```
```
- `open`: wait; the final message lists it with its brief. A `skip`: the record and the
  final message.
```

Unit doc section 9 counts "a later file `[2]` against a recorded `[1]` is a conflict refusal (rows 17 to 19)" as part of how the route honours `[2]`. In the skill, that refusal reaches the cycle as `refuse baseline: its entry in … reads keep but … reads drop` and becomes "one agent work item". Nothing routes the owner's `[2]` to the revert path or puts it in the final message, where step 7 would put the same skip. The sentence predates the round, but this round's carve-out for "picks no option" refusals makes the asymmetry sharper: an owner's `seen` reaches the final message and an owner's `[2]` does not.

**Recommendation:** Route a refusal that quotes a `check_answer` skip as step 7 routes a skip: the record and the final message, naming the file line. Alternatively, treat a skip whose file side reads `drop` as the `declined:` with `drop` branch.

## What Looks Good

- **F2 of pass 1 is fixed where it mattered.** `ges_decline` no longer prescribes "revert or explain". The prefix states a fact, and the skill routes `declined:` by its reading: `drop` goes to a find-and-revert work item, anything else to a re-ask. This matches how the other prefixes leave the action to the skill.
- **The refusal for a file answer now splits on `answer_word`'s word**, the lib's one classifier of the suffix, not on a glob of its own. Both new wordings carry the file and line, and the corpus pins both (`git-exec-state.bats:204-208`).
- **The entry shape matches merge entries**: `[1]` is the accept that `check_answer` reads as `keep`, and `[2]` reads `drop`. The heading-pin pattern is stated as "`--approved`'s check without its answers-file acceptance" in the lib comment, the skill and both research docs (pass 1's F3).
- **The usage-line marker** "(the one mode that writes: section 7c's baseline)" matches the header's existing "Read-only but for --git-exec-baseline" (line 110), so the write is visible at the usage line without a rename.
- **The `check_answer` contract line sits where the table's readers will see it** and names its dependent and pinning test, as the table's other cross-references do.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | File-answer refusal says "the cycle closes the entry first" for `[1], but …` and `done`, which the skill does not close | Inconsistent | `scripts/lib/git-exec-state.sh:141`; `skills/dev-cycle/SKILL.md:447` | High |
| 2 | "leads with [1], 1 or keep" misstates the option rule and contradicts the skill's detector | Minor | `scripts/lib/git-exec-state.sh:134,142`; `skills/dev-cycle/SKILL.md:447` | High |
| 3 | Route changed from owner-ratified `you: fyi` without an owner question; unit doc still says fyi | Minor | `skills/dev-cycle/SKILL.md:446`; `docs/working/research-2026-12-07-git-exec-state-c2.md:133,210` | Medium |
| 4 | Borrowed step-7 close is conditioned on `Applied:`; `declined:` gloss omits `done` | Minor | `skills/dev-cycle/SKILL.md:447,1008-1011` | Medium |
| 5 | "exactly when" holds one way only | Minor | `scripts/lib/dev-cycle-read.sh:1368-1371` | High |
| 7 | Conflict-skip refusal goes to an agent work item, not the record and final message | Minor | `skills/dev-cycle/SKILL.md:447,1023-1024` | Medium |
| 6 | First per-section timing line; no consumer affected | Informational | `scripts/dev-cycle.sh:812-814` | High |

## Pass-1 findings: resolved by the fix round?

| Pass 1 | Subject | Status at 2b75de53 |
|---|---|---|
| F1 | File `seen`/`[2]` on an open entry got "the cycle closes the entry first" | Mostly resolved. The tool branches on `answer_word`: `seen` gets "picks no option… leaves the entry open", the skill sends that to the final message, and tests pin both. Left over: the same promise for `[1], but …` and `done` from a file (Finding 1) |
| F2 | fyi route whose `seen` declines, and a decline line that pointed toward a revert | Resolved in tool and skill: judgment route, the decline text names no action, and `declined:` is routed by reading. Owner-ratification gap and stale unit-doc line remain (Finding 3) |
| F3 | "is build-loop.sh's approval()" overstated | Resolved: lib comment, skill and research docs (12-07:241, 12-15:17, 31) all say "without its answers-file acceptance" |
| F4 | OPEN branch said "wait" while the next paragraph acted | Resolved: OPEN runs `--check-answer` and acts on a `from PATH:LINE` reading (gap for `done`: Finding 1) |
| F5 | Writing mode named like a `--check-*` read | Resolved, by the second option: usage-line marker plus a Won't-Fix override-log row |
| F6 | 16-digit pin vs `merge-` 12 | Unchanged; pass 1 required nothing. Still stands as informational |
| F7 | Decline wording narrower than the reader | Partly resolved: "only" is gone, but the new "leads with" wording is too broad for `1 yes` and `keep it` (Finding 2) |

## Overall Assessment

The fix round fixes the two Inconsistent findings from pass 1 where they did harm. The tool's outcome lines now state facts and the skill routes every prefix, a seen-type answer in a file no longer gets a promise of a close, and the 7c entry now reads like a merge entry. What remains is wording, plus one real contract mismatch. The `keep|drop|done … from` refusal still says "the cycle closes the entry first", including for an answer with text after `[1]`. The skill's new sentence forbids exactly that close, and it is the only guard on that path. The tool cannot see that text, so the fix is to stop promising the action, not to parse more. The rest are fixable in place: three restatements of the option rule, one "exactly when", a borrowed procedure whose trigger does not apply, a conflict skip routed away from the final message, and the unit doc's stale `you: fyi` line. The route change against Q-434 [2] is defensible on section 9's argument, but it should reach the owner in the merge entry, not only in the research doc. Consumer impact is low: every inconsistency fails safe, since nothing writes the baseline that should not. The cost is the owner's round trips and a cycle that may follow the tool's words over the skill's.

## Goal-Alignment Note
- Success criterion (restated verbatim): A markdown report saved to /workspace/.worktrees/wt-2026-12-15-git-exec-state-answer-filter/docs/reviews/api-consistency-review-2026-12-15-git-exec-state-answer-filter-p2.md, structured per the api-consistency-reviewer skill.
- Answered: yes
- Out of scope: Test-strength issues (fact-check claim 61, the tie test) are the test critics' concern. The override-log rows' line citations (claims 17b, 19a) are documentation-only and not public surface. I ran no probe and relied on the fact-check's executed cases (claims 47, 49, 50b) for the message texts.
- Escalate: (1) Finding 3. The 7c route changed from the owner's Q-434 [2] (`you: fyi`) to `you: judgment` with no owner question. The merge entry or handoff marker should name it, with "merge with the fyi route" as an explicit alternative option (fact-check claim 62b is still unverifiable until the marker exists). (2) Finding 1 is the one Inconsistent item: the tool's output contradicts the skill sentence that the recorded residual relies on.
- Questions I would have asked: Should a file `done`/`3` on a two-option 7c entry close the entry, as step 7 would, or stay open with a final-message line?
- Decisions I made: I counted Finding 1 as Inconsistent, not Minor, because its wrong case is the exact case the skill's detector exists for. I counted Finding 7 as in scope because the round edited that sentence and the unit doc's route design depends on the conflict refusal.
