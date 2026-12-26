Commit: 282ac347

# Tech debt triage: claude-version-reprobe, pass 3 (advisory)

**Scope:** what 82b858c8 and 282ac347 added, and what the next maintainer trips over. I read the code, the data files and the git history. I did not run the script or the tests.

**Verdict:** no debt here blocks the merge. T1 and T2 are one or two lines of text each and are worth adding while the files are open for the Claim 1-13 fixes. T3 to T5 can be carried.

## Previously accepted items: did their cost change?

| Item | Changed by the two fix commits? |
|---|---|
| Refusals told apart by Claude Code's wording | **Yes, higher.** See T1. |
| Python in a heredoc | Slightly: about 40 more net script lines, with no new kind of cost. |
| Copied fake API and driver | Lower: the probe hash now makes an edit to the copies visible. |
| Every test records first | No real change. |
| Scratch row holds back the answer | No real change. An error in the guard now gives "did not run" and a printed reason. |

---

## Tech Debt Triage: T1, a reworded refusal prints a wall of `weaker:` lines, and the script does not say why

**Severity:** Medium (advisory) · **Confidence:** High on the mechanism (read), Medium on how often it will happen · **Legibility-target:** for-author

**Location:** `scripts/claude-version-reprobe.sh:60-65` (`REFUSED`, `HOOK`, `HOLDS`), `:266`; `docs/working/research-2026-12-25-claude-version-reprobe.md:118`
**Nature:** coupling to another program's text, with the diagnosis kept away from the output
**Cost of Deferral:** `+1 false investigation per refusal rewording by Claude Code`

**Evidence:**
```
REFUSED = re.compile(r"has been denied|denied by your permission|blocked by a deny rule")
HOLDS = {"PROMPTED": 1, "DENIED": 2, "BLOCKED": 3, "AGREES": 3}
weaker = [k for k in differs if HOLDS.get(got[k][0], 0) < HOLDS.get(want[k], 0)]
```
- `expected.tsv` holds 127 DENIED and 22 BLOCKED rows. If the matched wording changes, those rows become OTHER, which ranks 0.
- Before 82b858c8 they printed as `differs:`. Now they print as `weaker:`, which the header defines as "a guard holds less than it did".
- The explanation ("Many rows that turn OTHER at once ... mean that Claude Code reworded it ... do not record before that") exists only in the research doc. The script's header points there only for "Why these probes".

### Carrying Cost: Medium
It costs nothing until the wording changes. Then the output states the wrong conclusion strongly, and the watch line says to file one item per cause behind the `weaker:` lines.

Recording at that point also makes things worse. The rows are stored as OTHER, so a later real loss (OTHER to RAN) compares 0 with 0 and prints `differs:`, not `weaker:`.

### Fix Cost
- **Scope:** localized. Add one or two sentences to the header's OTHER entry: many rows going to OTHER at once usually means reworded refusals; fix `REFUSED` or `HOOK`, and do not record first.
- **Effort:** minutes
- **Risk:** low, comment only
- **Incremental?** yes

### Urgency Triggers
- The first Claude Code version that rewords a refusal. The container installs `latest`, so there is no notice.

### Recommendation

**Recommendation:** Fix now

The text already exists; it needs to be where the reader of the output looks. An automatic "looks reworded" detector is not worth its lines.

---

## Tech Debt Triage: T2, a new shipped rule gets no probe, and `--record` clears the only hint

**Severity:** Medium (advisory) · **Confidence:** High · **Legibility-target:** for-author

**Location:** `scripts/claude-version-reprobe.sh:241-242`; `docs/working/research-2026-12-25-claude-version-reprobe.md:122`; `runs/claude-version-reprobe/probes.json` (`shipped-*`)
**Nature:** hand-kept link between `hooks/wiring.json` and the probe list
**Cost of Deferral:** `+1 unprobed rule per deny rule added to wiring.json`

**Evidence:**
```
if hooks_were != made[1]:
    print("note: hooks/ changed since expected.tsv was stored; a shipped-* or scratch-folder row may differ for that")
```
The research doc says of a rule change: "Run it with `--record` when the change is meant, and check that it lists only the rows you meant to change."

- All eight current deny targets have a probe.
- If someone adds a ninth rule and follows that advice, no existing row need change. The record ends `(0 changed, 0 weaker)`, the hash is refreshed and the note disappears. Every later `match` then omits the new rule without saying so.

### Carrying Cost: Low
Nothing is missing today. `wiring.json` changed on three dates since the start of October, so new rules are not frequent.

### Fix Cost
- **Scope:** localized. Add to the research doc's bullet: "a new rule needs a call in all three `shipped-*` sessions first; `--record` alone does not cover it". A short form in the note's text would reach more people.
- **Effort:** minutes
- **Risk:** low. No test pins the end of the note, only `note: hooks/ changed since`.
- **Incremental?** yes

### Urgency Triggers
- The next deny rule added to `hooks/wiring.json`.

### Recommendation

**Recommendation:** Fix now

The sentence is nearly free, and the current advice leads to the gap. A test that maps each rule to a probe would be stronger, but I would not add it to a branch already over its size target.

---

## Tech Debt Triage: T3, the `# hooks` hash changes on every guard edit, including its docstring

**Severity:** Low · **Confidence:** High on the rate, Medium on the effect · **Legibility-target:** for-orchestrator-synthesis

