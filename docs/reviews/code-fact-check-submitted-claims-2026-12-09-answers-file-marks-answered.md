Commit: 584e9156

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered
**Scope:** Submitted claim from security-reviewer only (Stage 2.5, k=1); `scripts/build-loop.sh` and `scripts/lib/dev-cycle-read.sh` at f359c453 (byte-identical at HEAD 584e9156: `git diff --stat f359c453 HEAD` touches only docs)
**Checked:** 2026-12-09
**Total claims checked:** 2 (one submitted claim, split into 8a and 8b)
**Summary:** 1 verified, 0 mostly accurate, 0 stale, 1 incorrect, 0 unverifiable

---

## Submitted Claims

## Claim 8a: "At f359c453, `--land-cycle` compares `--main` with the resolved default-branch commit and refuses on mismatch before any rule runs, so a check that reads `MAIN_SHA` reads the commit the land moves main from"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:3044-3076`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `--main` vs `MAIN_SHA` equality check, where it sits relative to `mig_rules`/`cycle_rules`/`chore_record`, and that every land-cycle read of `MAIN_SHA` (including `check_answer`, which reads `$MAIN_SHA:docs/working/...`) sees that one startup value; does not establish that main still holds that commit when the move happens (see 8b), and does not cover the startup state gates (`state_gate`, `default_gate`, `gate_repo`), which run before the compare but are not cycle rules.

`MAIN_SHA` is resolved once at startup, before the mode dispatch:

```bash
# scripts/build-loop.sh:1135-1136
if [[ -n "$GATED" ]]; then state_gate || exit 2; fi
resolve_main || true
```

`resolve_main` sets it to the peeled commit of `refs/heads/<main>` (`scripts/lib/dev-cycle-read.sh:583-587`: `sha="$(git show-ref --verify --hash "refs/heads/$c" ...)"` then `sha="$(git rev-parse --verify --quiet "$sha^{commit}" ...)"` then `MAIN_SHA="$sha"`). In `land_cycle`, the compare is the second statement, after only the branch-name check, and refuses on mismatch:

```bash
# scripts/build-loop.sh:3049
[[ "$LAND_MAIN" == "$MAIN_SHA" ]] || { echo "refuse HEAD: the default branch is at $MAIN_SHA, not --main's $LAND_MAIN; ..."; return 1; }
```

Every rule comes later: `merge_result` (3055), the `diff-tree ... "$MAIN_SHA" "$r"` listing (3064), `cycle_rules "$MAIN_SHA" merge` (3069, which calls `mig_rules` first at 2867), `chore_record` (3070), then `land cycle` (3074) (excerpt ends :3049; enclosing `land_cycle()` continues to :3076 — read). Nothing in `land_cycle` reassigns `MAIN_SHA` (paraphrased — no quote available because the claim covers absence of code: the only assignments of `MAIN_SHA=` are in `resolve_main` and `scripts/lib/board-answer.sh:281`, which is not on the build-loop path). At f359c453 no land-cycle rule calls `check_answer` (its only call in `build-loop.sh` is in `approval`, `scripts/build-loop.sh:1972`, which `--merge` uses); the claim is about a check that would, and `check_answer` reads `git cat-file blob "$MAIN_SHA:$f"` (`scripts/lib/dev-cycle-read.sh:1418`), so it would read the compared commit.

Executed: in a scratch repo where main was one commit ahead of the `--main` value, `--land-cycle` printed the refuse line above and exited 2 before any rule output.

- Command: `timeout 60 bash /workspace/.worktrees/wt-2026-12-09-answers-file-marks-answered/scripts/build-loop.sh --land-cycle --main bbd1219dd7cc08c97e299898019e72bb932abba4`
- Cwd: a scratch repo under the session scratchpad (`.../scratchpad/c8/r`), HEAD on `chore/dev-cycle-2026-12-09`, main at `f88f2118...`
- Exit code: 2
- Timestamp: 2026-12-10T02:18:19Z (UTC)

