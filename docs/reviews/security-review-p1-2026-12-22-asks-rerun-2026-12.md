# Security Review — docs/2026-12-22-asks-rerun-2026-12 (research doc)

**Scope:** `git diff main...HEAD -- docs/working/`, one file: `docs/working/research-2026-12-22-asks-rerun-2026-12.md` (417 lines, read whole)
**Date:** 2026-12-22
**Commit:** 9be64be4
**Based on:** the fact-check summary (pass 1) in the brief. Its known items are not re-reported.

No HALT pattern matched.

## Trust Boundary Map

```
B1: [drafted watch text in the doc]            → [dev cycle pastes it into watching.md]     → [standing instruction every later cycle obeys] (new)
B2: [brief paths, git state, floor() exit code] → [Q-482 amendment's "refused / not refused"] → [watch fires, or closes itself as clean] (new)
B3: [owner's words, digest, questions.md, git log] → [conditions 1-4 of the new watch]        → [research item filed, or decision 040's trigger recorded as answered] (moved: replaces Q-381)
B4: [private repo and owner facts]             → [this doc]                                 → [main]
```

```
S1: the doc's drafted text        — runtime-mutable — trusted as prose; UNTRUSTED for completeness, since agents follow it literally
S2: brief path list               — runtime-mutable — one operator, no hostile author (constraints S1); trusted for exec, UNTRUSTED for accuracy
S3: floor() return code           — computed        — trusted as "do not self-merge"; UNTRUSTED as "this path is on the floor", since errors share the code
S4: owner sentences / answers     — runtime-mutable — trusted when read from the owner's own file; UNTRUSTED when an agent restates them
S5: DATE, D1, D2, C, T            — computed        — trusted for argv use; formats are fixed dates and hashes
```

Nothing here enters from outside the repo. The risk is that agent-followed text turns "could not check" or "did not look" into "nothing wrong". No merge gate changes. The affected controls are detectors that decide whether a question returns to the owner.

## Findings

#### 1. The Q-482 amendment reads a failed floor check as "refused", so the slip detector fails open

**Severity:** Medium
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:408` (with `:376`)
**Boundary:** B2
**Move:** #3 (error path), #11 (guardrail bypasses)
**Confidence:** Medium. The mechanism was executed; how often an agent will hit it is a judgment.

**Evidence:**
```
a brief with `Policy: review`, ... when neither the self-merge floor nor the `Self-merge never:` line refuses any path the brief names. ... check its paths with `floor` from `scripts/lib/dev-cycle-read.sh`
```
```
run `floor PATH STEM STATUS`: exit 0 means refused, with the kind in `FLOOR_WHY`.
```

`floor` returns 0 both for a real refusal and for "I could not tell" (`FLOOR_WHY=walk` or `case`). That fails closed for its real caller, the self-merge gate. The amendment inverts the use: "refused" now means "this review brief is fine", so an error clears the brief.

I ran it in this checkout:

| Setup | Path | Result |
|---|---|---|
| Correct setup | `hooks/guard-trusted-writes.py` (Q-490's kind of file) | exit 1: slip seen |
| Correct setup | `devcontainer-config/init-firewall.sh` (Q-491's kind) | exit 1: slip seen |
| `resolve_main` not called | both paths | exit 0, `why=walk`, "the default branch was not found by name": slip hidden |
| STATUS omitted | the brief's own `docs/reviews/STEM.md` | exit 0, `why=review` (exit 1 with `A`) |
| STEM and STATUS omitted | the brief's own research doc | exit 0, `why=working` (exit 1 with both) |

The STATUS cases matter because the watch checks a brief before any diff exists, so there is no status letter to copy. The amendment does not say what to pass. One such "refusal" clears the whole brief, because the test is "refuses any path". Q-482 then "closes itself after the tenth record in the window with no firing". That is the false clean close section 6.3 says the amendment exists to prevent.

**Recommendation:** Add to the drafted line: "Run it in bash from the checkout's root, with `ROOT_REAL="$PWD"` and `resolve_main` called first. Pass the brief's full stem, and `A` for a file the work adds or `M` for one it changes. Leave out the brief's own working docs and reviews. Record `FLOOR_WHY` for each path. `walk` or `case` means the check failed, not that the path is refused: the brief is then `cannot tell`, the cycle record says so, and the watch does not close as clean while one is outstanding." Make the same correction to "exit 0 means refused" in Appendix B.

**Legibility-target:** the dev-cycle agent running step 3 on Q-482, which will read the pasted line and perhaps not the appendix.

#### 2. Condition 1 drops the list of places to look for the owner's words, so a complaint can be missed or misattributed

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:395`
**Boundary:** B3
**Move:** #2 (assumed validation), #5 (invert the control)
**Confidence:** Medium

