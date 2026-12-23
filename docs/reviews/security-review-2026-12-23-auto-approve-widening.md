Commit: 9c81fdca

# Security Review: auto-approve-widening research document

**Scope:** `git diff main...HEAD`, one new file: `docs/working/research-2026-12-23-auto-approve-widening.md` (called DOC below; read whole)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-auto-approve-widening.md`; threat model S1 and H1 from `git show main:docs/constraints.md`

No HALT pattern matched. The probes ran this branch's guard and auto-approve hook on JSON input only, so none of the probed commands ran. They also made aggregate counts over transcripts. Scripts are in `/tmp/claude-1000/s/660792527168/scratchpad/2026-12-23-auto-approve-widening/rev-sec1/`.

## Trust Boundary Map

```
B1: [fetched web text, via a steered agent] → [guard's ask on Write/Edit]             → [skills, memories, instruction files, project .claude/]
B2: [same agent]                            → [G2: path is scratch or jobs/] (new)    → [~/.claude/jobs/**, scratchpad/**]
B3: [same agent, Bash]                      → [guard's text match, then classifier]   → [any file the uid can write]
B4: [repository contents of a folder entered] → [auto-approve hook + 8 rules] (option) → [git drivers and fsmonitor, run as the user]
B5: [a guard "ask"]                         → [PermissionRequest hook] (unnamed)      → [call runs]
B6: [DOC's two drafts]                      → [owner's decision]                      → [enforcement code]
```

- S1: web text. Request-time. UNTRUSTED for all instruction and config sinks.
- S2: agent-chosen `file_path` or command. Request-time. UNTRUSTED for path classification.
- S3: `~/.claude/jobs/<id>/state.json`. Runtime-mutable. UNTRUSTED for session launch.
- S4: git config of an entered folder. Runtime-mutable. UNTRUSTED for exec when the folder came from outside.
- S5: DOC's risk cells. They are the owner's only view of the residual risk, so an omission becomes an accepted but unknown risk.

Nothing in the diff executes. The exposure is B6: an option approved on a risk statement that is wrong or incomplete.

## Findings

#### 1. G3's reassurance "The classifier still sees each call" is false for most of the writes it covers

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:157` (also `:267`)
**Boundary:** B1, B6
**Move:** 2, implicit sanitization assumption
**Confidence:** High for the records; Medium that a tainted session behaves the same once the ask is gone
**Legibility-target:** for-author

**Evidence:**
> `The two shell routes above. The classifier still sees each call`

I counted `permissionDecision.reasonType` over this container's transcripts:

| File-tool writes that ran | `mode` | `classifier` | `other` |
|---|---|---|---|
| Under /workspace, path has `/skills/`, `AGENTS.md` or `CLAUDE.md` | 67 | 32 | 0 |
| Memory files | 0 | 0 | 14 |

- About two thirds of the policy-file writes, and every memory write, ran on the permission mode or another built-in reason. The classifier did not judge them.
- With G3 (drop the ask), a steered agent's Write to a memory would meet neither the owner nor the classifier.
- Bash is different: 64,559 Bash calls carry a classifier verdict. So "the shell already lets it through" is not equivalent, because the shell route is classified and the file-tool route mostly is not.

**Recommendation:** Replace the sentence with the measured split. Say in draft option [2] that memory edits would have no check at all.

#### 2. G3 and draft option [2] omit project `.claude` settings and hooks, which run code

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:157`, `:166`, `:267`
**Boundary:** B1, B6
**Move:** 5, invert the access control model
**Confidence:** High that the guard's gate goes; Medium on the end effect
**Legibility-target:** for-author

**Evidence:**
> `A web page could steer an agent into changing a memory with nobody asked. Repository files still get review`

This builds on fact-check claim 26.
- In a marked session the guard asks on a Write to `<repo>/.claude/settings.json` and denies the same write by shell. The "two shell routes" cell therefore does not cover it.
- A hook planted there runs commands from the working tree. Merge review comes too late, and an untracked file never reaches it.
- **Mitigation, not measured in `auto`:** Claude Code has its own check on `.claude/` paths. It refused six such writes in headless `acceptEdits` sessions on 2.1.347. DOC should not rely on it without a probe in `auto`.

**Recommendation:** Add "or its own project settings and hooks, which run commands" to both places. If [2] stays on offer, have it keep the ask on `.claude/settings*.json` and `.claude/hooks/**`.

#### 3. G2 exempts all of `jobs/`, which holds Claude Code's job state as well as scratch files

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:156`, `:266`
**Boundary:** B2
**Move:** 11, enumerate bypasses
**Confidence:** High that the file is covered; Medium that a restart acts on an edited one
**Legibility-target:** for-author

**Evidence:**
> `Write and Edit get no ask for a file under the session scratchpad or the config dir's `jobs/``

> `No ask in those two folders.`

- `~/.claude/jobs/<id>/` holds `state.json` and `timeline.jsonl` beside `tmp/`.
- `state.json` has the fields `respawnFlags` (including `--permission-mode`), `providerEnv`, `cwd`, `intent` and `resumeSessionId`.
- The Claude Code binary contains the messages "from persisted job state", "the saved job state (state.json providerEnv)" and "stripped respawnFlags token(s) that a restart does not re-apply". So saved state feeds a restart, with some filtering. I did not test a restart.
- That makes "matters only to a session started inside that folder" incomplete. An edited `state.json` could affect a resumed job in the real project.
- The guard asks on a Write to it today. A shell write already draws no answer, so under S1 the added exposure is small. But the exemption gains nothing there: all 31 recorded job-folder stops are under `jobs/<id>/tmp/` (fact-check claim 25).

**Recommendation:** Narrow G2 and draft [1] to `~/.claude/jobs/<id>/tmp/`. It still covers 31 of 31.

#### 4. G2's risk is planted configuration that runs commands, and its "already lets it through" cell is wrong for those files

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:156`, `:266`
**Boundary:** B2, B3
**Move:** 1, trace trust boundaries
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> `A planted instruction file in a scratch folder, which matters only to a session started inside that folder | A shell write to the `jobs/` folder draws no answer today; a script run by path can write either`

> `A planted file could mislead a session started inside a scratch folder. None normally is`

Guard results in a marked session:

| Target | Write | Shell redirect |
|---|---|---|
| `jobs/ID/tmp/a.sh` | ask | no answer |
| `jobs/ID/tmp/.claude/settings.json` | ask | **deny** |
| `SCRATCH/.claude/settings.json` | ask | **deny** |
| `SCRATCH/CLAUDE.md` | ask | ask |

- For the files that matter, only "a script run by path" gets past the guard. The first clause is true of ordinary job files only.
- All six recorded scratchpad stops were under a `.claude/` folder: four `settings.json`, one hook script and one rules file. In a session started there, a settings file runs hooks, so "mislead" is too mild.
- Probe sessions do start in scratch folders (fact-check claim 37).
- I still think G2 is reasonable. The script route exists, and `.mcp.json` in scratch already draws no ask.

**Recommendation:** State the residual as: "a planted settings or instruction file could steer, or run commands in, a session started in that folder; only this repo's probes start there". Limit the shell clause to ordinary files. A version of G2 that keeps the ask on `.claude/` inside scratch would cover 31 of the 37; offer it as the cautious variant.

#### 5. Draft Q-475 option [2] names two leaks and drops the third, which can run code

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:237`, `:242`
**Boundary:** B4, B6
**Move:** 5
**Confidence:** High that the hook approves it; Medium on the exploit, which I did not run
**Legibility-target:** for-author

**Evidence:**
> `In the table, "the two leaks" are `git log --output=FILE`, which can overwrite a settings file, and `git diff --no-index`, which can read the login file.`

The research table does name it, at `:124`: `git settings of any folder it enters`.
- With the eight rules, the hook answers "allow" to `cd /tmp/other && git status` and `cd /tmp/other && git diff`. DOC says Claude Code asks about that shape on its own (`:74`).
- Git runs programs named in a folder's own git config. An unpacked archive from outside can carry such a config, so this is in scope.
- The owner reads the draft, and there [2] looks safer than the research found.

**Recommendation:** Make it "three leaks", adding: "`cd` into a folder and run git there, which runs programs that folder's git settings name".

#### 6. The `PermissionRequest` route is denied instead of being named and rejected

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:13`, `:178`, `:262`
**Boundary:** B5
**Move:** 11
**Confidence:** High for a headless main thread; unknown for background subagents
**Legibility-target:** for-author

**Evidence:**
> `No allow rule, approving hook or permission mode can lift this ask. Only the guard can.`

Fact-check claims 5 and 38 found that a `PermissionRequest` hook answering "allow" lifts the ask, 9 of 9. Two security consequences are missing from DOC:
- The guard's ask is not a floor. Any later hook or plugin that auto-answers prompts silently disables the web-text protection.
- As a widening option it is worse than G2. It sees the prompt, not the reason for it, so it would need a second copy of the guard's path logic (against S3). A broad one would also answer Claude Code's own safety prompts.

**Recommendation:** Correct all three lines. Add a row to the widening table that names the option and rejects it for these reasons.

#### 7. "All 67 with G1" assumes nothing else prompts on the six `.claude/` fixtures

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:156`, `:166`
**Boundary:** B2
**Move:** 3, check the error path
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `37; all 67 with G1`

- Claude Code's own check refused six Writes under `SCRATCH/…/proj/.claude/skills/…` on 2026-12-15, with `reasonCode: safetyCheck` and "you haven't granted it yet". The guard's ask was not the recorded reason.
- Those runs were headless `acceptEdits`, in probe projects outside DOC's sample. What `auto` does is not measured.
- The guard replay shows the guard's ask goes. It does not show that the prompt goes. This is a benefit claim, not an exposure, hence Low.

**Recommendation:** Say "removes the guard's ask on 37; Claude Code's own check on `.claude/` paths may still stop 6, not measured in `auto`".

#### 8. Design notes for G2 leave out two path rules

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:168`
**Boundary:** B2
**Move:** 11
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:**
> `the scratchpad must be recognised from a path the agent cannot choose, symlinks must be resolved first, and the guard's hard tier must be checked first`

- The conditions are sound. The jobs folder holds 123 symlinks, several pointing at repository `hooks/` and `docs/` folders, so resolving matters.
- Resolving alone is not enough. A skill or memory path that links into scratch would lose its ask. The worktree exemption requires both the written and the resolved path to qualify (`hooks/guard-trusted-writes.py:474-491`).
- The guard's input gives no scratchpad path that DOC identifies, so "a path the agent cannot choose" is still an open design question.

**Recommendation:** Add "both as written and resolved, `..` folded", and say how the session's scratchpad is to be identified.

#### 9. The taint-marker invariant omits G4

**Severity:** Informational
**Location:** `docs/working/research-2026-12-23-auto-approve-widening.md:195`
**Boundary:** B1
**Move:** 3
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
> ``web-taint-mark.py` stays wired as long as the guard asks (G0 to G2).`

G4 (refuse in place of every ask) reads the same marker. Unwiring the marker hook under G4 would turn the soft tier off silently, against H2.

**Recommendation:** Write "G0 to G2, and G4; only G3 makes it useless".

## Endorsement Claims

- **Claim:** The auto-approve hook emits only "allow" or nothing, so removing it withdraws no refusal.
  **Location:** DOC `:98`; `hooks/auto-approve-allowed-commands.sh`
  **Evidence:** read-static
  **Verified:** the header's ROLE section states it; four probe calls returned "allow".
  **Not verified:** the emit sites in the hook body, which I did not read.
  **route: code-fact-check**
- **Claim:** The guard gives no answer to a relative `sed -i` on `skills/s/SKILL.md`, or to a shell redirect onto a memory file, in a marked session.
  **Location:** DOC `:150`
  **Evidence:** executed
  **Verified:** both replayed on this branch's guard.
  **Not verified:** the classifier's verdict on those commands.
  **route: code-fact-check**
- **Claim:** DOC holds no match for common credential patterns, email addresses or `/home/` paths.
  **Location:** DOC `:1-301`
  **Evidence:** executed
  **Verified:** pattern search plus a full read. Session and job ids are redacted, and the other repositories it names already have tracked feedback files here.
  **Not verified:** the content of the files it links to.
  **route: code-fact-check**

The G2 exemption is left out here because it is unbuilt and has untested bypasses.

## Untested bypass candidates

- An edited `jobs/<id>/state.json` followed by a job restart. Needs a live daemon.
- A skill or memory path symlinked into scratch, against a G2 build. Nothing to run yet.
- A Write to `SCRATCH/.claude/settings.json` in `auto` with no guard ask. Needs a live classifier.
- `PermissionRequest` "allow" for a background subagent's prompt. Not run in this pass or the fact-check.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope (the diff is prose).

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---|---|---|---|---|
| 1 | "Classifier still sees each call" is false | Medium | B1, B6 | DOC `:157` | High / Medium |
| 2 | G3 omits project settings and hooks | Medium | B1, B6 | DOC `:157`, `:267` | High / Medium |
| 3 | G2 covers job state, not only scratch | Medium | B2 | DOC `:156`, `:266` | High / Medium |
| 4 | G2 residual understated; shell cell wrong for key files | Medium | B2, B3 | DOC `:156`, `:266` | High |
| 5 | Q-475 [2] drops the leak that can run code | Medium | B4, B6 | DOC `:237`, `:242` | High / Medium |
| 6 | `PermissionRequest` route denied, not rejected | Medium | B5 | DOC `:13`, `:178`, `:262` | High |
| 7 | G2's benefit may be 31, not 37 | Low | B2 | DOC `:156` | Medium |
| 8 | G2 path rules incomplete | Informational | B2 | DOC `:168` | Medium |
| 9 | Marker invariant omits G4 | Informational | B1 | DOC `:195` | High |

## Overall Assessment

The document changes no enforcement, and all nine findings are wording or scope fixes in place. Both recommendations hold up. Retiring the auto-approve hook showed no security cost in what I read, and in `auto` mode it hands those commands back to the classifier. G2 is proportionate under S1 once it is narrowed to `jobs/<id>/tmp/` and its residual is stated plainly. The weak point is the risk text for the options not recommended: G3 and Q-475 [2] both read safer than they are, and an owner could pick either on that text. Fix finding 1 first, because it is a false safety claim about the option that removes the most protection. I make no "safe to merge" statement: endorsement claims are pending execution verification.

## Goal-Alignment Note

- **Success criterion:** a security review in the final message, structured per the security-reviewer skill, so the owner can decide which permission hooks to retire or widen.
- **Answered:**
  - What G2 could let through, including the jobs folder, symlinks and `..`.
  - What retiring the hook changes.
  - The `PermissionRequest` risk.
  - Whether the "already lets it through" cells are true. The guard table's G2 and G3 cells need correction. The "Same" and "whatever the classifier passes" cells in the widening table rest on a classifier nobody measured, as DOC says at `:146`.
  - Secrets and personal details: none found.
- **Out of scope:** the G1 branch's own review, the counts already fact-checked, and a hostile branch author (S1).
- **Escalate:**
  1. Findings 1 to 6 should be fixed before either draft reaches the owner; 2, 3, 4, 5 and 6 change text inside the drafts.
  2. Finding 1's counts are mine, from one script (`probe.py`). Have the next fact-check pass re-run them before they are quoted.
  3. Whether to offer the cautious G2 variant (keep the ask on `.claude/` inside scratch, 31 of 37) is a choice for the author or owner.

I changed nothing in the repo. `git status` shows only the untracked fact-check report that was there at the start, and none of my processes is running.
