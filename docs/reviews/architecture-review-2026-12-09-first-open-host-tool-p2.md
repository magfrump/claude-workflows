Commit: d5079cdb

# Architecture Review — feat/first-open-host-tool (final confirming pass)

**Scope:** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` (`devcontainer-config/cc-first-open.sh`, `test/cc-first-open.bats`, `docs/failure-patterns.md`, two research docs), read with the pass-1 architecture and security reviews for context
**Date:** 2026-12-09
**Based on:** the Stage 1 fact-check results in the brief (three replicates merged, `docs/reviews/code-fact-check-report-2026-12-09-first-open-host-tool-p2-r{1,2,3}.md`); `docs/reviews/architecture-review-2026-12-09-first-open-host-tool-p1.md`; override-log rows 2026-12-07 (C10, C12) and 2026-12-09 (A5, C3-C11)

Scope check: this is in scope under **module structure**. The diff adds a new internal-only module, inert on main. It is also in scope under **data model**, because the digest record set (`FO_REC`, versioned `cc-first-open-v1`) is the contract the future `.first-open` record binds to.

Trust-boundary cross-reference: `B1` comes from `docs/reviews/security-review-2026-12-09-first-open-host-tool-p1.md` (Commit: `90b2e60d`). That security review predates this diff, so the boundary may be stale. It reads "[foreign checkout tree] → [fo_scan: find walk, size cap, deadline, case arms] → [FO_NCONF / FO_REC / FO_BAD: the on/off decision]". Findings 1 and 2 sit on `B1`'s transition point. Neither recommendation moves that crossing. Both change only how the case arms classify a path inside it.

## Dependency Map

- `cc-first-open.sh` is a leaf. Nothing depends on it on main. It depends upward on `scan_vis` and `projects_dir`, as settled in pass 1 and C12, and nothing here changes that.
- Inside the module, the decision runs through three parts in sequence. First, the **walk predicate** (`cc-first-open.sh:229-235`, a `find` expression) chooses which paths are seen. Second, the **case dispatch** (`:256-283`) classifies each path into an arm. Third, the **record/allowlist layer** decides acknowledgeability: `fo_rec`, `fo_jq` → `fo_cmd` → `fo_prog` → `fo_target`. The walk and the dispatch are two lists that must agree (C10). The R1 fix made them disagree on purpose: the walk matches case-insensitively (`-ipath`/`-iname`), while the dispatch matches exact case. The fix relies on two arms to absorb the difference, the fall-through `*)` (`:282`) and one regex in the generic arm (`:267`).
- `fo_prog` is the single allowlist shared by shell-string commands (`fo_cmd`) and `.mcp.json` argv. A1's slash rule therefore applies to both. That is why `node server.js` in `.mcp.json`, which 90b2e60d acknowledged, is now refused. The 12-04 research doc (`:115` in the diff, §7 decision 3) still says relative MCP paths "stay acknowledgeable". The fact-check flagged this. Structurally it is the expected consequence of one shared allowlist, and the doc is what needs the fix.

## Findings

#### 1. The generic `*/.claude/*` arm is default-allow, so every walk/dispatch case mismatch beneath an exact `.claude/` is acknowledgeable; the author's planned fix shape over-refuses

**Severity:** Coupling
**Location:** `devcontainer-config/cc-first-open.sh:229-235` (walk), `:265-271` (generic arm), `:267` (the one case-folded check)
**Move:** 7 (coupling between two lists), 8 (an extension point that defaults open)
**Confidence:** High (string probe of the dispatch below, plus a full read of `fo_scan`)

The walk admits any case variant. The dispatch has two places to catch one. The fall-through `*)` is default-deny, but it is reached only when no exact `.claude/` appears in the path. The generic arm catches every path that does contain an exact `.claude/`, and it is default-allow: it counts and digests the path, and it refuses only a settings-name variant (`:267`). The fact-check replicates found `.claude/Workflows|Skills|Agents/...`. I ran a dispatch probe (`archF/dispatch-probe.txt`, strings only, at d5079cdb) and it shows two more variants reaching the same arm as "COUNTED, acknowledgeable":
- `.claude/worktrees/w/.MCP.json`: a case variant of `.mcp.json` below any `.claude/` directory. The `-iname .mcp.json` walk admits it, and the dispatch sends it to the generic arm, not the fall-through.
- `.claude/worktrees/w/.Claude/Skills/s/SKILL.md`: a variant `.claude` nested under an exact one.

The author's stated fix is "refuse a path below `.claude/` whose first directory is not exactly skills/agents/commands/workflows". It catches all five variants, but it also refuses every legitimate path that reaches this arm today. Two kinds of path reach it. The first is links anywhere under `.claude/`: `.claude/hooks/x.sh` as a link, or `node_modules/.bin` links inside a Claude Code worktree at `.claude/worktrees/<name>/`. The research doc §2 says "every symlink under a `.claude/`" is digested and acknowledgeable. The second is advisory names inside nested worktrees, covered in finding 2. The owner's own `/workspace` checkout has 9 such files today, `AGENTS.md`, `.gitattributes` and `global-instructions/CLAUDE.md` under `.claude/wt-q096b/`, `.claude/wt-egress-dnsmasq-ipset/` and `.claude/worktrees/q125-cc-isolated-sandbox/`. The research doc's smoke run called that checkout "acknowledgeable". The fix as worded would make it unacknowledgeable. The "first directory" is also ambiguous when `.claude` appears twice in a path.

The C10 Won't-Fix (2026-12-07, "find predicates and case arms are two lists") said the lists merely mirror each other. R1 and the incompleteness of its fix are two shipped defects from exactly that disagreement. That is new evidence. It does not justify generating the lists. It does justify making the reconciling arm default-deny for case variants.

**Recommendation:** Extend the existing case-folded check at `:267` in place: `[[ "/${p,,}" =~ /\.claude/(settings(\.local)?\.json$|skills/|agents/|commands/|workflows/)|/\.mcp\.json$ ]]`, with the message "another case of a configuration name: not modelled". A path in the generic arm that matches this case-folded pattern did not match the exact-case arms, so it is a variant by construction. Links and nested-worktree files still pass, and all five variants are refused (probe: "proposed regex: refuse/keep" column). Line cost: **+0 in the tool** (one line rewritten; it gets longer, which is fine under the file cap), and **+0 to +1 in the bats**. For the bats, add `.claude/Workflows/x.js` and `.claude/worktrees/w/.MCP.json` to the existing `tee` line in "a configuration name in another case…" and one `grep` of the message. While there, a `grep -q '.MCP.json (matched by'` already pins the fall-through arm. The untested fall-through `FO_NCONF` increment that the fact-check noted can be pinned in that same case by asserting `run ! grep -q 'on (no settings file'` on a checkout holding only `.MCP.json`, for +1 line.

#### 2. Arm precedence classes advisory names inside any `.claude/` subtree as configuration; a `.devcontainer` there makes the checkout unacknowledgeable

**Severity:** Minor
**Location:** `devcontainer-config/cc-first-open.sh:265-271` (the generic arm precedes the `CLAUDE.md`/`AGENTS.md`, `.gitattributes`, `.gitmodules`, `.devcontainer`, `.vscode/tasks.json`/`.envrc` arms at `:272-281`); `fo_rec` `:190`
**Move:** 2 (responsibility: one arm doing two jobs), 8
**Confidence:** High for the classification (probe and code read). Medium for the impact, which depends on how often a Claude Code worktree under `.claude/worktrees/` holds a `.devcontainer`.

`case` takes the first matching arm, and `*/.claude/*` lets `*` span slashes. The walk finds `AGENTS.md`, `.gitattributes`, `.gitmodules`, `.devcontainer`, `.envrc` or `.vscode/tasks.json` anywhere, and when one of them sits below any `.claude/` (in practice a nested worktree, which Claude Code itself creates at `.claude/worktrees/<name>/`), the generic arm takes it, not its advisory arm. The file is then counted as configuration and folded into the digest. A merge into that worktree's `AGENTS.md` or `.gitattributes` therefore withdraws the owner's acknowledgement of the outer repo. A `.devcontainer` directory goes through `fo_rec`, which fails `[ -f "$r" ]` with "(not a regular file)", so the whole checkout becomes unacknowledgeable and the screen gives a misleading reason. This shape predates the split: the arm is identical at facc8648. It fails closed, so it is not a safety issue. The cost falls on the owner: churn and a dead end in exactly the repos where Claude Code worktrees are used. It matters now because finding 1's fix must not widen it, which is the author's wording's failure mode.

**Recommendation:** This unit needs nothing beyond keeping finding 1's fix narrow. When the tool next has line room, or in the second unit, give the generic arm's default branch a guard: a non-link path whose basename is one of the advisory names, and which is not under the four exact directories, falls through to the advisory handling. Alternatively, record nested worktrees under `.claude/` as a stated residual in §2. That costs about +2 lines in the tool, which the 396-line file cannot spare today. File it as a revisit trigger, not a fix round.

#### 3. A1's shared-allowlist tightening changed the `.mcp.json` contract, and the design doc still states the old one

**Severity:** Informational
**Location:** `devcontainer-config/cc-first-open.sh:76-86` (`fo_prog`); `docs/working/research-2026-12-04-first-open-check-build.md` §7 decision 3 (diff line 553)
**Move:** 3 (module surface: what shapes the allowlist accepts)
**Confidence:** High

`fo_prog` is one allowlist for two callers that have different execution contexts. Hooks run from the session's cwd. MCP stdio servers start once from the project root. Decision 3 relied on that difference to keep relative MCP paths acknowledgeable. A1 put the slash requirement in the shared function, so `node server.js` and `./server` without an interpreter now differ for MCP too. That fails closed and is defensible: a bare word is ambiguous with PATH lookup. But the documented contract and the code now disagree, and the fact-check confirmed it.

**Recommendation:** Make a one-sentence doc correction in §7 decision 3: "relative paths that hold a slash stay acknowledgeable for `.mcp.json` stdio servers". There is no code change and no tool lines.

## What Looks Good

- **R1's fall-through is default-deny.** Turning `*)` from "silently ignored" into "counted and refused" is the right shape: any future walk name the dispatch does not know now fails closed. Finding 1 asks only that the generic arm get the same posture for case variants.
- **A1 lives in one place.** The slash rule sits in `fo_prog`, the single allowlist, not in each caller. That is why one edit covered hooks, helpers, the status line and MCP argv (finding 3 is the doc cost of this good choice).
- **A2 and C1 reuse existing bounds.** The per-file match caps reuse `FO_SHOW`, and the final `fo_due` reuses the deadline function. The fixes added no new knobs or concepts.
- **The split boundary is unchanged.** The module is still a leaf with no inbound edges on main. Pass 1's structural assessment holds, and §9 now lists the header revert (pass-1 #1 closed).

## Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Generic `*/.claude/*` arm is default-allow for case variants (also `.claude/**/.MCP.json`, nested `.Claude/Skills`); the planned "first dir not exactly the four" fix would refuse links and nested-worktree files, including 9 in the owner's own checkout; use a case-folded regex at `:267` (+0 tool lines) | Coupling | `cc-first-open.sh:229-235`, `:265-271` | High |
| 2 | Arm precedence classes advisory names under any `.claude/` subtree as configuration; a nested worktree's `.devcontainer` makes the checkout unacknowledgeable | Minor | `cc-first-open.sh:265-281`, `:190` | High / Medium |
| 3 | Shared `fo_prog` slash rule changed the `.mcp.json` contract; design doc §7 decision 3 still says relative paths stay acknowledgeable | Informational | `cc-first-open.sh:76-86`; research-2026-12-04 §7 | High |

## Overall Assessment

The module's structure is sound, and the pass-1 fixes sit in the right places. The one real structural concern is the walk/dispatch pair, two lists matched in different cases and reconciled by a default-allow arm. It produced R1, and it produced R1's incomplete fix. The fix the author has planned closes the variants, but it would refuse paths the design explicitly acknowledges, including files in the owner's own checkout. The fix that fits is a one-line case-folded check in the generic arm. It adds no lines to the tool, and it should also cover `.mcp.json` variants below `.claude/`. Finding 2 is a pre-existing usability cost of the same arm and can wait. Finding 3 is a doc correction. Nothing calls for restructuring.
