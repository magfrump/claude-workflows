Commit: 1163216d

# API Consistency Review — fix/bound-review-by-choice (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD` (docs/reviews/ records read only as needed); enclosing units: `skills/dev-cycle/SKILL.md` Rules (20-157), step 6 (749-843), step 7 (845-1055), step 8 (1057-1139), step 9's record template (1298-1316), step 10's settings options (1412-1413); `docs/dev-cycle.md` 1-60; `docs/working/cycles/cycle-2026-12-14.md` every `8.` line; `docs/failure-patterns.md` schema + vocabulary; `test/scripts/build-loop-orchestrator.bats` 505-570.
**Date:** 2026-12-14
**Based on:** Stage 1 merged fact-check summary (fc-summary-final.md, k=3)

## Baseline Conventions

- Merge entry options are written bold with number and label: `**[1] merge**`, `**[2] drop**`, `**[3] changes needed**`, `[4]` for a loop's pick (SKILL.md:930-931). Stopped entries offer `**[1] re-dispatch**` and `**[2] drop**` (992).
- Path-refusal terms: "the self-merge floor", "the never globs" / "never glob", "the `Self-merge never:` line" / "the never line" (SKILL.md:1089, 179-182, 1412-1413; docs/dev-cycle.md:26, 44).
- "What is theirs" is defined once, in the Rules: "an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host" (SKILL.md:129-130).
- An owner answer is cited as "one line quoting it with its PATH:LINE" (SKILL.md:134).
- Record `8.` line template is fixed (SKILL.md:1313); extra detail goes "beside the brief, inside its `briefs:` text" in prose (riders rule, 1135-1137). Records in practice write per-brief parentheses: `(review: REASON)` where REASON is a category or sentence, not necessarily a path (cycle-2026-12-14.md:19, 98, 370, 576), and `(review by choice)` with no reason, sometimes as the last clause of a provenance parenthesis (197, 230, 265, 299, 334).
- Failure-pattern lines: `- **FP-NNN** DATE symptom:… cause:<category> fix:<category> ref:…`, categories reused from the vocabulary table.
- Bats text-pin tests: name `SKILL.md <what it pins> (brief STEM)`, local `K`, `q`, `want()` helpers, `sect '### N. …'`, the shared awk for the "One decision per entry" bullet (bats:513).

## Name-Pattern Audit

| New name / term | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `(review by choice: REASON)` | record form | `(review by choice)`, `(review: REASON)`, brief token `review by choice:` | `docs/working/cycles/cycle-2026-12-14.md:19,98,197`; SKILL.md:1102-1103 | Consistent — extends the existing parenthesis with the brief token's colon form (placement settled in override-log 2026-12-01) |
| `(review: REASON)` | record form | records' `(review: gate code)`, `(review: skill text)` | cycle-2026-12-14.md:98,370,576 | Consistent in shape; the prose around it says "names the path" (Finding 3) |
| **[2] drop**, **[3] changes needed** | option labels | step 7's merge-entry options | SKILL.md:930-931 | Consistent — same labels, same bold |
| "the never globs" / "a never glob" | term | "the never globs" | SKILL.md:1089, 1412-1413 | Consistent; but the Rules clause attributes it to step 7, which never uses it (Finding 4) |
| "what is theirs" | term | Rules' definition | SKILL.md:129-130 | Consistent — reuses the defined term |
| "host-run file" | term | "their host" | SKILL.md:130; docs/dev-cycle.md:51-54 | Inconsistent — new term beside a defined one, with opposite treatment (Finding 2) |
| "self-merged brief's pick … under its `merged` line" | term | "a self-merge brief's record and final message name it under its `merged` line" | SKILL.md:947-948 | Consistent |
| "review without the sentence" | term | "says why in one sentence holding `review by choice:`" | SKILL.md:1102-1103 | Consistent — "the sentence" refers back within the same paragraph |
| "WT's copy", `closed/`, `git mv` | terms | step 6's own terms | SKILL.md:782-786 | Consistent |
| FP-212 `cause:overbroad-guard fix:narrow-the-guard` | FP entry | 13× overbroad-guard, 17× narrow-the-guard | docs/failure-patterns.md | Consistent (cause category settled in override-log) |
| FP-213 `cause:ordering fix:reorder` | FP entry | 11× ordering, 9× reorder | docs/failure-patterns.md | Consistent |
| bats test name `… (brief 2026-12-15-bound-review-by-choice)` | test | 46 neighbours with `(brief STEM)` | test/scripts/build-loop-orchestrator.bats | Consistent; helpers and the Rules-bullet awk copied from bats:513 |

## Findings

