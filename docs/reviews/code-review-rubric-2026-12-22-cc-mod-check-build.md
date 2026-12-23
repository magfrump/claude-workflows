Commit: 27c2635a
Loop closed at 27c2635a
Fact-check runs: 1, 3

# Code Review Rubric

**Scope:** main...HEAD on feat/cc-mod-check (pass 1 at c819b753: rows A1-A8, C1-C11; final confirming pass at 27c2635a: rows A9-A19, C12-C18) | **Reviewed:** 2026-12-22 | **Status: ✅ PASSES REVIEW** — single-sample review; absence of findings is not an attestation

Reports: code-fact-check-report, security-review, performance-review, api-consistency-review and tech-debt-triage-review, each `-2026-12-22-cc-mod-check-build.md`. The files hold the final pass; claim and finding numbers in rows A1-A8 and C1-C11 are those of pass 1, whose reports are in commit 27c2635a (named after the branch there).

---

## 🔴 Must Fix

None.

---

## 🟡 Must Address

| # | Finding | Domain | Severity | Source | Legibility-target | Considered overrides | Status | Author note |
|---|---|---|---|---|---|---|---|---|
| A1 | `test/scripts/cc-mod-check.bats:407`: the comment says a second copy of a Dockerfile step fails the test; it passed, even one writing the dead short id | Tests | Incorrect (high), test comment | Fact-check claim 30, tech-debt D1 | for-author | — | ✅ Fixed | a297e7fe; a second copy of each of the five steps now fails (run) |
| A2 | `guides/devcontainer-setup.md:400`: the exit 4 row says the control may still hold, but `admitted, did not run` means a mod got in | Docs | Mostly accurate; security Low | Fact-check claim 18b, security 1, tech-debt D2, API F2 | for-author | — | ✅ Fixed | a297e7fe |
| A3 | `guides/devcontainer-setup.md:484`: the egress profile and config hash are no longer the last layer | Docs | Stale | Fact-check claim 21 | for-author | — | ✅ Fixed | a297e7fe |
| A4 | `devcontainer-config/Dockerfile:551`: built-in mods still load; the comment says every unmanaged mod is refused | Docs | Mostly accurate | Fact-check claim 3 | for-author | — | ✅ Fixed | a297e7fe |
| A5 | `guides/devcontainer-setup.md:389`: an old container can still start when the build fails; what does not start is a session | Docs | Mostly accurate | Fact-check claim 17 | for-author | — | ✅ Fixed | a297e7fe |
| A6 | `test/scripts/cc-mod-check.bats:5`: the stub's PATH also held tools the script does not use | Tests | Mostly accurate | Fact-check claim 28 | for-author | — | ✅ Fixed | a297e7fe |
| A7 | `scripts/cc-mod-check.sh:94,133`: claude's stderr was printed raw, so a line of it could look like the script's own success line | API consistency | Inconsistent | API F1 | for-author | — | ✅ Fixed | a297e7fe: one line, control bytes replaced, tested. Bash's own "Killed" line stays; hiding it also hid the interrupt message |
| A8 | `devcontainer-config/Dockerfile:19`: the guide's version hold changes an argument above every heavy layer, so it rebuilds them all | Performance | Medium | Performance 1, tech-debt D3 | for-author | — | ✅ Fixed | a297e7fe: the guide says so. Moving the argument costs one full rebuild; noted for the dev cycle |
| A9 | `guides/devcontainer-setup.md:211`: managed settings that an account's organization sends replace the image's file without a warning, and the logged-out check still passes; the guide did not say so | Security | Medium | Security 1; fact-check claim 52 (verified against the vendor docs) | for-author | — | ✅ Fixed | 4365118b: the guide says so and names `/status`; also in the notes for the launch check |
| A10 | `guides/devcontainer-setup.md:400`: "treat it as `LOADED`" is wrong for the `--control` step, where a mod being let in is wanted | Docs | Incorrect (high), guide text | Fact-check claims 20, 21; security 2; tech-debt D2 | for-author | — | ✅ Fixed | 4365118b: one row per kind of run |
| A11 | `docs/working/research-2026-12-22-cc-mod-check-build.md:84,88`: the notes for the launch check asked it to match a message's text and never to do so | API consistency | Inconsistent | API F1 | for-author | — | ✅ Fixed | 4365118b: no text matching |
| A12 | `guides/devcontainer-setup.md:398`: exit 3 can also mean a missing, misspelled or unreadable file | Docs | Mostly accurate | Fact-check claim 19, security 2 | for-author | — | ✅ Fixed | 4365118b |
| A13 | `guides/devcontainer-setup.md:423`: the time limit edit also needs a commit and `install.sh` | Docs | Mostly accurate | Fact-check claim 26 | for-author | — | ✅ Fixed | 4365118b |
| A14 | `guides/devcontainer-setup.md:425`: a held version cannot pass "on `latest`", so the hold could never end as written | Docs | Mostly accurate | Fact-check claim 28, tech-debt D3 | for-author | — | ✅ Fixed | 4365118b |
| A15 | `scripts/cc-mod-check.sh:55`: a child of claude could still be writing when the temp dir goes | Docs | Mostly accurate | Fact-check claim 35 | for-author | — | ✅ Fixed | 4365118b: the comment now speaks of claude only |
| A16 | `test/scripts/cc-mod-check.bats:7`: only the verdict lines are copied from a real log, not the filler line | Tests | Mostly accurate | Fact-check claim 40 | for-author | — | ✅ Fixed | 4365118b |
| A17 | `test/scripts/cc-mod-check.bats:413`: a second control step written another way passes | Tests | Mostly accurate | Fact-check claim 42 | for-author | — | ✅ Fixed | 4365118b: the comment says what is counted; the good copy still guards the build |
| A18 | Research doc, lines 35, 43, 44, 72: four statements slightly too broad | Docs | Mostly accurate, loop record | Fact-check claims 12, 13, 15, 45 | for-author | — | ✅ Fixed | 4365118b |
| A19 | Commit c819b753 says eight changes to the sketch; a few smaller ones exist | Docs | Mostly accurate, loop record | Fact-check claim 44 | for-author | — | ✅ Fixed | a297e7fe in the research doc; the commit message stays |

