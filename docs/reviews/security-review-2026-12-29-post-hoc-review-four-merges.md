Commit: c1cc01a3

# Security Review: unread commits of four merges

**Scope:** partial: 8cdfeb62, 8156dc78, f51b6ddb, 782f0685, d8219e35, e190166b (one line), 44a9233c and 56f8fd72, each read as it stands on main
**Date:** 2026-12-29
**Based on:** `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/fc.md`
**Threat model:** S1 (honest slips by a same-uid loop) and H1, from main's `docs/constraints.md`

**Result:** two Medium findings and one Informational. In both Mediums, an owner's "no", given after a go, does not stop what the text says it stops. The fact-check's suggested fix for its Claim 17 is not enough.

**Probes.** S is `/tmp/claude-1000/s/518660937503/scratchpad/2026-12-29-post-hoc-review-four-merges/sec`. I ran the gate scripts in a `git archive` copy of HEAD (`S/zz-sec.bats`; output in `S/sec.txt` and `S/sec2.txt`). I also ran the skill's text-only command on 13 throwaway changes (`S/scope.sh`).

### Trust Boundary Map

```
B1: [owner's words / answers file]     → [--check-answer + step 7 text]     → [brief closed, held or given a go]
B2: [open brief + owner's answer]      → [step 10's go rule (text)]         → [build loop run started]
B3: [ready branch + owner's answer]    → [step 7 self-merge bullet, --merge] → [main]
B4: [Claude Code's private logs]       → [loop-spend.py]                    → [committed cycle record]
B5: [branch diff]                      → [text-only conditions 1 and 2]     → [smaller review, then merge]
```

```
S1: owner's answer in session    request-time     trusted for go/drop/hold, once written to the entry
S2: answers file on main         runtime-mutable  trusted for go/drop/hold; can disagree with S1
S3: brief's Applied: item        runtime-mutable  a cached copy of S1/S2; UNTRUSTED for start and merge when an answer came later
S4: Claude Code logs             runtime-mutable  private; UNTRUSTED for committed text, trusted for counts
S5: TASKID argument              request-time     UNTRUSTED for a path glob; validated
S6: branch file list and text    request-time     UNTRUSTED for choosing its own review depth
```

The brief's `go` item is a stored permission, while the owner can change the answer at any time. The text re-reads the answer before a first run. It does not require this before later runs or before a self-merge.

### Findings

