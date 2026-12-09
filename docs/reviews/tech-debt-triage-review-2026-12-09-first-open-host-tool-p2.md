Commit: d5079cdb

# Tech-debt triage: feat/first-open-host-tool, final confirming pass

Scope: `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at d5079cdb. Files: `devcontainer-config/cc-first-open.sh` (396 lines), `test/cc-first-open.bats` (404), `docs/working/research-2026-12-04-first-open-check-build.md`, `docs/working/research-2026-12-09-first-open-host-tool.md`, `docs/failure-patterns.md` (+1). Inputs: the shared review block, the Stage 1 fact-check summary in the brief, and pass 1's tech-debt report (`docs/reviews/tech-debt-triage-review-2026-12-09-first-open-host-tool-p1.md`).

Settled, not re-raised: override-log rows 2026-12-07 for `feat/first-open-check` and 2026-12-09 for `feat/first-open-host-tool` (`docs/reviews/override-log.md:1108-1117`: A5, C3-C11, including the inert tool, the five `--setting-sources user` literals, and line headroom). D5 touches C10's headroom row only because this pass's required fixes put the unit over 800 lines. That is new evidence C10 did not have.

Probe: `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/debtF/probe/probe.sh`. It sources `cc-isolated.sh` and then the tool, and runs `fo_check` on scratch fixtures. It ran under `timeout 60`, and nothing was left running. Its output is quoted where it is cited below.

---

## D1. The R1 fix's planned shape: keep links exempt, and decide which `.claude/` segment it tests

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:265-271` (the generic `*/.claude/*` arm), `:229-235` (the walk)
**Evidence:** The Stage 1 fact-check found that `.claude/Workflows/x.js` is counted and digested but not refused. The probe confirms it: `[R1 gap Workflows] state=off nconf=1 bad=0`. The author plans to "refuse a path below `.claude/` whose first directory is not exactly skills/agents/commands/workflows". The same generic arm also takes in every **symlink** under any `.claude/`, because the walk's `-ipath '*/.claude/*' -type l` clause matches them. Those links are acknowledgeable today, and research-2026-12-04 §2 says they should be ("every symlink under a `.claude/` ... settings and links inside a worktree are still walked"):

```
[link under hooks] state=off nconf=1 bad=0 err=
[link in worktrees] state=off nconf=1 bad=0 err=
```

The owner's own checkout has `.claude/worktrees/`, `.claude/wt-*` and `.claude/.cc-writes` (`ls -a /workspace/.claude`). A literal implementation of the planned rule would refuse every link in those directories, such as a `node_modules/.bin` link inside a worktree, and would make the owner's own repository unacknowledgeable. That is a fail-closed regression, so it is not a security problem, but it is the S10 cost (the owner's attention) that decision 1 exists to avoid.

Second, the arm's tests are greedy globs (`"/$p" == */.claude/workflows/*`, :268). They match any earlier `.claude/<dir>/` segment, not the last one. The probe shows `.claude/skills/s/.claude/Workflows/w.js` acknowledged (`bad=0`). Claude Code is unlikely to load a `.claude/` nested inside a skill directory, so this is an edge case. The new rule should still decide on purpose which `.claude/` it tests.

**Confidence:** High for the link behaviour (probe). Medium for the nested case mattering at all.
**Nature:** correctness of a fail-closed guard (the fix shape).
**Cost of Deferral:** `+0 — inert`. This concerns the fix about to be written, and the cost falls once, on how that fix is written.
**Failure Cost:** `Med × Med`. Without the fix, a case-variant `Workflows/` script on a case-insensitive mount (macOS, a Windows drive under WSL) is acknowledged without being shown as a workflow. With a fix that does not exempt links, the owner's own checkout is refused.

### Carrying Cost: Medium
The gap has already produced one incomplete fix (R1). Whichever fix lands has to satisfy three users of the same arm: case variants (refuse), links anywhere under `.claude/` (digest and allow), and the settings-name variants at :267 (refuse).

### Fix Cost
- **Scope:** localized. One `elif` in the arm at :265-271, and one test line.
- **Effort:** hours.
- **Risk:** low if links are exempt. Otherwise medium: the owner's repository is refused.
- **Incremental?** yes.

Suggested shape (+1 tool line). After the settings-variant `elif` at :267:
`elif [ ! -L "$FO_WS/$p" ] && ! [[ "/$p" =~ /\.claude/(skills|agents|commands|workflows)/ ]]; then FO_BAD+=("$p (another case of a configuration directory: not modelled)")`.
The regex, like today's globs, accepts any earlier `.claude/<dir>/` segment. To test only the last segment, use `${p##*/.claude/}` (with `/$p`) for the same line cost, but the last-segment test would also refuse plain files under `.claude/skills/s/.claude/hooks/`. In the test file, add `.claude/Workflows/x.js` to the `tee` at `test/cc-first-open.bats:244`, plus one grep (+1 test line). Also put a link under `.claude/hooks/` in an acknowledgeable case, so a fix that drops the `-L` exemption fails a test (+1 test line, or fold it into the existing linked-rule case at `:344-356`).

### Urgency Triggers
- This pass's fix round: the fix is being written now.

### Recommendation

**Recommendation:** Fix now

The fix is already planned. Its shape needs the link exemption, and a test that pins the exemption, or it trades a fail-open gap for refusing the owner's own checkout. The line cost is +1 in the tool and +1 to +2 in the tests.

---

## D2. The case-sensitivity rule exists only in the code: configuration names match any case, instruction names match one

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:229-235` (walk: `-ipath`/`-iname` for configuration names; `-path '*/.claude/rules/*'`, `-path '*/.claude/CLAUDE.md'`, `-name CLAUDE.md|CLAUDE.local.md|AGENTS.md` exact), `:256-282` (case arms, all exact case), `:215-218` (`fo_linked`)
**Evidence:** After R1, the walk has three matching modes: configuration names in any case, instruction names in exact case, and `case` arms in exact case that route the any-case matches. No comment states the rule. The R1 gap in D1 comes from the mismatch between the any-case walk and the exact-case arms. The probe shows the instruction side:

