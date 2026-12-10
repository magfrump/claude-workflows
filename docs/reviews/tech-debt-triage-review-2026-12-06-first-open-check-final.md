Commit: d7a87e99

# Tech-debt triage: feat/first-open-check (review-fix loop pass 3, final confirming pass)

Advisory contextual critic for the code-review run. Scope: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at d7a87e99 (10 files, +1019/-23). For each item the question is what the branch leaves for someone to pay later, how fast that cost grows, and whether to fix it before merge, fix it opportunistically, or carry it. Correctness claims belong to the stage-1 fact-check (k=3, pass 3). Where an item overlaps a fact-check claim, the claim is cited by replicate (r1/r2/r3). No probe was run in this pass. Every finding comes from reading the code at d7a87e99.

## Status of the pass-2 items (docs/reviews/tech-debt-triage-review-2026-12-06-first-open-check.md)

| Pass-2 item | Status at d7a87e99 |
|---|---|
| F1 allowlists vs unpinned Claude Code | Partly addressed. The header names the version the lists model (`probed on / # Claude Code 2.1.336, which the lists below model`, `cc-first-open.sh:14-15`). No watch or revisit trigger exists, and Dockerfile `:19` still says `ARG CLAUDE_CODE_VERSION=latest`. Carried as D5. |
| F2 front-matter matcher wording | Fixed. The comment at `:197-202` now names the spellings it covers. Line `:207` fails closed on escapes and `? * & %` key marks. The research doc A1 (`:119`) records it. The matcher itself is carried as D6. |
| F3 stale research doc (mark, helper, §5 host check) | Fixed. `:53`, `:67` and `:77` carry dispatch-3 markers. `printenv CC_PROJECT_SETTINGS` is gone. |
| F4 guide's headless rationale | Fixed. Guide `:234` now gives the real reason for each call, which matches research `:113`. |
| F5 find predicates vs case arms | Unchanged. Still Carry intentionally. The walk gained the `.claude` symlink predicate (`:227`) and the case gained the device arm (`:247`), and both stayed in step. |
| F6 jq programs under the dot-source lint | Unchanged. Still Carry intentionally. |
| F7 line cap | Worse. 389 of 400 lines (371 at pass 2). Carried as D7. |
| F8 test lists and chained tests | Unchanged. Carried as D8. |

## Findings

### D1. The entry points' host-tool lists are spelled out separately, and `--list` fell out of step with the launch
- **Severity:** Medium. This is structural debt that has already caused a defect: `--list` misreports exactly the case it exists to show.
- **Location:** `devcontainer-config/cc-isolated.sh:752` (the launch's list), `:531` (`--list`'s `lerr`), `:521-526` (comment), `:215-221` (`host_tool_files`); `guides/cc-isolated-usage.md:1169`
- **Evidence:** launch: `if HOST_TOOLS_ERR="$(verify_host_tools "$CC_ISOLATED_DIR" cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh)"; then`. `--list`: `lerr="$(verify_host_tools "$cfg_real" cc-exit-scan.sh cc-gitdir.sh)" || true`. Comment: `# Each entry point's file list: the launcher refuses on the two files it / # executes (and only warns on cc-push)`. Guide: `` `--list` shows which entry points refuse. ``
- **Confidence:** High. Read directly. All three fact-check replicates rate it Incorrect (r1 claims 20/40, r2 claims 20/44, r3 claim 21), and r2 executed it: `--list` printed "match the bless" while every launch refused.
- **Legibility-target:** the owner who runs `--list` after a launch refusal and is told the tools match the bless. Also the next agent who adds a host tool, who has to find three hand-written lists plus `host_tool_files` and keep them in step.
- **Analysis:** The repo already has a `KEEP IN STEP` convention for `verify_host_tools` between cc-isolated.sh and cc-push.sh (`:237`), but nothing ties the launch's file list to `--list`'s copy. This branch added a third launch file and updated one of the two places. It also widened the guide's refusal row with tools that do not trigger that refusal (cc-push.sh only warns, and the launch does not check cc-verify.sh; r1 claim 40, r2 claim 44). The defect is in the cost of carrying, not a future risk: each new launch-executed host tool repeats the miss unless the list lives in one place.
- **Cost of deferral:** `+1 misreporting --list per launch-executed host tool added`. It is wrong today.
- **Failure cost:** `Low × Low`. `--list` is diagnostic only, and the launch still refuses, so the check fails closed. The cost is a misled owner.
- **Fix cost:** minutes, in two files. Define one variable (for example `LAUNCH_HOST_TOOLS="cc-exit-scan.sh cc-gitdir.sh cc-first-open.sh"`), use it at `:752` and `:531`, change the comment's "two" to name the variable, and correct the guide's refusal-row cause list. Add one bats case: change cc-first-open.sh, then check that `--list` says `launches refuse`. The fix adds about 1 net line to cc-isolated.sh, well inside the S8 25-line cap (research `:65`).
- **Recommendation:** Fix now.

