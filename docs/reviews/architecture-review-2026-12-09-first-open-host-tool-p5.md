Commit: 1fd5b8e8

# Architecture Review — feat/first-open-host-tool (final confirming pass, full branch)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 1fd5b8e8 (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `docs/failure-patterns.md`, two research docs); the pass-4 fix `26c37e92..1fd5b8e8` read closely
**Date:** 2026-12-09
**Based on:** the Stage 1 fact-check results in the brief (three replicates merged, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p5-r{1,2,3}.md`); `docs/reviews/architecture-review-2026-12-09-first-open-host-tool-p{1,2,4}.md`; override-log rows dated 2026-12-07 and 2026-12-09

Scope check: in scope under **module structure** (a new module, internal-only and inert on main) and **cross-cutting concerns** (the locale the scan runs under, which pass 4 set for the whole of `fo_scan`).

Trust-boundary cross-reference: `B1` comes from `docs/reviews/security-review-2026-12-09-first-open-host-tool-p4.md` (Commit: `bee9faa8`). That security review predates this diff, so the boundary may be stale. `B1` = "[foreign checkout: file names and link types] → [fo_scan find predicates + case arms + spelling guards] → [FO_NCONF / FO_BAD: settings on or off]". Finding 1 sits on `B1`'s transition point, the find predicates. Its recommendation does not move that crossing. It only fixes the locale the predicates run under.

Probes: all under `timeout`, in `f3arch/probe{1,2,3}/` of the review scratchpad, on copies of the tool. No tracked file was changed.

## Dependency Map

- `cc-first-open.sh` is still a leaf on main. Nothing outside its own test sources it (`grep -rn cc-first-open` over `*.sh` and `*.bats`). It depends on `scan_vis` (cc-exit-scan.sh) and `projects_dir` (cc-isolated.sh). The tests source both, in the order the second unit's wiring will use.
- Inside the module the decision still runs through three layers:
  1. The walk predicate (`:229-235`) chooses which paths are seen.
  2. The case dispatch (`:256-284`) classifies each path.
  3. The record and allowlist layer (`fo_rec`, then `fo_jq` → `fo_cmd` → `fo_prog` → `fo_target`) decides whether the path can be acknowledged.
- Pass 4 changed only layer 2's reconciling arm (`:267`), one reason test in layer 3 (`:113`), the header (`:14-19`) and the scan's locale (`:226`).
- The locale is now a cross-cutting input to layers 1 and 2. In layer 2, bash's `${p,,}` and glob ranges read `fo_scan`'s `local LC_ALL=C`. In layer 1, the `find` child reads whatever locale the process environment exports. The sibling module `cc-exit-scan.sh` handles the same concern with a two-part convention: `local LC_ALL=C` for bash builtins (`:407`, `:450`) and an `LC_ALL=C` prefix on each external command (`:185`, `:237`, `:340`, `:1070`).

## Findings

#### 1. The locale pin reaches the walk only when the caller already exports LC_ALL, so layer 1's case fold still depends on the launcher's environment

**Severity:** Coupling
**Location:** `devcontainer-config/cc-first-open.sh:226` (the `local LC_ALL=C`), `:229-235` and `:238` (the two `timeout ... find` walks)
**Move:** 1 (a dependency on the caller's environment), 7 (the coupling surface of a cross-cutting setting)
**Confidence:** High on the mechanism (probe 1, executed). Low on the impact: whether `find -ipath`/`-iname` miss `.CLAUDE`/`.claude` under a dotless-i locale could not be run here, because there is no `tr_TR` locale and `find` here is bfs.

Pass 4 put `local LC_ALL=C` in `fo_scan` so that "byte ranges and `${p,,}` must not depend on the host's locale". In bash a `local` is not exported unless the shadowed global already was. Probe 1 on bash 5.2.15 shows this:
- With `LC_ALL` unset by the caller, a child of the function sees `LC_ALL` unset.
- With `LC_ALL` exported by the caller, the child sees `C`.
- With `local -x LC_ALL=C`, the child sees `C` in both cases, and the caller's value is restored on return.

The common host setup is `LANG=xx_XX.UTF-8` with `LC_ALL` unset. On such a host the walk's `-ipath`/`-iname` folding and its `[! -~]` range follow the host locale, while the arms that classify what the walk returns run under `C`. So the two layers whose agreement every red in this loop depended on (R1, R2, R3, A14) now take their fold rules from two different sources. The second of those sources belongs to the second unit's launcher (cc-isolated.sh's environment), not to this module. This is the same seam the pass-4 architecture review's finding 3 described. Pass 4 added a fourth way for the two layers to diverge, and no test runs under a locale where they would. The Stage 1 fact-check found the comment, rubric C19, the 12-09 doc and commit 1fd5b8e8's Notes overstating the pin. The structural point is that the fix half-follows the sibling module's convention: it copies the builtin half (`local`) and leaves out the per-command half that cc-exit-scan.sh applies to every external command whose behaviour depends on the locale.

**Recommendation:** Prefix both walks with `LC_ALL=C` (`LC_ALL=C timeout "$FO_TIMEOUT" find ...` at `:229` and `:238`), which matches cc-exit-scan.sh's convention. Line cost is **+0 tool lines** (`:229` and `:238` each grow by 9 characters) and +0 bats lines, so the tool stays at 397 and the unit at 800. Probe 3 ran 25/25 with `LANG=C.UTF-8` and `LC_ALL` unset. An alternative, also +0 lines, is `local list err rc p d deep; local -x LC_ALL=C` at `:226`. It pins every child of the scan, including `find`, `jq`, `grep` and `awk`, with one mechanism and makes the commit Notes claim true. Probe 2 ran 25/25 the same way. The prefix is the better fit with the codebase. Exporting is the better fit if the comment is meant to mean "the whole scan". Either way, correct the comment at `:226` to say which commands it covers.

#### 2. The header's settings-on list is one more hand-kept copy of the counted names, and the arm precedence already makes it diverge

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:14-19` (header), `:264-265` and `:273` (arm order: the generic `*/.claude/*` arm comes before the instruction-name arm)
**Move:** 7
**Confidence:** High (Stage 1 fact-check, "mostly accurate" row)

Pass 4 restored the enumerated list (A13), as the pass-4 architecture review suggested. Stage 1 still finds two divergences from what the dispatch does:
- `.claude/AGENTS.md` and `.claude/CLAUDE.local.md` are counted and digested by the generic arm, but the header lists instruction files as "listed, not gated", and they are never shown as instructions.
- The header says "no ... non-ASCII name under .claude", but `.claude/rules/café.md` leaves at the rules arm and is not counted.

Both come from the dispatch's arm order, the same precedence root as C15 (2026-12-09, Won't-Fix: advisory names inside a worktree under `.claude/` are counted). Both fail closed or are harmless. They are not a new fix round. They add evidence for the seam-property test that §9 of `docs/working/research-2026-12-04-first-open-check-build.md` already carries as a revisit trigger ("one table-driven test could pin" the case rules' copies).

**Recommendation:** No code change in this unit. When the second unit builds the table-driven test, include instruction names directly under `.claude/` and non-ASCII names under `.claude/rules/` as rows, so that the header, the walk and the arms are checked against one table. Optionally, now: correct the header wording at +0 lines (for example "instruction files outside `.claude/` (unless linked)").

#### 3. The anchoring-reason test now carries a third positional model of an interpreter's argv

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:111-114` (`fo_cmd`'s reason selection), compared with `:76-79` (`fo_prog`'s allowlist)
**Move:** 2, 7
**Confidence:** Medium

A16's fix adds `"${out[2]:-}" != @R/*` and `!= /workspace/*` to the test that picks which refusal text to print. So `fo_cmd` now encodes "the script is the interpreter's first or second argument" on its own, while `fo_prog` encodes "the script is the interpreter's first argument and holds a slash". These are two models of one argv shape, and they are already allowed to differ: the reason logic looks one word further than the allowlist does. The only effect is which reason text appears, and the command is refused either way. So this is knowledge duplicated within the module, not a defect. It is the same family as C18 and C20 (2026-12-09, Won't-Fix: refusal rows laid out several ways, packed lines), and it is recorded here only because pass 4 added the third position.

**Recommendation:** None in this unit. When the second unit frees lines, have `fo_prog` return which test failed (not a slash, outside the checkout, interpreter without a script) and derive the reason text from that, instead of re-parsing `out[]` in `fo_cmd`.

## What Looks Good

- **The A14 fix stays inside the one reconciling arm.** Pass 4 lowercases the path once (`/${p,,}`) and adds the `.mcp.j*([!/])on` basename test on the same line, without a new arm. This is the line-neutral shape the pass-4 architecture review recommended. An exact nested `.mcp.json` still leaves at the first arm, and a worktree's `docs/café.md` is still counted but not refused. Two new fixtures (`.claude/w/.Claude/ſettings.json`, `.claude/w/.mcp.jſon`) pin it.
- **The leaf boundary is intact.** Nothing on main sources the tool. The tests reach it in wiring order. §9 lists exactly what the second unit wires, including the three items deferred with one root (A9, A15, C15).
- **The default-deny fall-through still bounds the seam.** Every walk name the dispatch does not know is refused at `:283`. Pass 4 also gave that row the same refusal text as the generic arm (C17), so one screen no longer describes one rule two ways.
- **The data contract is stable.** `cc-first-open-v1` digests still change whenever the walk set changes, and a mismatch fails closed. Nothing has been acknowledged yet, so no version bump is needed.

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | `local LC_ALL=C` is not exported unless the caller exports `LC_ALL`, so the `find` walks fold case under the host locale while the arms fold under `C`. Fix: an `LC_ALL=C` prefix on both walks (cc-exit-scan.sh's convention), or `local -x`. +0 tool and +0 bats lines; both variants 25/25 | Coupling | `cc-first-open.sh:226`, `:229`, `:238` | High (mechanism) / Low (impact) |
| 2 | The header's list is one more copy of the counted names, and arm precedence makes it diverge (`.claude/AGENTS.md` counted, `.claude/rules/café.md` not). Add rows to §9's table-driven test | Informational | `cc-first-open.sh:14-19`, `:264-265`, `:273` | High |
| 3 | A16's reason test adds a third positional argv model beside `fo_prog`'s | Informational | `cc-first-open.sh:111-114`, `:76-79` | Medium |

## Overall Assessment

The module's structure holds. It is an inert leaf with a clean split boundary, and the pass-4 fix closes the A14 regression in the right place without growing either file. The one remaining structural concern is the cross-cutting locale. Pass 4 meant to take the host locale out of the walk-versus-dispatch seam, but the `local` it used reaches only bash builtins. `find`'s case folding therefore still depends on the launcher's environment, which belongs to the second unit. The fix is line-neutral (a prefix on both walks, following cc-exit-scan.sh's own convention) and passes the suite. It is the single item worth doing before merge. Findings 2 and 3 are evidence for revisit triggers already on §9's list, not fix rounds. Nothing calls for restructuring in this unit.

**Routed to code-fact-check:** (a) `local -x LC_ALL=C` inside a function exports `C` to children and restores the caller's value on return (probe 1 shows "after: unset" and "after: C.UTF-8"). (b) Commit 1fd5b8e8's Notes say the local "also applies to the jq and grep it runs". That holds only when the caller exports `LC_ALL`, which is the same defect Stage 1 already recorded.
