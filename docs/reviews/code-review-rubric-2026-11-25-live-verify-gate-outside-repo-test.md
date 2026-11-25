Commit: 6e1f05f0

# Code Review Rubric

**Scope:** test/live-verify-gate-outside-repo, 33237cf9...6e1f05f0 (`test/hooks/live-verify-gate.bats`: ten new cases and their helpers; one research doc; the hook is not changed) | **Reviewed:** 2026-11-25 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

How the loop ran. Three iterations, the cap. No pass found a red, and no pass found anything wrong in what the cases assert; the findings were about what the doc and the comments claim and about one command the doc proposed. The last fixes (f3eccbcf) were checked by the fix-drift check only: a fourth pass is not allowed, and every amber row below is fixed, split or immutable.

- **Iteration 1 of 3** (loop pass, full scope at 6291ddf8). One code-fact-check run (opus, k=1): 44 claims, 34 Verified, 1 Incorrect (medium confidence, a doc line), 7 Mostly accurate, 2 Unverifiable. Security and performance critics (opus), in parallel: security 2 Medium, 5 Low, 1 Informational; performance 1 Low, 2 Informational. Fixes: f2505603.
- **Iteration 2 of 3** (full pass at dcbd5329, full scope, no `--loop-pass`). Three code-fact-check replicates (opus, one identical brief): 62, 55 and 55 claims; all three rated the same commit-message line Incorrect (A14) and the same three wordings Mostly accurate (A9 to A11); two more Mostly accurate came from one replicate each (A12, A13), and one from one replicate did not survive the evidence check (U1). Verdicts differed on 5 of about 55 clusters. Security and performance critics: security 3 Medium, 1 Low, 3 Informational; performance 2 Low, 2 Informational. Fixes: 6e1f05f0.
- **Iteration 3 of 3** (loop pass over the fix commit, dcbd5329..6e1f05f0). One fact-check run (k=1): 48 claims, 40 Verified, 2 Incorrect (doc lines), 5 Mostly accurate, 1 Unverifiable. Security and performance critics on the same range: security 2 Medium, 3 Low, 2 Informational; performance 1 Low, 2 Informational. Fixes: f3eccbcf.

Stuck-loop signal, and the choice made. The watch command the doc proposed drew findings at the same place in all three iterations (A2, then C13 and C14, then A19): each fix closed the faults found and the next pass found others. The deeper read: a detector written as a shell command in a doc has no tests, so review is its only check. The structural fix (a tested script) is outside this brief's paths, and no finding on it was a red. Choice: `split`. The command is removed from the doc, which now lists what the script must do; the script is a tracked item in the research doc's "For the dev cycle" section and in the handoff marker, for the cycle to brief.

Reports came back as the agents' final messages; the agents wrote no files in the repository. The routed endorsement claims were not put through the submitted-claims check, because no Confirmed Good row is claimed. Tokens: iteration 1 about 400k (fact-check 178k, security 116k, performance 106k); iteration 2 about 886k (fact-check 208k, 222k and 215k, security 125k, performance 116k); iteration 3 about 413k (fact-check 189k, security 116k, performance 108k).

---

## 🔴 Must Fix

Issues that must be resolved before merge. Draft cannot pass review with any red items
unresolved.

| # | Finding | Domain | Severity | Source | Location | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|---|---|
| — | none | | | | | | | |

---

## 🟡 Must Address

