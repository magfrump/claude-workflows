Commit: 7b23b8c0

# Tech-debt triage: research/permission-premises-retest

Scope: `git diff main...HEAD` (one commit, 7b23b8c0). Two files: `docs/working/research-2026-12-15-permission-premises-retest.md` (+813, new; lines 253-813 are Appendices A and B, the probe harness kept verbatim) and `guides/bare-host-hook-wiring.md` (+6/-3). No hook, test or settings file changes. This triage is advisory and contextual: it asks what debt the branch adds, and what debt it uncovers and leaves in place.

Overall: the branch adds little debt of its own. The largest item is that the appendix cannot be re-run as written. The doc presents a "two-minute re-run" as the re-test trigger, so that matters. The larger debt is pre-existing: the stale #39344 premise in enforcement files. The doc records it and correctly leaves it to a follow-up unit.

## Triage Summary

| # | Debt Item | Carrying Cost | Cost of Deferral | Failure Cost | Fix Cost | Urgency | Recommendation |
|---|-----------|:---:|:---:|:---:|:---:|:---:|---|
| 1 | Appendix harness is not self-contained (about 30 input files missing, ephemeral paths) | Medium | +1 reconstruction session per re-test; grows with each Claude Code release | | Hours | Next permission-touching release | Fix opportunistically |
| 2 | `file:line` citations into enforcement files that the follow-ups will edit | Low | +1 stale citation per follow-up commit to the cited files | | Hours | None | Carry intentionally |
| 3 | Stale #39344 premise left in enforcement-file comments (pre-existing, surfaced here) | Medium | +0 (inert) until someone reasons from the comment | | Hours (plus `Live-verified:` trailer) | None | Fix opportunistically |
| 4 | Small harness cruft (duplicate `import os`, project template copied without substitution) | Low | +0 (inert) | | Minutes | None | Carry intentionally |

---

## Tech Debt Triage: the appendix harness cannot be re-run as written

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:255`, `:495`, `:597-618`, `:624`, `:632-633`
**Nature:** reproducibility / documentation
**Legibility-target:** a later session, without this run's scratchpad or worktree, re-runs `run-all.sh` and the corpus from the appendix alone and gets the same verdicts.
**Cost of Deferral:** `+1 reconstruction session per re-test`. Each Claude Code release that touches permissions triggers a re-run (doc line 250), and each reconstruction drifts further from the original inputs.

Evidence:
- Line 255: "The per-probe settings and command files are one-liners, written as described in each section above (for example `p1-cmds.json` is `["cat x.qpp-canary"]`)." Only `p1-ask-deny.json` is shown (lines 77-78). `run-all.sh` (lines 599-618) needs about 30 inputs, among them `p3-realhook.json`, `p4a-realhook.json`, `p4b-project.json`, `p5-rules.json`, `p6-rules.json` and the `p2`/`p3`/`p5`/`p6` command lists. Those can only be partly rebuilt from the prose. The real-hook settings (the hook command line that uses `@W@`) are not given anywhere.
- Line 633: `S=/tmp/claude-1000/s/793368012320/scratchpad/2026-12-15-permission-premises-retest/corpus`. A session scratchpad is cleared on reboot or cleanup, so `recorder.sh` points at a directory that will not exist.
- Line 495 and line 632 hardcode `/workspace/.worktrees/wt-2026-12-15-permission-premises-retest`, a worktree that goes away after merge. Line 487 flags `QPP_W` ("set it to the checkout under test"). Line 624 flags `W` and `S` ("are this run's").
- Line 46 (Limits): "`run-all.sh` re-runs the whole set in about two minutes." Line 232: "Appendix A makes that a two-minute, quota-free run." The run itself takes two minutes, but setting it up takes much longer than that.

### Carrying Cost: Medium
The doc's own watch item (line 250) and follow-up item 5 (line 232) depend on a cheap re-run. The owner questions at lines 241-249 also say "before acting on either owner question" re-run. A future session has to reconstruct the inputs from prose, and a reconstructed P3 or P4 setting that differs silently gives a different verdict. That is the failure the harness exists to prevent. Keeping the harness out of `scripts/` is correct under S6 (line 61). The debt is that the appendix is incomplete, not where it lives.

### Fix Cost
- **Scope:** localized (this doc only)
- **Effort:** hours. Add a short appendix listing each per-probe JSON verbatim, or a generator block that writes them, and replace the hardcoded paths with `${QPP_W:?}` / `${S:?}` parameters.
- **Risk:** low. Doc-only, no enforcement file.
- **Incremental?** yes

### Urgency Triggers
- The next Claude Code release that changes permission handling (the image installs `latest`, line 46). The first person to re-run pays the cost.
- Either owner question (lines 241-249) being answered, since the doc asks for a re-run first.

### Recommendation

**Recommendation:** Fix opportunistically

Cheap to fix now while the original inputs may still be in the scratchpad. After cleanup they can only be rebuilt from prose. If the branch merges as is, the best time to fix is before the scratchpad is cleared: copy the inputs into the appendix in a small doc-only follow-up. If follow-up item 5 (promote to `scripts/`) happens first, this item is absorbed into it.

---

## Tech Debt Triage: line-number citations into files the follow-ups will edit

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:118`, `:143-144`, `:164`, `:209-218`
**Nature:** documentation drift
**Legibility-target:** the follow-up unit's author finds each premise's passage in the hook after the lines have moved.
**Cost of Deferral:** `+1 stale citation per follow-up commit to the cited files`. Follow-up items 1-3 (lines 224-226) edit exactly these lines.