### D2. The read deadline is described as covering "the reads after" the walk, but it does not
- **Severity:** Low-Medium. It fails closed, because an overrun stalls the launch rather than loading settings. But the stated bound is the one the owner relies on.
- **Location:** `devcontainer-config/cc-first-open.sh:26`, `:242-245`, `:279`; `guides/cc-isolated-usage.md:285-289`; research `:121`
- **Evidence:** `FO_TIMEOUT="${FO_TIMEOUT:-60}"          # seconds for each walk, and for the reads after it`; the only check is `[ "$SECONDS" -le "$end" ] || { FO_ERR="reading the matched files took longer than FO_TIMEOUT ..."; break; }` between matched files. After the loop: `for p in "${FO_NAMED[@]}"; do fo_rec "$p" || true; done` with no deadline. Guide: `either walk over 60 s or failing, or / reading the matched files over another 60 s`.
- **Confidence:** High. r2 claim 7 measured 29 s at FO_TIMEOUT=1 on a 3 GiB sparse script, with no FO_ERR. r3 claim 6 measured 34 s.
- **Legibility-target:** the maintainer who later relies on FO_TIMEOUT as a bound (for example in a hang diagnosis), and the owner reading the guide's list of what turns settings off.
- **Analysis:** Pass 2 bounded the device and FIFO case. Large regular files named by a hook are still hashed without a deadline, after the loop has finished. There is no exposure, because the check finishes and digests correctly, only slowly. The debt is that the comment and guide promise a bound the code does not keep, and the next reader will believe them.
- **Cost of deferral:** `+0 — inert`. The cost is flat.
- **Fix cost:** minutes. Either add the same `SECONDS` check at the top of the `:279` loop (1 line), or narrow the comment and guide to "between matched files".
- **Recommendation:** Fix opportunistically. The one-line deadline check is the better fix and fits the line budget (D7).

### D3. Dead branch and a misattributed refusal reason in cc-first-open.sh
- **Severity:** Low
- **Location:** `devcontainer-config/cc-first-open.sh:259-260`, `:112-113`
- **Evidence:** `FO_NCONF=$((FO_NCONF + 1)); fo_rec "$p" || continue` followed by `if [ -L "$FO_WS/$p" ] && [ -d "$FO_WS/$p" ]; then FO_BAD+=("$p (a linked directory the walk does not enter)")`. Since pass 2, `fo_rec` returns 1 for anything that is not a regular file (`:189`), so the branch at `:260` can no longer be reached. At `:113` every unanchored word gets `(a relative path follows the session's current directory; anchor it at "$CLAUDE_PROJECT_DIR")`, including absolute non-/workspace paths, URLs and `node -e`.
- **Confidence:** High. Read directly. All replicates rate `:260` Stale (r1 claim 16, r2 claim 16, r3 claim 11). r3 claim 8b and r2 claim 10c rate `:113` Incorrect or Mostly Accurate.
- **Legibility-target:** the owner reading the refusal screen. They will "anchor" a command that is already absolute, or one that runs no file at all, and still get refused. Also the maintainer who reads `:260` as live behaviour.
- **Analysis:** Both are residue of the pass-2 fixes. The dead line costs one line of the D7 budget and misleads readers about what the walk does with linked directories (they are reported as `(not a regular file)`). The wrong reason sends the owner to the wrong remedy. Because the check fails closed, there is no exposure.
- **Cost of deferral:** `+0 — inert`
- **Fix cost:** minutes, in one file. Delete `:260` (it saves a line). At `:113`, give the anchoring reason only when the word is a relative path (contains `/` and does not start with `/`), and otherwise fall through to `fo_prog`'s existing reason.
- **Recommendation:** Fix opportunistically. It is trivial enough to go in with D1.

### D4. Documentation residue that still overstates the behaviour
- **Severity:** Low
- **Location:** `guides/cc-isolated-usage.md:237-241`; `docs/working/research-2026-12-04-first-open-check-build.md:65`, `:101`; `test/cc-first-open.bats:176`; `devcontainer-config/cc-first-open.sh:15-20`
- **Evidence:** guide: `(instruction files and their \`@\` imports are listed on a screen, never / gated)`, but `fo_linked` (`:211-216`) gates a linked instruction file, and in the on-without-asking case no screen is printed at all. Research `:65`: `` `devcontainer-config/cc-isolated.sh` (+14 lines) ``, but the diff is +16/-5. Research `:101`: `matched in any YAML key spelling`, which A1 at `:119` corrects. Test `:176`: `one that fetches is not acknowledgeable`, but in that test the remote URL server, which fetches, is acknowledgeable, and only the `uvx` runner is refused.
- **Confidence:** High. Read directly, and it matches the fact-check (r1 claims 4/35/42/25, r2 claims 38/27/46, r3 claims 3/32/36/20/26).
- **Legibility-target:** the owner reading the guide's "never gated" promise, and the next RPI reader of the research doc.
- **Analysis:** This is the same kind of item as pass-2 F3: wording that drifted behind code fixes. Each line is cheap, but the guide's "never gated" is the one an owner acts on. A `CLAUDE.md -> AGENTS.md` link is common, and the owner will not expect it to turn settings off.
- **Cost of deferral:** `+0 — inert`. Each future pass re-flags these lines.
- **Fix cost:** minutes, in four files, all docs, comments or test names.
- **Recommendation:** Fix now. Put it in one docs commit with D1's guide row, which also closes those fact-check claims before merge.

