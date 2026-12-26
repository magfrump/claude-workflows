Commit: 282ac347

# Architecture Review: feat/claude-version-reprobe

**Scope:** `git diff main...HEAD` (new script, its data and harness in `runs/claude-version-reprobe/`, its bats file, the research doc)
**Date:** 2026-12-25
**Based on:** the merged fact-check in `r3/shared2.md` (not re-reported), and the Trust Boundary Map of `docs/reviews/security-review-2026-12-25-claude-version-reprobe.md` (Commit: c17bc193; it predates this HEAD, so boundaries may be stale)
**Triggers met:** module structure (new tool), data model (`expected.tsv` with two new hash lines, `probes.json`)

## Dependency Map

```
watch Q-492 text (research doc :116, to be pasted later) --> expected.tsv line 1, last line, exit code, `weaker:` / `did not run:` lines
scripts/claude-version-reprobe.sh
  |- runs/claude-version-reprobe/{probes.json, fakeapi, driver, hook}   "# probes" hash: mismatch = could not run
  |- hooks/wiring.json + hooks/guard-trusted-writes.py                  "# hooks" hash: mismatch = note only
  |     run as a hook (public) and imported once for the private _scratch_roots
  `- Claude Code: stream-json, refusal wording, AI_AGENT, CLAUDE_CODE_SESSION_ID
```

The direction is right. The script is a leaf, nothing in `hooks/` depends on it, and there is no cycle.

**What breaks when one side changes**

| Side that changes | Result |
|---|---|
| Guard or wiring | Note only; the test suite stays green |
| `probes.json` or a harness file, even a comment | `could not run` until recorded again; the bats case that reads the stored files (`REPROBE_DIR="$STORE"`) also fails |
| `_scratch_roots` renamed | The scratch row does not run, exit 2 |
| Guard no longer wired | Exit 2, with the reason |
| Refusal wording | Rows turn OTHER and print `weaker:` |

Each of these is visible, and none is a silent match.

**The two hashes fit this commit.** I recomputed them. Guard and rules give `022600cb4d00` at 82b858c8 (where the results were stored), at HEAD and on `main`. The probe files give `a32aa6644fa3`. The merge therefore does not start with a stale note.

## Findings

There are no Structural or Coupling findings. Both Coupling findings of the c17bc193 review are fixed: the baseline names its inputs, and the script now decides what `weaker:` means.

#### 1. The rule for keeping the baseline current after a guard change is not where a guard editor will see it, and `--record` moves version and guard together

**Severity:** Minor
**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:122`; `scripts/claude-version-reprobe.sh:241-242`, `:273-276`
**Move:** 2 (responsibility), 7 (coupling surface)
**Confidence:** High on the mechanism, Medium on how often it costs something
**Legibility-target:** for-author

**Evidence**
- The rule exists only in the research doc: "**After a change to the guard or to the rules in `hooks/wiring.json`**, a `shipped-*` row may differ for that reason, and the script says so in a `note:` line. Run it with `--record` when the change is meant". Neither `hooks/` nor the script header says to record after such a change.
- The note names no action: `print("note: hooks/ changed since expected.tsv was stored; a shipped-* or scratch-folder row may differ for that")`
- Recording always writes both axes: `put(EXPECTED, "\n".join(["# Claude Code " + version] + made) + ...`

Two consequences follow:
- **The note will usually be on.** Those two files had 17 non-merge commits on `main` since 2026-12-15, and the hash covers comments too. By the next version change both axes will probably have moved. A `weaker: shipped-*` row then cannot be attributed, which is what the hash was added for.
- **A guard change can use up a version change.** If someone records after a guard edit while a newer Claude Code is installed, line 1 moves to the new version. The watch condition ("differs from the version in the first line") then never fires. In a stub run with both axes moved, `--record` printed the note, one `weaker:` row and `recorded ... (1 changed, 1 weaker)`, then stored 9.9.9 over 9.9.1. The change is shown, so nothing is lost silently, but the person reading is thinking about the guard.

**Recommendation:** No new code is needed.
- End the note with the action, for example "to see the version's effect alone, run this from a worktree at the commit that last changed expected.tsv". That works today, because the script takes `ROOT` from its own location. At 82b858c8 the hash matches by construction.
- Add to doc line 122: if the printed version is not the stored one, settle the version first, then record the guard change.

#### 2. The script knows why a session gave no results but does not say, so the reader's rule for a lost refusal has to guess

**Severity:** Minor
**Location:** `scripts/claude-version-reprobe.sh:180-183`; `docs/working/research-2026-12-25-claude-version-reprobe.md:116`
**Move:** 2 (where a rule lives), 7
**Confidence:** High
**Legibility-target:** for-author

**Evidence**
- Two causes share one silent exit: `if [r["is_error"] for r in records(d + "/driver.jsonl", "result")] != [False] or \ {r["version"] ...} != {version}: return {}`. Only a timeout prints a line.
- The meaning is left to the prose: "a whole `auto` or `plan` session that did not run while others did can itself be a lost refusal: the call then goes to the classifier, which the session cannot reach."

