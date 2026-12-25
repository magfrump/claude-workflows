# Code Fact-Check Report

Commit: 2299e1f5

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-24-guard-refuse-by-mode`, branch `feat/guard-refuse-by-mode`)
**Scope:** two claims submitted by security-reviewer about `hooks/guard-trusted-writes.py`; nothing else harvested
**Checked:** 2026-12-24 (probe clock: 2026-12-25T04:23:01Z)
**Total claims checked:** 3 (submitted claim 1 is split into 30a and 30b because its halves earn different verdicts)
**Summary:** 2 verified, 1 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Files tested.** I tested the scratch copies, not the worktree, which has uncommitted edits to the hook. Hashes match git:
- `guard-final.py` equals `git show 2299e1f5:hooks/guard-trusted-writes.py` (sha256 `d4f78fbb…`).
- `guard-old.py` equals `main:hooks/guard-trusted-writes.py` (sha256 `50b3cf72…`, main at a9a6ebb9).

**Provenance, shared by all three claims**
- **Command:** `timeout 115 python3 probe.py > probe.out 2>&1`
- **cwd:** `/tmp/claude-1000/s/408617057420/scratchpad/2026-12-24-guard-refuse-by-mode/sub-p2`
- **Exit code:** 0. Ran 2026-12-25T04:23:01Z to 04:24:18Z, Python 3.11.2, uid 1000.
- **Output:** `probe.out` (summary) and `raw.jsonl` (exit code, stdout and stderr of both guards per case), both in that cwd.
- **Payloads:** my own script, `probe.py` in that cwd; I did not open the critic's.
- **Size:** 2136 cases, each run through both guards as a subprocess with a temporary HOME, project and taint folder.

---

## Submitted Claims

## Claim 30a: "On sampled payloads, the new guard answers at least as strictly as the old guard, in any permission mode"

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:359-400`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 32 payload shapes (Write, Edit, MultiEdit, Bash, Read; soft, hard, ordinary, scratch, worktree, malformed) as main conversation and subagent, in marked, unmarked and unreadable sessions, across the 5 listed modes and 4 unlisted or absent values, plus 19 odd mode values on 4 soft payloads and 2 unparseable inputs; does not establish the property for unsampled payloads, Python versions other than 3.11.2, or what Claude Code does with the answer.
**Legibility-target:** the branch author and the owner deciding the merge

With the order no opinion < ask < deny, no case got weaker:

| Mode class | Old → new | Cases |
|---|---|---|
| Listed | none → none / ask → ask / deny → deny | 515 / 278 / 197 |
| Unlisted or absent | none → none / deny → deny | 409 / 199 |
| Unlisted or absent | ask → deny | 538 |

Every run exited 0 with empty stderr.

The code agrees. The only new early exit returns where the old guard also gave no opinion:

```python
# hooks/guard-trusted-writes.py:365-369
tainted, err = taint_state(sid)
if not (err or tainted):
    return
can_ask = mode in ASK_MODES
if not can_ask or (bash and subagent):
```
(excerpt ends :369; enclosing `soft_gate()` continues to :400 — read)

The path and command classifiers did not change (paraphrased — no quote available because the claim covers absence of code: the old/new diff shows only comment changes in `classify_path`, and none in `bash_targets`).

**Evidence:** `hooks/guard-trusted-writes.py:331`, `hooks/guard-trusted-writes.py:359-400`, `hooks/guard-trusted-writes.py:832-947`; `probe.out`, `raw.jsonl`

---