### D5. Allowlists track Claude Code `latest` with no re-check trigger (carried from F1)
- **Severity:** Medium
- **Location:** `devcontainer-config/cc-first-open.sh:14-15`, `:31-37`; `devcontainer-config/Dockerfile:19`, `:411`
- **Evidence:** `# rules and CLAUDE.md, in the session and in every subagent it starts (probed on / # Claude Code 2.1.336, which the lists below model).` and `ARG CLAUDE_CODE_VERSION=latest`.
- **Confidence:** High that the two will drift. Medium on how fast that costs anything.
- **Legibility-target:** the agent who bumps or rebuilds the image, and the next dev-cycle revisit pass.
- **Analysis:** The version line asked for at pass 2 is now present. What is still missing is a mechanism that compares the version against what the image installs. A new inert key costs friction, because the checkout becomes unacknowledgeable with no override. A listed key that gains command semantics is the tail risk.
- **Cost of deferral:** `+1 stale allowlist entry per Claude Code release that adds settings keys`
- **Failure cost:** `Low × Med`. A listed "inert" key gains command semantics and is acknowledged without the command being shown.
- **Fix cost:** about an hour, outside this branch's code. File a `docs/working/watching.md` entry (or a dev-cycle revisit trigger) that fires when the installed Claude Code version differs from the one named at `:15`.
- **Recommendation:** Fix opportunistically. File the watch at merge.

### D6. The front-matter matcher is still a line regex (carried from F2, matcher half)
- **Severity:** Low
- **Location:** `devcontainer-config/cc-first-open.sh:203-209`
- **Evidence:** `NR == 1 && $0 !~ /^---[ \t]*$/ { exit 1 }` and `NR > 1 && (/\\/ || /(^|[{,])[ \t]*(-[ \t]+)*[?*&%]/) { found = 1; exit 0 }`
- **Confidence:** Medium. r1 claim 13 and r3 claim 9 report that a leading blank line, CR-only line endings, and a flow key whose `:` falls on the next line are not scanned. Whether Claude Code's parser accepts those forms as front matter is unverified.
- **Legibility-target:** the maintainer judging whether a reported miss is a bug or a documented limit.
- **Analysis:** Pass 2's fail-closed line (`:207`) changed the growth rate. New exotic key spellings now trip the catch-all instead of each needing its own regex alternative. The remaining gaps sit at the front-matter boundary: the matcher may skip a block that Claude Code reads. False positives (`description: run these hooks: daily`) still make a checkout unacknowledgeable with no override.
- **Cost of deferral:** `+0 — inert` since the `:207` catch-all. Before it, the cost was one regex alternative per review round.
- **Failure cost:** `Low × Med`. A front-matter hook in a block the matcher skips loads after acknowledgement without being shown, but only if Claude Code accepts that form of block.
- **Fix cost:** about an hour to treat any file whose first non-blank line is `---` (after stripping CR) as having front matter, plus test rows.
- **Recommendation:** Defer and monitor. Revisit if a Claude Code probe shows it reads front matter after a leading blank line or with CR-only line endings.

### D7. 389 of the brief's 400-line cap (carried from F7)
- **Severity:** Low
- **Location:** `devcontainer-config/cc-first-open.sh` (389 lines); research `:39`
- **Evidence:** `wc -l` = 389. Research: `a host tool under 400 lines`.
- **Confidence:** High on the number.
- **Legibility-target:** whoever writes the next brief that touches this file.
- **Analysis:** The two review passes added 18 lines. D2 and D3 together come to about net 0 (one line added, one deleted). D6's rewrite or any new key model would cross the cap. Lines already pack several statements (`:97-101`, `:113`, `:247-248`, `:383-385`), which hurts readability.
- **Cost of deferral:** `+5-20 lines per modelling extension`
- **Fix cost:** none now. The next brief should restate the cap or drop it.
- **Recommendation:** Defer and monitor.

