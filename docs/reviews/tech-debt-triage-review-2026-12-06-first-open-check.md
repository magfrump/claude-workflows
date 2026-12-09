Commit: 6f46d46a

# Tech-debt triage: feat/first-open-check (review-fix loop pass 2)

Advisory contextual critic for the code-review run. Scope: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 6f46d46a (10 files, +900/-12). The question for each item: what the branch adds that someone will pay for later, how fast that grows, and whether to fix it before merge, fix it opportunistically, or carry it. No finding here is a correctness red; the fact-check (pass 2, k=1) owns the correctness claims, and where an item overlaps a fact-check claim the claim is cited.

Probe (scratch dir `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-04-first-open-check-build/debt`): `fo_frontmatter_runs` sourced from the worktree and run on seven front-matter files. Results: `"hooks":` on its own line and a multi-line flow mapping are flagged. Missed: `? hooks` (explicit key), a double-quoted key continued across lines, and `hooks:` after the closing `---` (the last is correct). Flagged, though no front-matter key is named: `description: run these hooks: daily` and a folded-scalar line `  mcpServers: none here`.

## Findings

### F1. Claude Code settings-key and env allowlists track an unpinned Claude Code
- **Severity:** Medium (debt; fails closed, so the cost is owner friction, plus a small tail risk)
- **Location:** `devcontainer-config/cc-first-open.sh:25-34` (FO_ENV_OK, FO_INERT, FO_HELPERS, FO_INTERP), `:117-147` (jq models), `devcontainer-config/Dockerfile:19,411`
- **Evidence:** `FO_INERT=' $schema permissions model includeCoAuthoredBy ... disableAllHooks '` and `# Settings keys that run nothing. Anything not here, in FO_HELPERS, or one of / # hooks, statusLine, env, enabledPlugins and extraKnownMarketplaces is unmodelled.` In the Dockerfile: `ARG CLAUDE_CODE_VERSION=latest` / `RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}`. The header records the model's basis: `(probed on / # Claude Code 2.1.336)`.
- **Confidence:** High that the lists and the version drift apart (the image installs `latest` on every build, and nothing records which Claude Code release the lists were checked against or re-checks them). Medium on how fast it costs anything.
- **Legibility-target:** the owner deciding whether to carry it, and the next agent who extends the lists. Each needs a named place that says "these lists were checked against Claude Code X; re-check on bump".
- **Analysis:** Two drift directions. (a) A new inert key (or a key the lists simply omit, e.g. `sandbox`, `forceLoginMethod`, `env` keys like `ANTHROPIC_MODEL`) makes every checkout that uses it unacknowledgeable. There is no override, so the owner's only recourse is a code change to a host tool, which means a re-bless (fails closed, H2-consistent). (b) The tail risk: a future release gives a listed "inert" key command or file-loading semantics (`outputStyle`, `permissions`, `statusLine.padding`-style sub-keys), and the check would then digest a configuration without modelling what it runs. Only (b) is a security cost, and it is speculative.
- **Cost of deferral:** `+1 stale allowlist entry per Claude Code feature release that adds settings keys` (frequent; most are inert and only cost friction).
- **Failure cost:** `Low × Med`: a listed key gaining command semantics in a future release, then acknowledged without the command shown.
- **Fix cost:** hours. Add a dated "checked against Claude Code <version>" line beside FO_INERT and a watching entry (or a dev-cycle revisit trigger) that fires on a CC release note mentioning settings keys. Pinning CLAUDE_CODE_VERSION is a larger decision outside this branch.
- **Recommendation:** Fix opportunistically. The version line is cheap and could go in this branch; the watch can follow merge.

