# Security Review — docs/hook-and-egress-text-fixes at e5efe1ef

**Scope:** `git diff main...HEAD`, full branch (docs/reviews/ excluded)
**Date:** 2026-12-22
**Commit:** e5efe1ef9c613d9a07eadfdf4c0c93766f276513
**Based on:** merged Stage 1 code-fact-check (k=3, at e5efe1ef), as summarised in the brief

**Result:** no Critical, High, Medium or Low findings, and one Informational.
- (a) Nothing that runs changed, and no allowed name changed.
- (b) None of the three user-facing texts leads a careful reader to an unsafe decision. The one finding is a line in the research doc that vouches for a README sentence broader than the hook.

**Limit of this pass:** I tried to run the hook against fixture settings (Edit deny present or absent, trusted or untrusted project). The guard on protected policy files refused the command, so I did not retry it. My statements about hook behaviour come from reading the code. The passing bats cases are Stage 1's evidence, not mine.

## Trust Boundary Map

```
B1: [agent-written Bash command]       → [auto-approve hook: allow or nothing]        → [runs without a prompt]
B2: [settings files, trust record]     → [settings_files / SETTINGS_RULES_JQ]         → [ALLOW_PREFIXES, EDIT_DENY]
B3: [client TLS SNI + encrypted Host]  → [SNI proxy, names from egress/android.txt]   → [front end picks the site]
B4: [guide / comment wording]          → [operator's reading]                         → [allow, deny and egress choices]
```

```
S1: Bash command string           — request-time    — UNTRUSTED for exec
S2: global settings rules         — runtime-mutable — trusted for approval by design; Bash writes to it are guarded elsewhere
S3: project settings rules        — runtime-mutable — UNTRUSTED for approval until the workspace is trusted;
                                                      its Edit denies are always read (they only reduce approvals)
S4: egress/android.txt names      — deploy-time     — trusted for name admission
S5: HTTP Host inside the TLS stream — request-time  — UNTRUSTED; the proxy cannot see it
S6: the changed prose             — deploy-time     — no machine sink; it informs operator decisions
```

The diff adds, moves and removes no boundary. B1 to B3 are described, not modified. The live question is B4: whether the wording gives more trust than the code earns.

## Findings

#### 1. The research doc calls the README's hook entry "already right", but that entry overstates the write check

**Severity:** Informational
**Location:** `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:59` (the README sentence is at `README.md:163`)
**Boundary:** B4, about B1
**Move:** 5 (invert the access control model)
**Confidence:** High on the text mismatch; Low that anyone acts on it
**Legibility-target:** for-author

**Evidence:**
- Research doc, line 59: "`README.md`'s entry on the hook, the hook's header and `init-firewall.sh` are already right."
- `README.md:163`: "when an `Edit(...)` deny rule exists, gives no answer for a file write whose arguments are not all literal."
- `hooks/auto-approve-allowed-commands.sh:767-770`: `writer` matches only `cp`, `mv`, `install`, `ln`, `tee` and `sed` with `-i`.
- The hook header lists other writers as residuals (from line 94: "other writers (dd, rsync, rm, ...").

By the code, an allow-listed `dd ... of=$X` is not declined by this check. A reader of the README alone could think an `Edit` deny makes the hook hold back on every non-literal write. The README sentence is pre-existing and outside the allowed paths. What this branch adds is the statement that it is right, which could stop the next pass from fixing it. The guide this branch edits has the scope right.

**Recommendation:** Remove the README from the "already right" sentence and add it to the "For the dev cycle" list (suggested wording: "a write by `cp`, `mv`, `install`, `ln`, `tee` or `sed -i`"). Not a reason to hold the merge.

## Wording checked for unsafe readings (question b)

