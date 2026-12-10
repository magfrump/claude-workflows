Commit: 16b9326b
# Security Review — feat/answers-file-close-line (review-fix loop pass 1)

**Scope:** `git diff 08a8cd088a87ca52b1fcd43552789f27f51bea31..HEAD` (scripts/build-loop.sh, scripts/lib/dev-cycle-read.sh, skills/dev-cycle/SKILL.md, two bats files, research doc, decision-log row 94)
**Date:** 2026-12-09
**Based on:** docs/reviews/code-fact-check-report-2026-12-09-answers-file-close-line-i1.md (pass 1, k=1); threat model S1, H1, H2 from docs/constraints.md on main, as pasted in the brief

## Trust Boundary Map

```
B1 (new): owner answers file on main (docs/human-author/answers-*) → check_answer on MAIN_SHA (answers_index, pathform, Opened window) → file_cleared's rebuilt line "ID: [N] (from PATH:LINE)"
B2 (new): session-written chore branch (questions.md entry: Status flip + closing line) → QDIFF_AWK fileclosed() shape rule + file_cleared byte compare → main (--land-cycle CAS)
B3 (new): orchestrator argv (--file-answered Q-NNN, --answered Q-NNN) → arg parser regex ^Q-[0-9]+$ + both-flags refusal in cycle_rules → QDIFF_AWK fok/ok sets
B4 (moved): closed entry's recorded line on main (REC) → check_answer row 20 (cited path + option must still be read from that file) → later readers (--merge --approved, rubric-check, board)
```

Input-source classification:

```
S1: answers file lines on main (docs/human-author/answers-*)  — runtime-mutable (owner commits; any commit to main)
       — trusted as the owner's answer for the "act on answer" sink only because cycle/build gates refuse
         docs/human-author/ paths (truth path); a forged file on main is the stated residual (row 94, family 1)
S2: answers file NAME (path)                                   — runtime-mutable
       — UNTRUSTED for string-parse sinks; constrained by pathform to [A-Za-z0-9._/-] before any read
S3: --file-answered / --answered IDs (orchestrator argv)        — request-time (session-chosen)
       — UNTRUSTED as an assertion (a session can name any ID); regex-validated ^Q-[0-9]+$, so trusted for
         awk -v and word-splitting sinks
S4: questions.md entry text on the chore branch                — request-time (session-written; outside text can steer it)
       — UNTRUSTED for the gate's land decision; key lines (h/n/a) judged, body lines not
S5: questions.md entry text on MAIN_SHA (incl. REC)             — runtime-mutable
       — input to check_answer; REC is data on the LHS of pattern matches only
S6: build-loop.sh and lib/dev-cycle-read.sh code                — deploy-time (image copy beside SCRIPT_DIR)
       — trusted (H1: the branch cannot edit what judges it)
```

What enters from outside is the session's own claim (S3) that an entry was closed from an answers file and the closing line it wrote (S4); the diff converts both into checks against main's commit (S1 via check_answer), so the gate no longer takes the session's word as `--answered` does. The diff assumes the answers files on main are the owner's (S1), which is enforced only for gate-landed changes, not for arbitrary commits to main (the documented residual).

## Findings

#### Body (non-key) lines of an entry may change in the same `--file-answered` close

**Severity:** Informational
**Location:** `scripts/build-loop.sh:2616-2625` (QKEYS_AWK emits only h/n/a/m lines), `scripts/build-loop.sh:2690-2701` (fileclosed compares those key lines only)
**Boundary:** B2
**Move:** #11 (bypass enumeration of the new shape rule)
**Confidence:** High
**Legibility-target:** the gate's header comment at `scripts/build-loop.sh:2644-2650` ("is added, nothing else")
**Evidence:**
```
{ t = $0; sub(/^- /, "", t); if (t ~ /^Q-[0123456789]+:/ || tolower(t) ~ /^\*\*answer(:|ed| \()/) print id "\t" f "\ta\t" $0 }
```
and
```
  return (met == 1 && r == e) ? "" : "shape"
```

`fileclosed` checks that the entry's key lines (heading, `**Needs:**`, answer-labelled lines) differ from the base only by the Status flip and the one closing line. The entry's body, including its options table, isn't among the lines it compares. So a close can rewrite what `[1]` says while the gate prints `file` (accepted). Under the in-scope prompt-injection chain, an injected session could reword option `[1]` and close the entry with the owner's `[1]` in the same land. The record would then show the owner approving text they never saw. This isn't new exposure: every cycle can already edit any entry's body, answered or open, because the questions rule has only ever judged key lines. The diff doesn't widen it. The new comment's "nothing else" reads wider than the rule it describes.

**Recommendation:** Narrow the comment to "no other key line (heading, Needs, answer lines) changes". If the owner wants an answered option's text pinned, that is a separate questions-rule change for all entries, not this branch.