### D8. Test maintainability: hard-coded host-tool lists, chained cases, and a `chmod 000` teardown leak (carried from F8)
- **Severity:** Low
- **Location:** `test/cc-isolated-functions.bats:841, 941, 1029, 1052, 1247`; `test/cc-first-open.bats:32-37`, `:195-204`
- **Evidence:** `[ "$host" = $'cc-exit-scan.sh\ncc-gitdir.sh\ncc-push.sh\ncc-verify.sh\ncc-first-open.sh' ]`, the same list in four more literal forms. `chmod 000 "$WS/locked"` / `launch; narrowed; grep -q 'could not read every path' "$OUT"` / `chmod 755 "$WS/locked"`. Teardown is `rm -rf "$TEST_TMPDIR"` with no permission restore.
- **Confidence:** High.
- **Legibility-target:** the next agent who adds a host tool (see D1), or who debugs a red H2 test.
- **Analysis:** No test covers `--list` against a changed cc-first-open.sh. `:1247` asserts only the all-match case, which is why D1 shipped green. If the grep at `:202` fails, `locked/` stays mode 000, `rm -rf` cannot clear it as a non-root user, and the temp dir leaks. The chained cases also stop at the first failing case.
- **Cost of deferral:** `+5 literal edits per new host tool`; `+0` for the chaining.
- **Fix cost:** minutes for the D1 regression case and `chmod -R u+rwx "$TEST_TMPDIR" 2>/dev/null` before teardown's `rm -rf`. About an hour to derive the expected lists from `host_tool_files`.
- **Recommendation:** Fix opportunistically. Add the D1 case and the teardown line with D1.

### F5, F6 (unchanged from pass 2)
- F5 (the walk's predicates and the case arms are two lists): Carry intentionally, `+0 — inert`.
- F6 (jq programs inside bash strings, under cc-verify.sh's dot-source lint): Carry intentionally, `+0 — inert`.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| D1 | Launch vs `--list` host-tool lists out of step; guide refusal row wrong | Medium | +1 misreport per launch-executed host tool | Low × Low (diagnostic only; launch fails closed) | Minutes | Wrong today | Fix now |
| D4 | Docs residue: "never gated", +14 lines, "any YAML key spelling", test name | Low | +0 (re-flagged each pass) | | Minutes | Before merge | Fix now |
| D2 | FO_TIMEOUT promises a bound the post-loop hashing ignores | Low | +0 (inert) | | Minutes | None | Fix opportunistically |
| D3 | Dead `:260` branch; anchoring reason given for every unanchored word | Low | +0 (inert) | | Minutes | None | Fix opportunistically |
| D5 | Allowlists vs Claude Code `latest`, no re-check trigger | Medium | +1 stale entry per CC release adding keys | Low × Med: listed key gains command semantics | ~1 hour (a watch) | Each CC release | Fix opportunistically |
| D8 | Literal host-tool lists; no `--list` regression case; chmod 000 teardown leak | Low | +5 edits per new host tool | | Minutes / ~1 hour | Next host tool | Fix opportunistically |
| D6 | Front-matter regex: boundary forms unscanned | Low | +0 (inert since `:207`) | Low × Med: hook in a skipped block | ~1 hour | CC probe result | Defer and monitor |
| D7 | 389 of 400 lines | Low | +5-20 lines per extension | | None now | Next modelling brief | Defer and monitor |
| F5 | find predicates and case arms are two lists | Low | +0 (inert) | | Minutes | Next walk extension | Carry intentionally |
| F6 | jq programs under the dot-source lint | Low | +0 (inert) | | Hours, cross-cutting | None | Carry intentionally |

### Recommended Order

1. Before merge, in one small fix commit: D1 (one shared list variable for `:752` and `:531`, the comment, and the guide's refusal-row causes), plus D8's `--list` regression case and teardown `chmod`. In a docs commit alongside it: D4. Both are trivial, and they close the only Incorrect claim that all three replicates agree on.
2. The same pass can take D3 (which saves a line) and D2's one-line deadline. Both are single-file and land at about net 0 lines.
3. At merge: file D5's watch.
4. Scope D6 against D7's line budget in one brief, if a Claude Code probe shows the boundary forms load.

## Goal-Alignment Note

The PR's goal is that a foreign checkout's project configuration does not load until the owner has read exactly what it would run. At d7a87e99 the debt that remains still serves that goal: every unmodelled, unreadable or oversized case keeps settings off, and none of the open items loads configuration that the owner has not seen. The pass-2 fixes held. The remaining debt sits on the owner's reading path, not on the gate. D1 makes `--list` report "match the bless" while every launch refuses, so the diagnostic for the check's own tamper refusal is wrong. D4's "never gated" and D3's wrong remedy send the owner toward the wrong expectation or fix. D1 and D4 together are minutes of work and should land before merge. D5 remains the long-term risk: the check models Claude Code 2.1.336, the container installs `latest`, and nothing signals when the two diverge.
