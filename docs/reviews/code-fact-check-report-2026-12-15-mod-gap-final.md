# Code Fact-Check Report

**Commit:** 293e1702
**Replication:** k=3
**Repository:** /workspace/.worktrees/wt-2026-12-15-mod-gap-probe (branch research/mod-gap-probe)
**Scope:** full branch diff main...HEAD at 293e1702 (final confirming pass). Verdicted: the research doc `docs/working/research-2026-12-15-mod-gap-probe.md`, plus the rubric's Status cells and author notes. Earlier review reports are records and were not re-verdicted.
**Checked:** 2026-12-15
**Total claims checked:** 14 merged clusters (r1: 27 claims, r2: 29, r3: 20)
**Summary:** 7 verified, 3 mostly accurate, 1 stale, 2 incorrect, 1 unverifiable (merged clusters; the per-replicate reports are `code-fact-check-report-2026-12-15-mod-gap-final-r{1,2,3}.md`)

Merged most-severe-wins from three byte-identical replicate briefs (the brief differed only in output path). Verdicts come from the most severe replicate. Annotations are the union across replicates.

---

## Claim 1: "Failure-pattern grep: no matches found" (Gotchas)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:229`
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers a literal grep of `docs/failure-patterns.md` for the doc's named terms; does not establish whether the hits apply to this work.
**Replicate verdicts:** r1=Incorrect · r2=Incorrect · r3=Incorrect
**Replicate annotations:** r1+r2+r3: "`bypass` matches `:79` (the `reflection-escape` category row) and `:299` (FP-157)". r1+r3: "`mod` matches only inside other words (`modes`, `sys-modules`)". r3: "`reflection-escape` fits 2c's `$.fs.read` at least as well as the `guard-misses-subject` category the doc names". r2: "the workflow defines the value as the FP IDs the grep returned, or `no matches found` only when it was empty (`workflows/research-plan-implement.md:139`)".

`grep -inE 'bypass' docs/failure-patterns.md` returns `:79` and `:299`. Doc-only: the line misreports the grep result.

**Evidence:** `docs/failure-patterns.md:79`, `:299`; `workflows/research-plan-implement.md:133-141`

---

## Claim 2: "This is the only control the engine documents that binds a mod" (item 1), echoed in 2c and item 5 as "the binding control"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:144`, item 1, item 5
**Type:** Reference
**Verdict:** Incorrect
**Confidence:** Medium
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the 2.1.347 declarations' documented controls over a user-tier mod; does not establish that any of them works (none probed).
**Replicate verdicts:** r1=Verified (compound) · r2=Incorrect · r3=— · single-replicate detection of the defect
**Replicate annotations:** r2: "the declarations also document `allowManagedHooksOnly` (`D:3814-3815`, a user-tier plugin loads no hooks), a managed module's `plugin.register` refusal (`D:6938-6949`), and a seated sec-default answering a person's mod `{ deny }` (`D:4316`)".

**Evidence:** `claude-code.d.ts:3805-3822`, `:4290-4317`, `:6935-6951`

---

## Claim 3: 2c verdict: "a loaded mod outranks `permissions.deny` and every PreToolUse hook in `hooks/wiring.json`, the guard included"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:148`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the probe (a `--settings` deny rule and hook) and the declared chain order; does not establish, by probe, the user-settings or `wiring.json` case.
**Replicate verdicts:** r1=Mostly accurate · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r1+r2+r3: "the doc already hedges the user-settings case at `:144`; the verdict sentence needs the same qualifier".

**Evidence:** `S/bin/probe-deny.sh`, `docs/working/research-2026-12-15-mod-gap-probe.md:144`, `claude-code.d.ts:1895-1896`

---

## Claim 4: 2b: "refuted for default and acceptEdits modes on the file tools"; "Writes to `~/.claude/...` ... also prompt in default mode"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:116-118`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the native plant probe (acceptEdits, a project `.claude/` target, headless); does not establish default mode, `~/.claude` targets or interactive prompting.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Mostly accurate
**Replicate annotations:** r2+r3: "default mode and the `~/.claude`, cache and dev-mods targets are inferred; line 118 should match the narrower summary row".

**Evidence:** `S/bin/probe-plant.sh`, `S/probe-plant2.out`

---