#### Row 20 keys only on the entry's first `ID:` line; an `**Answer:**` line above it hides the closing line

**Severity:** Informational
**Location:** `scripts/lib/dev-cycle-read.sh:1208` (rec set only on the `id ":"` branch), `scripts/lib/dev-cycle-read.sh:1479`
**Boundary:** B4
**Move:** #11
**Confidence:** High (fact-check pass 1 reports it Mostly accurate; traced here)
**Legibility-target:** contract row 20 at `scripts/lib/dev-cycle-read.sh:1362`
**Evidence:**
```
  if (index(line, id ":") == 1) { result = option(substr(line, length(id) + 2)); rec = line; done = 1; next }
```
```
  if [[ "$hit" =~ ^(keep|drop|done)$ && "$rec" == "$a: ["[123]"] (from docs/human-author/answers-"*")" && -z "$cl" ]]; then
```

If a `**Answer:**` line sits above the closing line, ANSWER_AWK sets `done` on that line and `rec` stays empty. Row 20 then doesn't fire, and the owner's later deletion of the file line no longer turns into a skip. The gate makes this hard to reach. Adding an answer line to an already-closed entry is refused as `gone` unless `--answered` is passed (QDIFF_AWK END block, `scripts/build-loop.sh:2724-2733`). A `--file-answered` close over a base that already has an answer line is refused as `held`. So the only paths are `--answered` (honour-system, pre-existing) or a hand edit on main, and both can already rewrite the entry's reading directly. That makes this a contract-wording gap, not a new mechanism.

**Recommendation:** Say in row 20's condition text that REC is the entry's first answer line only when that line is an `ID:` line, or have ANSWER_AWK record the first `ID:` line regardless of `done`. Low priority.

## Untested bypass candidates

None. Every candidate enumerated under move #11 for the new guardrail (fileclosed + file_cleared + both-flags refusal + row 20) was traced through code, and most were also exercised by the branch's tests (run below):

| # | Candidate | Dispatch |
|---|---|---|
| 1 | Closing line with another option/line/path than check_answer gives | Tested: file_cleared byte compare refuses (orchestrator.bats test 2) |
| 2 | ID in both `--answered` and `--file-answered`, so QDIFF's `ok` skip passes it unchecked | Tested: cycle_rules sets bad=1 (`build-loop.sh:2910-2914`), verdict stays a refusal (test 2; fact-check agrees) |
| 3 | Answers file written on the side (branch) only | Tested: check_answer reads MAIN_SHA ("open"), and the truth-path rule refuses `docs/human-author/` (test 2) |
| 4 | Base entry already holding an answer line (stale reading would win) | Tested: `held` refusal (test 2, Q-008) |
| 5 | Two closing lines / `- ` list marker / extra key-line change / entry deleted | Tested: `shape` or `gone` refusals (test 2) |
| 6 | `--file-answered` on a `--migrated` entry | Tested: the mk branch comes first and holds keysig, so the close fails as `gone` (test 4) |
| 7 | Answers file name holding `)` or ` from ` to confuse the suffix parse | Tested: pathform keeps such a file from being read, so the close refuses (test 3) |
| 8 | New entry filed already closed with `--file-answered` | Traced: the `new` rule excludes only `ok`, not `fok` (`build-loop.sh:2735`), so it refuses |
| 9 | Main moves between `--cycle-diff` and `--land-cycle` (TOCTOU on the answer) | Traced: land_cycle requires LAND_MAIN == MAIN_SHA (`:3116`), re-runs cycle_rules on the merge against MAIN_SHA (`:3136`), and lands by CAS. check_answer reads the same MAIN_SHA |
| 10 | Owner deletes, changes or reflows the file line after the close | Tested (dev-cycle.bats t19): deletion, prose, [4] or file removal skips; a reflow stands |
| 11 | ID prefix collision (Q-1 vs Q-12) in the closing-line match | Traced: both matches include `": ["` right after the ID (`:2697`, lib `:1468`) |
| 12 | Body-text rewrite in the same close | Traced: passes. Finding 1 (pre-existing, Informational) |

## Endorsement Claims