Issues that must be fixed or acknowledged by the author with justification for why they
stand. "Doc" is `docs/working/research-2026-11-25-live-verify-gate-outside-repo-test.md`; "suite" is `test/hooks/live-verify-gate.bats`. Line numbers are those of the commit each iteration reviewed.

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | The doc's "Plan (as carried out)" listed the brief's status line as done; the branch had not changed it (doc `:227`) | Docs | Incorrect (medium confidence) | Iteration 1, fact-check claim 32 | for-author | — | ✅ Fixed in f2505603 | The step now says the status line changes in the branch's last change. |
| A2 | The proposed watch command under-reported: exact pathspecs miss prefix siblings the hook gates, either trailer satisfied either set, the trailer's name anywhere in the body counted, and a fixed `--since` date re-printed the same commits (doc `:156-159`) | Docs, detector | Medium | Iteration 1: security 1; fact-check claim 23 (Mostly accurate); performance 1 (Low) | for-orchestrator-synthesis | — | ✅ Fixed in f2505603 | Rewritten then; see A19 for what became of the command. |
| A3 | The bypass table's "covered by a landing check: yes" left out commits made straight on main, called the option [2] where section 6 calls it [4], and had no family for the hook not running at all (doc `:169-186`) | Docs | Mostly accurate / Low | Iteration 1: fact-check claim 25; security 7 | for-author | — | ✅ Fixed in f2505603 | Column reads "build-loop branches", both numbers are named, family P added. |
| A4 | "The same guard as test/hooks/log-usage.bats": there the variable prefixes the left side of a pipe and never reaches the hook (doc `:208`; suite `:511`) | Docs, test comment | Mostly accurate | Iteration 1: fact-check claims 28, 38b | for-author | — | ✅ Fixed in f2505603 | The suite's comment no longer cites log-usage.bats; the doc lists that suite's defect for the dev cycle. |
| A5 | "Measured, dropped" was quoted as the 2026-11-19 research doc's words; it is the roadmap's phrase (doc `:209`) | Docs | Mostly accurate | Iteration 1: fact-check claim 29 | for-author | — | ✅ Fixed in f2505603 | Attributed to the roadmap. |
| A6 | The suite header said the section's cases "say so in their names"; the four controls did not, and read as a contract (suite `:24-27`, `:569-590`) | Test naming | Mostly accurate / Low | Iteration 1: fact-check claim 34; security 5 | for-author | — | ✅ Fixed in f2505603 | Control names carry "(today only because the hook sees no gated file)". |
| A7 | "Each gap case first runs the same command with the hook inside REPO, where it must block": the wrong-index case's in-repository run must pass (suite `:490-491`) | Test comment | Mostly accurate | Iteration 1: fact-check claim 37 | for-author | — | ✅ Fixed in f2505603 | Comment says "do what the header promises". |
| A8 | A bypass family was missing: the trailer's name anywhere in the command satisfies the hook (`hooks/live-verify-gate.sh:176`) | Docs, gate design input | Medium | Iteration 1: security 2 (executed; re-run by the author) | for-orchestrator-synthesis | — | ✅ Fixed in f2505603 | Family O and a probe row added. The hook is not changed (out of the brief's scope). |
| A9 | "One unquoted word, the only form the hook's pattern reads after `-C`": a quoted path with no blank is read too; the limit is a blank in the path, and it touches the `-C` cases only (suite `:497-499`; doc `:63`) | Test comment, docs | Mostly accurate | Iteration 2: fact-check, all three replicates; security 6 | for-author | — | ✅ Fixed in 6e1f05f0 | Reworded in both places. |
| A10 | The H1 and H2 "success:" lines were abridged without saying so (doc `:110-111`) | Docs | Mostly accurate | Iteration 2: fact-check, all three replicates | for-author | — | ✅ Fixed in 6e1f05f0 | Marked "in part", naming what is left out. |
| A11 | The timings in "Seen, not acted on" were from a loaded machine and were stated flat (doc `:210`) | Docs | Mostly accurate | Iterations 2 and 3: fact-check (all three replicates; claim 33); performance 4 | for-author | — | ✅ Fixed in f3eccbcf | Now a range that names load. |
| A12 | "From a shell that sits in another checkout" is not always true of the orchestrator (suite `:483-484`) | Test comment | Mostly accurate | Iteration 2: fact-check r2 only | for-author | — | ✅ Fixed in 6e1f05f0 | "Often"; the doc's Answer says where each shell sits, citing the skill. |
| A13 | The plan credited 3318df5c with helpers that came in f2505603, and "about 170 lines" was that commit's size, not the branch's (doc `:245`, `:249`) | Docs | Mostly accurate | Iteration 2: fact-check r3 only | for-author | — | ✅ Fixed in 6e1f05f0 | The plan says which commit added what. |
| A14 | f2505603's commit message says "Size: 205 code lines against main"; the count at that commit is 189 | Commit message | Incorrect (high confidence, a message only) | Iteration 2: fact-check, all three replicates | for-author | — | Accepted-immutable: commit f2505603's message | `[auto: code-review]` the message cannot be edited without rewriting the branch, which the loop may not do; dcbd5329's message and the doc's review record give the right figure. The estimate was written before the count was run. |
| A15 | The wrong-index case's message would tell a fixer to accept a hook that merely stops looking at commits naming a directory, and no case pinned `cd SUBDIR && git commit` inside the hook's own repository (suite `:513-533`) | Tests | Medium | Iteration 2: security 1 (executed) | for-author | — | ✅ Fixed in 6e1f05f0 | A tenth case pins the subdirectory forms; the message tells the two changes apart. Checked against a fail-open mutant: the wrong-index case and the tenth case fail. The critic's extra arm for the wrong-index case was not added: the "not seen" cases with a clean second repository are that arm, and the message points at them. |
| A16 | The orchestrator's prescribed commit form (`git -C WT -c commit.gpgSign=false commit …`, `skills/dev-cycle/SKILL.md:1033`) is unseen whatever the directory; the doc put every miss down to directory and staging | Docs, gate design input | Medium | Iteration 2: security 2 (executed); fact-check r1 escalation | for-orchestrator-synthesis | — | ✅ Fixed in 6e1f05f0 | Stated in the Answer, section 5, the owner question and family F. |
| A17 | A gated file whose name git prints quoted is unseen under default config; the table filed it under planted config (doc `:226`) | Docs, gate design input | Medium | Iteration 2: security 3 (executed; re-run by the author) | for-author | — | ✅ Fixed in 6e1f05f0 | Family Q; f3eccbcf adds the names quoted under any config (A23). |
| A18 | "Its own path check confirms the floor reading when it writes the brief": no such check exists; the merge gate applies the floor when the branch is checked (doc `:140`) | Docs | Incorrect (medium confidence) | Iteration 3: fact-check claim 17; security 5 (Low) | for-author | — | ✅ Fixed in f3eccbcf | The sentence now names the merge gate. The wrong clause was added in 6e1f05f0 while answering an Unverifiable verdict. |
| A19 | The reworked watch command printed "checked up to …" when its scan had not run (a mistyped cursor, a missing `main`), so the cursor could move past unread commits; it also read its patterns from the checkout, not from main (doc `:166-182`) | Docs, detector | Medium | Iteration 3: security 1 (executed) and 2; fact-check claim 24b (Incorrect); performance 1 (Low, reproduced) | for-orchestrator-synthesis | — | Split: a roadmap item for the dev cycle to file from the handoff marker, "a tested script for the watch's check" (also in the doc's "For the dev cycle" section) | Third iteration with findings on this command (A2, C13, C14, A19). The command is removed in f3eccbcf; the doc lists what the script must do, from all three passes' findings. Revisit trigger: reopen if the watch is filed in `docs/working/watching.md` with a check that is not that tested script. |
| A20 | "Two older cases that pass a `-F` file under the temp root fail": three older cases pass such a file and two of them fail (doc `:64`, `:221`) | Docs | Mostly accurate | Iteration 3: fact-check claim 11 | for-author | — | ✅ Fixed in f3eccbcf | "Two of the three". |
| A21 | "Eight separate cases plus two … each maps to one table row": the tenth maps to no row, and the two added cases loop over two forms (doc `:137`) | Docs | Mostly accurate | Iteration 3: fact-check claim 16 | for-author | — | ✅ Fixed in f3eccbcf | Reworded. |
| A22 | The header brief's one-sentence description of which commits the hook sees left out unseen spellings and `-a` (doc `:162`) | Docs | Mostly accurate / Low | Iteration 3: fact-check claim 22; security 3 | for-orchestrator-synthesis | — | ✅ Fixed in f3eccbcf | The goal no longer restates the pattern in prose; it points to section 5 and the families and names three things the header must say at the least. |
| A23 | Family Q: the fact-check said pinning `core.quotePath=false` would also do; the security critic showed names with a `"`, a tab or a backslash are quoted under any config (doc `:206`) | Docs | Mostly accurate / Informational | Iteration 3: fact-check claim 31; security 6 (executed; re-run by the author) | for-author | — | ✅ Fixed in f3eccbcf | The row names those names and keeps `-z` as the fix. |

---

## 🟢 Consider

Advisory findings from contextual critics, single-critic suggestions, and improvement
opportunities. Not required to pass review.

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | A temp root with a blank in its path broke the fixture: some cases passed for a wrong reason | Iteration 1: security 3 (executed) | Low | for-author | — | Fixed in f2505603: the fixture fails all nine cases with a message naming the reason. |
| C2 | No case pins the `-F FILE` half; the gap helper's message promised the file's name | Iteration 1: security 4 (traced) | Low | for-orchestrator-synthesis | — | Fixed in f2505603 for the message. Acknowledged for the cases: today no `-F` case can tell the two apart; the doc's fix brief asks for them. Revisit trigger: any change that makes the hook follow `-C` or `cd`. |
| C3 | The owner question said the launcher's receipt "still refuses it at run time"; the launcher probes an unverified config and refuses only one that fails | Iteration 1: security 6 | Low | for-orchestrator-synthesis | — | Fixed in f2505603. |
| C4 | The candidate list had no loud-but-not-blocking option; the `cwd`-field candidate was pruned on an unverified fact | Iteration 1: security 8; fact-check claim 18 (Unverifiable) | Informational | for-orchestrator-synthesis | — | Fixed in f2505603: candidate [11] listed; the field's content marked assumed. |
| C5 | The four no-repository cases built a second repository they never used | Iteration 1: performance 2 | Informational | for-author | — | Fixed in f2505603: `norepo_dir` and `other_repo`. |
| C6 | Fixture commits read the caller's global git config (predates the branch) | Iteration 1: performance 3 | Informational | for-author | — | Won't-Fix here. Reason (the override log cannot be edited on a self-merge branch): predates the branch and is outside the brief's goal; listed in the doc's "Seen, not acted on". |
| C7 | The live dry run in the real harness (doc section 3) could not be re-run by a reviewer | Iterations 1 and 2: fact-check (Unverifiable) | Low | for-orchestrator-synthesis | — | Acknowledged: the doc marks the conclusion as inferred and says why there is no positive control. |
| C8 | `test/hooks/log-usage.bats:162,183`: the ceiling never reaches the hook under test (outside this branch) | Iteration 1: fact-check escalation | Low | for-orchestrator-synthesis | — | Won't-Fix here. Reason: another suite's defect, outside the brief's goal; listed in the doc's "Seen, not acted on". |
| C9 | The file's wall time grew; the `fast` tag already did not fit one older case | Iterations 1 to 3: performance | Informational | for-orchestrator-synthesis | — | Acknowledged: about 1.4 s for the nine cases and about 0.7 s more for the later additions, serially; the tag question is listed for the dev cycle. |
| C10 | The owner table left out each option's uncovered remainder | Iteration 2: security 4 | Low | for-orchestrator-synthesis | — | Fixed in 6e1f05f0; f3eccbcf adds that the watch's check is still to be written. |
| C11 | The controls had no positive arm, so they passed in a broken environment | Iteration 2: security 5 | Informational | for-author | — | Fixed in 6e1f05f0: `trailer_passes_in_repo`. |
| C12 | The watch took any line starting with the trailer's name for the trailer | Iteration 2: security 7 | Informational | for-author | — | Fixed in 6e1f05f0 as a stated limit; carried into the script's requirements in f3eccbcf. |
| C13 | The watch's cursor rule could re-print commits and skip ones that landed mid-run | Iteration 2: performance 1 (measured) | Low | for-orchestrator-synthesis | — | Fixed in 6e1f05f0; see A19. |
| C14 | The watch's "patterns not read" guard did not stop the loop | Iteration 2: performance 2 (run) | Low | for-orchestrator-synthesis | — | Fixed in 6e1f05f0; see A19. |
| C15 | The watch started about five processes per commit where one `git log` pass would do | Iterations 2 and 3: performance | Informational | for-author | — | Fixed in f3eccbcf by removal; the requirements name the one-pass form. |
| C16 | With a blank in the temp root's path, two older `-F` cases fail (predates the branch) | Iteration 2: fact-check, all three replicates; security 6 | Informational | for-orchestrator-synthesis | — | Won't-Fix here. Reason: the hook's own `-F` reader, outside the brief's scope; listed in "Seen, not acted on". |
| C17 | That `hooks/live-verify-gate.sh` is off the self-merge floor: one replicate could not run the floor outside the gate (two verified it) | Iteration 2: fact-check r2 (Unverifiable) | Low | for-orchestrator-synthesis | — | Acknowledged: the doc says the merge gate applies the floor when a branch is checked (A18). |
| C18 | The tenth case called ignoring a relative SUBDIR "right" without saying it depends on the hook and the shell starting in the same directory | Iteration 3: security 4 | Low | for-author | — | Fixed in f3eccbcf: the comment and the doc state the condition; the fix brief says a relative DIR is the shell's to resolve. |
| C19 | The wrong-index case's message assumed all four "not seen" cases move together | Iteration 3: security 7 | Informational | for-author | — | Fixed in f3eccbcf: the message speaks per command form. |
| C20 | "About 7 seconds for 1,243 commits" depends on load | Iteration 3: fact-check claim 27 (Unverifiable) | Low | for-orchestrator-synthesis | — | Fixed in f3eccbcf by removal. |

---

## ↩️ Considered Overrides

No prior overrides matched this diff.

---

## ✅ Confirmed Good

None claimed. Over the three iterations the critics routed endorsement claims (argv-safe helpers, payloads built with `jq --arg`, the controls and the tenth case catching an over-blocking or fail-open change, no temp files left, no shared state under parallel runs, no timing assertions, the launcher sentence). They stay pending execution verification. Several were in fact exercised by the fact-check runs (the mutants, the blank-path and inside-a-repository runs), which is recorded in the iteration notes above, not as attestations.

---

## ⚠️ Unverified Findings

| # | Finding | Source | Cited location | Why unverified |
|---|---|---|---|---|
| U1 | "Only `guides/devcontainer-setup.md` describes the hook; `guides/cc-isolated-usage.md` only lists it under Relevant paths" | Iteration 2: fact-check r2 (Mostly accurate) | doc `:158` | Contradicted at the cited file: `guides/cc-isolated-usage.md:948-950` reads "The repo-side half of the same gate is `hooks/live-verify-gate.sh`: a `git commit` that includes any manifest-hashed file under `devcontainer-config/` is blocked unless its message carries a `Live-verified:` trailer". The doc's "two guides that describe it" stands. |

---

## ⏭️ Skipped Core Critics

| Critic | Reason | Signal |
|---|---|---|
| api-consistency-reviewer | No public surface touched (all three iterations) | `git diff --stat 33237cf9...6e1f05f0` lists one bats file and docs under `docs/working/` and `docs/reviews/`; no fact-check claim in its domain |

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | doc, the watch command (iteration 1 `:156-159`) | fact-check 23, security 1, performance 1 | distinct defects: pathspecs, either-trailer, no cursor; each fragment names its own fix |
| 2 | doc, the bypass table (iteration 1 `:169-186`) | fact-check 25, security 7, security 2 | distinct defects: a column's scope and two missing families |
| 3 | suite, the controls (iteration 1 `:565-595`) | fact-check 34, security 5, security 4 | distinct defects: 34 and 5 are one naming point (A6); 4 is the unpinned `-F` half (C2) |
| 4 | doc, the watch command (iteration 2 `:159-170`) | security 7, performance 1, performance 2, performance 3 | distinct defects: prose-line match, cursor, guard, process count |
| 5 | doc, the watch command (iteration 3 `:166-182`) | fact-check 24b, security 1, security 2, performance 1 | distinct defects (tip guard, unchecked scan, patterns from the checkout); together with clusters 1 and 4 they are the stuck-loop signal recorded above, which is a statement about the artifact, not a composed defect |
| 6 | doc, family Q (iteration 3 `:206`) | fact-check 31, security 6 | distinct: the two disagree, and the security critic's probe settles it (A23) |

---

## Fix-drift check

`scripts/lite-review.py --mode fix-drift` after each fix commit:

- 6291ddf8..f2505603: 3 findings, all Low `unverified claim` (the doc cites `cc-isolated.sh`'s "BLESSED IS NOT VERIFIED" header and `is_verified_live` note, hook line 176, and `log-usage.bats` lines 162 and 183). Each checked against the file and holds.
- dcbd5329..6e1f05f0: 5 findings, all Low `unverified claim` (the orchestrator's commit form in `skills/dev-cycle/SKILL.md`, line 65's handling of `-c`, the header's line range, the `-F` reader, the pattern after `-C`). Each checked against the file and holds.
- 6e1f05f0..f3eccbcf: 1 finding, Low `unverified claim` (d5fa26c1 as the commit that listed `cc-verify.sh`, dated 2026-10-20, and no gated commit from there to 33237cf9 lacking its trailer). Checked: `git log -S cc-verify -- hooks/live-verify-gate.sh` gives d5fa26c15 of 2026-10-20, and the scan over that range printed no commit in the author's run and in four reviewers' runs.

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
