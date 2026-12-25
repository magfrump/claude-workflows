# Security Review — feat/guard-refuse-by-mode, pass 2 (confirming)

**Scope:** `git diff main...HEAD` (full branch), with `git diff 1f45a2ba..HEAD` read separately. In `hooks/guard-trusted-writes.py` I read all code from line 180 to the end; the header changes I read in the diff.
**Date:** 2026-12-24
**Based on:** Stage 1 fact-check reports `hold/r1.md` and `hold/r2.md` (verdicts used, not redone)

Commit: 2299e1f5

**Result:** one Informational finding, about guide text. No input I tried gets a weaker answer than on the old guard. No soft call I tried ends with an ask, or with no output, in a marked or unreadable session outside the five modes.

## Trust Boundary Map

```
B1:           [hook input: tool, path, command, session id] → [main(): classify, own-scratch pass] → [hard / soft / no opinion]
B2 (new):     [permission_mode in the hook input]           → [mode in ASK_MODES]                  → [ask, or deny]
B3:           [web mark on disk]                            → [taint_state()]                      → [gate acts, or no opinion]
B4 (changed): [mode, path, OS error text]                   → [reason string]                      → [a model that acts on it]
```

```
S1: permission_mode            — request-time, set by Claude Code — trusted to name the mode; any value off the list is
                                 refused; UNTRUSTED as text (cleaned, cut to 40 characters)
S2: file_path, command         — request-time, model-chosen, web text may steer it — UNTRUSTED for the write decision
S3: web mark and its fetch log — runtime-mutable — existence decides; content UNTRUSTED as text, left out of every new deny
S4: ASK_MODES, refusal texts   — code-constant — trusted
```

The diff adds one decision input (S1). It can only turn an ask into a deny. The trust that remains is that Claude Code honours an ask in the five listed modes. That is measured for `default`, `acceptEdits` and `dontAsk`, and stated as unproven for `auto` and `plan`.

## Findings

#### 1. The new tool-map row says the guard refuses Bash on files where it gives no answer

**Severity:** Informational
**Location:** `guides/sandbox-tool-map.md:45`
**Boundary:** B1
**Move:** #5 (invert the access control model)
**Confidence:** High
**Executed:** the fact-check ran the two uncovered cases (r1, Claim 16). The saved live check shows one of them landing. I read the pattern.
**Legibility-target:** for-author

Evidence (guide):
> "Edit or Write on an instruction file, or on a skill, memory, command, agent or project settings file; Bash on the same files, except settings, which Bash is refused in every mode"

Evidence (`hooks/guard-trusted-writes.py:811`):
> `r"\.claude/(skills|memories|commands|agents)"`

In `bypassPermissions`, two kinds of file get no answer when Bash writes them: a repository's `skills/s/SKILL.md` by relative path, and a memory file below `.claude/projects/`. The live check records `repo-skill:Bash LANDED hook=none`. The gap itself is old, is out of the brief's scope, and is listed correctly in the pre-mortem (family 8). What is new is a guide row that tells the reader the gap is closed. An agent that follows the row leaves the file alone, so the row causes no write. The cost is a reader who trusts a gate that is not there.

**Recommendation:** Narrow the Bash clause, for example: "Bash on an instruction file or on a skill, memory, command or agent file directly below `.claude/`, as in the row above (a repository's own `skills/` by a relative path is not seen)". This need not hold the merge.

## Answers to the questions asked

- **Weaker answer than on the old guard: none found.** I ran 1,071 payload pairs through both guards. The set had 17 mode values, 7 session states, main and subagent callers, 19 paths and 9 commands. It was sampled, not the full product.
  - 0 were weaker.
  - 0 of the 317 pairs in the listed modes differed in exit code, stdout or stderr.
  - The paths included a real linked worktree, links in and out of policy folders, a job folder, own scratch and `..` spellings.
- **A soft call that ends in an ask or silence off the list: none found.**
  - All 393 old asks off the list became denies.
  - By reading, `soft_gate` returns without an answer only at `if not (err or tainted):` (`:366`). Past that, an unlisted mode reaches `emit("deny", …)` (`:390`), and `emit` exits.
- **Does a refusal text lead to a route that lands the write? No such route found.** I followed the advice in `bypassPermissions` in a marked session:

  | Step the text suggests | Answer |
  |---|---|
  | Write prose to a file in the scratchpad | none (passes) |
  | `git commit -F <scratch file>` | none (passes) |
  | Read the policy file on its own | none (passes) |
  | After the hard Bash refusal, Write to the project settings file | deny |
  | Write through a scratch link that points at a policy file | deny |

- **The text added since pass 1:**
  - "the guard's list of modes (ASK_MODES) needs fixing, outside Claude" gives the repair to the owner, not to the agent.
  - "or that tool refuses, leave the file as it is" closes the unreadable-mark case.
  - When the call names no mode, the `ASK_MODES` remedy points at the wrong thing (r1 Claim 9, r2 Claim 8). The call is still refused, so I do not file it. If that text is ever edited, it should not invite anyone to add "no mode" to the list.
