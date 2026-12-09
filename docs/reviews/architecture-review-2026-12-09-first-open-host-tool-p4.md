Commit: bee9faa8

# Architecture Review — feat/first-open-host-tool (final confirming pass, full branch)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at bee9faa8 (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `docs/failure-patterns.md`, two research docs); the pass-3 diff `ce4da075..bee9faa8` read closely
**Date:** 2026-12-09
**Based on:** the Stage 1 fact-check results in the brief (three replicates merged, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p4-r{1,2,3}.md`); `docs/reviews/architecture-review-2026-12-09-first-open-host-tool-p{1,2}.md`; override-log rows 2026-12-07 and 2026-12-09

Scope check: in scope under **module structure** (a new internal-only module, inert on main) and **data model** (the `cc-first-open-v1` digest record set that a future `.first-open` record binds to).

Trust-boundary cross-reference: `B1` from `docs/reviews/security-review-2026-12-09-first-open-host-tool-p2.md` (Commit: `d5079cdb`) — security review predates this diff; boundary may be stale. `B1` = "[foreign checkout: file names, case and Unicode spelling] → [fo_scan's find walk + case arms] → [FO_NCONF / FO_BAD / FO_REC: the on/off decision]". Findings 1 to 3 sit on `B1`'s transition point; none of the recommendations moves that crossing. They change only how the case arms classify a path inside it.

Probes (strings and fixture directories only, under `timeout`, in `f2arch/probe{1..4}/` of the review scratchpad): all run under `LC_ALL=C` and `C.UTF-8` with the same results.

## Dependency Map

- `cc-first-open.sh` is still a leaf. Nothing on main sources it. It depends upward on `scan_vis` (cc-exit-scan.sh) and `projects_dir` (cc-isolated.sh). The tests source both in the order the wiring will use. Pass 3 did not change this.
- Inside the module the decision runs through three layers. First, the **walk predicate** (`cc-first-open.sh:256-262`) chooses which paths are seen. Second, the **case dispatch** (`:283-311`) classifies each path. Third, the **record/allowlist layer** (`fo_rec`, then `fo_jq` → `fo_cmd` → `fo_prog` → `fo_target`) decides whether it can be acknowledged.
- Across passes 1 to 3 the "which names count as configuration" knowledge has spread into five places in the code and docs. They match in different ways:
  1. The walk uses `find` globs. Some are `-ipath`, which folds ASCII case only. One is `.mcp.j*on`, a wildcard for one Unicode spelling. One is `*/.claude/*[! -~]*`, which takes non-ASCII anywhere below `.claude/`.
  2. The exact-case arms at `:284` and `:291-292` use bash `case`.
  3. The generic arm's two tests at `:294`: a non-ASCII glob for the segment right after a `.claude/`, and a `${p,,}` regex that folds case through the locale.
  4. The header at `:42-44`.
  5. The on-message at `:379`.
- The generic arm (`:292-299`) and the fall-through `*)` (`:310`) reconcile the walk with the dispatch. Each pass so far has had to adjust that reconciliation.

## Findings

#### 1. Pass 3's narrowing reopened R2 for `.mcp.jſon` below a `.claude/` subtree: the walk's fold and the generic arm's two folds disagree again

**Severity:** Coupling (the instance is a fail-open; security-reviewer owns its rubric weight, and R2 itself was a red)
**Location:** `devcontainer-config/cc-first-open.sh:260` (walk: `-iname '.mcp.j*on'`), `:284` (exact `*/.mcp.json` arm), `:292-295` (generic arm and its refusal test); `test/cc-first-open.bats:927-929`
**Move:** 7 (coupling between the walk's list and the dispatch's list), 8 (a reconciling arm that defaults open)
**Confidence:** High (fixture probe at bee9faa8 and at ce4da075, see below)

The walk takes any `.mcp.j*on` at any depth. A path that is not exactly `.mcp.json` misses the `:284` arm. If the path has no `.claude/` segment, it lands in the default-deny fall-through and is refused. That is the top-level R2 case, and it is tested. If it sits anywhere below a `.claude/` (for example `.claude/worktrees/w/.mcp.jſon`), it lands in the generic arm, and neither of that arm's refusal tests catches it:
- The non-ASCII test now looks only at the segment right after a `.claude/`, which here is `worktrees` or `w`.
- The `${p,,}` regex lowercases U+017F to itself, so `.mcp.jſon` never becomes `/.mcp.json`.

So the path is counted and digested but not modelled. It is not in `FO_SETTINGS`, so the screen does not print it, its servers do not go through `fo_jq`, and it can be acknowledged. Probe 2 at bee9faa8 used a file holding `{"mcpServers":{"x":{"command":"uvx","args":["evil"]}}}`:
- `.claude/w/.mcp.jſon`, `.claude/w/.MCP.jſon` and `.claude/worktrees/w/.mcp.jſon` were all acknowledgeable (`NCONF=1 BAD=0`).
- `.claude/w/.MCP.json` (an ASCII variant) and `sub/.mcp.jſon` were refused.

Probe 3 ran the same paths against ce4da075, the pass-2 fix commit. Both were refused there, so bee9faa8's narrowing of the non-ASCII test (from any path to the segment after `.claude/`) caused the regression. The tool's own model treats a nested exact `.claude/w/.mcp.json` as configuration and runs it through `fo_jq`, and an ASCII variant at the same place is refused. So under the tool's own premise (R2: a filesystem that folds U+017F), this spelling should be refused too. The bats case at `:927` creates `$WS/.mcp.jſon` only at the top level, so no test covers it.

Structurally, this is the fourth defect from the same seam: R1, R2, R3, and now this. The walk folds in one way, and the dispatch reconciles in two other ways inside a default-allow arm. The C10 Won't-Fix (2026-12-07, "two lists mirror each other") no longer describes the seam. There are now three fold mechanisms, and narrowing one of them silently re-opened a case that another walk clause still admits.

**Recommendation:** In the generic arm, refuse any `.mcp.j*on` basename. The exact `.mcp.json` already left at `:284`, so anything that reaches the generic arm under that name is a variant by construction. At `:294`, change `if [[ "/$p" == */.claude/*([!/])[!\ -~]* ]] ||` to `if [[ "/$p" == */.claude/*([!/])[!\ -~]* || "/${p,,}" == */.mcp.j*([!/])on ]] ||`. Probe 4 confirmed the effect. All three variants above are refused. A nested exact `.mcp.json`, a worktree's `docs/café.md`, a skill file, and a `.mcp.jdir/python` path keep their current handling. All 25 bats cases still pass. **Line cost: +0 tool lines** (line 294 lengthens; the tool stays at 397) and **+0 bats lines**: add `"$WS/.claude/w/.mcp.jſon"` to the `tee` list at `:927` and `'w/.mcp.j.*on'` to the `for f in` list at `:929`. The unit stays at 800.

#### 2. Every non-ASCII file anywhere in a worktree under `.claude/` is now a configuration record, the third instance of one unmodelled concept

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:260` (`-ipath '*/.claude/*[! -~]*'`), `:292-293` (the generic arm counts and digests before it classifies)
**Move:** 2 (one arm doing two jobs), 8
**Confidence:** High for the behaviour (probe 1). Medium for the impact, which depends on how often worktrees under `.claude/worktrees/` hold non-ASCII names.

R2's walk clause takes any path with a non-ASCII byte anywhere below any `.claude/`. Pass 3 deliberately kept such files "walked and counted, not refused" (research-2026-12-09, Pass 3). In probe 1, a checkout with one skill plus a Claude Code worktree holding `.claude/worktrees/w/docs/日本/f{1,2,3}.md` gave `NCONF=4`, and all three worktree files were in `FO_REC`. Appending a byte to `f1.md` changed the digest. Appending a byte to an ASCII-named sibling did not. Three consequences follow:
- Ordinary work in that worktree withdraws the owner's acknowledgement of the outer repo.
- A checkout whose only `.claude/` content is such a worktree flips from "on (no configuration)" to off-until-acknowledged.
- A worktree with a large non-ASCII subtree counts toward `FO_MAX_FILES` and can turn settings permanently off.

All three fail closed. The structural point is that this is the third finding with one root, after A9 (2026-12-09, deferred: `node_modules` links under a `.claude` worktree) and C15 (2026-12-09, Won't-Fix: advisory names inside such a worktree). The module has no concept of "a nested checkout under `.claude/`". The generic arm treats everything below any `.claude/` as configuration. Each new walk clause therefore widens what a worktree's ordinary files can do to the digest. This is new evidence relative to C15: it is a new clause added by the R2 fix, not the pre-existing advisory-name arm precedence.

**Recommendation:** No change in this unit: the file has no line room and the behaviour fails closed. Add this instance to A9's and C15's revisit trigger (the second unit's wiring), and fix the three together with one concept. Make a path below `*/.claude/worktrees/*/` that contains no further `.claude/` segment and is not a link route as a plain-checkout file (advisory arms, not counted). Estimated cost is +2 to +3 tool lines once the wiring frees the header's "NOT YET WIRED" lines. Whether a loader reads anything there is the security question A9 already asks, so that review owns the decision.

#### 3. The counted-name list now lives in five places with three fold mechanisms; the header drift is the latest symptom

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:42-44` (header), `:256-262` (walk), `:284`, `:291-292` (exact arms), `:294` (generic-arm refusal), `:379` (on-message); research-2026-12-04 §2 "What the digest covers"
**Move:** 7
**Confidence:** High

The Stage 1 fact-check already has the header error ("a file under .claude but its rules and CLAUDE.md"), and the author is restoring the enumerated list, so this is not a second report of it. The architectural observation is the pattern behind it. Across this unit's three passes, every defect on `B1` came from one copy of the list or fold disagreeing with another:
- R1: walk vs arms on case.
- R2: walk vs filesystem on Unicode.
- R3: arms vs the generic arm.
- The header after pass 3.
- Finding 1 above: the walk's `.mcp.j*on` vs the generic arm's narrowed test.

No test asserts that the copies agree. The bats pins individual spellings, so each new spelling needs a new pin.

**Recommendation:** Nothing in this unit beyond finding 1 and the header restore. Both are line-neutral. When the second unit frees header lines, consider one small invariant test instead of more spelling pins. It would take each walk clause's generator spelling (exact, ASCII-case variant, U+017F variant), place it at top level and below a nested `.claude/worktrees/w/`, and assert "exact → modelled, variant → refused". That costs about +10 bats lines and turns the per-spelling pins into a property of the seam. Record it as a revisit trigger next to C10 rather than a fix round.

## What Looks Good

- **Pass 3's narrowing has the right intent and stays in one place.** Moving the non-ASCII refusal to the segment after `.claude/` keeps worktree files (`docs/café.md`) acknowledgeable, and it does so inside the single reconciling arm rather than adding a new one. Finding 1 asks only that the `.mcp.j*on` clause, which is not anchored at `.claude/`, get its own test in that same line.
- **The fall-through is default-deny.** Every walk name the dispatch does not know is refused (probe 2: `sub/.mcp.jſon`, top-level `.mcp.jſon`), so the regression in finding 1 is confined to paths below a `.claude/`.
- **The leaf boundary is intact.** The module has no inbound edges on main. The tests reach it the way the wiring will. §9 lists exactly what the second unit wires. Splitting inert-tool from wiring kept this unit's structural surface to one file.
- **The digest's data contract needs no version bump.** Every change to the walk set alters the digest, and a mismatch fails closed (settings off and re-acknowledge). Since nothing has been acknowledged yet, `cc-first-open-v1` is still correct.
- **The bounds are reused, not multiplied.** `fo_due` and `FO_MAX_READ` from e1db5b7c, carried through all three passes, added no new concepts beyond one size knob.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Pass 3 reopened R2 below `.claude/`: `.claude/**/.mcp.jſon` (and `.MCP.jſon`) is counted, unmodelled and acknowledgeable; it was refused at ce4da075. Fix: add `"/${p,,}" == */.mcp.j*([!/])on` to the `:294` test (+0 tool, +0 bats lines; 25/25 pass) | Coupling | `cc-first-open.sh:260`, `:284`, `:292-295`; `test/cc-first-open.bats:927-929` | High |
| 2 | Every non-ASCII file in a worktree under `.claude/` is counted and digested, so worktree churn withdraws acknowledgement; same root as A9 and C15 (no "nested checkout" concept) | Minor | `cc-first-open.sh:260`, `:292-293` | High / Medium |
| 3 | The counted-name list lives in five places with three fold mechanisms; every `B1` defect so far came from a disagreement between copies; consider a seam-property test in the second unit | Informational | `cc-first-open.sh:42-44`, `:256-262`, `:284-294`, `:379` | High |

## Overall Assessment

The module's structure holds. It is a leaf, it is inert on main, and its split boundary is clean. Pass 3's changes sit in the right arm. The one structural concern is the same seam every pass has hit: the walk's list and the dispatch's lists use different folds and are reconciled by a default-allow arm. Pass 3's narrowing of one fold re-opened a case R2 had closed. A `.mcp.jſon` below any `.claude/` directory is acknowledgeable at bee9faa8 and was not at ce4da075. The fix is line-neutral in both the tool and the tests and passes the suite, so it fits the 397/400 and 800/800 limits. That is the single most important item. Finding 2 adds a third instance to the deferred "worktree under `.claude/`" class and belongs with A9 and C15's revisit trigger. Finding 3 suggests replacing per-spelling pins with one seam test when the second unit frees room. Nothing calls for restructuring in this unit.
