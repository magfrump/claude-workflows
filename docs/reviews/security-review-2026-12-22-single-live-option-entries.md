Commit: b16bad91

# Security Review — research/single-live-option-entries (drafted `Open points` line, confirming pass)

**Scope:** `git diff 48f27327...b16bad91`: `docs/working/research-2026-12-22-single-live-option-entries.md`, read whole. Main target is the draft block (lines 204-239), its two clauses (243-244) and the test it encodes (90-100).
**Date:** 2026-12-21
**Commit:** b16bad91
**Based on:** `fcsum2.md` (three fact-check replicates) and the pass-1 rubric and security report.

No executable, gate or skill file changes. Severities rate what the draft would do once copied into `skills/dev-cycle/SKILL.md`.

## Trust Boundary Map

```
B1 (new): [loop-written stamp, commits, marker body] → [cycle applies the seven-point test] → [`Open points` line in a merge entry]
B2 (new): [gate deny lines, policy, brief]           → [cycle picks REASON]                 → [claim about why the owner is asked]
B3 (new): [`Open points` line]                       → [copied into the final message]      → [owner answers, possibly a batch `[1]`]
B4:       [owner's `[1]`]                            → [`--check-answer` / `approval`]      → [merge to main]
```

```
S1: rubric `Commit:` stamp  — runtime-mutable (loop-written)   — UNTRUSTED for the "nothing unreviewed" claim; now hex- and ancestor-checked
S2: marker body             — runtime-mutable (loop-written)   — UNTRUSTED for "no limit, no departure"; usable when attributed
S3: branch commit graph     — runtime-mutable (loop-written)   — trusted as to content; the git filter decides what is seen
S4: `--check`/`--merge` lines — computed by the image's gate   — trusted for what they print
S5: owner answers on main   — runtime-mutable, owner-written   — trusted when read from the default branch
S6: the cycle's judgment    — model output                     — advisory only (H4)
```

Loop-written text still feeds a summary placed above the options table. The gate (B4) is unchanged, so nothing merges without an answer. The remaining risk is informed approval: "none", or silence, where the record holds something.

## Status of the earlier security rows

| Row | Verdict | Basis |
|---|---|---|
| A6 hand-resolved merges, side branches | **Partly fixed** | Mixed-content resolutions are now listed. A resolution that keeps the branch's own side can still go unlisted (Finding 1). Side branches are a stated limit in the doc (line 112), but not in the draft. |
| A7 `docs/` exclusion | **Fixed** | `docs/constraints.md`, `docs/decisions/` and `docs/dev-cycle.md` are back in PATHS, and a document deliverable gets its own run. A docs-only branch with no rubric has no STAMP, so it reads "not checked". Small remainder in Finding 5. |
| A8 REASON denies a refusal | **Fixed** | `deny` lines come first and are quoted; rule claims need a gate line for this TIP. |
| A9 final-message clause | **Partly fixed** | The plain line on what merges stays. A "not checked" entry can still appear there with no mark (Finding 2). |
| A10 marker skip, attribution, settled answers | **Partly fixed** | A skip, attribution and the default-branch rule are covered. The silent marker is not (Finding 3). |
| C1 STAMP validation | **Fixed** | Line 213: "it must be hex only and an ancestor of TIP". |
| C2 quoted owner answers | **Fixed** | Line 228 cites ID, option and PATH:LINE, not the words. |

## Findings

#### 1. The hand-resolution command misses a conflict settled by keeping the branch's own side

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:215-217` (draft), `:93`, `:293`, `:338`
**Boundary:** B1 (S3)
**Move:** #11 enumerate bypasses
**Confidence:** High on the mechanism (executed); Low to Medium on frequency
**Legibility-target:** for-author

Evidence:
> `log --first-parent --merges --remerge-diff --name-only --format= STAMP..TIP -- PATHS` lists files a merge resolved by hand

With a pathspec, git's history simplification drops a merge whose PATHS content equals its first parent's. That happens when the loop resolves every conflict as "ours" and main brought in nothing else under PATHS.

- **Scratch repo:** main fixed a line in `gate.sh`, and the loop merged main keeping its own line. The drafted command printed nothing and exited 0. `git diff main HEAD` showed main's fix gone.
- **Effect:** landing that branch silently reverts main's change, while the entry can read "none that the record shows".
- **This repo's history:** I scanned 1,262 merges since 2026-10-01. Two have this shape: d6395450 and c9ff3e84, both on `test/auto-approve-allowed-commands.bats`. Both merged a sibling branch, not main. The drafted command lists nothing for either.
- **More likely for the document rule:** its pathspec is a single file, and the probe reproduced the miss there too.
- **When it does not occur:** if main also changed another file under PATHS, the merge is listed.

The honest path is an auto send-back that has a loop merge main in after its last review pass.

**Recommendation:** Add `--sparse` to the merges command in the draft and in appendix C. In my runs it listed the missed file in both real merges and both scratch cases. It stayed empty for a clean merge, and changed nothing on the branches of Q-486, 487, 488 and 490. Also add to the draft: "a merged parent that is not on the default branch is unreviewed code". Today that limit appears only in the doc.

#### 2. An entry whose points were "not checked" can look clear in the final message

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:244`, `:196`, against `:229-232`
**Boundary:** B3
**Move:** #3 check the error path
**Confidence:** High on the gap in the text; Medium on the effect
**Legibility-target:** for-author