### F2. Hand-rolled YAML front-matter matcher: misses rare spellings, flags prose, and its comment overclaims
- **Severity:** Medium (the comment's claim is the actual problem; the matcher is acceptable debt)
- **Location:** `devcontainer-config/cc-first-open.sh:189-198`; `guides/cc-isolated-usage.md` "What cannot be acknowledged" (`in any / YAML spelling`); `test/cc-first-open.bats:221`
- **Evidence:** `# in any YAML spelling (quoted, indented, a blank before the colon, in a flow / # mapping, CRLF or a byte-order mark), so a spelling it misses reads as present.` Regex: `NR > 1 && /(^|[ \t{,?])["'"'"']?(hooks|mcpServers)["'"'"']?[ \t]*:/ { found = 1; exit 0 }`. Probe: `? hooks` and a line-continued quoted key are missed; `description: run these hooks: daily` is flagged.
- **Confidence:** High (probe output above; matches fact-check claims 5b and 7).
- **Legibility-target:** the owner reading the guide's guarantee, and a maintainer judging whether a miss is a bug or a documented limit.
- **Analysis:** A line regex cannot model YAML, and every extra spelling makes the regex longer, so the debt grows with each review round (pass 1 already added five spellings). The misses are exotic. A skill author has to work to write `? hooks`. The false positives fail closed, but they have no override: a skill whose description happens to say "hooks: ..." makes the whole checkout unacknowledgeable, and the owner cannot fix it short of editing the foreign repo. The stated invariant ("a spelling it misses reads as present") is false as written. That is the part to fix: either narrow the claim to the listed spellings, or invert the matcher to fail closed on front matter it cannot classify. A line that is neither a `key: value` with a known-safe key nor indented continuation would then count as unmodelled. The inversion is the durable fix, because it stops the regex from growing.
- **Cost of deferral:** `+1 regex alternative per review round that finds a new spelling` (two rounds so far).
- **Failure cost:** `Low × Med`: a skill's front-matter hook loads after acknowledgement without being shown.
- **Fix cost:** narrowing the comment, guide and test name takes minutes. An allowlist-of-keys matcher takes hours, is single-file and needs about six new test rows.
- **Recommendation:** Fix now for the wording (trivial, three places, already a fact-check Incorrect). Fix the matcher opportunistically.

### F3. Stale research doc after the dispatch-3 removal of the headless half and the mark
- **Severity:** Low-Medium (docs-only, but this doc is the design record a future reader loads into RPI)
- **Location:** `docs/working/research-2026-12-04-first-open-check-build.md:8, 35, 54, 67-69, 76-77, 88-89`
- **Evidence:** `:35` `the launcher's own \`--remote-env\` and \`claude --setting-sources user\` call are verified only by the hermetic tests`; `:67` `4. \`scripts/self-improvement.sh\`: \`claude_headless_flags()\` adds \`--setting-sources user\` without the mark, and takes \`--read-only\`.`; `:77` `2. **Mark forged.** Code in the container exports \`CC_PROJECT_SETTINGS=on\` for a child \`claude -p\`.`; `:89` `and \`printenv CC_PROJECT_SETTINGS\` in the session prints \`on\`.`; `:88` names `test/claude-headless-flags.bats` (deleted). Only `:53` carries a `(Removed in dispatch 3 ...)` note.
- **Confidence:** High (fact-check claims 13, 14, 17, 18, 22; re-read at 6f46d46a).
- **Legibility-target:** the owner running the one live host check in §5. As written it tells them to expect `on` from `printenv CC_PROJECT_SETTINGS`, which now prints nothing, so a correct install reads as a failure. Also the next RPI reader of the pre-mortem.
- **Analysis:** The §5 host-check line is the costly one. It is the paste the owner will actually run to pay the `Live-verified: no` / `Host-tool-tested: no` trailers, and it now fails on a correct build. Pre-mortem family 2 reasons about a mark that no longer exists. Family 1's "inherit ... the mark's absence" sentence is similar. The rest is history that needs a one-line "(removed in dispatch 3, §7)" marker, as `:53` already has.
- **Cost of deferral:** `+0 — inert` for the history lines; the §5 line costs one confused owner check the first time it is run.
- **Fix cost:** minutes; one file.
- **Recommendation:** Fix now (trivial, single file, and it sits on the owner's verification path).

### F4. Guide's headless-call rationale is wrong for one of the two calls
- **Severity:** Low-Medium
- **Location:** `guides/cc-isolated-usage.md:233-235`; research `:113`
- **Evidence:** `A headless \`claude -p\` started inside the session gets no flag of its own: the / harness's two (\`scripts/lite-review.py\`, \`test/skills/generate-reports.bash\`) run / in an empty temp directory, which holds no project settings to load.`
- **Confidence:** Medium-High (fact-check claim 25b: generate-reports.bash copies the fixture into its dir; its `--restricted --safe-mode` flags are what keep settings out; not re-run here).
- **Legibility-target:** a future maintainer adding a third headless call. They will copy the stated reason ("empty temp dir") rather than the real one (the flags), and that is how a call later loads a checkout's settings.
- **Analysis:** This is the residue of the dispatch-3 removal. The guarantee that `claude_headless_flags()` used to give is now an informal property of two call sites, and the guide states the wrong reason for one of them. The repo CLAUDE.md headless rule now carries the real rule, so the cheap fix is to point there.
- **Cost of deferral:** `+1 call site to audit per new headless claude -p`.
- **Fix cost:** minutes.
- **Recommendation:** Fix now (trivial wording, same doc pass as F3).

### F5. Walk name list and dispatch `case` are two lists that must stay in sync
- **Severity:** Low
- **Location:** `devcontainer-config/cc-first-open.sh:213-219` (find predicates) and `:233-260` (case arms)
- **Evidence:** find: `-path '*/.claude/settings.json' -o -path '*/.claude/settings.local.json' -o -path '*/.claude/skills/*' ... -o -name .envrc -o -name .devcontainer`; case fallback: `*) FO_BAD+=("$p (matched by the walk, not modelled)") ;;`
- **Confidence:** High.
- **Legibility-target:** the maintainer who extends the walk for a new Claude Code config file (pre-mortem family 4 names "the walk's name list" as the place to extend).
- **Analysis:** Adding a name to find without a case arm fails closed (the `*)` fallback). Adding a case arm without a find predicate silently does nothing. That is the dangerous direction, but it is caught only if a test exercises the new name. The coupling is acceptable at this size; a short comment at each list naming the other would cover it.
- **Cost of deferral:** `+0 — inert` until the next extension.
- **Fix cost:** minutes (comments) or hours (derive both from one table).
- **Recommendation:** Carry intentionally; add the cross-reference comments when F1's lists are next touched.

### F6. Embedded jq programs inside bash strings, constrained by a third file's dot-source lint
- **Severity:** Low
- **Location:** `devcontainer-config/cc-first-open.sh:115-147`
- **Evidence:** `# Never a jq \`.\` followed by a blank after \`|\`, \`(\`, \`;\`, \`{\` or a word such / # as if/then/else: cc-verify.sh's source_lines_ok reads it as a dot source.`
- **Confidence:** High.
- **Legibility-target:** the next editor of the jq models (F1's list updates land here).
- **Analysis:** Two 10-20 line jq programs live as single-quoted bash strings, and their syntax is restricted by a lint in `cc-verify.sh:43-50` that knows nothing about jq. The comment is the only guard. A violation fails loudly (the launcher refuses), so this costs friction, not risk. Moving the programs to `.jq` files would add host-tool payload entries and hash lines (install.sh PAYLOAD, host_tool_files, four test lists; see F8), so that fix costs more than carrying.
- **Cost of deferral:** `+0 — inert`.
- **Fix cost:** hours, cross-cutting (payload and bless).
- **Recommendation:** Carry intentionally.

### F7. 371 of the brief's 400-line cap: little headroom for the modelling F1/F2 will ask for
- **Severity:** Low
- **Location:** `devcontainer-config/cc-first-open.sh` (371 lines); research `:39` (`a host tool under 400 lines`)
- **Evidence:** `wc -l` = 371; research: `the brief's own criteria (S8 caps of 25 lines in \`cc-isolated.sh\` and 5 in \`install.sh\`, a host tool under 400 lines)`.
- **Confidence:** High on the number. Medium on whether the cap binds after the brief closes.
- **Legibility-target:** whoever writes the next brief touching this file.
- **Analysis:** Each modelling extension (new keys with structure, a key-allowlist front-matter matcher) costs 5-20 lines. Packing lines to stay under the cap is already visible in lines like `:93-97` and `:113-114` (several statements per line), which costs readability. A future brief should either restate the cap or drop it, not let it press code density.
- **Cost of deferral:** `+5-20 lines per modelling extension`.
- **Fix cost:** none now; a sentence in the next brief.
- **Recommendation:** Defer and monitor. Revisit when the F2 matcher rewrite is scoped.

### F8. Test maintainability: hard-coded host-tool lists and state-chained multi-case tests
- **Severity:** Low
- **Location:** `test/cc-isolated-functions.bats:37, 841, 941, 1029, 1052, 1247`; `test/cc-first-open.bats:100-117, 170-184, 119-138`
- **Evidence:** `[ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]` (and the same list in five more literal forms); in cc-first-open.bats `@test "each H2 path keeps settings off and names the gap"`, which runs six cases in sequence on one `$WS`, ending `chmod 000 "$WS/locked"` / `launch; narrowed; grep -q 'could not read every path' "$OUT"` / `chmod 755 "$WS/locked"`.
- **Confidence:** High.
- **Legibility-target:** the next agent adding a host tool, or debugging a red H2 test.
- **Analysis:** (a) The host-tool name appears literally in six places in cc-isolated-functions.bats. Each new host tool edits all six, and the fact-check found one (claim 36, "exactly the three tools" at `:1020-1021`) already out of date. This branch extends a pre-existing pattern and does not create it. (b) The chained multi-case tests stop at the first failing case. Later cases inherit earlier fixture state: `a/b/c` from the depth case is still present for the `locked` case. If an assertion fails between `chmod 000` and `chmod 755`, teardown's `rm -rf` cannot clear `locked/` and a temp dir leaks. (c) The `chmod 000` case assumes a non-root runner (uid 1000 here); as root, `find` reads the directory and the assertion fails. The loop tests do print which case missed (`echo "missed: $fm"`), which keeps them debuggable.
- **Cost of deferral:** `+6 edits per new host tool`; `+0` for the chaining.
- **Fix cost:** about an hour. Derive expected lists from `host_tool_files` once in a helper, and add `chmod -R u+rwx "$TEST_TMPDIR"` before teardown's `rm -rf`.
- **Recommendation:** Fix opportunistically. The teardown chmod line is trivial and could go in now.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| F3 | Stale research doc after dispatch 3 (owner's host check expects `on`) | Medium | +0 (one confused host check) | | Minutes | Before the owner runs §5 | Fix now |
| F2 | YAML front-matter matcher: comment overclaims; misses/false positives | Medium | +1 regex alternative per review round | Low × Med: unshown front-matter hook | Minutes (wording) / hours (matcher) | Wording: now | Fix now (wording); matcher opportunistically |
| F4 | Guide gives wrong reason the headless calls are safe | Low | +1 call site to audit per new `claude -p` | | Minutes | None | Fix now |
| F1 | Settings/env allowlists vs unpinned Claude Code `latest` | Medium | +1 stale entry per CC release adding keys | Low × Med: listed key gains command semantics | Hours | Each CC release | Fix opportunistically |
| F8 | Hard-coded host-tool lists; chained tests; chmod 000 teardown | Low | +6 edits per new host tool | | ~1 hour | Next host tool | Fix opportunistically |
| F7 | 371/400-line cap pressing density | Low | +5-20 lines per extension | | None now | F2 matcher rewrite | Defer and monitor |
| F5 | find predicates and case arms are two lists | Low | +0 (inert) | | Minutes | Next walk extension | Carry intentionally |
| F6 | jq programs in bash strings under a dot-source lint | Low | +0 (inert) | | Hours, cross-cutting | None | Carry intentionally |

### Recommended Order

1. One docs commit before merge: F3 (research doc markers and the §5 host-check line), F4 (guide reason) and F2's wording (the source comment, the guide's "any YAML spelling", and the test name at `test/cc-first-open.bats:221`). All are trivial. Each also closes an open fact-check claim (5b, 7, 13, 14, 17, 18, 22, 25b, 34), which shortens pass 3.
2. After merge, together, since they touch the same lines: F1 (version line plus a watch) and F5 (cross-reference comments).
3. When someone next adds a host tool: F8.
4. Scope the F2 matcher rewrite against F7's line budget in one brief.

## Goal-Alignment Note

The PR's goal is that a foreign checkout's project configuration does not load until the owner has read exactly what it would run. The debt this branch adds mostly preserves that goal: every unmodelled case fails closed, and the cost lands as owner friction (unacknowledgeable checkouts with no override) rather than exposure. The two places where debt reaches the goal itself are both claims, not code. F2's "a spelling it misses reads as present" is the check's own invariant, stated stronger than it holds. F3's §5 host check would make a correct install look broken on the one live verification the owner is asked to run. Both are cheap to fix before merge. F1 is the long-term risk to the goal: the check's model of Claude Code is a snapshot of 2.1.336, while the container installs `latest`. Nothing currently signals when the two diverge.
