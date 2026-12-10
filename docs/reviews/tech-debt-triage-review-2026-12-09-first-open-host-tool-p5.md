Commit: 1fd5b8e8

Line numbers below are the files' own line numbers at 1fd5b8e8, not the shared block's diff numbering.

# Tech-debt triage: feat/first-open-host-tool, final confirming pass (after pass 4)

**Scope.** `git diff refs/heads/main...HEAD -- . ':!docs/reviews'` at 1fd5b8e8. The tool is `devcontainer-config/cc-first-open.sh` (397 lines). The tests are `test/cc-first-open.bats` (403 lines). Together that is 800 code lines.

**Inputs.**
- the shared review block
- the Stage 1 fact-check summary
- my pass-4 report (`tech-debt-triage-review-2026-12-09-first-open-host-tool-p4.md`, items D1-D5)
- override-log rows 1108-1128

**Not re-raised.** Override-log rows dated 2026-12-07 and 2026-12-09 are already decided. They cover:
- C10: line headroom
- C11: test scaffolding
- C13: exact-case instruction names
- C18 and C20: refusal layout, packed lines and the single shared message. These cover my pass-4 items D3 and D4.
- A9, A15 and A16

## What happened to the pass-4 items

| Pass-4 item | Status at 1fd5b8e8 |
|---|---|
| D1: §9 omitted the deferred items | **Resolved.** §9 of `docs/working/research-2026-12-04-first-open-check-build.md` now lists A9, A15, C15, the leftmost-match residual, and the copied reason texts and case rules ("What the second unit wires", last two bullets). |
| D2: the header restates the walk in prose and drifts | **Recurred.** See F2 below. |
| D3, D4 | Settled by override-log rows C18 and C20. Not re-raised. |
| D5: locale not pinned for the walk | **Fixed in the wrong form.** See F1 below. |

**Probes.** All files are under `/tmp/claude-1000/s/749409159764/scratchpad/2026-12-09-first-open-host-tool/f3debt/probe/`. Every run used `timeout`, and nothing was left running. No tracked file was modified.

1. **Does `local LC_ALL=C` reach child processes?** It depends on the caller:
   - The caller exported `LC_ALL`: the child sees `LC_ALL=C`.
   - `LC_ALL` is unset, or set but not exported: the child sees **no `LC_ALL`**. This is the usual case on a host that sets only `LANG`.
2. **The same function with `local -x LC_ALL=C`:** the child sees `LC_ALL=C`, and the caller's value is restored after the function returns.
3. **A copy of the tool with line 226 changed to `local list err rc p d deep; local -x LC_ALL=C  # …`:** `bats test/cc-first-open.bats` gives 25/25 ok. The tool stays at 397 lines (`bats-out.txt` beside the probe).
4. **`p2.sh`, which puts one file under `.claude/` and runs `fo_check`:**
   - `.claude/AGENTS.md`: `state=off nconf=1 bad=0 instr=0`
   - `.claude/CLAUDE.local.md`: `state=off nconf=1 bad=0 instr=0`
   - `.claude/CLAUDE.md`: `state=on nconf=0 instr=1`

---

## F1. The pass-4 locale fix pins only bash's own matching, not the child processes it was meant for