- **Claim:** A `--file-answered` close lands only when its closing line equals, byte for byte, the line built from `check_answer` run on the same main commit the land compare-and-swaps from.
  **Location:** `scripts/build-loop.sh:3031-3042`, `:3095`, `:3116`, `:3136`
  **Evidence:** executed
  **Verified:** ran `bats -f answers-file-close-line test/scripts/build-loop-orchestrator.bats test/scripts/dev-cycle.bats`: 6/6 ok (output at `/tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-close-line/review-1/sec/bats.txt`). Read file_cleared, the questions_rules dispatch loop and land_cycle's LAND_MAIN check.
  **Not verified:** the final `land cycle` (`land`'s CAS and its fast-forward in MAIN_WT) wasn't re-read in this pass. It is inherited, not changed.
  **route: code-fact-check**
- **Claim:** Every new refusal path fails closed and names its gap (H2). An unreadable or skipped check_answer result makes `n` empty, which file_cleared refuses with the raw line.
  **Location:** `scripts/build-loop.sh:3033-3039`, `:3096-3099`
  **Evidence:** read-static
  **Verified:** read file_cleared and the filebad/gone refusal messages. Under `set -euo pipefail`, file_cleared runs in a `|| bad=1` context.
  **Not verified:** the behaviour when writing `$GATE_TMP/cy.fa` fails (for example, a full disk). Traced only to "raw empty ⇒ refuse".
- **Claim:** The new judging logic runs from the image copy (H1). The lib is sourced from `$SCRIPT_DIR/lib/dev-cycle-read.sh`, and the branch's own copies of the lib and build-loop.sh are GATE_CODE paths that the cycle rules refuse.
  **Location:** `scripts/build-loop.sh:825-827`
  **Evidence:** read-static
  **Verified:** read the READ_LIB assignment. The cycle-diff header lists GATE_CODE and the truth-path refusals.
  **Not verified:** check_answer's git calls use plain `git`, not `gate_git` (pre-existing, shared with approval()). Whether the repo config can affect `git cat-file blob` or `ls-tree` output wasn't re-checked in this pass.

## Primitive sweep

Primitive: untrusted text in shell pattern / parameter-expansion / awk `-v` sinks (no eval, exec or `sh -c` in the diff)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `scripts/build-loop.sh:2910` `for id in $(printf ... FILE_ANSWERED ...)` | S3 | argv regex `^Q-[0-9]+$` (`:904`) | cleared: no glob or IFS characters can reach it |
| `scripts/build-loop.sh:3091` `awk -v fids=...` | S3 | same regex | cleared: no backslash escapes possible |
| `scripts/build-loop.sh:3040` `${raw#"$r from "}` | S1/S2 via check_answer | quoted pattern | cleared: matched literally |
| `scripts/build-loop.sh:3041` `[[ "$3" == "$r" ]]` | S4 (`$3`), S1 (`$r`) | quoted RHS | cleared: literal compare |
| `scripts/build-loop.sh:3095` `read -r i f k c m` of awk output | S4 line | last var takes the remainder; line starts `Q-` and ends `)` | cleared: no trimming changes the compared text |
| `scripts/lib/dev-cycle-read.sh:1424` `awk -v wantrec=1` | code constant | n/a | cleared |
| `scripts/lib/dev-cycle-read.sh:1468` `"$rec" == "$a: [$n] (from $p:"*` | S5 (rec), S2 (p) | quoted prefix; p checked by pathform | cleared |
| `scripts/lib/dev-cycle-read.sh:1479` row 20 glob | S5 (rec on LHS) | code-constant pattern | cleared |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Body lines may change in a `--file-answered` close; the comment's "nothing else" reads wider than the key-line rule | Informational | B2 | `scripts/build-loop.sh:2644-2650, 2690-2701` | High |
| 2 | Row 20 reads only the first `ID:` line; an `**Answer:**` line above it hides the closing line | Informational | B4 | `scripts/lib/dev-cycle-read.sh:1208, 1362, 1479` | High |

## Overall Assessment

Security gets stronger with this change. Before it, landing an answer change needed `--answered`, an honour-system flag the session asserts. Now a close read from an answers file is rebuilt from main's commit and compared byte for byte. The two flags can't be combined. An entry with a prior answer line, a migrated entry and a new entry all fail closed, and every refusal names its gap. Contract row 20 turns an owner's later deletion or change of the file line into a loud skip instead of a silent stale "keep". All nine pre-mortem bypass families were checked: eight are closed by code or tests, and the ninth (a forged answers file committed to main outside the gates) is the residual recorded in decision-log row 94. That residual doesn't widen, because the close adds no action the file didn't already cause. Neither finding is a mechanism a reachable attacker gains from this diff. Both are wording or pre-existing-scope notes that can be fixed in place. The most useful follow-up is to narrow the "nothing else" comment (Finding 1) so a later reader doesn't assume the option text is pinned. The first endorsement claim is executed (the branch's 6 tests pass). The other two are read-static with their unread hop named. So within the code paths read there are no findings above Informational, and the read-static claims are pending execution verification.

## Goal-Alignment Note

The goal was a security design review of feat/answers-file-close-line before merge (pass 1 of the review-fix loop). This review covers the full branch diff against the S1/H1/H2 threat model. It traced every bypass family the brief and pre-mortem name and ran the branch's six new tests. It found nothing that blocks the merge, only two Informational wording and scope notes. Not covered: `land`'s CAS internals (inherited and unchanged) and whether the repo config can affect check_answer's plain-`git` reads (pre-existing).