Evidence:
> its parenthesis "(merge entries marked; …" becomes "(merge entries marked, with their open points if any; …".

The draft separates a point that "holds" from one that is "not checked". "Open points if any" names only the first kind. An entry with an unusable STAMP or a skipped marker can therefore appear in the final message with no mark, exactly like a "none" entry. That same sentence offers the batch form `Q-235..237: [1]`, so the owner may approve from there without opening the entry. The failed check is loud in the entry and silent where the batch approval is given, which is the FP-184 shape the doc cites.

**Recommendation:** Write "(merge entries marked, with their open points and anything "not checked", if any; …". Have the planned bats case pin both.

#### 3. A limit or departure the marker does not mention reads as "none", though the record states it

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:220-222`, `:229-232`, `:95`, `:110`
**Boundary:** B1 (S2)
**Move:** #2 implicit sanitization assumption
**Confidence:** High that the draft reads only the marker; Medium on a wrong "none"
**Legibility-target:** for-author

Evidence:
> what the loop's marker says departs from the brief, or is a defect or a limit in how the merged result behaves

This is the security side of fact-check row F7, and the unfixed half of A10. Only "a `--marker` skip" counts as unreadable. `scripts/build-loop.sh:135` allows a ready marker's body to be empty, so an empty or partial body yields no point and no "not checked".

Q-490 shows the partial case. Its rubric defers C3 ("Taint states the guard cannot know still read as untainted") and marks C10 and C18 Won't-Fix ("defers a HARD payload"). The marker says only "no open red or amber rows". The gate prints `clean`, because deferred rows count as closed. Q-490 is still flagged, but only through its unreviewed last fix. Without that commit, its fail-open limits on a write guard would rest on the vague "other" point.

**Recommendation:** Read this point from the marker, the rubric's Deferred and Won't-Fix rows, and the entry's own text, each attributed to its source. For an empty marker body, write "the loop named no departure or limit" in place of silence.

#### 4. A settled point disappears, and "none that the record shows" is then untrue

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:227-232`, `:100`
**Boundary:** B1 (S5, S6)
**Move:** #5 invert the model
**Confidence:** Medium
**Legibility-target:** for-author

Evidence:
> Leave out a point that an owner answer on the default branch settles, never one a marker or the branch reports as settled; cite the answer by its ID, option and PATH:LINE.

"Leave out" and "cite" pull apart, and the draft does not say where the citation goes. For Q-486 the doc's result is "none", yet the record holds a known H2 gap the owner chose to defer. Whether an old answer covers the present fact is the cycle's judgment, and line 113 lists that as a way to be wrong. If the citation is dropped, the owner cannot catch it. I rated this Low because the text does ask for a citation and the owner has already seen the point once.

**Recommendation:** Give it a form: "none open; settled by you: the filter's skipped-line gap (Q-484 [2], PATH:LINE)". Reserve "none that the record shows" for entries with nothing settled either.