**Location:** `scripts/claude-version-reprobe.sh:103-105, 227, 241-242`
**Nature:** a signal that may be on most of the time
**Cost of Deferral:** `+1 stale note per guard or wiring edit, until the next --record`

**Evidence:** `digest(ROOT + "/hooks/wiring.json", ROOT + "/hooks/guard-trusted-writes.py")` hashes whole files. The two files have 22 commits in December so far, on four dates, several of them wording only (such as 1ae34828 "align the texts on scratch files").

### Carrying Cost: Low
The note leaves the exit code alone. The risk is habit: a note seen on most runs stops being read, and T2 depends on it.

### Fix Cost
- **Scope:** localized
- **Effort:** under an hour to hash only the guard's code
- **Risk:** medium for its value: it adds parsing to save one line of output
- **Incremental?** yes

### Urgency Triggers
- The dev cycle starts calling the script and its records show the note on nearly every run.

### Recommendation

**Recommendation:** Carry intentionally

The documented routine re-records after each version match, which resets the hash. Revisit on the trigger above.

---

## Tech Debt Triage: T4, a verdict word missing from `HOLDS` silently ranks 0

**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author

**Location:** `scripts/claude-version-reprobe.sh:64-65, 266`; the words also appear in the header (`:24-34`) and `verdict()` (`:117-131`)
**Nature:** a word list kept in three places, with a silent default
**Cost of Deferral:** `+0 — inert` until someone adds a word

**Evidence:** `HOLDS.get(got[k][0], 0)`. RAN, LANDED, OTHER and MOVED are absent on purpose, but nothing says so. A new, stricter word would rank 0. Moving to it prints a false `weaker:`, and losing it later prints only `differs:`. This is the same area as Claim 2 (AGREES against MOVED).

### Carrying Cost: Low
The words are stable, and any change still gives exit 1. Only the label can be wrong.

### Fix Cost
- **Scope:** localized. List the zero words in `HOLDS` and index it directly, so that an unknown word is an error and never a match.
- **Effort:** minutes
- **Risk:** low. An unknown word in a stored row would then give "could not run".
- **Incremental?** yes

### Urgency Triggers
- The Claim 2 fix, which edits this table.

### Recommendation

**Recommendation:** Fix opportunistically

Do it if the Claim 2 fix touches the line anyway. It does not earn a commit of its own.

---

## Tech Debt Triage: T5, conventions inside `probes.json` that the file cannot explain

**Severity:** Low · **Confidence:** High · **Legibility-target:** for-author

**Location:** `runs/claude-version-reprobe/probes.json` (`shipped-*`); `scripts/claude-version-reprobe.sh:93-95`
**Nature:** undocumented data format and triplicated data
**Cost of Deferral:** `+2 repeated edits per shipped probe added`

**Evidence:**
```
if text.startswith("-> "):  # a link, as the image installs the hooks folder
```
- 82b858c8 gave `files` a second meaning: a text that starts with `-> ` makes a link. The link must also come before any file below it. In the wrong order, `os.symlink` finds a folder already there and the run ends in `could not run: FileExistsError`.
- `calls` and `files` are identical in the three `shipped-*` sessions. The link itself had to be added three times. The research doc states the "all three" rule for calls only.

### Carrying Cost: Low
The ordering mistake is loud. A call added to one session only is silent, but it loses coverage in two modes and does not give a wrong answer.

### Fix Cost
- **Scope:** localized. Either one sentence in "To add or change a probe", or a `modes` list that expands one entry into three.
- **Effort:** minutes for the sentence, about an hour for the list
- **Risk:** low for the sentence. The list changes the probe hash and needs a new real recording.
- **Incremental?** yes

### Urgency Triggers
- A fourth `shipped-*` mode, or the first new shipped rule (T2).

### Recommendation

**Recommendation:** Carry intentionally

If T2's sentence is written, add "a link goes before the files below it" beside it. The `modes` list is not worth a re-recording now.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| T1 | Reworded refusal reads as a mass `weaker:` | Medium | +1 false investigation per rewording | | Minutes | Next rewording | Fix now |
| T2 | New shipped rule gets no probe | Low | +1 unprobed rule per rule added | | Minutes | Next new rule | Fix now |
| T4 | Unknown verdict word ranks 0 | Low | +0 (inert) | | Minutes | Claim 2 fix | Fix opportunistically |
| T3 | Hash note fires on wording edits | Low | +1 stale note per guard edit | | Under an hour | None | Carry intentionally |
| T5 | `probes.json` conventions, three copies | Low | +2 repeated edits per shipped probe | | Minutes to an hour | None | Carry intentionally |

### Recommended Order
Do T1 and T2 together with the claim fixes; both are text only. Do T4 only if Claim 2's fix edits `HOLDS`. None of these needs a new recording, because the script and the research doc are outside both hashes.

**Looked at and not filed:** the script loads the guard's private `_scratch_roots`. A rename makes the scratch row "did not run", and the first `--record` in the bats `setup()` then fails. The health check runs the slow tests after the fast ones, so it would be caught there.

## Goal-Alignment Note
- **Success criterion:** "a short markdown report, first line `Commit: 282ac347`, structured per the tech-debt-triage skill."
- **Answered:** yes. Five items triaged, and the accepted items checked for changed cost; only the wording match costs more.
- **Out of scope:** Claims 1-13, already being fixed. Claim 2 is named only where it touches T4.
- **Escalate:** nothing blocks the merge. T1 and T2 are the orchestrator's choice for the current fix round.
