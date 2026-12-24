Commit: bea6b97b

# Code Fact-Check Report

**Repository:** /workspace (worktree `/workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space`)
**Scope:** one submitted claim about `bash_targets`, compared between `main` (8a0d4693) and bea6b97b
**Checked:** 2026-12-24 (UTC)
**Total claims checked:** 1
**Summary:** 1 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

---

## Submitted Claims

## Claim 45: "In every command tried, the branch's classifier gives an answer at least as strict as main's."

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:666-685`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the tier `bash_targets` returns (`None` < `soft` < `hard`) for the same command text under `main` and bea6b97b, on my inputs and, by the pattern argument below, on any text. Does not establish that the branch catches every write to these files, that the added stops are wanted (false positives), what `main()` or `soft_gate` does with a `soft` tier, or anything about the Edit/Write tier. I did not re-run the critic's script or confirm its count of 400,000.
**Legibility-target:** for-orchestrator-synthesis

**By reading.** Old alternatives, from `git show main:hooks/guard-trusted-writes.py`:

```
\.claude/(skills|memories|commands|agents)|(^|[\s\"'=/])(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)
```

New, `hooks/guard-trusted-writes.py:666-668`:

```python
SOFT_FRAG = re.compile(
    r"\.claude/(skills|memories|commands|agents)"
    r"|(^|[\s\"'=/\\{},)]|>[|&!]*)(AGENTS|CLAUDE|CLAUDE\.local)\.md|\.mdc(\b|$)", re.I)
```

- The first and last alternatives are unchanged. In the middle one, `^` stays, the character class only gains `\ { } , )`, and `>[|&!]*` is added as a further branch.
- There is no lookaround negation, possessive or atomic group, so anything the old pattern finds the new one finds too.
- The pattern is used only as a yes/no test, after every `hard` branch has returned (`:683-685`):

```python
    if SOFT_FRAG.search(cmd):
        return "soft"
    return None
```

- So a wider `SOFT_FRAG` can only turn `None` into `soft`. The script found the other six compiled patterns identical in text and flags, and the bytecode and names of `bash_targets` identical.

**By running.** My own script loads both versions with `git show` and compares tiers. It ran 9,417,442 inputs (some strings repeat) and found **0 weaker answers**. The only change seen was `None` to `soft`.

| Input set | Inputs | Weaker | `None` → `soft` |
|---|---|---|---|
| Every Unicode code point directly before `AGENTS.md` and `CLAUDE.local.md`, and after `.mdc` | 3,342,336 | 0 | 12 |
| Name at the start of the text, or after a newline or `\r` | 540 | 0 | 0 |
| Every pair of ASCII characters (plus 5 Unicode ones) before three names | 52,272 | 0 | 2,379 |
| `.claude/<folder>` spellings | 945 | 0 | 0 |
| Every sequence of 1 to 6 tokens from a 12-token set | 3,257,436 | 0 | 158,924 |
| Random token strings | 1,000,000 | 0 | 14,693 |
| Commands `main` calls `soft`, with 1 to 3 random edits | 300,000 | 0 | 14,511 |
| Every line of the tracked files, and each line with `.md` again behind `tee o` | 1,463,913 | 0 | 215 |

- **The 12 changes in the first row** are the six new characters (`\ { } , )` and `>`), each with two names.
- **Negative controls:** the script was also run against six deliberately weakened copies of the new pattern (dropping `^`, narrowing `\s`, or dropping `=`, `"`, `.mdc` or `memories`). It caught all six, with 75 to 4,645 weaker answers each, so it can see the failure it looks for.
- **Speed:** a slower pattern could weaken the answer if the hook timed out. On strings of about 200,000 characters built from `>`, `|`, `&` and `!`, the new `SOFT_FRAG` search took at most 0.021 s, against at most 0.012 s for the old one.

**Provenance.** Command: `timeout 400 python3 -B mono.py > mono.out 2>&1`. Working directory: `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sub2`. Exit code 0. Started 2026-12-24T05:31:12Z, ended 05:32:58Z. The process has exited, and nothing in the worktree was changed.

**Evidence:** `hooks/guard-trusted-writes.py:631-639`, `hooks/guard-trusted-writes.py:646-685`; script `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sub2/mono.py`; output `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sub2/mono.out`

---

## Claims Requiring Attention

None.

## Goal-Alignment Note

- **Success criterion:** a report starting `Commit: bea6b97b`, with the one submitted claim given a verdict in the per-claim format.
- **Answered:** yes. Claim 45 is Verified, by my own test and by reading.
- **Out of scope:** other claims in the diff, false positives from the wider pattern, and the settled rows.
- **Escalate:** nothing.