---

## 🟢 Consider

| # | Finding | Source | Severity | Legibility-target | Considered overrides | Status |
|---|---|---|---|---|---|---|
| C1 | Guide exit 2 row and the exit 3 `--control` recovery were incomplete | API F2 | Minor | for-author | — | ✅ Fixed a297e7fe |
| C2 | `CLAUDE_CODE_REFRESH` lives only in the Dockerfile; a value in devcontainer.json would override it | API F3 | Minor | for-author | — | ✅ Fixed a297e7fe (comment) |
| C3 | The timeout variable and its extra 5 seconds were not in the guide or header | API F4 | Informational | for-author | — | ✅ Fixed a297e7fe |
| C4 | `# usage:` against the siblings' `# Usage:` | API F5 | Informational | for-author | — | ✅ Fixed a297e7fe |
| C5 | A refresh re-runs the elan layer, small only while `LEAN_TOOLCHAINS` is empty | Performance 2 | Low | for-author | — | ✅ Fixed a297e7fe (wording) |
| C6 | The check repeats per project per bless, about a second each | Performance 3 | Informational | for-orchestrator-synthesis | — | Acknowledged: accepted in the design |
| C7 | The verdict lapses when Claude Code updates itself after the build | Security 2 | Informational | for-orchestrator-synthesis | — | Split: unit 2 of the design (the launch check) |
| C8 | `--plugin-url`, synced plugins, dev-mods and a logged-in session are not exercised | Security 3 | Informational | for-orchestrator-synthesis | — | Acknowledged: watch Q-494 needs a logged-in observation |
| C9 | The script is on neither gate list | Tech-debt D4 | Advisory | for-orchestrator-synthesis | — | Split: listed for the dev cycle in the research doc |
| C10 | The verdict depends on debug-log wording | Tech-debt D5 | Advisory | for-orchestrator-synthesis | — | Acknowledged: fails as exit 4, guide says where to fix it |
| C11 | Commit c819b753 says the sketch changed in eight places; there are a few smaller ones | Fact-check claim 1 | Mostly accurate, loop record | for-author | — | ✅ Fixed a297e7fe in the research doc |
| C12 | Step 1 and the script say to retry a case that a retry cannot mend | API F2 | Minor | for-author | — | ✅ Fixed 4365118b in the guide; the script's line stays, since it points there |
| C13 | Each refresh re-runs the elan layer; moving the install below it would avoid that | Performance 2 | Low | for-author | — | Acknowledged: small while no toolchain is baked |
| C14 | The stall test takes over 2 s in a file marked fast | Performance 3 | Informational | for-author | — | Acknowledged: the waits are what it tests |
| C15 | Claude's words are not quoted inside the script's line | Security 3 | Informational | for-orchestrator-synthesis | — | Acknowledged: only on exit 4, and callers use the exit code |
| C16 | The live-verify list, too, lacks the script | Tech-debt D4 | Advisory | for-orchestrator-synthesis | — | Split: added to the research doc's list for the dev cycle (4365118b) |
| C17 | The managed JSON is inline in the Dockerfile | Tech-debt D5 | Advisory | for-orchestrator-synthesis | — | Acknowledged: move it with the roadmap item that adds hooks to that file |
| C18 | Docker's cache and stop-on-failure behaviour, and versions before 2.1.328, were not observed | Fact-check claims 2, 25, 46, 51 | Unverifiable | for-orchestrator-synthesis | — | Acknowledged: the first image build shows the former |