## Claim 5: Disclosure: rubric C2 "✅ Fixed (d3d0c87b)"; summary "a personal claude.ai <tier> plan"

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:49`; rubric C2
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the tip against 27d7c4e4; does not establish whether the subscription type is sensitive.
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "the subscription type is still named at `:14` and `:49`; the pass-1 recommendation was to drop it too". r1+r3: "27d7c4e4 still holds the removed values (rubric A11)".

**Evidence:** `docs/working/research-2026-12-15-mod-gap-probe.md:14`, `:49`

---

## Claim 6: Rubric skipped-critics signal: "1 file, `docs/working/*.md` only"

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md:82`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-author
**Scope:** Covers `git diff --stat main...HEAD`; the skip decision itself still holds.
**Replicate verdicts:** r1=— · r2=— · r3=Stale · single-replicate detection
**Replicate annotations:** r1: "the rubric's `Commit:` line also predates later Status cells (out of scope there)". r3: "the diff is now 6 Markdown files".

**Evidence:** `git diff --stat main...HEAD`

---

## Claim 7: The dev-mods auto-enable sentence quoted from the plugin-authoring SKILL.md body

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:90`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Low
**Verification mode:** static
**Legibility-target:** for-author
**Scope:** Covers the on-disk skill files (the sentence is absent); the injected skill text is not on disk.
**Replicate verdicts:** r1=Unverifiable · r2=Unverifiable · r3=Verified (doc's own disclaimer)
**Replicate annotations:** r1+r2+r3: "the doc says the sentence is not on disk and quotes the session transcript; rubric A10 acknowledges it".

**Evidence:** `.../plugin-authoring/` (no match)

---

## Claim 8: Host paste, docker half (throwaway container, `{{.Image}}`, no network or mounts, root versus node)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:241-292`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers syntax, flags, the label (`cc-isolated.sh:620`), and the inner probe re-run under an outer heredoc; does not establish an end-to-end Docker run, or whether `runuser` keeps node's npm PATH.
**Replicate verdicts:** r1=Verified (inner) / Unverifiable (docker) · r2=Unverifiable · r3=Verified
**Replicate annotations:** r1+r2+r3: "no Docker in the sandbox". r2: "PATH for `node` under `runuser` is unestablished". r1+r3: "the `IN` block is byte-identical to `bin/node-probe.sh`; a re-run printed `session started: yes`, four LOADED and `== after`".

**Evidence:** `S/bin/node-probe.sh`, `S/node-probe-dryrun3.out`, `S/final/r1/node-probe-rerun.out`

---

## Claim 9: 2c probe evidence (envelope, denials s3/s4 only, canaries, marker-1) and declaration quotes (`:1895`, `:4298`, `:12719`, `:21038`, `:21041-21042`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:123-148`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the saved outputs and the declarations; does not establish whether the s2 hook ran (the doc says so).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "the `result:` block is reformatted, accurate but not byte-verbatim; the ceiling quote lowercases 'The'".

**Evidence:** `S/probe-deny.out`, `claude-code.d.ts` cited lines

---

## Claim 10: 2b tables (load table, 21 guard cells), native plant envelope, symlink layout

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:68-118`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the saved outputs, the guard source and a read-only `ls -ld`; does not establish a real symlink swap (the doc says inferred).
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "the guard TODO block starts at :457, one line before the cited :458".

**Evidence:** `S/probe-load*.out`, `S/probe-guard.out`, `S/probe-plant2.out`

---

## Claim 11: Container state and 2a (2.1.347, no `/etc/claude-code`, no sec-default, no hooks modules in the cache or synced folders)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:13-14`, `:36-61`
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers re-runs in this container; does not establish sec-default's seating rule.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r1: "this run lists `cc-plugin-easel`, consistent with the doc's note that the set varies".

**Evidence:** `claude --version`, `claude plugin list`, `ls -ld /etc`

---

## Claim 12: Follow-up premises (node-owned npm prefix, no auto-updater switch, linker ENTRIES and stderr warning, `postStartCommand`, `is_policy_file`, `--all-files`, `--safe-mode`)

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:194-225`
**Type:** Configuration / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the cited files and help text; does not establish any proposed control's effect.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "the `.py` cite `:141-153` points at the folder pruning, not the policy filter at `:37-53`". r1: "the only `DISABLE_AUTOUPDATER` hit is an allowlist entry in `cc-first-open.sh:24`".

**Evidence:** `devcontainer-config/Dockerfile:69-70`, `:379-411`; `devcontainer-config/link-claude-home.sh:50-61`; `hooks/claude-config-audit.sh:89-104`; `scripts/claude_config_audit.py:152-153`, `:219`

---

## Claim 13: Cost "about $0.014" over three real-login calls

**Location:** `docs/working/research-2026-12-15-mod-gap-probe.md:26`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers the three envelopes' `total_cost_usd`.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** none

0.00475945 + 0.0046618 + 0.00468798 = 0.01411.

**Evidence:** `S/probe-deny.out`, `S/probe-plant.out`, `S/probe-plant2.out`

---

## Claim 14: Rubric Status cells A1-A9, C1-C8 (Fixed) and author notes A10, A11

**Location:** `docs/reviews/code-review-rubric-2026-12-15-research-mod-gap-probe.md`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers each fix's presence in the doc at 293e1702 and the A10/A11 notes; C2 residue is Claim 5.
**Replicate verdicts:** r1=Verified · r2=Verified · r3=Verified
**Replicate annotations:** r3: "A10's claim that loading the skill starts a dev-mods watch is not on disk to check".

**Evidence:** `git show d3d0c87b`, `git show b6c2db39`

---

## Escalations

- `docs/working/research-2026-12-15-mod-gap-probe.md` item 1 and item 5 · r2 · addressee: security-reviewer · the "only binding control" framing overlooks `allowManagedHooksOnly` and a managed `plugin.register` refusal, which may change the follow-up's design (routed to the final security pass).

## Verdict stability

- Clusters: 14
- All reporting replicates agreed: 9 (Claims 1, 3, 9, 10, 11, 12, 13, 14, and Claim 7 apart from r3's reading of the disclaimer)
- Disagreed: 5. Claim 2 (r1=Verified (compound), r2=Incorrect), Claim 4 (r1=Verified, r2=Mostly accurate, r3=Mostly accurate), Claim 5 (r1=Verified, r2=Mostly accurate, r3=Verified), Claim 7 (r1=Unverifiable, r2=Unverifiable, r3=Verified), Claim 8 (r1 split, r2=Unverifiable, r3=Verified)
- Agreement rate: 9/14 (64%)
