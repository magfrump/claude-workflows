Commit: 009ad132

# Tech-debt triage, review pass 2: research/permission-premises-retest

Scope: `git diff main...009ad132 -- docs/working/research-2026-12-15-permission-premises-retest.md guides/bare-host-hook-wiring.md`. The research doc is new (984 lines; lines 276-984 are Appendices A and B, the harness and its 37 inputs). The guide changes one paragraph (+7/-3). Everything was read from git at 009ad132. This triage is advisory and contextual.

Pass 1 status (from `docs/reviews/tech-debt-triage-review-2026-12-15.md`, context only):
- Item 1 (harness not self-contained) is **fixed**. All 37 inputs are at lines 282-401, and the scratchpad path is gone.
- Item 4 (cruft) is **fixed**. One `import os`, and the env-var design removes the placeholder substitution.
- Items 2 (line citations) and 3 (stale #39344 comments in enforcement files) were "Carry intentionally" and "Fix opportunistically". Both are unchanged and still correctly carried. Item 2 has one new instance: line 233 cites `guides/bare-host-hook-wiring.md:90-94 (corrected here)`, but after this branch's edit the paragraph spans lines 90-98.

What pass 2 adds: the harness is now self-contained, so the remaining debt is about whether a **re-run** can be trusted. That matters because the doc's watch item (line 273) asks for a re-run before either owner question is acted on. Two harness items can make a re-run silently report wrong verdicts. Both are one-line fixes in a listing.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| 1 | `out/<probe>/` is never cleared, and `r()` ignores run-probe's exit status. A probe that fails to start reports the previous pass's verdicts, and the P0 canary can pass on a stale `shell.log` | Medium | +1 silently stale verdict set per re-run in which a probe fails to start | Low × Med: an old release's verdicts get read as the new release's; a canary bypass would run the probe commands for real, though inside a temp HOME | Minutes | Next re-run (the watch at line 273) | Fix now |
| 2 | The `QPP_W` default (lines 646, 803) names this branch's worktree, which is removed after merge. Real-hook probes then lose their hook without any error | Medium | +1 misread real-hook column per re-run without `QPP_W` set, starting at merge | | Minutes | Certain at merge (worktree removal) | Fix now |
| 3 | Three fact-check inaccuracies in doc and harness prose: P2's hook label (line 115, and the harness comment at line 770), and P3's "outside the working directories" (lines 20, 140) | Low | +0 (inert), except the line 770 copy, which goes with every re-run | | Minutes | None | Fix now (trivial, in place) |
| 4 | Harness portability: the container-only `PATH` in `env -i` (line 688), and 37 inputs in one `==> name <==` block with no extractor | Low | +1 ad-hoc split and PATH edit per re-run off this image | | Minutes to hours | A second re-run, or promotion to `scripts/` | Defer and monitor |

---

## Tech Debt Triage: stale `out/` results survive into a re-run, the canary included

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:658`, `:700`, `:758`, `:763-764`; Appendix B `:794`
**Nature:** reproducibility. The harness can report results it did not produce in this run.
**Legibility-target:** someone re-running `run-all.sh` on a new release can trust that every printed verdict, and the canary's pass, came from this run. A probe that fails to start stops the run or shows as failed.
**Cost of Deferral:** `+1 silently stale verdict set per re-run in which a probe fails to start`. It does not compound. It costs nothing until the first re-run, and the watch makes that re-run routine.

Evidence:
- `:658` `mkdir -p "$OUT" || exit 1`. The directory is reused and nothing removes the earlier pass's `api.jsonl`, `hook.log` or `shell.log`.
- `:700` `cp "$T"/*.jsonl "$T"/*.log "$T"/driver.out "$T"/driver.err "$OUT"/ 2>/dev/null`. If the session produced nothing, the copy fails without a message and the old files stay.
- `:758` `r() { timeout 250 ./run-probe.sh "$@" >/dev/null; echo "== $1"; python3 summarize.py "../out/$1"; }`. The exit status of `run-probe.sh` is dropped, so `summarize.py` reads whatever is in `out/`.
- `:763` `grep -q 'qpp-stub-canary' ../out/p0-canary/shell.log 2>/dev/null`. After one good pass this matches the old log, so the canary passes even if this run never reached the stub. This is the fact-check's P0 finding. The mechanism is not specific to P0: it applies to every probe.
- `:794` Appendix B runs the corpus groups through `run-probe.sh` directly, so no canary guards them. Line 65 says "commands from the corpus that the hook must refuse (credential reads, `curl`) never run". That statement rests on the stub alone.

### Carrying Cost: Medium
The harness exists to catch drift between releases. Its failure mode, though, is to print the previous release's verdicts again. Here is how that happens: a new `claude` that rejects a flag, a missing binary, or a port timeout makes `run-probe.sh` exit early, and the summary then shows the old verdicts as if they were current. The P0 canary was added in pass 1 as the safety interlock. As written, it can pass on stale data. The damage is contained: `env -i` sets `HOME` to a temp dir, and the sandbox has no egress. That keeps the failure cost low but not zero.

### Fix Cost
- **Scope:** localized: two lines in the `run-probe.sh` listing, one in `run-all.sh`.
- **Effort:** minutes. Add `rm -rf -- "$OUT"` before `mkdir -p "$OUT"`. Have `r()` print `FAILED` and stop when `run-probe.sh` exits non-zero. Optionally, run the canary step at the top of the Appendix B instructions too.
- **Risk:** low. Doc-only listing, no enforcement file. The verdicts recorded in the doc were produced in fresh passes, so they are unaffected.
- **Incremental?** yes

### Urgency Triggers
- The next re-run: the watch at line 273, or before either owner question at lines 264-272 is acted on. That is the first time stale output exists to be misread.

### Recommendation

**Recommendation:** Fix now

The fix is a few lines in a listing (the "trivial, fix in place" route), and it closes the gap in the safety interlock this branch just added. Do it in this branch's next fix pass rather than file it.

---

## Tech Debt Triage: `QPP_W` defaults to a worktree that goes away at merge

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:646` (`run-probe.sh`), `:803` (`recorder.sh`), `:278`
**Nature:** an ephemeral path default. Pass 1 made the path overridable, but the default is still ephemeral.
**Legibility-target:** a re-run on `main` without `QPP_W` set either uses the right checkout's hook or fails with a message. It never quietly runs with no hook.
**Cost of Deferral:** `+1 misread real-hook column per re-run without QPP_W`. It starts at merge, when the worktree is removed.

Evidence:
- `:646` `QPP_W=${QPP_W:-/workspace/.worktrees/wt-2026-12-15-permission-premises-retest}`, and the same default at `:803`.
- `:278` "`QPP_W` names the checkout whose hooks the real-hook probes run (default: this run's worktree)."
- The charset check (`:654-656`) validates the path's characters. Nothing checks that `$QPP_W/hooks/auto-approve-allowed-commands.sh` exists.

### Carrying Cost: Medium
Inferred, not run: with the default gone, the hook command `bash "$QPP_W/hooks/…"` exits 127. Claude Code treats that as a non-blocking hook error and decides natively. P3's real-hook column would then match its native column, and in this doc those two columns are already identical (all PROMPTED except `echo hi`), so a reader cannot tell. P4a and P4b would flip from RAN to PROMPTED, which reads like "the hook was narrowed". The doc's own liveness argument (line 134: "P4a shows it approving…") catches this only if the reader checks it. For `recorder.sh` the corpus run fails loudly (the bats tests fail), so that half is safe in practice.

### Fix Cost
- **Scope:** localized: two lines and one sentence.
- **Effort:** minutes. Use `QPP_W=${QPP_W:?set QPP_W to the checkout under test}`, or add `test -f "$QPP_W/hooks/auto-approve-allowed-commands.sh" || exit 1`, and update line 278.
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- Merge. The worktree is removed with the branch, which makes the default dead.

### Recommendation

**Recommendation:** Fix now

The fix is one line, and the trigger is certain. It pairs with item 1: once both are fixed, a missing hook or a failed probe stops the run instead of producing believable output.

---

## Tech Debt Triage: fact-check inaccuracies that carry into the re-run

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:115`, `:770`, `:20`, `:140`
**Nature:** documentation accuracy (the debt angle on the k=3 fact-check's Incorrect items)
**Legibility-target:** someone reading P2 or P3 knows which hook ran and how far the redirect result reaches, without opening the appendix.
**Cost of Deferral:** `+0 — inert`. The `:770` comment is the exception: it is copied into every re-run.

Evidence:
- `:115` "One run uses Q-176's test hook, which approves exactly those nine strings and stays silent on anything else". But `p2-allow.json` (`:304-305`) wires `sh \"$QPP_H/hook-decide.sh\" allow`, which approves every call (`:409-412`). The harness comment `:770` repeats the claim: "with Q-176's allow hook". The verdict holds, because an allow-all hook approves those nine strings too. Only the label is wrong.
- `:20` "a write outside the working directories still prompts (P3)". `:140` "Outside the working directories it **holds even against a hook `allow`**: `~/.bashrc` still prompted." This generalises from a single target (`ls > ~/.bashrc`, `:319`). Claude Code may protect a shell rc file specifically, so the fact-check's finding stands: one sample does not support "outside the working directories".

### Carrying Cost: Low
The verdicts are unchanged. The risk is a follow-up unit reasoning from the general P3 phrasing, for example "native protects every write outside the workspace even against the hook". Proposal item 4 (lines 249-251) leans on what native covers, so the narrower wording matters to the owner questions.

### Fix Cost
- **Scope:** localized: four sentences.
- **Effort:** minutes. For P2, say "an allow-all test hook (Q-176's approved exactly these nine)". For P3, say "a redirect to `~/.bashrc` still prompted; other targets outside the working directories were not tested", and match row 6.
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified. Batch it with items 1 and 2 in the same fix pass.

### Recommendation

**Recommendation:** Fix now

These are trivial wording fixes in a file the next pass is editing anyway.

---

## Tech Debt Triage: harness portability off this image

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:688`, `:280-401`
**Nature:** environment coupling and extraction friction
**Legibility-target:** a re-run on the bare host (or a changed image) needs no edits to the listings.
**Cost of Deferral:** `+1 ad-hoc file split and PATH edit per re-run off this image`. The cost is flat. It does not grow.

Evidence:
- `:688` `env -i PATH="/usr/local/share/npm-global/bin:/usr/local/bin:/usr/bin:/bin"`. This is the container's npm-global prefix. On a host where `claude` lives elsewhere, `claude` is not found. With item 1 unfixed, that failure is silent.
- `:280` "The 37 probe input files (settings templates and command lists), each under its name:". They come as one `head`-style block (`==> p0-canary.json <==` …), and the doc gives no command that splits it into files.

### Carrying Cost: Low
Every re-run so far was in this container, where both details work. Splitting the block is a short awk one-liner for anyone who needs it. If item 1 is fixed, a missing `claude` fails loudly, so it cannot be misread.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes for the PATH (`PATH="$(dirname "$(command -v claude)"):/usr/bin:/bin"`). An hour or so for an extractor, which is better done as part of promoting the harness to `scripts/` (proposal item 5, line 254).
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- A second re-run. That is the point at which the S6 call-site case for `scripts/` exists (line 64), and promotion absorbs this item.
- Any re-run on the bare host.

### Recommendation

**Recommendation:** Defer and monitor

Revisit when the harness is re-run a second time, or when it first runs off this image. Fold the PATH change into items 1-2 if it is convenient.

---

## Not debt (checked)

- **The guide paragraph** (`guides/bare-host-hook-wiring.md:90-98`). It now separates the design reason (the guard defers) from the empirical claim, which it tags with the version and "headless run", and it keeps "Wire the hook without these rules and that tier does nothing". That is correct whatever later releases do. A dated claim in a guide is the normal cost of citing evidence. The doc's watch item (line 273) covers drift.
- **Harness in an appendix rather than `scripts/`** (line 64). A deliberate S6 call with a named promotion trigger. Unchanged from pass 1.
- **`summarize.py` shows `hook=-` for file-tool calls** (P4d, P7), because `hook-decide.sh` logs `.tool_input.command // empty`. The P7 claim ("the hook log holds one line, for the control call", line 189) is read from the raw log, which the doc says. This is a limit of the tool, not a defect.

## Recommended Order
1. Items 1, 2 and 3 together in this branch's next fix pass. All are doc-only edits to listings and prose, take minutes, and need no enforcement trailer. Items 1 and 2 together make a broken re-run fail loudly instead of printing believable results.
2. Item 4 waits for the second re-run or for promotion to `scripts/`.
3. Pass 1's items 2 and 3 stay as pass 1 left them: carry, and batch with the follow-up enforcement unit.

None of these blocks the merge on its own. Item 2 becomes live at merge, so it is the one to fix before merging if only one is done.

## Goal-Alignment Note

Success criterion (verbatim): "a markdown report saved to /tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/review-final/td/tech-debt-triage-review.md (with `Commit: 009ad132` at the top), structured per the tech-debt-triage skill."

Met: this file is at that path, and line 1 is `Commit: 009ad132`. It follows the skill's multi-item format: a summary table, then per-item triage with Location, Nature, Cost of Deferral, Carrying Cost, Fix Cost, Urgency Triggers and one verbatim Recommendation value, then Recommended Order. Failure Cost is filled in only for item 1, where a canary bypass is the material tail risk. Every finding cites a location in the doc at 009ad132 with verbatim evidence and states a Legibility-target. Nothing in the repo was edited or committed, and no process was started.