```
[lowercase claude.md link out] state=on nconf=0 bad=0 err=
```

A root `claude.md` that links outside the checkout is not walked. Settings stay on, and on a case-insensitive mount Claude Code loads it as `CLAUDE.md`. `fo_linked` exists so that a linked instruction file leaving the checkout cannot be acknowledged (:213-214), and that holds only in exact case. By contrast, `.claude/Rules/r.md` linked out is caught, through the link clause (`[Rules link out] ... BAD: .claude/Rules/r.md (a link or path leaving the checkout)`).

**Confidence:** High (probe). Low that the instruction gap matters: the target is read as instruction text inside the container, and nothing runs.
**Nature:** an undocumented design rule, the kind that becomes cognitive load.
**Cost of Deferral:** `+1 case mismatch to find per configuration or instruction name added to the walk`. Pre-mortem family 4 (research-2026-12-04 §4) names the walk's name list as the place to extend, and every extension has to choose a mode in two places.
**Failure Cost:** (blank. Instruction text only, nothing runs.)

### Carrying Cost: Low
The rule is defensible: an instruction file is listed, not gated, and a lowercase `claude.md` is common enough that refusing it would cost false refusals. But it is unwritten, and R1 shows what an unwritten rule costs here.

### Fix Cost
- **Scope:** one comment, or reword the find comment line.
- **Effort:** minutes.
- **Risk:** none.
- **Incremental?** yes.

### Urgency Triggers
- The next name added to the walk, which pre-mortem family 4 expects.

### Recommendation

**Recommendation:** Fix opportunistically

If a line is free, add one comment above the walk: "Configuration names match in any case and are refused unless exact; instruction names match in exact case only (listed, not gated)". That is +1 line, or 0 if it rewords header line 15. Do not make instruction names any-case. That would refuse every repository with a lowercase `claude.md`.

---

## D3. Nothing tests the fall-through arm's FO_NCONF increment

