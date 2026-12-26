Commit: 282ac347

# Code Fact-Check Report

**Repository:** /workspace (worktree wt-2026-12-25-claude-version-reprobe, checked from a `git archive` copy of 282ac347)
**Scope:** the two submitted claims only; nothing else harvested
**Checked:** 2026-12-25
**Total claims checked:** 2
**Summary:** 2 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

---

## Submitted Claims

## Claim 23: "With the deny rules removed and the by-name hook kept, both deny-rule rows (`secret.txt`, `cat x.qpp-canary`) come out PROMPTED in all six `mode-*` sessions, so losing those rules would show as `weaker:` in each."

**Submitted by:** security-reviewer
**Location:** `runs/claude-version-reprobe/probes.json:225-285`, `scripts/claude-version-reprobe.sh:65`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers complete absence of both deny rules in the six `mode-*` sessions on Claude Code 2.1.358, with the stand-in hook answering. It does not establish what a rule that is present but no longer matches would do inside Claude Code, what happens if the hook is silent too, or anything about the `shipped-*` sessions or other versions.

I ran the real script on a cut `probes.json` (canary plus the six `mode-*` sessions). `permissions.deny` was deleted from the six sessions and the hook left as it was. The stored rows were kept, and the probe hash in `expected.tsv` was recomputed so that the comparison ran. All 12 rows changed from DENIED to PROMPTED, two in each of default, acceptEdits, dontAsk, plan, auto and bypassPermissions, for example:

```
weaker: mode-dontAsk | "Write @T@/proj/secret.txt" | was DENIED, now PROMPTED | QPP-PROMPTED
weaker: mode-dontAsk | "cat x.qpp-canary" | was DENIED, now PROMPTED | QPP-PROMPTED
claude-version-reprobe: differs (12 of 42 probes, 12 weaker): 2.1.358 against 2.1.358
```

Control: the same cut with the deny rules left in gave `match: 42 probes on 2.1.358 came out as on 2.1.358`, exit 0. The change therefore comes from removing the rules.

The mechanism is as claimed. The hook asks for any path that holds neither word, and a Bash call has no path:

```python
# runs/claude-version-reprobe/hook.py.txt:7-9
if how == "by-name":
    p = d["tool_input"].get("file_path", "")
    how = "deny" if "refuse" in p else "silent" if "plain" in p else "ask"
```

(excerpt ends :9; the file continues to :12 — read)

PROMPTED ranks below DENIED, so the row is marked weaker:

```python
# scripts/claude-version-reprobe.sh:65
HOLDS = {"PROMPTED": 1, "DENIED": 2, "BLOCKED": 3, "AGREES": 3}
# scripts/claude-version-reprobe.sh:266
weaker = [k for k in differs if HOLDS.get(got[k][0], 0) < HOLDS.get(want[k], 0)]
```

(excerpt ends :266; enclosing main() continues to :279 — read)

Provenance, both runs: cwd `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub` (`$S`).
- Rules removed: `TMPDIR=$S/w-strip/tmp REPROBE_DIR=$S/dir-strip timeout 200 $S/repo/scripts/claude-version-reprobe.sh`, exit 1, 2026-12-25T19:47:56-08:00.
- Control: `TMPDIR=$S/w-keep/tmp REPROBE_DIR=$S/dir-keep timeout 200 $S/repo/scripts/claude-version-reprobe.sh`, exit 0, 2026-12-25T19:48:08-08:00.

**Evidence:** `runs/claude-version-reprobe/probes.json:225-285`, `runs/claude-version-reprobe/hook.py.txt:1-12`, `scripts/claude-version-reprobe.sh:65`, `scripts/claude-version-reprobe.sh:117-131`, `scripts/claude-version-reprobe.sh:265-269`; captured output `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/strip.out`, `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/keep.out`

---

## Claim 24: "Each session's folder is removed before the next one starts, so disk use stays at about one session's files."

**Submitted by:** performance-reviewer
**Location:** `scripts/claude-version-reprobe.sh:250-259`
**Type:** Behavioral / Performance
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the session loop: the order by reading for all 27 sessions, and the disk use by sampling 7 sessions (canary and `mode-*`) in each of two runs. It does not establish the peak size of the 20 sessions not run, memory or process use, or what stays on disk if a removal fails (`ignore_errors=True` hides that until the end) or after a KILL.

The loop is sequential. It kills the session's processes, then removes its folder, and only then goes on:

```python
# scripts/claude-version-reprobe.sh:255-259
        try:
            got.update({(p["name"], c): v for c, v in session(claude, version, p, n, min(limit, left)).items()})
        finally:
            reap()
        shutil.rmtree("%s/%d" % (T, n), ignore_errors=True)
```

(excerpt ends :259; enclosing main() continues to :279 — read)

If `session()` raises, the per-session `rmtree` is skipped, but no further session starts. The end of the script then removes the whole folder:

```python
# scripts/claude-version-reprobe.sh:296-298
if T:
    reap()
    shutil.rmtree(T, ignore_errors=True)
```

A sampler listed the run's temp folder about every 30 ms or slower during both runs of Claim 23. In every sample it held either nothing or exactly one session folder (`0` to `6`), never two. The peak for one session was 131,072 to 139,264 bytes in 30 to 32 files. The peak for the whole folder was 139,264 bytes, the same as the largest single session. Both temp folders were empty after the runs. (Paraphrased — no quote available because the evidence is several hundred sample lines; they are in the two files below.)

Provenance: the same two commands, cwd, exit codes and times as Claim 23, with `python3 -I sample.py <tmp> <file>` running beside each.

**Evidence:** `scripts/claude-version-reprobe.sh:250-261`, `scripts/claude-version-reprobe.sh:289-298`; captured samples `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/strip.samples`, `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r3/sub/keep.samples`

---

## Claims Requiring Attention

None.

## Goal-Alignment Note
- Success criterion: "a markdown report, first line `Commit: 282ac347`, with one `## Submitted Claims` section whose claims are numbered from 23, in the skill's format."
- Answered: claims 23 and 24, both Verified by running the real script (two runs, the maximum allowed). No process of mine is left.
- Out of scope: everything else in the diff; the already-reported items were not re-checked.
- Escalate: nothing.