Evidence: line 211 cites "`hooks/guard-trusted-writes.py:15-18`, `:401`, `:570`; `hooks/auto-approve-allowed-commands.sh:54-55`; `hooks/wiring.json:38-42`; …". Line 143: "The hook's RULE SYNTAX section (lines 101–110)". The citations are correct at c009624e: for example `guard-trusted-writes.py:15-18` holds the "SILENTLY OVERRIDES permissions.deny" text, and `:40` holds "deny rules don't cover at all".

### Carrying Cost: Low
The doc has `Last verified:` and `Relevant paths:` fields (lines 6-7), which is the repo's freshness mechanism (guides/doc-freshness.md). Most citations also name a section header (`CLOSED GAPS`, `RULE SYNTAX`, `SETTINGS SOURCES`, `DENY RULES ARE CLAUDE CODE'S`), so a reader can find the passage again after the lines shift. This is normal for a dated research doc.

### Fix Cost
- **Scope:** localized
- **Effort:** hours, if done (swap line numbers for section anchors or grep strings)
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- None identified. The follow-up unit that edits these files will read this doc as its input anyway, and it can re-locate the lines then.

### Recommendation

**Recommendation:** Carry intentionally

The freshness fields plus section names already cover this. The line-to-premise table (lines 209-218) is useful as a work list for follow-up item 1 at the commit it names. Rewriting it now buys little.

---

## Tech Debt Triage: stale #39344 premise in enforcement-file comments (pre-existing, surfaced)

**Location:** `hooks/guard-trusted-writes.py:15-18` (3 mentions of 39344 in the file), `hooks/auto-approve-allowed-commands.sh`, `hooks/wiring.json`, `test/auto-approve-allowed-commands.bats` (2), `test/hooks/guard-trusted-writes.bats`, `test/link-claude-home-wiring.bats`, `docs/roadmap.md` (2). Counts are from `rg -c 39344` on this branch.
**Nature:** stale design rationale in comments
**Legibility-target:** a maintainer reading the guard or the auto-approve header learns the premise's current, version-tagged status without opening the research doc.
**Cost of Deferral:** `+0 (inert)`. The behaviour stays safe if the comment is wrong (line 224: the defer-on-HARD design "stays safe if a later release regresses"). The cost is only paid when a reader reasons from the comment.

Evidence: `hooks/guard-trusted-writes.py:16-17`: "Critical: a hook that returns "ask" SILENTLY OVERRIDES permissions.deny (Claude Code issue #39344 …)". The research doc, P1 (line 106): "on 2.1.347 a hook `ask` does not override a deny rule. Deny wins, for Bash at both tiers." `:40`: "For Bash, which deny rules don't cover at all". P5/P6 (line 164) find this false for literal paths.

### Carrying Cost: Medium
The comments now state something the repo's own evidence contradicts, and they sit in the files that matter most. The guide was corrected in this branch (`guides/bare-host-hook-wiring.md:92-97`) but the hooks were not, so the repo now disagrees with itself. The guide's new wording is careful ("was built that way because a hook "ask" once overrode", "the guard still defers"), which limits the confusion. The rating is Medium under the skill's rule that diverging rationale is at least Medium. Day-to-day friction is low.

### Fix Cost
- **Scope:** about 8 files, comment-only
- **Effort:** hours, plus the `Live-verified:` trailer the repo requires for enforcement-file commits (`CLAUDE.md`, enforced by `hooks/live-verify-gate.sh`)
- **Risk:** low. No behaviour change. The real risk is over-correcting: writing "deny always wins" as a timeless fact when it was verified on one version. Item 1 at line 224 already says to tie it to 2.1.347.
- **Incremental?** yes

### Urgency Triggers
- Owner answer to the retire/shrink questions (lines 241-249). Any hook change would touch these comments anyway, so batch them.
- A Claude Code regression of #39344 would make the current comments true again. That argues for version-tagged wording, not urgency.

### Recommendation

**Recommendation:** Fix opportunistically

Correctly left out of this branch: the brief puts enforcement files out of scope (line 222). It is already queued as follow-up item 1. Batch it with items 2-3 or with whatever the owner decides on the hooks, so the enforcement-file review is paid once.

---

## Tech Debt Triage: small harness cruft

**Location:** `docs/working/research-2026-12-15-permission-premises-retest.md:283` and `:406`, `:508`
**Nature:** code smell in a documentation listing
**Legibility-target:** whoever copies the listing into `scripts/` gets lint-clean code, and template placeholders are substituted in both tiers.
**Cost of Deferral:** `+0 — inert`

Evidence:
- `fakeapi.py` imports `os` twice: line 283 `import os`, line 406 `import os  # noqa: E402`.
- `run-probe.sh:508`: `cp "$QPP_PROJECT_TPL" proj/.claude/settings.json`. The project-tier template is copied without the `@T@`/`@H@`/`@W@` substitution applied to the main template at line 505. This is harmless for P4b's one-line `Bash(touch:*)` rule. A future project template that wires a hook would get literal placeholders.