**Severity:** Medium
**Location:** `devcontainer-config/cc-first-open.sh:282`; `test/cc-first-open.bats:243-248`
**Evidence:** The Stage 1 fact-check found that a mutant without `FO_NCONF=$((FO_NCONF + 1))` at :282 passes 25/25. The case-variant test's fixture also creates `.claude/Settings.json`, which goes through the generic arm and increments FO_NCONF itself. So the test never isolates the fall-through arm. That increment is R1's fail-closed backstop, and `fo_check` returns `on` at :313 when FO_NCONF is 0, before it reads FO_BAD.
**Confidence:** High (fact-check mutant run; fixture read).
**Nature:** a testing gap on a security invariant.
**Cost of Deferral:** `+0 — inert`, until someone edits the arm (unit 2 touches this file).
**Failure Cost:** `Low × High`. A refactor that drops the increment silently turns `.MCP.json` back into "no configuration", which is the R1 red.

### Carrying Cost: Medium
The red finding's fix is guarded by nothing. Unit 2 edits this file (the header and the caller comments), which is the kind of edit where the line could go.

### Fix Cost
- **Scope:** one test line.
- **Effort:** minutes.
- **Risk:** none.
- **Incremental?** yes.

Suggested: at the start of the case-variant test, before the other fixtures are created, add `printf 'x\n' > "$WS/.MCP.json"; launch; narrowed` (+1 line). Then create the rest.

### Urgency Triggers
- Unit 2's edit to this file.

### Recommendation

**Recommendation:** Fix now

One line pins the backstop of this branch's only red. It costs +1 test line (see D5).

---

## D4. False refusals the fixes added: `node server.js` and `"${CLAUDE_PROJECT_DIR}"/x`

**Severity:** Low
**Location:** `devcontainer-config/cc-first-open.sh:79` (A1: interpreter script needs a slash), `:97` (the three `CLAUDE_PROJECT_DIR` substitutions); `docs/working/research-2026-12-04-first-open-check-build.md:115`
**Evidence:** Probe:

```
[node server.js] ... BAD: MCP server s (.mcp.json): node server.js  (not an in-checkout file, nor a reviewed interpreter running one)
[quoted-braced] ... BAD: hook Stop (.claude/settings.json): "${CLAUDE_PROJECT_DIR}"/x.sh (shell syntax the check does not model)
```

`{"command":"node","args":["server.js"]}` is an ordinary `.mcp.json` shape. 90b2e60d acknowledged it correctly, and research-2026-12-04:115 still says "Relative paths stay acknowledgeable for `.mcp.json` stdio servers". A1 refuses it to close `node inspect x.js`. That cannot be told apart statically without modelling each interpreter's subcommands, so the refusal is the honest fail-closed result. The second form is a plausible spelling. The braced replacement turns it into `"@R"/x.sh`, a partly quoted word, which the comment at :89 ("quoted, braced or bare") suggests is accepted.
**Confidence:** High (probe).
**Nature:** fail-closed false refusals: owner friction, not risk.
**Cost of Deferral:** `+1 permanently-off repository per foreign checkout using these shapes`. The owner cannot acknowledge such a checkout without editing it, so the session runs without its `CLAUDE.md`. That is the cost decision 1 was chosen to avoid.
**Failure Cost:** (blank. Both shapes fail closed.)

### Carrying Cost: Low
Nothing is wired yet, so there are no real hits. The friction starts with unit 2.

### Fix Cost
- **Scope:** `"${CLAUDE_PROJECT_DIR}"`: add a fourth substitution, `c="${c//\"\$\{CLAUDE_PROJECT_DIR\}\"/@R}"`, to line 97 before the others (0 net lines; the line gets longer), and add the form to an existing loop in the tests (0 lines). `node server.js`: no code change. Correct research-2026-12-04:115 (0 code lines).
- **Effort:** minutes.
- **Risk:** low. The new substitution produces the same `@R` that the other three do.
- **Incremental?** yes.

### Urgency Triggers
- Unit 2 wires the tool, and foreign checkouts start hitting these refusals.

### Recommendation

**Recommendation:** Fix opportunistically

Add the quoted-braced substitution while the file is open. It is free in lines. Keep A1's refusal and correct the doc line. If the owner's host check shows that slashless `.mcp.json` scripts are common, revisit with an explicit per-interpreter subcommand list.

---

## D5. The fixes this pass needs push the unit past ~800 lines

