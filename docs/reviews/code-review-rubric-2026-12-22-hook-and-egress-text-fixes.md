Commit: e5efe1ef
Loop closed at e5efe1ef
Fact-check runs: 1, 3, 3

# Code Review Rubric

**Scope:** docs/hook-and-egress-text-fixes, `main...HEAD`: pass 1 at 4f3af792 (`--loop-pass`, k=1), pass 2 at b025acdd (k=3), pass 3, the final confirming one, at e5efe1ef (k=3), each over the full branch | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

The final pass found no red, one amber (A3) and one Informational (C7). Both are lines in the research doc, fixed in 766165ea after the pass and checked by hand, not by a fourth pass. The guides, the wiring comment and the android profile are unchanged since e5efe1ef.

---

## 🔴 Must Fix

No red findings.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | "other writers get through" was wider than the evidence: the hook does not check them, but Claude Code denies a literal `>`, and `dd`, `rsync`, `rm` and others were not measured (`guides/bare-host-hook-wiring.md`) | Docs | Mostly accurate | Fact-check, pass 2 (r1, r3; r2 Verified) | for-author | — | ✅ Fixed in d155b96d | The restatement is gone; the guide points to the hook header |
| A2 | "an argument ... is not literal" left out `cd -`, which the hook also declines (`guides/bare-host-hook-wiring.md`) | Docs | Mostly accurate | Fact-check, pass 2 (r1; r2, r3 Verified with the caveat) | for-author | — | ✅ Fixed in d155b96d | As A1; the research doc's table names `cd -` |
| A3 | The failure-pattern line named FP-073 only; its pattern also hits FP-190, which does not bear on this change (`docs/working/research-2026-12-22-hook-and-egress-text-fixes.md`) | Docs | Mostly accurate | Fact-check claim 15, pass 3 (r2; r1, r3 Verified) | for-author | — | ✅ Fixed in 766165ea | FP-190 is named as irrelevant |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | The bare-host guide let a reader take an `Edit` deny as a full stop on Bash writes (`guides/bare-host-hook-wiring.md`) | security-reviewer, pass 1 | Informational | for-author | — | ✅ Fixed in a720d781, reworded in d155b96d |
| C2 | The usage guide left out that both Gradle probes requested `/` only (`guides/cc-isolated-usage.md`) | security-reviewer, pass 1 | Informational | for-author | — | ✅ Fixed in a720d781 |
| C3 | The research doc's status line named this rubric before it existed | Fact-check, pass 1 | Unverifiable | for-author | — | ✅ Fixed by this file |
| C4 | The guide limited the `install` / `ln -sf` gap to a literal path; a `$HOME` path runs too (`guides/bare-host-hook-wiring.md`) | security-reviewer, pass 2 | Low | for-author | — | ✅ Fixed in d155b96d |
| C5 | The Gradle texts did not name the likeliest untried Host, another Gradle site (`devcontainer-config/egress/android.txt`, `guides/cc-isolated-usage.md`) | security-reviewer, pass 2 | Informational | for-author | — | ✅ Fixed in d155b96d |
| C6 | b025acdd's message cites a drift check with no output on record | Fact-check, passes 2 and 3 (all replicates) | Unverifiable | for-author | — | ✅ Fixed: summarised below; the raw output is not kept |
| C7 | The research doc called `README.md:163` already right; it says "a file write" where the hook checks six writers | security-reviewer, pass 3 | Informational | for-author | — | ✅ Fixed in 766165ea; the README sentence is outside this brief's paths and is on the research doc's dev-cycle list |

Drift checks (`lite-review.py --mode fix-drift`), all "unverified claim", Low, each checked against its source and correct. Over 4f3af792..a720d781: decision-log row 76 and the Q-393 entry read as the research doc says; the 2.1.354 `install`/`ln -sf` statement matches the hook header; both probe commands request `/` only. Over b025acdd..d155b96d: the hook's `cd` clause does name `cd -` (`lit_word == "-"`).

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

Scan: full read (python3: can't open file '/home/node/.claude/scripts/override-log-prefilter.py': [Errno 2] No such file or directory)

The pre-filter script is not installed here, so all 1107 rows were matched by a one-off script and the candidates read. The nearest rows, on decision-log row 76 and on citing a raw answers file, concern the same subsystem; no finding here repeats one.

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Hooks and permissions in `hooks/wiring.json` are the same as on main | ✅ Confirmed | Hash without `_comment` is a7c719226ec4 on both (fact-check claim 12, executed) | Fact-check, Security | for-orchestrator-synthesis |
| The android profile's allowed names are the same as on main | ✅ Confirmed | Hash without comments is b2833367eed3 on both (fact-check claim 2, executed) | Fact-check, Security | for-orchestrator-synthesis |
| An `Edit` deny only makes the hook approve less | ✅ Confirmed | `hooks/auto-approve-allowed-commands.sh:812` is the one use of `$edit_deny`, a refusal (fact-check claim 6, executed) | Fact-check, Security | for-orchestrator-synthesis |

The security critic's three routed endorsement claims are these, already given verdicts by Stage 1, so no separate submitted-claims run was made.

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| performance-reviewer | Text and comments only | No code in `git diff --stat main...HEAD`; no performance claim in the fact-check (all passes) |
| api-consistency-reviewer | No consumer-facing surface changed | Parsed wiring and allowed names hash the same as main (all passes) |

No contextual critic matched. Agents read the diff from one shared file instead of having it pasted into each prompt.

---

## 🧩 Composition check

No multi-source co-located clusters qualified.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