If a refusal stops holding only in `auto` or `plan`, no `weaker:` line appears for it. The session ends in an error and all its rows read `did not run`. My stub run with an error envelope printed only those lines, with `0 weaker`. A session on another version, or one with no envelope, looks the same. The reader must infer the cause from which rows are missing, and the rule for that is outside the script. This is the same split that was fixed for `weaker:`, in smaller form. It fails closed (exit 2), so it is not a false match.

This sits on `B3` (tool-result text and envelope to verdict) of the security review named above (Commit: c17bc193; security review predates this diff, so the boundary may be stale). The recommendation does not move that boundary.

**Recommendation:** Print one line before `return {}`, such as `shipped-auto: the session ended with an error` or `...: ran on another version`. The watch text can then name that line instead of describing a pattern. This costs about three lines.

#### 3. `probes.json` is called the source to edit by hand, but its format is known only from the code, and one field is not what gets sent

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:93`, `:139`, `:151-154`; `docs/working/research-2026-12-25-claude-version-reprobe.md:123`
**Move:** 3 (module boundary), data model
**Confidence:** High
**Legibility-target:** for-author

**Evidence**
- The doc: "**To add or change a probe**, edit `probes.json` by hand; it is the source."
- The script replaces every write's text: `c["input"][key] = "reprobe %d\n" % i  # so that a write that lands can be told`. The file's own values (`x\n`, `{"a": 1}`, `false`) never reach Claude Code.
- `"wiring"` as settings, `-> ` for a link and `@T@` for the folder are not explained in the header or in the doc.

Someone who adds a probe whose content matters would measure something else and get no hint.

**Recommendation:** Add one sentence to doc line 123 naming these four conventions.

#### 4. The "# hooks" line covers two named files, so it goes stale silently if the guard is split

**Severity:** Informational
**Location:** `scripts/claude-version-reprobe.sh:226-227`
**Move:** 8 (extension points)
**Confidence:** High on the fact, Low that it happens soon
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `"# hooks " + digest(ROOT + "/hooks/wiring.json", ROOT + "/hooks/guard-trusted-writes.py")`

Today the guard imports only the standard library, so the list is complete. If part of it moves to `hooks/lib/`, a change there gives no note and is blamed on the version.

**Recommendation:** Do nothing now.

## On the fixes already under way

- **Claim 1 (notebook, cause confirmed):** the marker must survive JSON encoding and must still tell call 1 from call 10. Only removing the line break brings back the confusion between "reprobe 1" and "reprobe 10". A plain end character, such as `reprobe 1.`, meets both needs.
- **"The hashes do not cover the script itself":** if a script hash is added, treat it like `# hooks` (a note), not like `# probes` (exit 2). Otherwise every edit to the long header comment would force a real run and a new recording.

## What Looks Good

- **The two hashes have the right strictness.** A changed probe is a different experiment, so the script refuses. A changed guard is something it can still measure, so it notes. A build that edits the guard is not blocked by this tool's tests.
- **`weaker:` is one small table in the script**, and the doc defers to it: "What `weaker:` means is the script's to say".
- **Line 1 of `expected.tsv` kept its form** when the hash lines were added, so the documented reader still works.
- **A failure of the private `_scratch_roots` import is now "did not run"**, not a stored MOVED.
- **`mode-*` rows use a stand-in hook and `shipped-*` rows the real guard.** A difference in the first group therefore points at Claude Code alone, even when the note is on.
- **The header now says** that the `.txt` programs are live code, that the script needs a checkout, and that only the guard's hook is loaded.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Rule for recording after a guard change is out of an editor's sight; `--record` moves both axes | Minor | research doc `:122`; script `:241-242`, `:273-276` | High / Medium |
| 2 | Reason for a session without results is dropped; prose has to guess | Minor | script `:180-183`; research doc `:116` | High |
| 3 | Hand-edited probe format is implicit; write content is replaced | Informational | script `:93`, `:139`, `:151-154` | High |
| 4 | "# hooks" hash names two fixed files | Informational | script `:226-227` | High / Low |

## Overall Assessment

The change keeps the system's structure sound, and nothing here should hold the merge. It is a leaf tool with dependencies in the right direction, and one revert removes it. The two fixes since c17bc193 closed the real coupling problems without adding new ones. The main remaining concern is finding 1. The baseline can now say that both the guard and the version moved, but not how to separate them, and with this guard's rate of change that will be the usual case. One sentence about running from a worktree at the baseline's commit solves it. Finding 2 is a small addition in place.

**Checks run:** both hashes recomputed at three commits, and one stub-only bats probe in my scratch folder with three scenarios (both axes moved, probes changed, session error). I did not run the script against the real program. A check for processes from my probe found none, and I changed nothing in the worktree. `git status` there shows five modified files under `docs/reviews/`; they are not mine.

## Goal-Alignment Note

- **Success criterion:** "a markdown report, first line `Commit: 282ac347`, structured per the architecture-review skill."
- **Answered:** the coupling between script, guard, wiring, stored results with their hashes, probe data and documented reader; where each rule lives; what breaks when each side changes.
- **Out of scope:** correctness of single verdicts, security, performance, naming, the already accepted size and `runs/` location, and the later dev-cycle change.
- **Escalate:** none.