#### 1. Step 8 names the wrong route for a later change to `docs/constraints.md` or `docs/dev-cycle.md`, contradicting step 7 and docs/dev-cycle.md

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1111-1113` (pinned at `test/scripts/build-loop-orchestrator.bats:551`)
**Move:** 3 (consumer contract), cross-step contradiction
**Confidence:** High

Evidence (SKILL.md:1111-1113):
> later unit that makes that change has its own policy line: the self-merge floor refuses an
> instruction file, `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md`, so that
> unit comes as a merge entry of its own, and a host-run file is the next case); and the kind

Against step 7 (SKILL.md:905-906): "(a deny from a rule every merge applies refuses again under `--approved`, and is then filed as `stopped`)", step 7 (931-932): "A `refuse` verdict is filed as `stopped`", and docs/dev-cycle.md:30-34: "Under both policies the N rules refuse a change to `docs/constraints.md`, this file, … under review such a branch is filed as stopped; under self-merge it first comes to you as a merge entry, whose `[1] merge` the gate then refuses, so it ends as stopped." A cycle reading step 8 expects a merge entry it can answer [1]; for two of the four paths the consumer actually gets (or ends in) a stopped entry. This is the fact-check's M1; it is in scope here because the brief asks that no other step contradict the new text. The paragraph's conclusion (the change reaches the owner anyway) holds.

**Recommendation:** Replace "so that unit comes as a merge entry of its own" with a route-neutral phrase such as "so that unit reaches the owner on its own (a merge entry, or a `stopped` entry for `docs/constraints.md` and `docs/dev-cycle.md`, step 7)", and update the bats pin at line 551 in the same commit.

#### 2. "host-run file" sits beside the Rules' "their host" with the opposite treatment

**Severity:** Inconsistent
**Location:** `skills/dev-cycle/SKILL.md:1113-1116` against `skills/dev-cycle/SKILL.md:129-130, 134-136`
**Move:** 2 (naming), 3 (contract)
**Confidence:** Medium

Precedent: "what is theirs (… `docs/dev-cycle.md`, their host)" used in `skills/dev-cycle/SKILL.md:129-130`; "runs on your host" used in `docs/dev-cycle.md:51-54`

Evidence (SKILL.md:129-130): "acting on it would change what is theirs (an instruction file, `docs/constraints.md`, `docs/decisions/`, `docs/dev-cycle.md`, their host)". New Rules clause (134-135): "The test governs asking before an act (a spend, an edit to what is theirs)". Step 8 (1113-1116): "and a host-run file is the next case); … a path off the floor and off that line self-merges, a host-run file included". The Rules tell the cycle an edit to "their host" is asked before the act; step 8 tells it a unit changing a host-run file self-merges with no reason to ask. Whether "their host" covers repo files that run on the host (`install.sh`, `hooks/`) is not said anywhere, so the two passages can be read as contradicting each other (fact-check caveat, r1). "a host-run file is the next case" is also opaque: it does not say what that case is until the next clause. docs/dev-cycle.md:51-54 shows the owner accepted self-merged `install.sh` running on their host, which supports step 8, but the skill is read in other repos too.

**Recommendation:** Use one term, and say in one of the two places that "their host" means the machine itself and not a repo file that runs there, whose path the never line governs. Drop or spell out "is the next case".

#### 3. "names the path" beside a `REASON` placeholder; records write a reason, not a path

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:1117-1118`
**Move:** 2 (naming), 7 (asymmetry)
**Confidence:** High

Precedent: `(review: gate code)`, `(review: skill text)`, `(review: \`workflows/\` never self-merges)` used in `docs/working/cycles/cycle-2026-12-14.md:19,98,370,576`

Evidence (SKILL.md:1117-1118): "that brief is review without the sentence, and the record's `8.` line names the path, as `(review: REASON)`." The sentence says the line names a path, but the placeholder is `REASON`, and the records write a category or a sentence (line 98: "(review: gate code)"). A cycle following the prose literally writes `(review: skills/dev-cycle/SKILL.md)`, and one following the placeholder writes the current form. The watch counts only by-choice parentheses, so nothing breaks; only the reader of a record has to work out which one was meant.

**Recommendation:** "names the path or the rule that refuses it, as `(review: REASON)`", or rename the placeholder `(review: PATH)` if a path is really wanted.

#### 4. The Rules clause points to step 7 for "the never globs", which step 7 never names

**Severity:** Minor
**Location:** `skills/dev-cycle/SKILL.md:136-137`
**Move:** 2 (term cross-reference)
**Confidence:** High

Precedent: "the self-merge floor and the never globs" used in `skills/dev-cycle/SKILL.md:1089` (step 8); "never globs" in `skills/dev-cycle/SKILL.md:1412-1413` (step 10)

Evidence (SKILL.md:136-137): "which the brief's `Policy:` line (step 8) and, at the merge, the self-merge floor and the never globs (step 7) decide". Step 7 (897-917) speaks only of "the self-merge floor" and "A refusal of the paths ("K of N changed paths refused", `deny` lines following)". A cycle that follows the pointer to step 7 does not find the term there. The list also leaves out the `Paths:` allowlist, the rules every merge applies, and, for a review brief, the owner's answer (fact-check M3). The clause is meant to show which things decide the merge (research doc, "Other design choices"), not to list them all, so this is a pointer problem and not a contract break.

**Recommendation:** Point the never globs to step 8 (where 1089 names them) or the Project settings, or say "and, at the merge, the gate's path checks (step 7)". A full list is not needed.

