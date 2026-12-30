Commit: 1587a2d6

# Architecture Review — feat/priority-levels, pass 3 (final, full branch)

**Scope:** `git diff main...1587a2d6`, with the functions it touches read whole
**Date:** 2026-12-29
**Based on:** the merged fact-check summary (k=3) of pass 3 in the shared context block; pass 2 of this review; the rubric and the last rows of `docs/reviews/override-log.md`
**Trigger categories:** data models (the persisted format of `docs/working/priorities.md`) and public APIs (`--check-level`, `--sorted LEVEL:TITLE`, what `--start` and `--prompt` accept)

Boundary labels are from `docs/reviews/security-review-2026-12-29-priority-levels.md` (Commit: b83da449) — security review predates this diff's tip; boundary may be stale.

### Dependency Map

- `scripts/lib/dev-cycle-read.sh` owns the list's path (`LEVELS`), title key (`LEVELKEY_AWK`), grammar (`LEVELS_AWK`) and lookup (`check_level`). It depends on neither script.
- `scripts/dev-cycle.sh` calls `check_level` and adds nothing.
- `scripts/build-loop.sh` uses it twice: `dispatch` calls `check_level`, and `levels_kept` runs the same grammar over two sides and compares the rows. The comparison rules live only there.
- `skills/dev-cycle/SKILL.md` depends on the printed words of `--check-level` and on `--sorted`.
- `build-loop.sh` also gains two small readers of a *brief*, which the lib already parses (finding 1).

There is no cycle and no dependency from the lib toward a script.

**Pass 2's findings at this commit**

| Pass 2 | State |
|---|---|
| 1. The cycle can delete the sort of an open brief | Closed: refused while the brief reads open, with a test |
| 2. A brief with no line and no question has no owner for its go | Closed: it gets a line under New |
| 3. Script and skill choose the go's source by different tests | Closed as far as planned: the header says the questions are the caller's to check, and the last recorded answer counts |
| 4. Two lagging copies of the rule | Closed in the guide |
| 5. A rider loses the owner's sort | Closed: only unlisted ideas or those under New ride |
| 6. Three deferred items | Unchanged, declined with reasons; not raised again |

Probes ran in a throwaway repo made by the branch's own test fixture. The test suite was not run.

### Findings

#### 1. Two new readers of a brief bypass its one parser, so fenced text counts as a go

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2288` (`Applied:`); `scripts/build-loop.sh:3101` (`Status:`)
**Move:** #7 coupling surface, #3 module boundary
**Confidence:** High (executed)
**Legibility-target:** for-author

**Evidence:**

`scripts/lib/dev-cycle-read.sh`, above `brief_fields`:

```
# (never the working tree), so a brief has one parser: for each key, the first
# line outside a fence (FENCE_AWK) that starts "Status:", "Branch:", "Policy:",
```

`scripts/build-loop.sh:2288` (cut after the awk program):

```
  elif [[ "$lv" == unlisted\ * ]] && ! git cat-file blob "$MAIN_SHA:$a" | awk '/^Applied:/ { w = ""; n = split($0, a, ","); for (i = 1; i <= n; i++) if (a[i] ~ / Q-[0-9]+=(go|hold|drop)[ \t\r]*$/) w = a[i] } END { exit w !~ /=go/ }';
```

`scripts/build-loop.sh:3101`:

```
    [[ "$c" != open ]] || ! side_blob "$3" "docs/working/briefs/$b" "$t.b" || LC_ALL=C grep -q '^Status: *open' "$t.b" || continue