**Severity:** Low
**Location:** the unit, 800 changed code lines (`cc-first-open.sh` 396, `test/cc-first-open.bats` 404)
**Evidence:** `wc -l` at d5079cdb gives 396 and 404. The fixes recommended now cost: D1 +1 tool line and +1-2 test lines, D3 +1 test line, D2 0-1 tool lines, D4 0. That is about 397-398 tool lines and 803-805 for the unit. C10 (override row 1116) said "Revisit if a later fix would push the tool past 400". The tool stays under 400; the unit does not stay under 800.
**Confidence:** High for the counts. The fold estimates are mine.
**Nature:** size budget.
**Cost of Deferral:** `+1 to 2 lines over the limit per review round that adds a test`.

### Carrying Cost: Low
The overrun is a few lines, and the brief made the limit criterion 3.

### Fix Cost
- **Effort:** minutes: either fold or record.
- **Risk:** cutting test assertions to fit costs more than a few lines over the limit.

### Urgency Triggers
- This pass's fix round.

### Recommendation

**Recommendation:** Defer and monitor

Do not drop D1's or D3's test lines to stay at 800. Either fold them into existing lines with `;`, as the test file already does at `:244-246`, or record the unit at about 803 with a one-line note in research-2026-12-09 §Size. Revisit at unit 2, which deletes three header lines (:3-5) and two test-setup lines.

---

## D6. Doc and comment drift (the fact-check's Incorrect, Mostly accurate and Stale items)

**Severity:** Low
**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:40` ("six ambers"; seven are listed); `:30` (the pre-mortem "no `docs/working/pre-mortem-*.md`" claim); `docs/working/research-2026-12-04-first-open-check-build.md:3` (brief path, now under `briefs/closed/`), `:115` (see D4); `devcontainer-config/cc-first-open.sh:14-16` (settings-off causes omit non-regular files and the fall-through arm), `:89` (see D4), `:351` (the "on" line omits "or link under .claude")
**Evidence:** Stage 1 fact-check verdicts (one Incorrect, the rest Mostly accurate or Stale). They match the lines above.
**Confidence:** High (fact-check).
**Nature:** documentation drift.
**Cost of Deferral:** `+0 — inert`, except :351. That line is the owner-facing statement of why settings are on, and it becomes visible when unit 2 wires the tool.

### Carrying Cost: Low

### Fix Cost
- **Scope:** rewording in place. 0 net lines in the tool (lengthen :351 and :15 instead of adding lines). Doc lines are outside the code-line count.
- **Effort:** minutes.
- **Risk:** none.
- **Incremental?** yes.

### Urgency Triggers
- Unit 2's brief is written from these docs.

### Recommendation

**Recommendation:** Fix opportunistically

Fix all of them in this round. None needs a new line in the tool.

---

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| D1 | R1 fix shape: exempt links, decide which `.claude/` segment (`:265-271`) | Medium | +0 (inert; one-time) | Med × Med: case-variant workflow acknowledged unseen, or own checkout refused | Hours, +1 tool / +1-2 test lines | This round | Fix now |
| D2 | Case rule exists only in code; lowercase `claude.md` link not walked (`:229-235`) | Low | +1 mismatch per name added to the walk | | Minutes, 0-1 line | Next name added | Fix opportunistically |
| D3 | Fall-through FO_NCONF increment untested (`:282`, bats `:243`) | Medium | +0 (inert) | Low × High: R1 red returns silently | Minutes, +1 test line | Unit 2 edits the file | Fix now |
| D4 | False refusals: `node server.js`, `"${CLAUDE_PROJECT_DIR}"/x` (`:79`, `:97`) | Low | +1 permanently-off repo per foreign checkout with these shapes | | Minutes, 0 lines | Unit 2 wiring | Fix opportunistically |
| D5 | Unit past ~800 after this round's fixes | Low | +1-2 lines per test-adding round | | Minutes | This round | Defer and monitor |
| D6 | Doc/comment drift (fact-check items) | Low | +0 (inert) | | Minutes, 0 tool lines | Unit 2 brief | Fix opportunistically |

### Recommended Order
1. D1 and D3 together. They are the same arm and the same test, so one commit.
2. D4's braced substitution and D6's rewording in the same commit. Both cost 0 tool lines.
3. D2's comment only if a line is free after step 1. Otherwise put it in unit 2's brief, where three header lines come free.
4. D5: count after steps 1-3, then fold or record.