#### 1. A self-merge branch can merge after the owner's [2], and a conflicting answer never stops it

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:932-939`, with `:1130`, `:1175` and `:1190-1192`
**Boundary:** B3, B1
**Move:** #4 (check and use), #3 (error path)
**Confidence:** High
**Legibility-target:** for-author
**Evidence:**
- `:932`: "- **ready**, POLICY `self-merge` (one whose work is a substantial surprise by step 8's **The" (excerpt ends inside the bullet; read)
- `:1175`: "- `open`: wait; the final message lists it with its brief. A `skip`: the record and the"
- `:1191-1192`: "no" / "later run starts and its branch does not merge."

There are two gaps:

- **Order (Claim 17, confirmed).** Step 7 merges ready branches before it reads answers.
- **Conflict (new).** When the session and an answers file disagree, `--check-answer` prints `skip`, not `drop`. A `skip` is only recorded, so the brief stays open with its `go` item, and nothing in the text ever stops the merge.

| Answers, branch ready | `--check-answer` | `--merge` |
|---|---|---|
| Session [1], later file [2] | `skip` | `merged` |
| File [1], later session [2] | `skip` | `merged` |
| `reapprove-1-` entry, [2] | `drop` | `merged` |
| [3] hold | `done` | `merged` |

**Does the gap exist for the other cases?**
- **`reapprove-` entry:** yes, the same gap. It opens once the re-approved run has finished and the owner then answers [2].
- **[3]:** no. The text says that a run already going finishes and "its work is merged or filed as usual" (`:1194`).
- **Review-policy briefs:** not affected. They wait for a merge entry.

**Is the fact-check's fix enough?** No.
- Reading approve entries first changes nothing by itself. A drop lands only in step 9, so main's brief still reads open and `--merge` accepts it.
- Its other wording, "unless its approve entry reads `drop`", misses both `skip` rows.

It is Medium and not High because the self-merge floor and never globs still apply, and a merge can be reverted.

**Recommendation:** Add to the self-merge bullet, before `--merge BRIEF`: "First run `--check-answer` on the brief's newest `approve-STEM` or `reapprove-` entry, if it has one. On `drop`, on a `skip`, or when the owner gave a [2] in session, do not merge. A `drop` closes the brief as below. A `skip` waits, and the final message names both answers and says that the finished branch is held." Keep `done` as a merge. Add a test that pins this sentence.

#### 2. After a first run, a [2] or [3] does not reliably stop the next run

**Severity:** Medium
**Location:** `skills/dev-cycle/SKILL.md:1624-1628`, with `:1194`, `:1200-1202` and `:1707`
**Boundary:** B2, B1
**Move:** #5 (what the check does not cover)
**Confidence:** High that the rule and the script allow it; Medium that a cycle would act on it, since a careful one might stop anyway
**Legibility-target:** for-author
**Evidence:** `:1624-1625`: "- a brief's first run (DISPATCHED 0, absent or not), and any run of a brief with a `reapprove-`" / "entry or a `hold` item, starts only when, on the default branch, its `Applied:` line holds its"

Step 10 re-reads the owner's answer only for a first run, or for a brief with a `reapprove-` entry or a `hold` item. A brief on its second or later run with a plain `go` item is not checked. I ran `--prompt BRIEF --steal` on such a brief, and each case printed `dispatched 2`:

| Answers, one run already made | `--check-answer` |
|---|---|
| [2] on main, brief not closed yet | `drop` |
| File [1], later session [2] | `skip` |
| Session [1], later file [3] | `skip` |

The second case is the worst:
1. The owner says [2] in session. The cycle stops the loop's task and reports "dropped next iteration".
2. The next iteration reads `skip`, so the brief is not closed.
3. The stopped loop reads as working with no marker, so step 7 sends it to step 10, which may start it again.

The text does ask the owner to change the file line too, but it does not hold the brief meanwhile. The first case also happens within one iteration: step 9 lands an in-session [2], the brief closes only next iteration, and step 10 runs in between. An in-session [3] has the same window if its `hold` item is left for the next iteration (Claim 20).

A brief whose newest entry is a `reapprove-` one is safe here, because every run of it needs `keep`.

**Recommendation:**
- In step 10, replace the opening condition with: "any run of a brief that has an `approve-STEM` or `reapprove-` entry, and every first run, starts only when ...". Keep the rest. `drop`, `done` and `skip` then all stop it.
- In step 7, change "A go given in session is applied as its answer is written" to "A go or a hold given in session ...".
- At `:1707`, have the final message say, for a [2] or [3] that an answers file contradicts: "not applied until PATH:LINE changes; the brief is held meanwhile".

#### 3. No one but the loop checks its claim that a branch is text-only

**Severity:** Informational
**Location:** `skills/dev-cycle/SKILL.md:1043-1045`
**Boundary:** B5
**Move:** #11
**Confidence:** Medium
**Legibility-target:** for-author
**Evidence:** `:1044`: "review" when that rubric's `**Scope:**` line says `text-only at` (read that"

The merge entry repeats the loop's own `text-only at` line. If a loop misjudges the scope, the owner reads "a text-only review" for a change that should have had the full one. The harm is limited: the security and API-consistency critics run on a text-only scope either way, and the loop has a mechanical command for condition 1. What would be lost is two of the three final fact-check runs, the performance and contextual critics, and usually one pass.

**Recommendation:** Optional. Have the cycle run condition 1's command at TIP when the line says `text-only at`. If it prints anything but `text-only`, write "the loop called this text-only, but the branch changes PATH".

### Answers to the areas you named

- **Can a change that needs the full review reach the smaller one?** I found no way past condition 1. Agent definitions, new `.bats` files and `.bats` files outside a test folder do print `text-only`, so they rest on condition 2, which names tool-granting frontmatter and tests that do more than pin text. That part is judgment, with "a doubt about either means the full review" as its default.
- **Does it skip a critic it should not?** Not the security one. It runs on every text-only pass, and the short-circuit is off there.
- **What does `loop-spend.py` put in a record?** Counts, agent IDs, bare file names, unknown usage-field names (cut to 40 characters) and error names. I found no path by which message text is printed.
- **Undercounts (Claims 6 and 7b).** These are accuracy faults, not security ones. A low figure could make a go question's Size line look cheaper than it was. It starts and merges nothing by itself.

### Untested bypass candidates

- **Text-only condition 2:** a skill or command `.md` whose body runs a shell command when loaded. Condition 2 names frontmatter and gate-deciding command blocks, not this. My search found none in `skills/`, and the security critic would read one. Not tested, because condition 2 is a reader's judgment.
- **Go rule:** an answer that lands on main between `--check-answer` and `--merge` in one step. The window is short, and running the check directly before `--merge` (Finding 1) narrows it.

### Endorsement Claims

- **Claim:** Condition 1's command prints `full` for a script renamed to `.md`, a `.md` symlink, a `.md` made executable, a deleted test, a tab or newline in a name, and a settings file.
  **Location:** `skills/code-review/SKILL.md:171-177`
  **Evidence:** executed
  **Verified:** `S/scope.sh`, each of these beside or as the change, on throwaway repos.
  **Not verified:** a submodule entry.
  **route: code-fact-check**
- **Claim:** `loop-spend.py` rejects an agent ID that holds a wildcard, slash or dot before the ID reaches the glob.
  **Location:** `scripts/loop-spend.py:254`
  **Evidence:** read-static
  **Verified:** `fullmatch` on `[A-Za-z0-9][A-Za-z0-9_-]*` comes before `spend()`. The fact-check ran the `*` case (exit 2).
  **Not verified:** how the cycle quotes TASKID in its shell call.
- **Claim:** The `OSError` branch prints the file's base name and not its full path.
  **Location:** `scripts/loop-spend.py:263-265`
  **Evidence:** read-static
  **Verified:** the branch uses `Path(exc.filename or '').name`. The fact-check ran an unreadable log.
  **Not verified:** output when a file name cannot be encoded for the terminal.

### Primitive sweep

Primitive: file open and path glob in `scripts/loop-spend.py` (all read-only)

| Call site | Source | Guard | Disposition |
|---|---|---|---|
| `:185` glob on the agent ID | S5 | `fullmatch` at `:254` | cleared |
| `:191`, `:193` glob and read of `.meta.json` | S4 | JSON object check | cleared: IDs and names only |
| `:202` `iterdir` | S4 | known-agent names, else `?` | cleared: name cut to 60 characters |
| `:118` open of an agent log | S4 | ID comes from a listed `.meta.json` | cleared: counts only |
| `:227`, `:152` `model-calls` | S4 | one fixed file name | cleared: counts only |

The reviewed code holds no process execution, `eval`, network call or write.

### Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | Self-merge goes ahead after an owner's [2], or on conflicting answers | Medium | B3, B1 | `skills/dev-cycle/SKILL.md:932` | High |
| 2 | Later runs start without re-reading the owner's answer | Medium | B2, B1 | `skills/dev-cycle/SKILL.md:1624` | High / Medium |
| 3 | The text-only claim is repeated, not checked | Informational | B5 | `skills/dev-cycle/SKILL.md:1043` | Medium |

### Overall Assessment

Both Mediums have one cause: a stored `go` outlives the owner's later answer. Both can be fixed in place with a few sentences in steps 7 and 10, with no change to the design or the gate scripts. The most important thing is to treat `skip` as "do not start, do not merge", because today a conflict between two owner answers counts as permission. The spend script and the text-only test showed no security finding in the code paths read; endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** "a report in the security-reviewer format, returned as your final message, with each finding still true of main's files and each saying what words or code to change."
- **Answered:** all three areas, and Claim 17: rated Medium, present for `reapprove-`, not for [3], and its suggested fix not enough.
- **Out of scope:** the settled points, including that `--start` does not check the go. Findings 1 and 2 are about the instruction text and ask for no script change.
- **Escalate:** Findings 1 and 2, to be fixed together. Until then, an owner who changes a [1] must make the session answer and the answers-file line agree. Even then, a branch that is already ready can merge in the iteration that first reads the [2].
- **Decisions I made:**
  - I rated the merge after a [2] Medium because self-merge is already limited to permitted paths and can be reverted.
  - The probes show what the scripts permit. No live cycle was run, and I did not look for a past case.
  - Nothing in the repository was changed, and no process is left running.