**Severity:** Medium (on the size of this fix: a comment, rubric row C19, the 12-09 doc's pass-4 bullet and the commit Notes all say the walk is locale-independent when it is not).

**Location:** `devcontainer-config/cc-first-open.sh:226`. It fails to cover:
- the walk at `:229-235` (`-ipath`/`-iname` case folding and the `-ipath '*/.claude/*[! -~]*'` range)
- the depth walk at `:238`
- the `awk` in `fo_frontmatter_runs` (`:206-210`, which matches BOM bytes with octal escapes)
- the `grep` calls at `:271`, `:276`, `:278`, `:280`
- `jq` inside `fo_jq`

The same overstatement appears in `docs/working/research-2026-12-09-first-open-host-tool.md` (pass-4 bullet: "`fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale").

**Evidence.**
- Probe 1 shows that `local LC_ALL=C` is exported only when the caller had already exported `LC_ALL`.
- A host with `LANG=en_US.UTF-8` and no `LC_ALL` therefore runs `find` and `awk` in the host locale. That is exactly the case pass-4 D5 and the security critic's Turkish-locale candidate asked to remove.
- The idiom comes from `cc-exit-scan.sh:407` and `:450`. There it pins only bash-internal operations (`${#p}`, `read`), so it is correct in that file. Here it was applied to a function whose locale-sensitive work is mostly done by child processes.
- The Stage 1 fact-check rated the comment Incorrect (replicates 2 and 3) for the same reason.
- The suite passes under `C` and `C.UTF-8` only. This container has no other locale, so no test here can detect the gap.

**Confidence.**
- High for the mechanism (probe 1).
- Low that a shipped glibc locale actually skips a gated path. With dotless-i in tr_TR, `-ipath '*/.claude/skills/*'` might not fold `SKILLS`. This is inferred and could not be run here.

**Nature:** a convention copied from a context where it worked into one where it only partly works. The comment claims more than the code does.

**Cost of deferral:** `+0 — inert` until the tool is wired. After wiring, the risk depends on each host's locale. Every future child-process call added to `fo_scan` inherits the gap without anyone noticing.

**Failure cost:** `Low × High`.
- Probability is low: it needs a folding locale on the host and a foreign checkout that spells a gated name in a case variant.
- Severity is high: it is R1/R2 again (fail-open). A gated file that is never walked leaves settings on without an acknowledgement.

### Carrying cost: Low
There is no cost today, because nothing sources the tool. The real cost is the false comment and the false review-record claims, which future fixes would build on.

### Fix cost
- **Scope:** one token on `:226`: `local list err rc p d deep; local -x LC_ALL=C  # …`. This covers `find`, `awk`, `grep`, `jq`, `stat`, `wc` and `tr` for the whole extent of `fo_scan`, including the `fo_jq` and `fo_frontmatter_runs` calls.
- **Alternative:** Stage 1's planned fix, `LC_ALL=C timeout … find` on both walks. It also costs 0 lines, but it leaves `awk` and `grep` in the host locale.
- **Effort:** minutes. Probe 3 has already run the full suite against the changed copy: 25/25.
- **Risk:** low. Under C, `-ipath` folds ASCII only. That is enough, because every non-ASCII path under `.claude/` is already taken by the range clause, and `.mcp.j*on` takes the `ſ` spelling (pass-4 D5 reasoning, unchanged).
- **Line cost:** tool 0 (397 lines; `:226` grows by about 10 characters). Unit 0 (800).
- **Also needed:** correct the comment on `:226`, and add one bullet to §5 "Live" in the 12-04 doc: "run it under the host's own locale". That bullet is 0 code lines, because the docs are outside the code-line count.

### Urgency triggers
- The second unit's wiring, which is the first time this runs on a host.
- The owner's host check (12-04 doc §5).

### Recommendation

**Recommendation:** Fix now

The fix costs 0 lines and has already been run against the suite. Without it, the pass-4 change claims a guarantee it does not provide. `local -x` is preferred over prefixing only `find`, because the same claim covers the `awk` and `grep` calls too.

---

## F2. The header's prose copy of the walk's name list has drifted again: four passes out of four

**Severity:** Low

**Location:** `devcontainer-config/cc-first-open.sh:14-19`. The claim "instruction files (unless linked) … are listed, not gated" is at `:19`.

**Evidence.**
- Pass 4 restored the enumerated list instead of replacing it with a pointer (the alternative I suggested in pass-4 D2). Stage 1 now rates it Mostly accurate, with two exceptions:
  - Instruction names placed directly under `.claude/` are gated but never shown. Probe 4: `.claude/AGENTS.md` and `.claude/CLAUDE.local.md` give `nconf=1 instr=0`. They reach the generic arm at `:265`, so settings go off and stay acknowledgeable, but the screen lists them in no group.
  - The list names non-ASCII names in general, but `.claude/rules/café.md` is not counted.
- So far the drift has been corrected four times:
  - pass 1: A4
  - pass 2: A10
  - pass 3: the restored list
  - pass 4: A14
- Each round costs one fact-check finding and one fix commit.
- The `find` expression at `:229-235` and the `case` at `:256-284` are the only authoritative versions.

**Confidence:** High (probe 4; Stage 1; rubric history).

**Nature:** documentation duplication of executable logic.

**Cost of deferral:** `+1 header correction per change to the walk or the case arms`. This has happened four times in four passes.

**Failure cost:** (blank. It is a comment. The screen side, where a counted file is shown in no group, is already covered by override-log C8, "the screen does not name every digested file".)

### Carrying cost: Low
It has no effect on behaviour. It costs review attention in every pass.

### Fix cost
- **Scope:** replace the parenthetical on `:15-16` with a pointer: "when the walk (fo_scan's find and case arms) counts nothing". Also drop or qualify "(unless linked)" on `:19`, for example "outside .claude".
- **Effort:** minutes.
- **Risk:** none.
- **Line cost:** tool 0, possibly −1. Unit 0.

### Urgency triggers
- The second unit rewrites the header at `:3-5`. That is the natural moment.

### Recommendation

**Recommendation:** Fix opportunistically

Make the 0-line correction at `:19` together with the comment fix in F1. If the author prefers not to touch the header in a confirming pass, add "header: point at the walk, do not enumerate" to §9's second-unit list (0 code lines). That stops a fifth round of drift.

---

## Triage summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| F1 | `local LC_ALL=C` is not exported, so `find`, `awk` and `grep` follow the host locale (`cc-first-open.sh:226`, `:229-238`) | Low | +0 until wired | Low × High: a fold-dependent gated name is never walked, fail-open | Minutes, 0 lines, 25/25 already run | Second unit / host check | Fix now |
| F2 | The header's enumerated walk list drifted a fourth time (`:14-19`) | Low | +1 correction per walk change | | Minutes, 0 lines | Second unit's header rewrite | Fix opportunistically |

### Recommended order
1. F1: `local -x LC_ALL=C` on `:226`, the comment corrected, and a §5 host-check bullet for the host locale.
2. F2: the `:19` wording in the same commit, or a §9 bullet.

Line budget after both: tool 397, unit 800. No change.

### Claims routed to code-fact-check
- "`fo_scan` runs with `LC_ALL=C`, so the byte ranges and `${p,,}` do not depend on the host's locale". This appears in the `:226` comment, rubric C19, the 12-09 doc's pass-4 bullet and commit 1fd5b8e8's Notes. It holds only when the caller has exported `LC_ALL` (probe 1). This agrees with Stage 1's Incorrect verdict.
- "instruction files (unless linked) … are listed, not gated" (`:19`) is false for `.claude/AGENTS.md` and `.claude/CLAUDE.local.md` (probe 4: counted, not listed). This agrees with Stage 1.
