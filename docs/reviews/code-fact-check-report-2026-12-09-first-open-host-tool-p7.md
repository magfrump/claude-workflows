Commit: 5fd11eaa

# Code Fact-Check Report

**Repository:** claude-workflows (branch `feat/first-open-host-tool`)
**Scope:** full branch, `git diff refs/heads/main...HEAD -- . ':!docs/reviews'`, and commit 5fd11eaa's message. Review-fix loop pass 7, the fact-check-only confirming pass the owner chose in Q-449 [3]. Merged from `code-fact-check-report-2026-12-09-first-open-host-tool-p7-r1.md`, `-p7-r2.md` and `-p7-r3.md` (all `Commit: 5fd11eaa`), most severe verdict wins. Only the claims that are not Verified in every replicate are carried here; the replicate reports hold the Verified ones.
**Checked:** 2026-12-09
**Total claims checked:** 26 (r1), 22 (r2), 19 (r3); 6 merged clusters below are not Verified
**Summary:** 0 incorrect, 2 mostly accurate (code-facing), 1 mostly accurate (residue), 2 stale (research doc), 1 unverifiable
**Commit:** 5fd11eaa
**Replication:** k=3

---

## Claim 1: "skills, subagents, commands and workflows ... all count"

**Location:** `devcontainer-config/cc-first-open.sh:13-14`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the case arms' order for files under `.claude/{skills,agents,commands,workflows}/`; does not establish whether Claude Code loads a nested `.claude/` inside a skill directory.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Mostly accurate
**Replicate annotations:** r1+r3: "the rules/CLAUDE.md arm (`:263`) comes before the skills arm (`:264`), so `.claude/skills/a/.claude/rules/x.md` or `.claude/skills/a/.claude/CLAUDE.md` is listed, not counted, not digested; an edit to it leaves an acknowledged checkout's settings on, even when SKILL.md runs it through a `` !` `` line" · r1+r3: "fix: qualify the clause, or put the tree arms first"

**Evidence:** r1 probe rows `.claude/skills/a/.claude/rules/x.md` -> `state=on nconf=0`; r3 ran the case patterns verbatim over path strings.

---

## Claim 2: "it reads the checkout with plain file reads, find and jq"

**Location:** `devcontainer-config/cc-first-open.sh:8-9`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what the check reads; settings stay off in the case found.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Mostly accurate · r2=Verified · r3=Verified
**Replicate annotations:** r1: "the import grep at `:275` also reads an instruction file's link target outside the checkout and lists its `@` tokens (`imports @~/secret`); `fo_linked` refuses the link, so settings stay off" · single-replicate detection

**Evidence:** r1 probe row "CLAUDE.md -> outside".

---

## Claim 3: "links under .claude, linked instruction files and non-regular files all count"

**Location:** `devcontainer-config/cc-first-open.sh:14-15`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** static
**Scope:** Holds for devices, FIFOs and sockets; not for a link at an advisory name.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Verified · r2=Mostly accurate · r3=Verified
**Replicate annotations:** r2: "a link at `.gitattributes`, `.gitmodules`, `.lfsconfig`, `.vscode/tasks.json` or `.envrc` is not counted (the residue rubric C22 recorded)" · single-replicate detection

**Evidence:** `devcontainer-config/cc-first-open.sh:247-249`, advisory arms `:276-283`.

---

## Claim 4: research doc size line "800 after the final-pass fixes (397 and 403)"

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:26`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** executed
**Scope:** The 800 total holds; the split is 396 + 404 at 5fd11eaa.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=—
**Replicate annotations:** none

**Evidence:** `git diff --numstat refs/heads/main...HEAD` at 5fd11eaa.

---

## Claim 5: the "Cap decision: escalate" section (A19, A20 open; merge at 3b73e745; no fix until the owner answers)

**Location:** `docs/working/research-2026-12-09-first-open-host-tool.md:75-90`
**Type:** Reference
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** The doc has no record of Q-449 [3], 5fd11eaa or pass 7.
**Legibility-target:** for-author
**Replicate verdicts:** r1=Stale · r2=Stale · r3=Stale
**Replicate annotations:** none

**Evidence:** commit 5fd11eaa changes only the two code files.

---

## Claim 6: what `--setting-sources user` drops inside Claude Code 2.1.336

**Location:** `devcontainer-config/cc-first-open.sh:9-12`
**Type:** Reference
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** The tool sets `FO_CLAUDE=(--setting-sources user)` when off; what Claude Code does with it needs a live session (12-04 doc §1 records the probe).
**Legibility-target:** for-orchestrator-synthesis
**Replicate verdicts:** r1=Unverifiable · r2=— · r3=—
**Replicate annotations:** none

**Evidence:** `devcontainer-config/cc-first-open.sh:345-353`.

---

## Claims Requiring Attention

- Mostly accurate: Claim 1 (arm order, a digest gap; fixed after this pass), Claim 2, Claim 3 (header wording).
- Stale: Claims 4, 5 (research doc).
- Verified in all three replicates: the A19, A20 and C22 fixes; the locale test kills the plain-`local` mutant (r1, r2, r3 by execution); 25/25 under four locale settings; 800 changed code lines; "NOT YET WIRED".

## Escalations

None. No replicate named a critic; Q-449 [3] runs no critics.

## Verdict stability

Clusters carried here: 6. All reporting replicates agreed on Claims 4, 5 and 6. Disagreed: Claim 1 (r1, r3 Mostly accurate; r2 Verified), Claim 2 (r1 only), Claim 3 (r2 only). The remaining clusters (about 17) were Verified by every replicate that reported them. Agreement about 20 of 23.