#### 5. Committed scripts under `docs/working/` stay outside the unreviewed-code check

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:202`, `:217-218`
**Boundary:** B1 (S3)
**Move:** #11
**Confidence:** High on the exclusion; Low that it matters
**Legibility-target:** for-author

Evidence: "PATHS leaves out `docs/reviews/` and `docs/working/`; when the brief's deliverable is a document under `docs/working/`, run them for that document too".

The repo tracks four scripts there, for example `docs/working/live-check-q125.sh` and `docs/working/feedback/herald-probe.sh`. A late unreviewed change to one is not listed unless it counts as "a document". I found no gate that runs them.

**Recommendation:** Change "a document" to "a file".

## Untested bypass candidates

- **Octopus merges:** I did not test whether `--remerge-diff` reports a merge with more than two parents.
- **A stamp from a short-circuited or partial pass:** a valid STAMP that covers less than a full review. The doc discloses this (line 111).
- **"Removes or loosens" missed by the cycle:** a pure judgment point with no source that could read "not checked". Q-460's removed checklist gate (fact-check caveat) is an example of the ambiguity.
- **Loop or brief text holding `<!--` inside the line:** the Rules replace it on cells and `> ` lines, but the draft does not repeat that for this column-0 line. From the skill text, `--check-answer` would refuse the whole file, which fails closed. Not run.

## Endorsement Claims

- **Claim:** The drafted merges command lists `scripts/lib/dev-cycle-read.sh` on Q-487's branch.
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:293`
  **Evidence:** executed
  **Verified:** ran it from the merge base with 48f27327 to b6bbb898, with the signature pin.
  **Not verified:** the same run from that branch's own rubric STAMP.
  **route: code-fact-check**
- **Claim:** The draft puts gate `deny` lines first in REASON and ties any floor or gate-rule claim to a gate line for this TIP.
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:233-237`
  **Evidence:** read-static
  **Verified:** read the REASON order and the sentence after it.
  **Not verified:** how it sits with step 7's required note on floor-refused paths (fact-check F2).
- **Claim:** The draft tells the cycle to report an unusable STAMP, a failed git call, a failed rubric read and a `--marker` skip as "not checked: WHY".
  **Location:** `docs/working/research-2026-12-22-single-live-option-entries.md:229-231`
  **Evidence:** read-static
  **Verified:** read the sentence and the "none" condition after it.
  **Not verified:** the bats case that would pin it, which is not written.

## Primitive sweep

```
Primitive: git command built from loop-written text
| Call site | Source | Guard | Disposition |
|---|---|---|---|
| draft :213-214 `log --no-merges STAMP..TIP` | S1, S3 | hex and ancestor check | cleared |
| draft :214-215 `show --shortstat SHA`       | S3     | hash printed by git    | cleared |
| draft :215-216 `log --merges --remerge-diff`| S1, S3 | hex and ancestor check | Finding 1 (coverage, not injection) |
| appendix C :338 same commands, `git show TIP:RUBRIC` | S1, S3 | one-off, by hand | Finding 1 applies to the merges form |
| appendix D :340 `floor PATH STEM STATUS`    | S3     | one-off, by hand       | cleared: not in the draft |
```

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Merges command misses an "ours" resolution | Medium | B1 | research doc:215-217 | High |
| 2 | "Not checked" can vanish from the final message | Medium | B3 | research doc:244 | High / Medium |
| 3 | A limit missing from the marker reads as none | Medium | B1 | research doc:220-222 | High / Medium |
| 4 | Settled points vanish behind "none" | Low | B1 | research doc:227-232 | Medium |
| 5 | Scripts under `docs/working/` not covered | Informational | B1 | research doc:202, 217-218 | High |

## Overall Assessment

The design is sound for security: the line is advisory, no script reads it, and the gate still needs an answered entry. A7, A8, C1 and C2 are fixed. A6, A9 and A10 are partly fixed, and Findings 1 to 3 are what remains of them. All five findings are small wording or flag edits to the draft, not a design problem. Finding 1 matters most, because an unsafe merge (a silent revert of main's change) would read as settled; one flag closes it. Merging this research doc changes no behaviour, so none of this makes the merge itself unsafe. The draft should be corrected before the follow-up unit copies it. This is not a categorical all-clear: endorsement claims are pending execution verification.

No HALT pattern matched. I changed nothing in the repo, and all probes have exited. Their files are in `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-single-live-option-entries/sec2` (`r`, `p.sh`).

## Goal-Alignment Note

- **Success criterion:** a security review structured per the skill, each finding with severity, location, verbatim evidence, confidence and a specific recommendation.
- **Answered:** where the draft could make an unsafe merge look settled (1, 2, 4), fail open (1, 2, 3), or rely too much on loop text (3); the status of A6-A10, C1 and C2.
- **Out of scope:** a deliberately hostile loop, stamp or marker (constraints S1); fact-check rows with no added security consequence.
- **Escalate:** nothing needs the owner. The rubric's "Fixed" on A6, A9 and A10 overstates; the orchestrator should reopen them or carry them as new rows.
- **Decisions I made:** rated effects as if the draft were in force; kept 1-3 at Medium under the skill's floor rule, with uncertainty in Confidence.