**Evidence:**
```
the owner wrote, on or after the Opened date, that the asks, the merge entries or reading them are too many, too long or a burden. Quote the sentence with its file and line.
```
The closed watch it replaces, Q-381 in `docs/working/watching.md`, says:
```
It counts only when quoted in the closing line with its file and line, from one of: an answer line, or the owner's note under it, in `docs/working/questions.md` or `docs/working/questions-archive.md` on main; a file under `docs/human-author/` in the main checkout, tracked or not, ...; a cycle record under `docs/working/cycles/` that quotes the owner.
```

This is the only condition the owner can trigger directly, and the draft loosens it in two ways.

- **Missed:** answers files can be untracked and exist only in the main checkout. A cycle working in its own worktree will not see them unless told to look there, so a real complaint reads as "not met".
- **Misattributed:** any file and line now qualifies, including an agent's paraphrase of the owner in a research doc.

The doc does not mention dropping either rule. The impact is bounded, because firing only files a research item.

**Recommendation:** Restore the source list, including "in the main checkout, tracked or not", and the rule that a sentence in a questions file is dated by the commit that added it. If shortening was intended, say so in section 8.

**Legibility-target:** the dev-cycle agent reading condition 1 at every step 3; the owner, whose word this carries.

#### 3. Decision 040's trigger is silenced from the merge until the watch is filed, with no end date

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:403`
**Boundary:** B1, B3
**Move:** #3 (error path), #4 (gap between check and use)
**Confidence:** Medium

**Evidence:**
```
From this doc's merge until the watch is filed, it reads as answered by this doc. Its text does not change.
```

The owner's recorded trigger ("`you:` asks exceed ~5 per cycle for 3 cycles") is suppressed as soon as the doc lands. Its replacement exists only once a later agent pastes it. If that step is missed, for example in an interrupted cycle, the trigger still reads as answered and nothing measures load. Filing normally happens in the landing iteration, so this is unlikely. It would also be silent.

**Recommendation:** Bound it: "…until the watch is filed, which the iteration that lands this doc does. If a later step 2 finds no such watch in `watching.md`, the trigger is read literally again and the watch is filed then."

**Legibility-target:** the dev-cycle agent at step 2 (revisit triggers).

#### 4. The new watch lets an agent exclude entries from condition 3 without recording which

**Severity:** Low
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:397` (with `:393`)
**Boundary:** B3
**Move:** #5 (what the check does not cover)
**Confidence:** High on the text, Low on impact

**Evidence:**
```
Leave out of N any entry that only asks for a go-ahead to start a loop.
```
```
Each reading adds one dated line with the counts, met or not.
```

N otherwise comes straight from `questions.sh counts`. This clause subtracts by judgment, always toward "not met", at a bar of 12. The dated line needs only "the counts", so a wrong exclusion leaves no trace. Q-381 required the line to name the file, C, T, D1, D2, M, L, R, B and the entry IDs counted in B. The draft drops that requirement, so condition 4's entries go unnamed too.

**Recommendation:** Require the line to give the file, C, T, D1, D2, L, P, M, N before and after exclusion, the Q-IDs left out of N, and the Q-IDs counted in condition 4.

**Legibility-target:** whoever audits a "not met" line later: the claim spot-check, or the next rerun.

