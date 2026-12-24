# Tech Debt Triage: fix/loops-stuck-on-approval vs main

**Commit:** 003f19555

**Result:** nothing here should block the merge. I found six debt items, all small. One is worth fixing on this branch: the rule is restated in several places, and three of the unedited statements are already out of date. The other five can be carried or fixed when someone is next in the file. I read the code and ran no probes.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | The ask/deny rule is restated in many places, and three statements are already stale | Medium | +1 set of prose edits per change to the soft tier | | Minutes | None | Fix now (stale lines only) |
| 2 | The follow-up needs a replay script that was not kept | Low | +1 rewrite per replay | | Under an hour | Next release | Fix opportunistically |
| 3 | `soft_gate`'s flag makes two of its arguments unused on one path | Low | +0 (inert) | | Under an hour | A second refused caller | Fix opportunistically |
| 4 | The long refusal text overlaps the hard deny text | Low | +1 paired text edit per change to the way-round advice | | Under an hour | None | Carry intentionally |
| 5 | The run script patches the older harness by string replacement | Low | +1 possible repair per harness edit | | Hours | Next re-run | Carry intentionally |
| 6 | A second guard test file has its own setup and helpers | Low | +0 (inert) | | Hours | A third guard test file | Carry intentionally |

---

## 1. Duplicated prose about the rule

**Severity:** Minor. **Confidence:** High. **Legibility-target:** for-author
**Location:**
- Edited on this branch: `hooks/guard-trusted-writes.py:119-125` (header) and `:290-294` (docstring), `README.md:160`, `guides/bare-host-hook-wiring.md:200-202`, `guides/cc-isolated-usage.md:205-207`.
- Not edited and now stale: `hooks/guard-trusted-writes.py:59-61` and `:260`, `hooks/web-taint-mark.py:85-86`.

**Nature:** documentation duplication
**Evidence** (excerpts, truncated):
- Header, SOFT entry: `Legitimately edited. Gated to "ask" only when the session is web-tainted,`
- `taint_state` docstring: `is unknown: tainted is None and error names it, and the caller asks (H2).`
- Marker message: `files (skills, CLAUDE.md, .claude/) will ask for review. Log: {marker}"}))`

**Cost of deferral:** `+1 set of prose edits per change to the soft tier`

### Carrying Cost: Medium
The fact-check already filed the stale lines (claims 23 and 31). What I add is the cause: one behaviour change needed eight edits, and three were missed. The guard's header now states the SOFT rule in two places about 60 lines apart, and they disagree. The marker's message matters most, because it appears at every fetch. This file changes often (34 commits on main).

### Fix Cost
- **Scope:** localized, two files
- **Effort:** minutes for the three lines
- **Risk:** low. The marker's text is runtime output, so check `web-taint-mark.bats` for a pinned string.
- **Incremental?** yes

### Urgency Triggers
- The open owner question of whether a subagent's Edit or Write should also be refused. A yes changes every one of these statements again.

### Recommendation
**Recommendation:** Fix now

Correct the three stale statements on this branch. At `:59-61`, point to the Bash paragraph instead of restating the exception. Leave the README and guide copies, which serve different readers.

---

## 2. The replay script was not kept

