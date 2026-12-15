Commit: 83802212

# API Consistency Review — fix/bound-review-by-choice (pass 1)

**Scope:** `git diff refs/heads/main...HEAD` (4 files: `skills/dev-cycle/SKILL.md`, `test/scripts/build-loop-orchestrator.bats`, `docs/failure-patterns.md`, `docs/working/research-2026-12-15-bound-review-by-choice.md`)
**Date:** 2026-12-14
**Based on:** Stage 1 code-fact-check summary in shared-pass1.md (34 claims; FC8, FC10, FC12b incorrect; FC1/5, FC14, FC17, FC21, FC30 mostly accurate)

The public surface here is the contract the skill text sets for the orchestrator session, briefs, cycle records, the owner's merge entries, and the tests that pin the text.

## Baseline Conventions

- **Option labels** in merge entries: `**[1] merge**, **[2] drop**, **[3] changes needed**` plus `**[4] merge with ALT**` (`skills/dev-cycle/SKILL.md:928-929`, `:944`).
- **What is the owner's**: the Rules define it by list, "what is theirs (an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host)" (`SKILL.md:129-130`). No "owner file" term exists anywhere in the skill, `docs/dev-cycle.md` or `docs/constraints.md` before this diff.
- **What keeps a path off self-merge**: step 8 always names two things together, "the self-merge floor and the never globs" (`SKILL.md:1087`); `docs/dev-cycle.md:11,44` calls the second the "never line" / `Self-merge never:`.
- **Record `8.` line**: template `8. briefs: <written this iteration, or none>; queue <k>/<slots> (...)` (`SKILL.md:1307`); prose riders go "beside the brief, inside its `briefs:` text" (`SKILL.md:1130`). The 2026-12-14 records write plain review as `(review: REASON)` and by-choice as `(review by choice)` alone or as the last clause of a combined parenthesis (`docs/working/cycles/cycle-2026-12-14.md:19,98,197,230,265,299,334,466,576`).
- **Failure-pattern entries**: `- **FP-NNN** DATE symptom:… cause:<category> fix:<category> ref:…`, categories from the backfilled vocabulary (`docs/failure-patterns.md:18-102`).
- **Orchestrator bats pins**: one `@test "SKILL.md … (brief STEM)"` per brief, a local `want()`, the shared `sect()` helper (`build-loop-orchestrator.bats:24`), and the Rules-bullet `awk` extractor (`:513`).

## Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `(review by choice: REASON)` | record-line format | `(review: REASON)`, `(review by choice)`, rider "names it and the test it failed beside the brief, inside its `briefs:` text" | `docs/working/cycles/cycle-2026-12-14.md:19,98,576`; `SKILL.md:1129-1131` | Consistent shape; ambiguous on combined parentheses (Finding 4) |
| `review by choice:` (token, unchanged) | brief sentence token | itself (pinned) | `SKILL.md:1100-1101`; bats pin | Consistent; record form reuses the same token with its colon |
| "owner file" | term | "what is theirs (an instruction file, …, their host)", "truth file" | `SKILL.md:129-130`, `SKILL.md:1369-1372` | Inconsistent (Finding 1) |
| "never glob" | term | "the never globs" | `SKILL.md:1087`; `docs/dev-cycle.md:44` ("Never line") | Consistent |
| "plain review" | term | `(review: REASON)` in records; "Review is not a choice here" in briefs | `docs/working/cycles/cycle-2026-12-14.md:576` | New term (Finding 5) |
| `**[2] drop**`, `**[3] changes needed**` | option labels | step 7's option labels | `SKILL.md:928-929` | Consistent: exact labels, bold form |
| `Self-merge never:` line | settings key | settings template | `SKILL.md:166`; `docs/dev-cycle.md:11` | Consistent |
| FP-212 `cause:overbroad-guard fix:narrow-the-guard` | FP categories | `instruction-drift`/`align-the-contract`, `overbroad-guard`/`narrow-the-guard` | `docs/failure-patterns.md:68,75,93,102` | Existing categories; fit debatable (Finding 6) |
| FP-213 `cause:ordering fix:reorder` | FP categories | same pair, 11 and 9 uses | `docs/failure-patterns.md:65,96` | Consistent |
| `@test "SKILL.md bounds review by choice … (brief 2026-12-15-bound-review-by-choice)"` | test name | neighbouring `SKILL.md … (brief STEM)` tests | `test/scripts/build-loop-orchestrator.bats:539-586` | Consistent: same suffix, same `want`/`sect`/awk helpers (the awk is byte-identical to `:513`) |