#### 5. Condition 4 cannot see a pause caused by the owner's load

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:307` (with `:125` and `:309`)
**Boundary:** B3
**Move:** #5
**Confidence:** Medium

**Evidence:**
```
An entry nobody could collect is not a sign of load.
```
```
- **Why the gap.** Not on record.
```

Counting cycle days fixes the false alarm this doc explains. It also means that if the owner stops the cycle because the queue is too heavy, no cycle days pass and condition 4 stays unmet. Line 125 says the cause of the last gap is not on record, so line 307 is stated more firmly than the evidence allows. The "What it does not see" bullet omits this case.

**Recommendation:** Add the case to "What it does not see" at line 309, note that only condition 1 would catch it, and soften line 307 to "is not by itself a sign of load". No new mechanism is needed.

**Legibility-target:** the owner, and a later reader judging whether the watch covers enough.

## Untested bypass candidates

For the amended Q-482 check. The error and missing-argument inputs in finding 1 were tested; these were not:

- **A brief that names paths as globs or directories** (`hooks/*`, "the tests under `test/`"). `floor` takes one literal path. I did not check how often briefs do this.
- **A brief whose paths change floor status later**, because an instruction file on main starts importing one with `@`. `floor` walks main as it is at the reading, not as it was when the brief was written.
- **A brief missing from a record's `8.` line.** The check starts from that line. I did not compare the records with the briefs directory.

## Endorsement Claims

- **Claim:** The new watch's command for C returned a commit for the four digests tried.
  **Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:394`
  **Evidence:** executed
  **Verified:** run for the 2026-10-30, 12-01, 12-09 and 12-21 digests; each printed one hash. The last three match the C values recorded in Q-381.
  **Not verified:** an empty C. `git show :docs/working/questions.md` then succeeds and reads the index without an error. The watch reads only digests found on main, so I saw no route to it.
- **Claim:** For an approved merge, `approval` compares the entry's heading with the brief's stem and the tip's first 12 hex digits, as line 39 describes.
  **Location:** `docs/working/research-2026-12-22-asks-rerun-2026-12.md:39`; `scripts/build-loop.sh`, `approval`
  **Evidence:** read-static
  **Verified:** the body of `approval` and its call site at line 3231.
  **Not verified:** `check_answer`, which reads the answer from main's commit.
- **Claim:** A pattern search of the doc for common token prefixes, `password`, `.com` email addresses and home-directory paths returned no secret or personal path.
  **Location:** the whole file
  **Evidence:** executed
  **Verified:** the search, plus a full read. The "double usage" quote is already in `watching.md` and `questions-archive.md`. The "Tokens are the constraint again" quote comes from commit 6d147331, whose message is in this repo.
  **Not verified:** whether the owner wants that unmerged proposal's wording quoted on main.

None is routed to code-fact-check, because no verdict depends on them.

## Primitive sweep

Primitive: process execution and sourcing

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:353` `subprocess.run(["git", *a])` | S5 | argv list, no shell, `check=True` | cleared: constants only |
| `:376` source the lib, call `floor PATH STEM STATUS` | S2, S3 | needs bash, `ROOT_REAL` and `resolve_main` | Finding 1. Under zsh the source fails and `floor` exits 127, which is loud |
| `:378` `git log … -- FILE`, `git show C:…` | S5 | `--` before the path | cleared |
| `:394`, `:396`, `:398` `git log`, `git show`, `git rev-parse` | S5 | fixed formats, `--` before the path | cleared: read-only |
| `:397` `questions.sh counts --since D1 --until D2` | S5 | the script validates both dates and dies on malformed entries | cleared: read-only |
| `:408` `floor` in the Q-482 line | S2, S3 | none stated | Finding 1 |

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Q-482 amendment reads a failed floor check as "refused" | Medium | B2 | `:408`, `:376` | Medium |
| 2 | Condition 1 drops the source list for the owner's words | Low | B3 | `:395` | Medium |
| 3 | Decision 040's trigger silenced with no end date | Low | B1, B3 | `:403` | Medium |
| 4 | Exclusions from condition 3 are not recorded | Low | B3 | `:397`, `:393` | High (text), Low (impact) |
| 5 | Condition 4 blind to a load-caused pause | Informational | B3 | `:307` | Medium |

All locations are in `docs/working/research-2026-12-22-asks-rerun-2026-12.md`.

## Overall Assessment

The doc changes no gate, and nothing in it loosens the floor, the never line, the approval rule or the review cap. Its commands are read-only, and I found no secret. The weakness is in the texts meant for pasting: in several places "could not check" or "did not look" would be recorded as "not met". Finding 1 matters most, because it can restore the false clean close the amendment is meant to prevent. All five are wording fixes in place. Fix finding 1 before the text is pasted. Beyond these, there are no findings within the code paths read; the read-static endorsement claim is pending execution verification.

## Goal-Alignment Note

- **Success criterion restated:** a critique in the security-reviewer format, returned whole as the final message, so that a trustworthy research doc can land on main.
- **Answered:**
  - Do the drafted texts weaken a human gate or fail open? No merge gate is weakened; the detectors fail open in findings 1 to 4.
  - Are the commands unsafe or misread? None is unsafe; one is misread (finding 1).
  - Is anything private disclosed? Nothing found.
  - Is a gate's enforcement misstated? Only "exit 0 means refused" at line 376 (finding 1), beyond the known fact-check items.
- **Out of scope:** the known fact-check items, the correctness of the counts, and any attack needing a malicious branch or loop (constraints S1). I did not re-run Appendix A or C.
- **Escalate:** nothing to the owner. For the doc's author: the pending fix for "paths the brief names" edits the same sentence as finding 1, so make both changes together.

Scratch: one probe script, `/tmp/claude-1000/s/673972873223/scratchpad/2026-12-22-asks-rerun-2026-12/sec1/t.sh`. Every probe ran under `timeout` and has ended. I changed nothing in the checkout.