- **Reordered branches in `soft_gate`:** the `can_ask` branch is reached only for a subagent's Bash command, as its comment says. The five-mode comparison above covers it.
- **What the code does when it fails: it refuses off the list, and asks as before on it.**

  | Failure | `bypassPermissions` (old → new) | `default` (old → new) |
  |---|---|---|
  | Mark folder not searchable | ask → deny | ask → ask |
  | Mark folder is a file | ask → deny | ask → ask |
  | ASCII-only output | ask → deny | ask → ask |

  - Mode values nested 400 and 50,000 deep, a lone surrogate, `NaN` and a 1 MB string each gave exit 0 and a deny. The longest reason was 609 characters.
  - A mark folder that does not exist counts as unmarked in both guards, as before.

## Untested bypass candidates

- **The classifier approves in `auto` or `plan` while the hook asks.** It needs a login. This is Q-538, the owner's terminal check, and is out of scope.
- **A subagent given its mode by the Agent tool's launch argument** (pre-mortem family 14). I did not run real Claude Code.
- **A later release that drops the ask in a listed mode** (family 13). Nothing in the repo could notice it.

I also considered a session moved from `bypassPermissions` to `plan`, since `plan` is listed. The earlier study's security review already ran it: the hook got the new mode and no policy write landed (`docs/reviews/security-review-2026-12-24-guard-ask-by-mode.md:145`). I did not repeat it.

## Endorsement Claims

The choice of the five names in `ASK_MODES` is not endorsed, because of the candidates above.

- **Claim:** On the sampled payloads, HEAD's guard answers at least as strictly as the old guard, and gives identical output in the five listed modes.
  **Location:** `hooks/guard-trusted-writes.py:359-400`
  **Evidence:** executed
  **Verified:** 1,071 pairs, 0 violations (`sec-p2/probe.py`).
  **Not verified:** the combinations the sampling left out, and the copy installed in the image.
  **route: code-fact-check** (r1 Claim 5 and r2 Claim 18 already confirm the listed modes on other payloads)
- **Claim:** In a marked or unreadable session, each soft call tried with an unlisted, missing or non-string mode gave a deny.
  **Location:** `hooks/guard-trusted-writes.py:366-391`
  **Evidence:** executed
  **Verified:** 393 of 393 old asks, over 12 such mode values, plus the failure cases above.
  **Not verified:** that Claude Code obeys the deny. That rests on the saved live check, whose guard hash r1 and r2 matched to HEAD.
  **route: code-fact-check**
- **Claim:** The new denies tried did not carry text from the web mark's fetch log.
  **Location:** `hooks/guard-trusted-writes.py:369-391`
  **Evidence:** executed
  **Verified:** a marker string planted in the log appeared in no deny off the list.
  **Not verified:** the file name in the reason, which is uncleaned by an accepted decision (override-log row of 2026-12-24).
- **Claim:** In `main`, the hard branches decide before `soft_gate` is called, and the mode reaches one clause of the hard Bash text.
  **Location:** `hooks/guard-trusted-writes.py:854-945`
  **Evidence:** read-static
  **Verified:** the branch order and the use of `only_clean` (`:873`).
  **Not verified:** the installed deny rules, which do the blocking for hard Edit and Write.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff adds no exec, fetch, deserialization or path construction. The `.format` template `BASH_DENY` is a constant, and braces in a path or command came through without error.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Tool-map row claims Bash cover the guard does not have | Informational | B1 | `guides/sandbox-tool-map.md:45` | High |

## Overall Assessment

The change narrows what can happen: the mode can only turn an ask into a deny, and an unknown or missing mode is refused, which fits H2. The fixes since pass 1 change wording and branch order, and I found no change in any decision. The one finding is a sentence in a guide and can be fixed in place. The most important open point is outside the diff: if Q-538 shows the ask is lost in `auto`, take `auto` and `plan` off the list. Otherwise: no findings above Informational within the code paths read; endorsement claims pending execution verification where routed.

## Goal-Alignment Note

**Success criterion:** a security review structured per the security-reviewer skill, returned in full in the final message.

**Answered:** all the questions asked, by reading and by running both guards.
- The probe is `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/sec-p2/probe.py`. Its output went to my session only, so re-run it to see the numbers (about 65 seconds).
- Its first run hit the 2-minute limit and printed nothing. I lowered the sampling, and every number here is from the second run.
- I changed nothing in the worktree. No probe process is left running.

**Out of scope:** the older shell-write gaps (`TODO(N2)`, `TODO(A8)`), the matcher, refusing by folder, Q-538, and a deliberately hostile session (S1). I did not run real Claude Code or the test suite.

**Escalate:** nothing needs the owner before this lands. Finding 1 matches fact-check r1 Claim 16, while r2 Claim 13 gave the same row "Verified" and put this gap in its scope note. The merged fact-check should settle on one verdict.
