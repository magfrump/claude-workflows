Commit: 331b7dc9

## Tech Debt Triage: `fix/loops-follow-installed-workflows` at 331b7dc9 (advisory)

Two new items, both Low carrying cost. Neither argues against merging.

### Already recorded (last six rows of `docs/reviews/override-log.md`)
1. FP-226 wording and date: **stands** (Won't-Fix); no carrying cost.
2. Prompt growth: **stands** (Defer). Measured: the `loop_prompt` source is 3,175 bytes on 2026-10-12, 7,081 on main and 8,096 here (2.5 times, and +14% from this branch). The row's trigger, "when a brief next adds a prompt line", fires on the next such brief.
3. No-installed-copy rule in two places: **stands** (Defer).
4. Whole-sentence test pins: **stands** (Won't-Fix); the new test repeats the `--start`/`--prompt` setup once more.
5. One sentence in nine routers: **stands** (Won't-Fix); the changed test now pins the full sentence in every router.
6. A missing code-review skill can end at the checkout's copy: **stands** (Defer); the research doc's "To file" bullet carries it.

### TD-A: The "which copy did a loop read" script is copied between research docs
**Legibility-target:** for-orchestrator-synthesis
**Location:** `docs/working/research-2026-12-24-loops-follow-installed-workflows.md` ("For the dev cycle"); `docs/working/research-2026-12-24-loop-prompt-installed-rubric.md`; a related scanner in `docs/working/research-2026-12-23-review-briefs-installed-skills.md`
**Nature:** duplicated, untested measurement code
**Cost of Deferral:** `+1 copy per installed-copy unit` (three units so far; a skill-file fallback unit is already suggested)

**Carrying Cost: Low.** The two 2026-12-24 scripts (40 and 42 lines) share their skeleton and have already drifted in how they recognise a loop:
- earlier: `You are (?:the build loop for docs/working/briefs/|a build loop\b)`
- this branch: `...|a build loop\b|an autonomous build loop\b)`

The drift is small. In my count of 30 days of transcripts, the earlier pattern matches 177 loops and the new alternative adds 2. Each script is meant to be run about a month after its release.

**Fix Cost:** localized, hours, low risk, incremental. One script would take the path pattern as an argument.
**Urgency Triggers:** a third loop-reading script, or a change to the prompt's "You are the build loop for" line, which would silently make every copy count zero.
**Recommendation:** Carry intentionally. A shared script needs tests and upkeep for a check that runs once per unit. Extract it if another unit needs the same count.

### TD-B: The prompt's stop bullet does not list all its stop cases
**Legibility-target:** for-author
**Location:** `scripts/build-loop.sh`, `loop_prompt` (:2480, :2494-2496)
**Nature:** one rule stated in several places, with a partial summary
**Cost of Deferral:** `+1 unlisted stop per prompt rule that adds one` (this branch adds the third)

**Carrying Cost: Low.** The marker bullet reads as a closed list: "on a stop condition: adding a dependency, a symlink on a self-merge brief, an edit these rules forbid, or a --check refusal you cannot fix within Paths:." Three stops sit outside it:
- new, :2480: "or when that commit has no such file, end with "handoff: stopped: REASON""
- on main, :2495: an unresolvable merge conflict
- on main, :2496: a wait over 30 minutes

Each is explicit where it applies, so a loop has the instruction. The cost falls on whoever edits the prompt and trusts the bullet as complete. I found no loop that went wrong over it.

**Fix Cost:** localized, under an hour, low risk: end the list with "or another stop this prompt names". It adds a few words to a prompt whose growth is already recorded (row 2).
**Urgency Triggers:** none identified.
**Recommendation:** Fix opportunistically, with the next change to the prompt (rows 2, 3 and 6 wait on the same event). It does not justify another review round here.

### Triage Summary
| # | Debt Item | Carrying Cost | Cost of Deferral | Fix Cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|---|
| TD-B | Partial stop list | Low | +1 unlisted stop per rule that adds one | <1 hour | None | Fix opportunistically |
| TD-A | Copied transcript script | Low | +1 copy per unit | Hours | None | Carry intentionally |

**Considered, not raised:** `rubric.md` gives no order between the `Workflow file:` and `Fix-commit drift check:` lines, but the fact-check shows the new line changes nothing the parser prints. The one-clause router edit made five eval reports stale; that whole-skill stamp rule predates the branch.

## Goal-Alignment Note
- **Success criterion restated:** a markdown report in the tech-debt-triage structure, with items grounded in quoted lines.
- **Answered:** all six recorded rows checked and still standing; two new items triaged. The report runs over the 50-line limit.
- **Out of scope:** correctness, security and API findings; the prose of the regenerated eval output; earlier passes' review files (not read).
- **Escalate:** nothing.