#### 5. The record forms cover by-choice and refused-path review, not review set by the repo's policy

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1116-1123`
**Move:** 3 (contract coverage)
**Confidence:** Medium

Evidence (SKILL.md:1116-1118): "A path the floor or a never glob refuses is not a choice: that brief is review without the sentence, and the record's `8.` line names the path, as `(review: REASON)`." The settings template's default is `Build-loop policy: review` (SKILL.md:164), and the skill runs in other repos. There every brief is review because of the repo's policy, which is neither by choice nor a refused path, and the text gives no record form for it. Today's records add nothing in that case, so nothing breaks; the gap is only that the new text lists two of the three routes as though they were all of them.

**Recommendation:** Optional: "(or the repo's policy is review)" after "A path the floor or a never glob refuses".

#### 6. How a by-choice parenthesis sits beside other per-brief notes is unstated

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1120-1123`, `skills/dev-cycle/SKILL.md:1135-1137`
**Move:** 7 (asymmetry)
**Confidence:** Medium

Evidence (SKILL.md:1121-1122): "in a parenthesis of its own directly after the brief's path, `(review by choice: REASON)`, never the bare words or a clause of a longer parenthesis". Riders (1135-1136): "the record's `8.` line names it and the test it failed beside the brief, inside its `briefs:` text". Records already put a provenance parenthesis directly after the path (cycle-2026-12-14.md:197: "(roadmap Now "probe the mod gap", triage A1; review by choice)") and fold a rider note into the review parenthesis (576: "(review: `skills/dev-cycle/` is gate code; rider "…")"). The new rule moves provenance after the by-choice parenthesis and holds by-choice to a stricter form than `(review: REASON)`. That is deliberate, since only by-choice is counted, but the riders rule and the provenance habit are not reconciled with it (fact-check caveat, r2/r3). Separately, a line like 576's "None is review by choice." holds the bare words; the research doc's watch reads each matching line by hand, so it is counted correctly, but "never the bare words" could be read as forbidding that sentence.

**Recommendation:** None required. If touched, one clause: "other notes on the brief follow it, in their own parenthesis".

## What Looks Good

- The option labels **[2] drop** and **[3] changes needed** exactly match step 7's merge-entry options, bold included.
- The by-choice record form keeps the brief token `review by choice:` with its colon, so one `rg` finds briefs and records alike; the template `8.` line (fingerprinted, pinned whole) is untouched and the detail is in prose, as the riders rule set the pattern.
- "what is theirs", "PATH:LINE", "the Rules' "One decision per entry"", "self-merge floor", `closed/`, WT and `git mv` are the skill's existing terms, used as it uses them; the Rules' new clause matches step 7's pick handling ("[4] merge with ALT" where a merge entry names it, under the `merged` line otherwise; 943-948).
- The step 6 rider's terms (`Status: open`, "WT's copy", "the next iteration's check") match step 6's own text; it adds no new route.
- FP-212 and FP-213 follow the schema and reuse existing high-frequency categories; refs point to the research doc as neighbours (FP-210, FP-211) do.
- The bats case follows the file's naming, helper and section-extraction conventions, reuses the Rules-bullet awk verbatim from bats:513, and leaves the old step 8 pin (bats:537) valid.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Wrong route ("merge entry") for later `docs/constraints.md` / `docs/dev-cycle.md` changes contradicts step 7 and docs/dev-cycle.md | Inconsistent | `skills/dev-cycle/SKILL.md:1111-1113` (+ bats:551) | High |
| 2 | "host-run file" vs the Rules' "their host": opposite treatment, term undefined | Inconsistent | `skills/dev-cycle/SKILL.md:1113-1116` vs `:129-136` | Medium |
| 3 | "names the path" vs `REASON` placeholder and record practice | Minor | `skills/dev-cycle/SKILL.md:1117-1118` | High |
| 4 | Rules clause cites step 7 for "the never globs", which step 7 never names | Minor | `skills/dev-cycle/SKILL.md:136-137` | High |
| 5 | No record form for review set by repo policy | Informational | `skills/dev-cycle/SKILL.md:1116-1123` | Medium |
| 6 | Layout beside riders/provenance notes unstated; "None is review by choice." vs "never the bare words" | Informational | `skills/dev-cycle/SKILL.md:1120-1123, 1135-1137` | Medium |

Legibility-target: findings 1-4 for-author; 5-6 for-orchestrator-synthesis.

## Overall Assessment

The three passages mostly use the skill's established terms, option labels and record shapes, and the new record form extends existing practice in a countable way. Two places fall short of the brief's "no other step contradicts" bar. Finding 1 names a route that step 7 and docs/dev-cycle.md contradict for two of four paths. Finding 2 reads as the opposite of the Rules' "their host". Both can be fixed in place with a clause each; finding 1 also needs the bats pin at line 551 changed. Findings 3-4 are one-word pointer fixes. Consumer impact is low: no script parses the `8.` line, and each mismatch leads a cycle to a slightly wrong expectation or record wording, not to a wrong merge.