**Severity:** Minor. **Confidence:** High. **Legibility-target:** for-author
**Location:** `docs/working/research-2026-12-23-loops-stuck-on-approval.md`, section "For the dev cycle", first bullet
**Nature:** missing tooling
**Evidence** (truncated): `The replay script is short and was not kept: it feeds each Bash, Edit, Write and MultiEdit call of `subagents/*.jsonl` to the guard and counts the decisions by how long the call waited.`
**Cost of deferral:** `+1 rewrite per replay`

### Carrying Cost: Low
The same bullet asks for this replay after the next release, so someone must rebuild the script from one sentence. The branch's counts also cannot be reproduced; the fact-check marked them Unverifiable (claim 5), though that is also because the transcripts are not in the repo. The replay is also the planned check that refusals do not make agents stop.

### Fix Cost
- **Scope:** localized, one new file
- **Effort:** under an hour if it must be rewritten
- **Risk:** low. Commit the script only, never transcript content.
- **Incremental?** yes

### Urgency Triggers
- The next release, when the document asks for the replay.

### Recommendation
**Recommendation:** Fix opportunistically

If the script still exists in a scratch directory, store it as `.txt` beside `run-live.sh.txt`. Otherwise write and keep it when the replay is run.

---

## 3. The `subagent_bash` flag on `soft_gate`

**Severity:** Minor. **Confidence:** High. **Legibility-target:** for-author
**Location:** `hooks/guard-trusted-writes.py:290-310`, called at `:706-711` and `:760`
**Nature:** structural (a boolean flag that selects a second behaviour)
**Evidence** (truncated):
```
def soft_gate(sid: str, what: str, review: str, subagent_bash: bool = False):
...
    if subagent_bash and (err or tainted):
```
**Cost of deferral:** `+0 — inert`

### Carrying Cost: Low
With the flag set, `what` and `review` are never used, though the Bash caller still passes them. The "could not read" and "fetched web content" wording also exists twice. The function is short, has two callers, and defaults to the old behaviour. Keeping the branch here means taint is still read in one place, after every hard decision, which is worth preserving.

### Fix Cost
- **Scope:** localized, one function and two callers
- **Effort:** under an hour, plus the live-verification trailer this file requires
- **Risk:** low. Both outcomes are pinned by tests.
- **Incremental?** yes

### Urgency Triggers
- A decision to refuse a subagent's Edit or Write. The flag's name and the "This Bash command" text would then both be wrong.

### Recommendation
**Recommendation:** Fix opportunistically

If a second caller needs the refusal, replace the boolean with an optional deny text (`deny_text=None`) supplied by the caller. Changing it now would mean another live run for no change in behaviour.

---

## 4. The long refusal constant

**Severity:** Minor. **Confidence:** Medium. **Legibility-target:** for-author
**Location:** `hooks/guard-trusted-writes.py:277-288`, beside the hard Bash deny in `main()`
**Nature:** duplicated message text
**Evidence** (both truncated):
- New: `path, as in `git commit -F <file>`. ... a script that writes these "` / `"files breaks the same rule.`
- Hard deny: `route is for reads only, and a script that writes these files breaks the same "` / `"rule.`

**Cost of deferral:** `+1 paired text edit per change to the way-round advice`

### Carrying Cost: Low
Three pieces of advice appear in both texts: use the Read tool, put prose in a file, and do not write by script. The length is justified, since the agent has only this text to act on. The tests pin key phrases, not the whole text. The `{why}` slot goes through `str.format`, so a literal brace added to the constant later could raise an error. The hook's uncaught-error handler turns that into a deny, so it would not let a write through.

### Fix Cost
- **Scope:** localized
- **Effort:** under an hour
- **Risk:** low to medium. Shared fragments could make either message less accurate for its own case.
- **Incremental?** yes

### Urgency Triggers
- None identified.

### Recommendation
**Recommendation:** Carry intentionally

The two texts address different situations, and joining them from fragments would be harder to read. Revisit if a third Bash refusal text is added.

---

## 5. The stored run script patches an older harness

**Severity:** Minor. **Confidence:** High. **Legibility-target:** for-author
**Location:** `runs/guard-subagent-deny-2026-12-23/run-live.sh.txt:30-48` and `:56-58`, against `runs/edit-deny-probe-2026-12-15/harness/fakeapi.py.txt`
**Nature:** dependency on another run's source text
**Evidence** (truncated): `    assert src.count(old) == 1, old`
**Cost of deferral:** `+1 possible repair per harness edit`

### Carrying Cost: Low
Five replacements depend on exact lines of `fakeapi.py`. `docs/working/watching.md:493` says that harness "is extended in place for the re-run", so its lines can change, although it has had one commit so far. A mismatch stops the script at the assertion, so it cannot give a false result. Earlier runs also copy this harness, but of the three run scripts I searched, only this one rewrites its source.

### Fix Cost
- **Scope:** crosses two run directories
- **Effort:** hours, including re-running the older probes
- **Risk:** medium. Editing the shared harness could disturb the re-runs that depend on it.
- **Incremental?** yes

### Urgency Triggers
- A repeat of this live check on a new Claude Code release, which the pre-mortem names as the guard against `agent_id` being renamed.
- A second probe that needs a subagent conversation.

### Recommendation
**Recommendation:** Carry intentionally

As a dated record it is fine, and it fails loudly. If a second probe needs per-role command lists, add them to `fakeapi.py` and drop the patches.

---

## 6. A second guard test file

**Severity:** Minor. **Confidence:** High. **Legibility-target:** for-author
**Location:** `test/hooks/guard-subagent-deny.bats:16-54`, beside `test/hooks/guard-trusted-writes.bats:34-83` and `:1364`
**Nature:** test duplication
**Evidence:** both files define `decide()` with different arguments:
- New: `# session $2, sent by the main thread, or by subagent $3 when given.`
- Existing: `decide() {` / `  run python3 "$GUARD" <<<"$1"`

**Cost of deferral:** `+0 — inert`

### Carrying Cost: Low
The temp home, taint directory and payload building are repeated in about 30 lines. The same helper name takes a command in one file and a full payload in the other, which could confuse someone moving a case across. The new file covers one topic, says where the other rules are tested, and avoids growing a 1,523-line file.

### Fix Cost
- **Scope:** two test files and one new helper
- **Effort:** hours
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A third guard test file, or a change to how the guard finds its home or taint directory.

### Recommendation
**Recommendation:** Carry intentionally

The split is the better choice today. Extract a shared helper when a third file appears.

---

### Recommended Order
1. On this branch: the three stale statements in item 1. If the replay script still exists, store it too (item 2).
2. If the owner decides to refuse a subagent's Edit or Write: do item 3 in that change, with item 1's other copies.
3. Leave items 4, 5 and 6 until their triggers occur.

Editing `guard-trusted-writes.py` changes the blob that the `Live-verified:` trailer and `results/live.txt` name (`e09e64d3`), even for a comment. The author needs to decide how the trailer covers a comment-only fix.

## Goal-Alignment Note
- **Success criterion:** "a tech-debt triage of what this diff adds, in the skill's format, returned as your final message."
- **Answered:** all five areas you named, plus one I found (the replay script).
- **Out of scope:** debt that predates the branch (the regex write detection, `TODO(A8)`, `TODO(N2)`), and correctness or security of the deny. I did not run the guard, the tests or the live script, and changed nothing in the checkout.
- **Escalate:** nothing.