## Findings

#### 1. "owner file" is a new, undefined term where the Rules already have a defined list, and the two sets differ

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1108-1110`
**Move:** 2 (naming), 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

Precedent: "what is theirs (an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host)" used in `skills/dev-cycle/SKILL.md:129-130`

Evidence (`SKILL.md:1108-1110`):
> "One decision per entry"); a finding that may later lead to a change in an owner file (the
> later unit that makes that change is stopped by the self-merge floor on its own, and gets
> its own entry); and the kind of path the work changes, or how many sessions run it (the

Evidence (`SKILL.md:129-130`):
> acting on it would change what is theirs (an instruction file, `docs/constraints.md`,
> `docs/decisions/`, `docs/dev-cycle.md`, their host), spend their time or quota, reorder

`rg -n -i 'owner file'` over the skill, `docs/dev-cycle.md` and `docs/constraints.md` finds only this new line (the term comes from the brief and `docs/working/dd-question-entry-beliefs.md:35`). An orchestrator reading cold has to map "owner file" onto the Rules' "what is theirs", and that list includes "their host", which the floor does not refuse (FC21: `install.sh` and `hooks/` self-merge per `docs/dev-cycle.md:49-55`). So the parenthetical "stopped by the self-merge floor on its own" is true for only part of the set the Rules call theirs. A cycle could read "host-run file" as an owner file, find the later unit would *not* be stopped, and conclude by-choice is justified, which is the misreading the paragraph exists to close.

**Recommendation:** Use the Rules' own wording and limit it to what the floor refuses, e.g. "a later change to a file on the self-merge floor (an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`)". A host-run file then falls under the existing fourth non-reason ("the kind of path the work changes"). Update the bats pin at `:551` to match.

#### 2. The Rules clause names only "the self-merge floor" as what decides the merge; step 8 always names the floor and the never globs

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:134-137`
**Move:** 3 (consumer contract), 7 (asymmetry)
**Confidence:** High
**Legibility-target:** for-author

Evidence (`SKILL.md:134-137`):
> loop's branch or marker, is applied, one line quoting it with its PATH:LINE. The test governs
> asking before an act (a spend, an edit to what is theirs), while an answer can still stop
> it, not the merge of work already done, which the brief's policy lines and the self-merge
> floor decide (step 8); a loop's pick inside that work is still put to it (step 7). A claim of no

Evidence (`SKILL.md:1086-1087`):
> reads: `Policy: self-merge` only when `--settings` prints `policy self-merge set` and every
> path the work needs is off the self-merge floor and the never globs, then with it

The new step 8 paragraph also says "the floor or a never glob" (`:1112`). The Rules clause leaves out the never line, which is the owner's own instrument for this exact question (`docs/dev-cycle.md:44`), so it reads as if the floor alone decides. Two smaller pointer mismatches in the same clause: the floor is applied at step 7's `--merge` (`:901-903`, a path refusal "falls through to review"), not in step 8; and "a loop's pick inside that work is still put to it (step 7)" is true only of a review brief's merge entry. Step 7 names a self-merge brief's pick without testing it (`:942-946`; FC14).

**Recommendation:** "…which the brief's policy lines, the self-merge floor and the never globs decide (steps 8 and 7); a loop's pick in a review brief's merge entry is still put to it (step 7)." Update the pin at `:561`.

#### 3. Step 6's rider points at a moment (after step 9's merge of main) where no step moves a brief

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:784-787`
**Move:** 3 (consumer contract)
**Confidence:** High
**Legibility-target:** for-author

Evidence (`SKILL.md:784-787`):
> line), stage it again by name before step 9's commit. A brief step 7 merges this
> iteration reads `done` only on main, so it is moved only after main has been merged
> into WT (step 9): a `git mv` staged when that merge runs makes it refuse, and WT's copy
> still reads `Status: open`. Left where it is, the next iteration's check moves it.