## Claim 30b: "[On sampled payloads, the new guard] gives identical output in the five listed modes"

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:359-400`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers byte equality of exit code, stdout and stderr for 990 old/new pairs in `default`, `acceptEdits`, `dontAsk`, `plan` and `auto`; does not establish equality for unsampled payloads or that the critic's own sample held the exception.
**Legibility-target:** the branch author, whose brief says these answers stay "byte for byte"

985 of 990 pairs were byte-identical. The other 5 are one payload, once per listed mode: well-formed JSON nested 200,000 deep. Both guards deny it, but the text names a source line, and that line moved:

- old: `hit an error at line 794 before it could judge this call (RecursionError: …`
- new: `hit an error at line 844 before it could judge this call (RecursionError: …`

With the line number masked, the outputs are equal. The number comes from the uncaught-error handler:

```python
# hooks/guard-trusted-writes.py:213-214
frames = [f for f in traceback.extract_tb(tb) if f.filename == __file__]
where = frames[-1].lineno if frames else "?"
```
(excerpt ends :214; enclosing `_deny_uncaught()` continues to :241 — read)

This error is raised before the mode is read, so the mode change does not cause it; any edit that shifts lines would.

**Precise version:** "identical output in the five listed modes, except the source line number named in the internal-error deny."

**Evidence:** `hooks/guard-trusted-writes.py:210-241`, `hooks/guard-trusted-writes.py:843-854`; `probe.out` ("listed-mode pairs: 990 differing: 5"), `raw.jsonl` (cases `deep-nesting`)

---

## Claim 31: "In a session that is marked, or whose mark cannot be read, each soft write tried (Write, Edit, MultiEdit, Bash; main conversation and subagent) with an unlisted, missing or non-string permission_mode gives a deny."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:366-391`
**Type:** Behavioral / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers 14 soft payloads with 4 unlisted, missing or non-string mode values, and 4 of them with 19 more, for both callers, in marked and unreadable sessions; does not cover policy-named files in the session's own scratch folder (no opinion by design), Bash writes the guard does not recognise, or whether Claude Code honours the deny.
**Legibility-target:** the branch author and the owner deciding the merge

All 600 cases gave a deny. Each tool was covered in both callers and both states, with at least 31 cases per combination.

- **Mode values tried:** `bypassPermissions`, absent, null, empty string, case and whitespace variants, a Cyrillic look-alike of `default`, `manual`, control characters, a 5,000-character string, format braces, numbers, booleans, lists (including `["default"]`) and objects.
- **Marked states:** a marker with a fetch log, and an empty marker.
- **Unreadable states:** a taint path that is a file (`NotADirectoryError`), a folder with mode 000 (`PermissionError`), and an over-long session id (`OSError`, main conversation only). The deny text named the error in each.

The membership test is against a tuple, so an unhashable value is compared rather than raising:

```python
# hooks/guard-trusted-writes.py:331
ASK_MODES = ("default", "acceptEdits", "dontAsk", "plan", "auto")
```

Every path through the `not can_ask` branch ends in `emit("deny", …)`:

```python
# hooks/guard-trusted-writes.py:390-391
emit("deny", text + (" Name the guard's error in your report too, and leave the fix to "
                     "the owner, outside Claude." if err else ""))
```
(excerpt ends :391; enclosing `soft_gate()` continues to :400 — read)

**Limit on the broad reading.** A `CLAUDE.md` in the session's own scratch folder got no opinion from both guards in all 16 marked or unreadable cases with an unlisted or missing mode. The caller skips `soft_gate` there:

```python
# hooks/guard-trusted-writes.py:942
if tier == "soft" and not _in_own_scratch(fp, data):
```
(excerpt ends :942; enclosing `main()` continues to :947 — read)

This is existing behaviour, documented in the file header under "Scratch". It does not contradict the claim unless the critic counted such a file as a soft write.

**Evidence:** `hooks/guard-trusted-writes.py:308-326`, `hooks/guard-trusted-writes.py:331`, `hooks/guard-trusted-writes.py:359-400`, `hooks/guard-trusted-writes.py:888-895`, `hooks/guard-trusted-writes.py:942-944`; `probe.out` ("soft off-list, not clean: 600", "not deny: 0"), `raw.jsonl`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 30b** (`hooks/guard-trusted-writes.py:213-214`): add "except the source line number named in the internal-error deny". The decision is the same in both guards.

### Unverifiable
- None.

`docs/reviews/hallucination-patterns.md`: I searched it for guard, permission-mode and ask entries and found no match to these claims. There are no new entries to add.

## Goal-Alignment Note

- **Serves the goal:** yes. Neither claim turned up a weakened answer, and the only difference in the listed modes is a line number in an error text. I see nothing here that should block the change.
- **Not covered:** Claude Code's own handling of ask and deny in each mode, and the hook edits now uncommitted in the worktree (`git status` lists `hooks/guard-trusted-writes.py` and `test/hooks/guard-ask-modes.bats` as modified). These verdicts apply to 2299e1f5 only; re-run `probe.py` against the final file if the hook changes.
- **State left behind:** I changed nothing in the worktree and no probe process is running. My files are all in the `sub-p2` scratch folder.