| Possible overrating | What the text says | Result |
|---|---|---|
| An `Edit` deny stops all Bash writes | `guides/bare-host-hook-wiring.md:224-228` limits it to "the commands it knows as writers". It sends the reader to WRITE TARGETS for "the writes that an `Edit` deny may still not stop" | Cleared. The header names the other writers, the unread settings sources, and the `install` / `ln -sf` gap on 2.1.354 |
| The hook enforces denies | "leaves deny rules to Claude Code"; "only to approve less" | Cleared. `EDIT_DENY` reaches only the refusal clause at hook lines 812-815 |
| No approvals at all in an untrusted workspace | "does not approve from a project's allow rules" (guide lines 228-229) | Cleared. Scoped to project rules, so it does not claim global rules stop approving |
| The credentials deny is complete | The guide and `hooks/wiring.json:46-51` both keep the string-match limit and the glob example | Cleared. "Apply" in place of "read" does not weaken the warning |
| The Gradle name does not front | `android.txt:49-62` and `cc-isolated-usage.md:1128-1138` say it routes by Host, with `GET /` only and untried Hosts "not covered" | Cleared. This is more cautious than the text it replaces, and matches `init-firewall.sh`'s RESIDUAL comment |
| "Adds no reach" is unconditional | Both texts tie it to `plugins.gradle.org` being on the profile | Cleared. The two names are adjacent in `android.txt`, so removing one would put the reason in view |

Each Host and status in the Gradle texts matches `docs/human-author/answers-11-7-26.txt:10-14` and `answers-12-15-26.txt:22-26`.

## Endorsement Claims

- **Claim:** The parsed `hooks/wiring.json` without `_comment` is identical on main and HEAD.
  **Location:** `hooks/wiring.json`
  **Evidence:** executed
  **Verified:** `jq -S 'del(._comment)' | sha256sum` gives a7c719226ec4... for both; the file parses.
  **Not verified:** a linker run that merges this file into a live settings file.
  **route: code-fact-check** (Stage 1 already reports the same result)
- **Claim:** The set of allowed names in the android profile is identical on main and HEAD.
  **Location:** `devcontainer-config/egress/android.txt`
  **Evidence:** executed
  **Verified:** with comments and blank lines stripped, both hash to b2833367eed3...; every changed line in the diff starts with `#`.
  **Not verified:** the allowlist composed inside a built image.
  **route: code-fact-check** (Stage 1 already reports the same result)
- **Claim:** The branch changes no script; its files are one profile, one JSON file and Markdown.
  **Location:** `git diff --stat main...HEAD`
  **Evidence:** executed
  **Verified:** six files listed, none of them `.sh` or `.py`. `docs/constraints.md` is not among them, so the threat-model lines are unchanged.
  **Not verified:** the result of merging with main's newer commits (main is now 2deb8ee7, the merge base is b800499c).
- **Claim:** In the code read, an `Edit` deny record leads to fewer approvals and adds no approval path.
  **Location:** `hooks/auto-approve-allowed-commands.sh:383-388, 812-815, 916`
  **Evidence:** read-static
  **Verified:** the `E` record sets `EDIT_DENY`, which is passed to `SHAPE_FILTER`; its one use there yields a REFUSE reason.
  **Not verified:** a live run with fixture settings (refused by the guard, see above).
  **route: code-fact-check**

The hook's write check is not endorsed as a guardrail. The diff does not modify it, and its header lists open residuals.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff changes comments, a JSON comment array and Markdown.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Research doc vouches for a README sentence wider than the hook | Informational | B4 | `docs/working/research-2026-12-22-hook-and-egress-text-fixes.md:59` | High (text mismatch) |

## Overall Assessment

The security posture is unchanged by this branch: the hook wiring, permissions, allowed names and scripts are the same as before. The new wording is more accurate and more cautious than what it replaces, mainly by correcting the impression that the Gradle front end refuses every other Host. No findings block the merge within the code paths read. The static endorsement claim is scoped with its unverified step named. The most useful follow-up is the README sentence in finding 1, which can wait for the dev cycle.

## Goal-Alignment Note

- **Success criterion:** a security review in the skill's format, every finding tied to path:line and a severity.
- **Answered:** (a) nothing that runs and no allowed name changed (executed). (b) No unsafe reading found in the guides, the profile comment or the wiring comment; one Informational in the research doc.
- **Out of scope:** a deliberately malicious branch author (constraints S1); live Gradle behaviour today (no network); Claude Code's own deny matching (no live run).
- **Escalate:** `README.md:163` needs a narrower sentence in a later change, since it is outside this branch's allowed paths.

I changed nothing in the worktree and left no process running.