### Carrying Cost: Low
Listings in a research doc. Nobody imports them.

### Fix Cost
- **Scope:** localized
- **Effort:** minutes
- **Risk:** low
- **Incremental?** yes

### Urgency Triggers
- If the harness is promoted to `scripts/` (follow-up item 5), lint and review will catch both. Fix them then.

### Recommendation

**Recommendation:** Carry intentionally

Not worth a commit by itself. Fold it into item 1's fix or the `scripts/` promotion.

---

## Not debt (checked)

- **Guide linking to a `docs/working/` doc** (`guides/bare-host-hook-wiring.md:95`). Established practice: `guides/cross-project-board.md:114` and `guides/cc-isolated-usage.md:72` do the same. Not a new link-rot pattern.
- **Harness in an appendix rather than `scripts/`** (line 61). A deliberate S6 call with a named promotion trigger. This is carrying by design, not accidental debt.
- **Version pinning to 2.1.347 against a `latest` image** (line 46). This is a property of the findings, not debt in the diff, and the doc already routes it to a watch (line 250).

### Recommended Order
1. Item 1, soon: capture the per-probe inputs into the appendix while the scratchpad may still hold them. Doc-only, no enforcement trailer.
2. Items 3 and 4 together with the follow-up enforcement unit (proposal items 1-3), after or alongside the owner's answer on the hooks.
3. Item 2: carry. Re-anchor citations only if the follow-up unit finds them confusing.

None of these blocks the merge.

## Goal-Alignment Note

Success criterion (verbatim): "a markdown report saved to docs/reviews/tech-debt-triage-review-2026-12-15.md in that worktree (with `Commit: 7b23b8c0` at the top), structured per the tech-debt-triage skill."

Met: this file is at that path, line 1 is `Commit: 7b23b8c0`, and it follows the skill's multi-item format: a summary table, then per-item triage with Cost of Deferral, Carrying Cost, Fix Cost, Urgency Triggers and one of the four verbatim Recommendation values, then Recommended Order. Each finding cites a location with verbatim evidence. The Legibility-target for every finding is a future session re-running or correcting this work without the original author's scratchpad. This report is advisory only. Nothing was committed.