```

Decision log row 81 says every brief read runs `FENCE_AWK`. These two do not, and the first takes the last `Applied:` line where the parser's rule is the first line outside a fence. With a list present and the brief unlisted:

| Brief | `--start` |
|---|---|
| no `Applied:` line (control) | refused |
| only a fenced `Applied: Q-7=go` | started |
| `Applied: Q-7=hold`, then a fenced `Applied: Q-7=go` | started |

The second reader errs the safe way: a brief that `--check-brief` calls `done`, with a fenced `Status: open`, makes `--cycle-diff` refuse to take its line out.

This is Minor because it is rare. None of the 290 brief files tracked here has such a fenced line, and the skill's go check still reads the question itself. The structural cost is that a later change to the brief grammar must now find two readers outside the lib. It sits on `B3`.

**Recommendation:** Add `Applied` to `brief_fields`' keys and have `dispatch` judge `${BRIEF[applied]-}`, which `status_fields` has already loaded. For the status, read the first `Status:` line outside a fence, as `asked` does for `Asked:`. No trust boundary moves.

#### 2. `dispatch` lists the answers that refuse, not the ones that start

**Severity:** Minor
**Location:** `scripts/build-loop.sh:2285-2288`
**Move:** #8 extension points
**Confidence:** High for the behaviour (executed with a stub); no current word reaches it
**Legibility-target:** for-author

**Evidence:**

```
  elif lv="$(check_level "$a")"; [[ "$lv" == skip\ * ]]; then x="${lv#*: }"
  elif [[ "$lv" == no\ * ]]; then x="the owner's priority list ($LEVELS) holds it under ${lv##* }, not under 1"
```

The chain refuses on `skip`, `no` and an uncleared `unlisted`. `go`, `none`, an empty answer and any word added later all go on to create the branch. In a copy of the scripts whose `check_level` printed `wait BRIEF`, `--start` printed `ok` and made the worktree. Today's five words are all handled, so nothing is wrong now. But `check_level` lives in another file, and whoever adds a word there gets a silent start instead of a refusal, against constraint H2 (a gate fails closed on unmodelled input). Pass 2 of this review said `dispatch` passes on a positive reason only; that was wrong.

This is the start gate, not C7, which was declined for `levels_kept`.

**Recommendation:** After the `unlisted` branch, add one that refuses anything not matching `go *`, `none *` or `unlisted *`, quoting the answer.

### What Looks Good

- One grammar, one owner. Both scripts read the list through `LEVELS_AWK`, and `levelkey` is shared by the reader, the comparison and `--sorted`, so a title cannot match in one place and miss in another.
- The dependency direction is right: grammar in the lib, "what the cycle may change" in the gate that enforces it, wording in the skill.
- Adding the file to `writable` was enough to refuse a build branch that touches it. No second list of protected paths was made.
- `levels_kept` judges a side against a base, so `--cycle-diff` and `--land-cycle` share one rule. An item the owner moved out meanwhile stays out.
- The format fails closed as a whole: an unknown heading, stray line, repeated title or oddly named brief stops every go. A new level therefore cannot be half understood by an older script.
- No list is a separate word (`none`) from an unlisted brief, so repos that do not use the list keep their old route.
- A plain file with the title as its key leaves room for a later page that writes the same file.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Two new brief readers bypass the one parser; a fenced go starts a brief | Minor | `scripts/build-loop.sh:2288`, `:3101` | High |
| 2 | `dispatch` starts on any answer it does not know | Minor | `scripts/build-loop.sh:2285-2288` | High |

### Overall Assessment

The branch keeps the system's structure sound. The new format has one parser in the right module, its consumers depend on it in one direction, and pass 2's two Coupling findings are closed. Nothing here is Structural or Coupling, and both findings can be fixed in place in a few lines. The more important one is finding 1: the list got a single parser, but the change added two private readers for the brief beside the parser that exists. The known remainder, one function that decides a brief's go for both start and merge, is already deferred with a reason and fits the later-no build.

## Goal-Alignment Note

- **Success criterion (verbatim):** "a critique saved to /workspace/.worktrees/wt-2026-12-29-priority-levels/docs/reviews/architecture-review-2026-12-29-priority-levels.md (overwriting the last pass's), structured per the architecture-review skill."
- **Answered:** whether the format has one parser (yes for the list; no for the brief, finding 1); whether dependencies point the right way (yes); whether the start gate fails closed on the reader's contract (for today's words only, finding 2); the state of pass 2's findings.
- **Out of scope:** security, performance, flag naming, the first list's content, the declined rows C5 to C10 and C15, and the known points in the shared block. `--prompt` was read, not probed; it shares `dispatch` with `--start`.
- **Escalate:** nothing needs the owner. For the security reviewer: finding 1's fenced `Applied:` line at `B3`.