**Evidence:** `scripts/build-loop.sh:1135-1136`, `scripts/build-loop.sh:3044-3076`, `scripts/build-loop.sh:2864-2867`, `scripts/lib/dev-cycle-read.sh:575-597`, `scripts/lib/dev-cycle-read.sh:1405-1418`, /tmp/claude-1000/s/505321427797/scratchpad/2026-12-09-answers-file-marks-answered/final/claim8-land-cycle-main-mismatch.txt (session scratch, not committed)

---

## Claim 8b: "(the later compare-and-swap uses that same commit as its expected old value)"

**Submitted by:** security-reviewer
**Location:** `scripts/build-loop.sh:2131-2156`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** static
**Scope:** Covers both move paths in `land` (called as `land cycle`); does not establish whether a concurrent ref move between the checks and the fast-forward is reachable in practice, and I did not run a race.

`land` moves main in one of two ways. Only one of them is a compare-and-swap. When no worktree has the default branch checked out (`w` empty), it is a CAS with `MAIN_SHA` as the expected old value, as claimed:

```bash
# scripts/build-loop.sh:2145-2147
if [[ -z "$w" ]]; then
  git update-ref --no-deref -m "$msg" "refs/heads/$MAIN" "$NEW" "$MAIN_SHA" 2>/dev/null \
    || { MERGE_WHY="the default branch moved after the check, or could not be updated; it was left as it is"; return 1; }
```

When a worktree has main checked out, which is the case for `/workspace` itself (main worktree on `main`), there is no compare-and-swap. The move is a fast-forward from whatever main holds at that moment, followed by a check of the result:

```bash
# scripts/build-loop.sh:2148-2155
else
  ...
  GIT_REFLOG_ACTION="$msg" git -C "$w" -c gc.auto=0 -c maintenance.auto=false -c "branch.$MAIN.mergeOptions=" merge --ff-only -q "$NEW" > "$GATE_TMP/ff" 2>&1 \
    || { MERGE_WHY="the fast-forward in $in failed"; return 1; }
  [[ "$(git rev-parse --verify -q "refs/heads/$MAIN")" == "$NEW" ]] || { MERGE_WHY="the default branch is not at the merge after the fast-forward in $in"; return 1; }
fi
```

(excerpt ends :2155; enclosing `land()` ends at :2156 — read). On that path `MAIN_SHA` is compared earlier, not atomically with the move: `"$(git -C "$w" rev-parse --verify -q 'HEAD^{commit}')" == "$MAIN_SHA"` (`scripts/build-loop.sh:2111`). Then come `commit-tree -p "$MAIN_SHA"` (2133) and a re-run of `state_gate && default_gate` (2136). The `default_gate` comment says that re-run deliberately does not compare `MAIN_SHA`: "The ref itself, not MAIN_SHA: land's re-run must leave a moved branch to its own refusal (the compare-and-swap, or the fast-forward in W)" (`scripts/build-loop.sh:1107-1109`). So if main moves forward after the check, the fast-forward refuses, because NEW's first parent is `MAIN_SHA`. But if main is moved to any ancestor of NEW (for example reset back to an ancestor of `MAIN_SHA`), the fast-forward succeeds, and main moves from a commit other than `MAIN_SHA` (paraphrased — no quote available because this follows from `git merge --ff-only` semantics combined with the lines quoted above, not from one snippet). On this path, 8a's conclusion ("the commit the land moves main from") holds only up to that check-to-move window.

**Evidence:** `scripts/build-loop.sh:1104-1110`, `scripts/build-loop.sh:2001-2010`, `scripts/build-loop.sh:2108-2112`, `scripts/build-loop.sh:2131-2156`

---

## Claims Requiring Attention

### Incorrect
- **Claim 8b** (`scripts/build-loop.sh:2145-2155`): the land uses a compare-and-swap with `MAIN_SHA` as the expected old value only when no worktree has main checked out. With main checked out in a worktree (the `/workspace` layout), it uses `merge --ff-only NEW` after an earlier, non-atomic `HEAD == MAIN_SHA` check. That refuses a main that moved forward, but not one moved to an ancestor of NEW. The endorsement should name both paths.