Evidence (`SKILL.md:1339-1341`):
> 2. Commit the index as staged (after the Rules' identity check): `git -C WT -c commit.gpgSign=false commit -q --no-verify -F
>    MSGFILE`, never `-a` or paths (rows 747, 749; step 3 reads the tree it made).
>    Committing first leaves WT clean, so main can be merged in.

Step 6 runs before step 7 in the Flow, so step 6's own `--check-brief` never sees a brief merged later in the same iteration. Step 9 commits before it merges main, and after that merge it goes straight back to `--cycle-diff`/`--land-cycle`, with no step that would stage a move. "Moved only after main has been merged into WT (step 9)" therefore invites an orchestrator to add an unlisted move after step 9's merge, which `--cycle-diff` would then see as a new change on a re-run. The sentence's last clause ("Left where it is, the next iteration's check moves it") is the rule that actually holds. Same as FC17. It is filed here because the brief asks that no other step be contradicted.

**Recommendation:** Reword so it says only what can happen: "A brief step 7 merges this iteration is not moved this iteration: WT's copy still reads `Status: open`, and a `git mv` staged before step 9 merges main in makes that merge refuse. The next iteration's check moves it." Update the pin at `:565`.

#### 4. The prescribed record form does not say whether it stands in its own parenthesis, and the 2026-12-14 combined form defeats the watch's count

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1115-1117`; `docs/working/research-2026-12-15-bound-review-by-choice.md:292`
**Move:** 2 (format against neighbours), 3 (consumer: the watch's regex)
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: `(review: REASON)` and `(…; review by choice)` used in `docs/working/cycles/cycle-2026-12-14.md:19,197,576`

Evidence (`SKILL.md:1115-1117`):
> record's `8.` line gives each by-choice brief's reason inside its `briefs:` text, as
> `(review by choice: REASON)` after the brief's path, never the bare words, so the reasons
> can be counted from the records alone.

Evidence (`docs/working/cycles/cycle-2026-12-14.md:197`):
> 8. briefs: docs/working/briefs/2026-12-15-mod-gap-probe.md (roadmap Now "probe the mod gap", triage A1; review by choice); queue 3/3 (full: no new briefs)

Evidence (`research…:292`):
> Count: `rg -n '^8\. briefs: .*\(review by choice' docs/working/cycles/` over those files

Five of the eight by-choice briefs on 2026-12-14 put the label after other text in one parenthesis. The new sentence says "after the brief's path" but does not rule out combining, and a REASON can contain `; `, the `8.` line's field separator (`; queue`). The watch's regex needs `(` right before `review by choice`, so a combined form passes uncounted (FC12b). The new prose and the watch are two consumers of one format and should agree.

**Recommendation:** Either say "in its own parenthesis directly after the brief's path, its REASON holding no `;`", or have the watch count `review by choice` anywhere on an `8. briefs:` line (excluding "None is review by choice").

#### 5. "plain review" names a record/brief category whose record form the skill never prescribes

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1112-1113`
**Move:** 2 (naming)
**Confidence:** Medium
**Legibility-target:** for-author

No existing precedent in `skills/`, `docs/dev-cycle.md`, `docs/working/cycles/` (the only other `plain review` hits are a brief slug, `import-walk-plain`)

Evidence (`SKILL.md:1112-1113`):
> its own question). A path the floor or a never glob refuses is not a choice: that brief is
> plain review and names the path. A merge entry costs the owner a read and holds finished

Precedent would have been Minor; downgraded one tier for no precedent. The records already show the form a plain-review brief takes (`(review: gate code)`, `docs/working/cycles/cycle-2026-12-14.md:98`), but the skill prescribes only the by-choice form. With the by-choice form now required, the counterpart for plain review is left as habit, and a reader of the `8.` line tells the two apart only by the words "by choice".

**Recommendation:** Optional: in the same sentence, give the plain form as `(review: PATH)` so both forms are stated side by side. Otherwise leave as is.

#### 6. FP-212's cause category is a loose fit for its own definition

**Severity:** Informational
**Location:** `docs/failure-patterns.md:354`
**Move:** 2 (vocabulary)
**Confidence:** Low
**Legibility-target:** for-author

Precedent: `overbroad-guard` "the check was correct but rejected legitimate input as well" used in `docs/failure-patterns.md:68`

Evidence (`docs/failure-patterns.md:354`):
> - **FP-212** 2026-12-14 symptom:dev-cycle-wrote-self-mergeable-briefs-as-review-by-choice-for-quota-the-loop-had-already-spent-and-for-later-owner-file-changes-so-six-merge-entries-reached-the-owner-five-of-them-with-no-decision cause:overbroad-guard fix:narrow-the-guard ref:docs/working/research-2026-12-15-bound-review-by-choice.md

The by-choice rule was not a correct check over-rejecting. It was an unbounded rule the cycle filled with the Rules' test applied in the wrong place, which is close to `instruction-drift` ("one was read as permission for less", `:75`). `overbroad-guard`/`narrow-the-guard` is defensible if "review" is read as the guard. The entry also carries the term "owner-file" (Finding 1) and the "six … exist only because of the label" count that FC1 qualifies. Schema, numbering and date style match FP-211.

**Recommendation:** Consider `cause:instruction-drift`, or keep it as is. If Finding 1 is taken, change `owner-file` in the symptom to match.

## Coverage notes (cleared)

- **Option labels [1]–[4]**: the new text uses `**[2] drop**` and `**[3] changes needed**` exactly as step 7 defines them (`SKILL.md:928-929`). Cleared.
- **`Policy: review` / `Policy: self-merge`**: the new "is written `Policy: self-merge`" applies only to briefs "the policy rules above would let self-merge" (`:1100`), so it does not contradict the `--settings`/`Paths:` precondition (`:1086-1089`). Cleared.
- **"needs the owner" / quota**: "a spend that needs the owner is asked before the brief is written" agrees with the Rules' test (`:128-131`) and step 8's hold rule (`:1064-1066`). Cleared.
- **Riders rule's record format** (`:1129-1131`): the by-choice reason sits in the same `briefs:` text and does not collide with it. Cleared, apart from Finding 4.
- **`git mv` / `closed/`** (step 6, `:780-783`): unchanged. The rider is Finding 3.
- **Fingerprinted blocks**: the paragraph sits after "line a loop's merge changes." and outside the record template. The test asserts the order, and the fact-check verified `migrations.sh check` exit 0. Cleared.
- **"never glob"**: matches `:1087` "the never globs". Cleared.
- **Bats test**: the name suffix, the local `want`, `sect`, and the Rules awk (byte-identical to `:513`) all match their neighbours. Cleared.
- **FP-213**: `ordering`/`reorder` matches its definition (`:65,96`). Cleared.
- **Settled items not re-raised**: brief key-line placement of `review by choice:`, and "One decision per entry" vs "One judgment per entry". This diff does not change their premise.

## What Looks Good

- The bounded paragraph reuses the merge entry's exact option labels and the `Self-merge never:` key, and it points at the Rules' test instead of restating it.
- The record form keeps the existing `review by choice:` token, so the old `rg` count and the brief pin still work, and it follows the riders paragraph's pattern of prose describing the `briefs:` text without touching the fingerprinted template.
- The test follows the file's conventions exactly and pins placement as well as wording.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "owner file" undefined; differs from Rules' "what is theirs" and from the floor | Inconsistent | `skills/dev-cycle/SKILL.md:1108-1110` | High |
| 2 | Rules clause omits the never globs; step pointers overstate (floor at step 7; pick only for review briefs) | Minor | `skills/dev-cycle/SKILL.md:134-137` | High |
| 3 | Rider names a post-merge move point no step has | Minor | `skills/dev-cycle/SKILL.md:784-787` | High |
| 4 | Record form ambiguous on combined parentheses / `;`; watch regex misses it | Minor | `skills/dev-cycle/SKILL.md:1115-1117`; `research…:292` | Medium |
| 5 | "plain review" has no prescribed record form | Informational | `skills/dev-cycle/SKILL.md:1112-1113` | Medium |
| 6 | FP-212 cause category is a loose fit | Informational | `docs/failure-patterns.md:354` | Low |

## Overall Assessment

The diff mostly matches existing conventions: option labels, the settings key, the token, the test style and the FP schema. Nothing breaks a consumer. No script parses the `8.` line, and the pins and fingerprints hold. The real issues are terms and cross-references the brief asked to be checked. Finding 1 brings in a term whose meaning the floor does not back up. Finding 2 leaves the never line out of the Rules clause and overstates two step pointers. Finding 3 describes a move point that does not exist in the Flow. All three can be fixed in place in a few words each, with the matching pins updated. Finding 4 needs the skill text and the watch in the research doc to agree on one form.