---

## ↩️ Considered Overrides

| Override (PR ref / Date) | Prior finding | Original → Override | Reason | This run's treatment |
|---|---|---|---|---|
| `fix/doc-drift-cycle1` / 2026-10-15 | No documented way to refresh the image's cached Claude Code layer (security 2) | 🟢 → Defer | A refresh path was out of scope | Resolved by this branch: the refresh argument and its guide section. |

---

## ✅ Confirmed Good

| Item | Verdict | Evidence | Source | Legibility-target |
|---|---|---|---|---|
| Of the spellings tried, only the long id in the file keeps the four planted mods out on 2.1.356 (stand-in directory) | ✅ Confirmed | `devcontainer-config/Dockerfile:565` — "cc-plugin-sec-default@builtin"; FC claim 6 (executed) | Fact-check | for-orchestrator-synthesis |
| The managed directory gets mode 0755 and the file 0444 in a `USER root` step, and no later instruction names either (instruction text; no image built) | ✅ Confirmed | `devcontainer-config/Dockerfile:567` — "chmod 0755 /etc/claude-code"; FC claim 47 (executed) | Security, fact-check | for-orchestrator-synthesis |
| The check script is mode 0555 before its first run (the payload step run on a copy) | ✅ Confirmed | `devcontainer-config/Dockerfile:536` — "-exec chmod 0555 {} +"; FC claim 49 (executed; ownership read only) | Security, fact-check | for-orchestrator-synthesis |
| The logged-out check tried no connection to any address | ✅ Confirmed | `scripts/cc-mod-check.sh:89` — "env -i PATH"; FC claim 33 (executed) | Fact-check | for-orchestrator-synthesis |

---

## ⚠️ Unverified Findings

All findings' evidence resolved.

---

## ⏭️ Skipped Core Critics

All core critics ran; no skips applied.

---

## 🧩 Composition check

| Cluster | File / lines | Fragments | Disposition |
|---|---|---|---|
| 1 | `guides/devcontainer-setup.md:389-412` | A2, A5, C1, C3 | distinct defects: each states its own fix |
| 2 | `devcontainer-config/Dockerfile:410-418` | A8, C2, C5 | distinct defects: each states its own fix |
| 3 | `test/scripts/cc-mod-check.bats:399-433` | A1 (claim 30, D1) | distinct defects: one defect, already stated whole |
| 4 | `guides/devcontainer-setup.md:396-427` (final pass) | A10, A12, A13, A14, C12 | distinct defects: each states its own fix |
| 5 | `guides/devcontainer-setup.md:196-216` (final pass) | A9 | distinct defects: one defect, already stated whole |

---

To pass review: all 🔴 items must be resolved. All 🟡 items must be either fixed or
carry a qualifying author note (a discoverable TODO or a concrete revisit trigger; see
"Qualifying author note" in `skills/code-review/references/rubric.md`). 🟢 items are optional.
