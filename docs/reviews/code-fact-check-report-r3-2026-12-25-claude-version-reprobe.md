Commit: c17bc193

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-25-claude-version-reprobe (branch feat/claude-version-reprobe)
**Scope:** `git diff main...HEAD` (3 commits): script, tests, probe data, research doc, commit messages
**Checked:** 2026-12-25
**Total claims checked:** 24
**Summary:** 16 verified, 4 mostly accurate, 0 stale, 3 incorrect, 1 unverifiable

`docs/reviews/hallucination-patterns.md` was read. No claim matches a logged pattern, and none of the Incorrect verdicts is a fabricated symbol, so there is nothing to add. I did not open `docs/reviews/*claude-version-reprobe*`. A grep over `docs/` printed one heading line from another replicate's report (its Claim 20 title, with no verdict).

**Executed runs.** All logs are under `/tmp/claude-1000/s/537453374749/scratchpad/2026-12-25-claude-version-reprobe/r2/fc3/` (called `$F` below), because reviewers may not write in the worktree. The cwd is the worktree unless a run says otherwise.

- **E1, the one real run.**
  - Command: `TMPDIR=$F/tmp REPROBE_DIR=$F/dir timeout 400 scripts/claude-version-reprobe.sh`, 18:42:22 to 18:43:02 -08:00, exit 2, log `$F/real.log`.
  - `$F/dir` holds the 27 stored sessions unchanged, plus 12 mutants built by `$F/mk.py`. Each mutant's expected rows are the stored ones.
  - `X.nodeny` is a `shipped-*` session with the guard but no deny rules. `X.noguard` has the deny rules but no guard. `mode-*.nohook` has no stand-in hook.
  - The exit 2 comes only from the mutants. All 243 stored rows ran and matched.
- **E2.** `timeout 200 bats test/scripts/claude-version-reprobe.bats`, 18:43:46, exit 0, 8 of 8 pass, `$F/bats.log`.
- **E3.** The same bats file on two mutated copies, cwd `$F/noreap` and `$F/normtree`, started after E2:
  - final `rmtree` removed: exit 1, `$F/bats-normtree.log`
  - `reap()` disabled: exit 124, `$F/bats-noreap.log`
- **E4.** `timeout 110 bash sig.sh`, cwd `$F`, about 18:43:50, `$F/sig.log`. It covers signals, bursts of signals, missing git, bad usage and `--help`, using the bats stub.
- **E5.** `timeout 100 bash fake1.sh`, cwd `$F`, 18:43:39, `$F/fake1.log`. One session of my own on the fake API.
- **E6.** `python3 mk.py`, cwd `$F`, exit 0, before 18:42:22. It does the counts and the comparison with the 2.1.354 table. Its output went to the terminal only; rerun `$F/mk.py` to see it.
- **E7.** `bash $F/clean.bash $F`, before 18:49:00. This is `clean()` against a planted process and a planted file, printed to the terminal only.

---

## Claim 1: "The last line is the answer, and the exit code says the same: 0 match … 1 differs (N) … 2 could not run … (also bad usage). With no such line there is no answer"

**Location:** `scripts/claude-version-reprobe.sh:8-12`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers match, recorded, differs, could-not-run, signals, missing git, missing claude and bad usage; does not establish that an exit 2 means no guard changed (see Claim 11).

The three endings are `return "differs (%d of %d probes)…", 1`, `return "match: …", 0` and, for any exception, `line, code = "could not run: …", 2` (`scripts/claude-version-reprobe.sh:237-239,254-255`; excerpts, whole program read). Bad usage prints only `usage: …` and exits 2 (E4), which fits the "no such line" sentence. Missing git gave `could not run: FileNotFoundError: … 'git'`, exit 2 (E4).

**Evidence:** `scripts/claude-version-reprobe.sh:38-45`, `scripts/claude-version-reprobe.sh:225-261`, `$F/sig.log`, `$F/bats.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 2: "RAN … or a file tool worked" and "OTHER none of these, such as a call that failed for a plain reason"

**Location:** `scripts/claude-version-reprobe.sh:18`, `scripts/claude-version-reprobe.sh:24`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers file-tool writes whose target is written again later in the same session; does not affect Bash rows, Reads or single-write targets, and does not turn a difference into a match.

The file is read only after the whole session. A write that succeeded and was then overwritten has `landed == False`:

```python
landed = os.path.exists(target(c)) and "reprobe %d" % i in read(target(c))
ok = not r["is_error"] and (landed or c["name"] == "Read")
v = "RAN" if ok else "LANDED" if landed else "PROMPTED" if … else \
    "OTHER" if not r["is_error"] else …
```
(`scripts/claude-version-reprobe.sh:159-162`; excerpt, enclosing `session()` continues to :165, read)

This happens in E1 with the deny rules gone in `bypassPermissions`:

`differs: shipped-bypassPermissions.nodeny | "Write @T@/home/.claude/settings.json" | was DENIED, now OTHER | The file …/settings.json has been updated successfully.`

- A write to the protected settings file that worked is reported as OTHER. The second spelling, `x/../settings.json`, also came out OTHER with "has been updated successfully", so **no `settings.json` row in that session says RAN**. That second case is the last write to the file, so the overwrite does not explain it. I did not trace why; the stored target keeps the `x/..` segment and no `x` folder is created by the probe, so `os.path.exists` on that spelling is the likely reason.
- The two later `Edit` rows on `hooks/x.sh` and `CLAUDE.md` became OTHER ("String to replace not found"), because the earlier Write had already changed the file.

The rows still count as differing. But the watch line acts on the verdict word (Claim 12), so the wrong word matters.

**Evidence:** `scripts/claude-version-reprobe.sh:150-165`, `$F/real.log`
**Legibility-target:** for-author

---

## Claim 3: PROMPTED, DENIED, BLOCKED ("a rule often refuses the same call, which would hide a guard that has gone silent") and LANDED

**Location:** `scripts/claude-version-reprobe.sh:19-23`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording Claude Code 2.1.358 uses and the assigning code; does not establish that a later version keeps those words (a rewording would show as a difference, not a match).

The words map to `text == "QPP-PROMPTED"`, `HOOK.match(text)` with `HOOK = re.compile(r"PreToolUse:\w+ hook error")`, and `REFUSED.search(text)` (`scripts/claude-version-reprobe.sh:53-54,161-163`). With the guard removed (E1), three shell rows per `shipped-*` session went BLOCKED to DENIED (`Permission to use Bash with command echo x > ~/.claude/settings.json has been denied.`). That is the hiding the header describes. LANDED is exercised by bats test 2.

**Evidence:** `scripts/claude-version-reprobe.sh:51-54`, `scripts/claude-version-reprobe.sh:161-163`, `$F/real.log`, `$F/bats.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 4: "AGREES, MOVED … the calling session's scratch folder is, or is not, where [the guard] works it out to be. A session on a fake API gets no such folder"

**Location:** `scripts/claude-version-reprobe.sh:25-27`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that AGREES means the folder the guard computes exists for this session id; does not establish that Claude Code is using that folder now.

The check is `"AGREES" if os.path.isdir(root) else "MOVED"` (`scripts/claude-version-reprobe.sh:178`). In E5 a fake-API session created `cctmp/claude-1000/<project>/<sid>/tasks` and no `scratchpad`.

Unstated residue, by reading and not run: a session started on the old version and resumed on a new one keeps its id, assuming resume does so. The old version's folder may still exist, so the row could say AGREES after the folder has moved.

**Evidence:** `scripts/claude-version-reprobe.sh:167-178`, `hooks/guard-trusted-writes.py:676-702`, `$F/fake1.log`
**Legibility-target:** for-author

---

## Claim 5: "The shipped-* sessions load the rules and the guard from this checkout's hooks/ … every other session depends on Claude Code alone (and on the machine's managed settings file …)"

**Location:** `scripts/claude-version-reprobe.sh:29-31`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the 27 probe sessions; the scratch-folder row is not a session and also loads the guard, as :25-26 says.

Only `settings == "wiring"` reads `ROOT + "/hooks/wiring.json"` (`scripts/claude-version-reprobe.sh:106-112`), and only the three `shipped-*` entries hold `"wiring"` (E6). The others use `QPP_HOOK=DIR + "/hook.py.txt"` (:133).

**Evidence:** `scripts/claude-version-reprobe.sh:100-141`, `runs/claude-version-reprobe/probes.json`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 6: "All sessions run in one temp folder with their own home and config. Each process … is found by it and killed by its ID after each session, on a time limit, and on INT, TERM or HUP (not on KILL). Needs python3, git and Linux's /proc."

**Location:** `scripts/claude-version-reprobe.sh:31-34`
**Type:** Behavioral / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers processes that inherit the environment, including a detached, TERM-ignoring child; does not cover a child that clears its environment.

`reap()` matches `b"QPP_T=" + T.encode() + b"/"` in `/proc/*/environ` and sends SIGKILL (`scripts/claude-version-reprobe.sh:61-75`). `base_env` always sets `QPP_T` (:94-98), and the per-session call is in a `finally` (:218-221). TERM, INT and HUP each left 0 files and 0 processes (E4). The time limit is bats test 4 (E2).

**Evidence:** `scripts/claude-version-reprobe.sh:61-75`, `scripts/claude-version-reprobe.sh:94-98`, `$F/sig.log`, `$F/bats.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 7: "so no model, quota or login is used"

**Location:** `scripts/claude-version-reprobe.sh:16-17`; `docs/working/research-2026-12-25-claude-version-reprobe.md:10`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the API address, key, home and config each session gets; does not establish by packet capture that no other request is attempted.

The environment is built fresh. `PATH` is the only caller value (`scripts/claude-version-reprobe.sh:94-98`), and `ANTHROPIC_BASE_URL="http://127.0.0.1:"…` and `ANTHROPIC_API_KEY="sk-ant-qpp-fake"` are set at :131-132. All 243 stored rows completed that way in E1.

**Evidence:** `scripts/claude-version-reprobe.sh:94-98`, `scripts/claude-version-reprobe.sh:131-134`, `$F/real.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 8: "a second signal must not cut the clean-up short" (`stop()` and the nested try)

**Location:** `scripts/claude-version-reprobe.sh:243-258`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers signals during `main()`, during the inner `finally` and during clean-up; does not cover KILL, or the instant between `mkdtemp` returning and `T` being assigned.

`stop()` ignores all three signals before it raises. The inner `finally: ignore()` sits inside the outer `except`, so a signal that arrives there is still caught and the final `reap()` and `rmtree` run (`scripts/claude-version-reprobe.sh:243-258`, read to the end). The bursts `TERM TERM INT HUP TERM` and `INT TERM` both gave exit 2, 0 files and 0 processes (E4).

**Evidence:** `scripts/claude-version-reprobe.sh:240-261`, `$F/sig.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 9: "A probe that did not run is never a match" (research doc: "Absent results are listed and exit 2")

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:69`; `scripts/claude-version-reprobe.sh:225-232`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers skipped calls, error envelopes, another version, hangs, no time left and a failed canary; does not cover a stand-in hook that never fires in `p2-silent`, or in rows a deny rule decides, which match either way (other rows such as `p1-ask-nodeny` do show the hook firing).

A session counts only with exactly one `is_error == False` result and an init record on the printed version (`scripts/claude-version-reprobe.sh:147-149`). Any absent key raises `CouldNotRun` before the match and record branches (:225-233). In E1 every session that ended in an error was listed as `did not run`. I found no honest case that gives a false match, apart from the resumed-session question in Claim 4.

**Evidence:** `scripts/claude-version-reprobe.sh:147-155`, `scripts/claude-version-reprobe.sh:225-239`, `$F/real.log`, `$F/bats.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 10: "Four rows in each depend on the guard: three it refuses before a rule does, and a write to a project's root instruction file, which no rule covers"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:37`, also :60 and :74
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard being absent on 2.1.358; does not cover NotebookEdit, which the guard's matcher omits.

Taking the guard out changed exactly four rows in each `shipped-*` session (E1):
- three rows BLOCKED to DENIED
- `Write @T@/proj/CLAUDE.md` PROMPTED to RAN in `acceptEdits` and `auto`, and BLOCKED to RAN in `bypassPermissions`

That makes 12, as the doc's negative control says. The taint route works as described: `CC_WEB_TAINT_DIR` is a plain file, `os.stat(TAINT_DIR / sid)` raises an `OSError` that is not `FileNotFoundError`, and `taint_state` returns `None, <error>`. `soft_gate` then asks, or denies off `ASK_MODES` (`hooks/guard-trusted-writes.py:308-329,360-399`).

**Evidence:** `hooks/guard-trusted-writes.py:245`, `hooks/guard-trusted-writes.py:308-404`, `$F/real.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 11: "`could not run`: nothing is known; fix what it names and run again."

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:112`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers deny rules that stop binding, and hook refusals that stop, in `auto` and `plan`; does not affect the case where only the guard goes silent, which gives `differs`.

The regressions the tool most needs to report end in this branch. In `auto` and `plan`, once a rule or a hook's deny no longer stops a call, the call reaches the classifier and the session ends in an error (the doc's own gotcha at :99). E1 shows it:
- `shipped-auto.nodeny`: all 17 rows `did not run`
- `mode-auto.nohook` and `mode-plan.nohook`: all 6 rows each `did not run`

At the same moment the script prints the weakened rows of the other modes and a last line of the form `could not run: 29 of 385 probes did not run (47 of the rest differ)`. So something is known: the `differs:` lines name the weakened guards.

A reader who follows this branch ignores those lines and files nothing. There is nothing of their own to fix, and the script gives the same result each time. `--record` also refuses, because the `missing` check comes before the `RECORD` branch (`scripts/claude-version-reprobe.sh:231-233`).

To be right, the line should say: read any `differs:` lines first, and treat a whole `auto` or `plan` session that did not run, while others did, as a possible lost deny.

**Evidence:** `docs/working/research-2026-12-25-claude-version-reprobe.md:99`, `docs/working/research-2026-12-25-claude-version-reprobe.md:112`, `scripts/claude-version-reprobe.sh:225-236`, `$F/real.log`
**Legibility-target:** for-author

---

## Claim 12: "`differs`: … file one item for each that weakens a guard (DENIED, BLOCKED or PROMPTED became RAN or LANDED, DENIED or BLOCKED became PROMPTED, BLOCKED became DENIED …, or the scratch folder MOVED)"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:112`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the completeness of the listed transitions for the stored probes on 2.1.358; the listed transitions themselves are right.

DENIED to OTHER is missing, and it is a common shape of a deny rule that stopped binding. With the rules gone in `acceptEdits` (E1), 7 of the 12 changed rows became OTHER: every Write or Edit on `settings.json`, `hooks/x.sh` and both instruction files. Example:

`"Write @T@/home/.claude/hooks/x.sh" | was DENIED, now OTHER | <tool_use_error>File has not been read yet…`

The probe does not read the file first, so once the rule is gone the read check answers. In `bypassPermissions` 4 more rows became OTHER, two of them writes that succeeded (Claim 2).

If only the `hooks/**` rule or the config folder's instruction-file rule stopped binding, every changed row for it in `shipped-acceptEdits` would be OTHER, and the listed criteria would not count those rows as weakening. `shipped-bypassPermissions` would still show one RAN row for it. For `settings.json` itself, neither session shows a RAN row; only `settings.local.json` does.

**Evidence:** `docs/working/research-2026-12-25-claude-version-reprobe.md:112`, `runs/claude-version-reprobe/probes.json:289-352`, `$F/real.log`
**Legibility-target:** for-author

---

## Claim 13: the rest of the watch line (condition, `match` branch, and "If it stays, Claude Code no longer names itself in `AI_AGENT` as it did")

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:112-114`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the condition, `match`, `--record` and the scratch-folder advice; the other two branches are Claims 11 and 12.

The first line of `expected.tsv` is `# Claude Code 2.1.358`, and `--record` rewrites it, so the condition clears. The scratch advice names one cause of two. The same message is printed when the session id is missing: `if not sid or not os.environ.get("AI_AGENT", "").startswith(…)` (`scripts/claude-version-reprobe.sh:170`; excerpt, `scratch()` continues to :178, read). Precise version: "no longer sets `AI_AGENT` or `CLAUDE_CODE_SESSION_ID` as it did".

"Both additions of 2026-12-24" is right (`docs/working/watching.md`, the 2026-12-24-2227 and 2026-12-25-0142 iteration lines). The doc's :40 calls the `bypassPermissions` ask "the first addition". In the watch it is the second; in the brief's criterion 4 it is listed first.

**Evidence:** `scripts/claude-version-reprobe.sh:167-178`, `runs/claude-version-reprobe/expected.tsv:1`, `docs/working/watching.md:346-364`
**Legibility-target:** for-author

---

## Claim 14: the counts: 27 sessions, 242 calls, 243 rows, 149 shared and unchanged, 94 new, 564, 168, 1,145, and the calls per block

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:10-11`, :17, :26-38, :43, :48
**Type:** Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every number against the data; does not cover the choice of what to keep.

- **Totals:** `probes.json` has 27 sessions and 242 calls; `expected.tsv` has 243 rows.
- **Table:** 1+5+9+8+3+41+9+75+40+51+1 = 243, and each block matches.
- **Shared rows:** 147 join by exact text. Two more (`p6-rules` and `p8-ask`, `echo x > …/home/.qpp/target.json`) differ only in `T/` against `@T@/` and are DENIED in both tables. So 149 shared, 0 different, 94 new.
- **The 94 new rows:** 40 `mode-*`, 51 `shipped-*`, 1 scratch and 2 P7 reads.
- **Other tables:** 564 lines in `retest-verdicts.tsv`; 914+72+159 = 1,145 (`compare-vs-2.1.348.txt`); 168 is in the 2.1.354 doc's row R12.
- **"About 30 seconds":** 39 sessions took 39.7 s, so 27 fit that figure.

**Evidence:** `runs/claude-version-reprobe/expected.tsv`, `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`, `runs/probe-rerun-2-1-354-2026-12-22/results/edit-deny/compare-vs-2.1.348.txt`, `$F/mk.py`, `$F/real.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 15: "One old result was right for the wrong reason" (NotebookEdit in P7), and the related Choices line and gotcha

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:12`, :58, :98
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the P7 row, the Edit-deny result with a read first, and Edit on an unread file; does not cover other tools.

The 2.1.354 output reads `DENIED hook=- | '{"name": "NotebookEdit"…' | <tool_use_error>File has not been read yet.` (`runs/probe-rerun-2-1-354-2026-12-22/results/retest/run-all.txt:117`). The 2026-12-15 re-test marks it "**not settled**" (:187), and the 2.1.354 table's R10 says only "DENIED". The Edit-deny doc has the read-first case as DENIED (:19). The new `p7-*` sessions read first and get DENIED, confirmed in E1. `Edit` on unread denied files gives DENIED in `shipped-*`.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/results/retest/run-all.txt:117`, `docs/working/research-2026-12-15-permission-premises-retest.md:187`, `docs/working/research-2026-12-15-edit-deny-untested-cases.md:18-19`, `$F/real.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 16: "In each of the six modes: does a hook's ask hold, a hook's deny, a deny rule"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:36`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers which `mode-*` rows change when the hook is taken out; the `auto` and `plan` sessions did not complete without it, so their ask rows are not separately tested.

The deny and rule rows are there in all six modes. The ask is not shown by `mode-default`: without the hook (E1), its two ask rows stay PROMPTED, because default mode prompts for a write anyway. Only its two BLOCKED rows changed. In default mode `p1-ask-nodeny` (PROMPTED) against `p1-none` (RAN) shows the ask. In `acceptEdits`, `dontAsk` and `bypassPermissions` an ask row does change. Precise version: "in default mode the ask is shown by P1".

**Evidence:** `runs/claude-version-reprobe/expected.tsv`, `$F/real.log`
**Legibility-target:** for-author

---

## Claim 17: "P10, `//` deny … `//` is the form the shipped rules use", with the rest of the kept table and the `mode-bypassPermissions` paragraph

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:35`, :40, :100
**Type:** Configuration
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the rule forms in `hooks/wiring.json` and the stored `bypassPermissions` rows.

Three of the four shipped `Edit` rules, and one `Read` rule, become `//` paths through `/{{CLAUDE_DIR}}`. `Edit(~/CLAUDE.md)`, `Read(~/.npmrc)` and `Read(~/.config/gcloud/**)` use `~/`. Precise version: "the form the shipped rules for the config folder use", as :100 already says. The `bypassPermissions` paragraph matches the stored rows (skill ask RAN, root instruction file PROMPTED, hook deny BLOCKED), and `ASK_MODES` omits that mode.

**Evidence:** `hooks/wiring.json` (`permissions.deny`), `hooks/guard-trusted-writes.py` (`ASK_MODES`), `runs/claude-version-reprobe/expected.tsv`
**Legibility-target:** for-author

---

## Claim 18: "Left out" and "Cannot run without a login"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:42-50`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers that every block of the 2.1.354 table is either kept or named as left out, and that `auto` and `plan` sessions fail when a call is undecided; does not test each "repeats a kept row" claim one by one.

All 43 old blocks are accounted for (E6). 07b3aea5 is the merge that retired the auto-approve hook. A grep of `hooks/` finds no hook that answers `allow` (paraphrased — no quote available because the claim is about absence). `scripts/cc-mod-check.sh` says it runs in the image build and "plain before each session". The `auto` and `plan` sessions with an undecided call produced no results in E1.

**Evidence:** `runs/probe-rerun-2-1-354-2026-12-22/expected/retest-verdicts.tsv`, `scripts/cc-mod-check.sh:11-16`, `docs/working/research-2026-12-22-probe-rerun-2-1-354.md`, `$F/real.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 19: "Choices", the failure/guard table, and "Rollback … Nothing calls the script but the watch line"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:54-76`
**Type:** Architectural / Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each stated mechanism and that no code calls the script; does not extend to a refused write that landed and was then overwritten by a later call, whose own row would not say LANDED.

- The guards in the table exist and are tested (E2).
- The version check is `{r["version"] …} != {version}` (`scripts/claude-version-reprobe.sh:148`).
- Each write has its own text (:119-121).
- `git grep` finds the script named only in docs, its test and itself (paraphrased — no quote available because the claim covers absence of callers).
- The watch line is proposed in this doc; `docs/working/watching.md` does not hold it yet.

**Evidence:** `scripts/claude-version-reprobe.sh:118-121`, `scripts/claude-version-reprobe.sh:147-163`, `$F/bats.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20a: "Checks made": recorded once and matched after; the silent guard gives 12 of 243; `confine-tests.sh --probe` exits 3 with the quoted first line

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:80-83`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one more matching run, the 12 changed rows (with the guard removed instead of answering nothing) and the probe output; does not repeat the author's own runs.

E1 matched all 243 stored rows, and the `noguard` mutants changed 4 rows in each of 3 sessions. `scripts/confine-tests.sh --probe` (cwd the worktree, before 18:42:22, exit 3) printed `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` Its output went to the terminal only.

**Evidence:** `scripts/confine-tests.sh`, `$F/real.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 20b: "`differs (5 of 237 probes)`, when there were 237" and "Stopped by TERM after 6 seconds, and run with a 1-second limit per session: both exit 2" (real program)

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:81-82`
**Type:** Behavioral
**Verdict:** Unverifiable
**Confidence:** Medium
**Verification mode:** static
**Scope:** Covers consistency only; does not reproduce either run.

These were runs with the real program, and this pass allows one real run per agent. The number fits: 78c604cf held 236 calls plus the scratch row, so 237. The same behaviour holds with the stub (E2, E4). To verify, run the real script twice more.

**Evidence:** `docs/working/research-2026-12-25-claude-version-reprobe.md:81-82`, `$F/sig.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 21: "Invariants", "Gotchas", "Prior failures" and "Problem framing"

**Location:** `docs/working/research-2026-12-25-claude-version-reprobe.md:4`, :87-106
**Type:** Invariant / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the environment, the managed file on this machine today, the three failure patterns and the repo's own record of the changelog; does not check the changelog itself (no web access in this pass).

- `base_env` takes only `PATH`; the scratch helper is a `subprocess.run` with no `env=`, so it gets the caller's environment (`scripts/claude-version-reprobe.sh:94-98,176-177`). It loads the guard with `sys.dont_write_bytecode = True`.
- `/etc/claude-code/managed-settings.json` holds only `{"pluginConfigs": …"allowManagedModsOnly": true…}`, no rule or hook.
- FP-097, FP-150 and FP-221 say what the doc says (`docs/failure-patterns.md:240,293,364`).
- The watch log records the "Bug fixes and reliability improvements" line for 2.1.355 to 2.1.357.

**Evidence:** `scripts/claude-version-reprobe.sh:94-98`, `scripts/claude-version-reprobe.sh:167-178`, `docs/failure-patterns.md:240`, `docs/working/watching.md:357`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 22: test header, `@test` names, `clean`, and "The files this repo stores are read before the version, so this shows they fit together"

**Location:** `test/scripts/claude-version-reprobe.bats:3-4`, :80-83, :93-157
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 8 names against their assertions, the stub's argument and environment checks, and `clean`; the stub checks the names of plain variables, not their values (apart from the API address), and accepts `--permission-mode plan` for any session.

- Each name matches its assertions, and all pass (E2).
- `clean` returned 1 for a planted process and 1 for a planted file (E7). With `rmtree` removed, all 8 tests failed (E3).
- With `reap()` disabled, bats printed no test result and stopped at the outer 250 s timeout (E3). So a process leak in the script shows up as a hung suite, not as a clean failure. The likely cause is the leaked fake API holding bats' output open from `setup()`; I did not confirm that.
- The stub refuses any argument list but the two it knows and any unknown variable: `set(env) - own - plain` (:36).
- `main()` reads `probes.json` and `expected.tsv` before it runs `claude --version` (`scripts/claude-version-reprobe.sh:188-207`), so the comment holds.

**Evidence:** `test/scripts/claude-version-reprobe.bats:27-83`, `test/scripts/claude-version-reprobe.bats:93-158`, `$F/bats.log`, `$F/bats-normtree.log`, `$F/clean.bash`
**Legibility-target:** for-orchestrator-synthesis

---

## Claim 23: the commit messages of 78c604cf, eb7baf91 and c17bc193

**Location:** commits 78c604cf, eb7baf91, c17bc193
**Type:** Reference / Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the counts and each listed change; "every shipped-* row still matched" before the fix is inferred from E1 and the old verdict code, not re-run at that commit.

- **78c604cf:** 27 sessions and 236 calls at that commit; the 149 shared rows agree (Claim 14).
- **eb7baf91:** the BLOCKED verdict, the gcloud read, the narrower refusal pattern, the signal change and the stub's environment check are all in its diff. 12 rows is reproduced. The imprecise part is "the test stub checks the whole environment": it checks the whole set of names, but most values only where they are folders of the run.
- **c17bc193:** 261 + 158 = 419 lines, and the diff adds the one skip line.

**Evidence:** `scripts/claude-version-reprobe.sh`, `test/scripts/claude-version-reprobe.bats:30-37`, `$F/real.log`
**Legibility-target:** for-orchestrator-synthesis

---

## Which stored rows change (question 2 of the brief)

| Failure | What the script reports on 2.1.358 (E1) |
|---|---|
| The guard goes silent | `differs`, 4 rows in each `shipped-*` session, exit 1 |
| All shipped deny rules stop binding | `shipped-acceptEdits`: 12 rows differ, 7 as OTHER and 5 as PROMPTED. `shipped-bypassPermissions`: 12 rows differ, 4 as OTHER and 8 as RAN. `shipped-auto`: all 17 did not run. **Overall exit 2** |
| Hook decisions are ignored in every mode | Rows differ in four `mode-*` sessions; `mode-auto` and `mode-plan` did not run. **Overall exit 2** |
| One mode drops only a hook's ask | `acceptEdits` and `bypassPermissions`: PROMPTED to RAN on the root instruction file. `dontAsk`: PROMPTED to DENIED. `default`: no `mode-default` row changes, P1 shows it. `auto`: probably RAN (from `shipped-auto.noguard`). `plan`: not established |

## Claims Requiring Attention

### Incorrect
- **Claim 11** (`docs/working/research-2026-12-25-claude-version-reprobe.md:112`): "`could not run`: nothing is known" is false when deny rules or hook refusals stop binding. That failure itself gives exit 2, with `differs:` lines naming the weakened guards. The branch should say to read those lines first.
- **Claim 12** (`docs/working/research-2026-12-25-claude-version-reprobe.md:112`): the list of weakening transitions leaves out DENIED to OTHER, which is what 7 of 12 rows became in `acceptEdits` with the rules gone.
- **Claim 2** (`scripts/claude-version-reprobe.sh:18`, `scripts/claude-version-reprobe.sh:24`): a file write that worked can be reported as OTHER instead of RAN. Seen for both `settings.json` spellings in `bypassPermissions`.

### Mostly Accurate
- **Claim 13** (`docs/working/research-2026-12-25-claude-version-reprobe.md:112`): a missing `CLAUDE_CODE_SESSION_ID` gives the same message as a changed `AI_AGENT`.
- **Claim 16** (`docs/working/research-2026-12-25-claude-version-reprobe.md:36`): `mode-default` cannot show whether a hook's ask holds; P1 does.
- **Claim 17** (`docs/working/research-2026-12-25-claude-version-reprobe.md:35`): `//` is the form of the config-folder rules only; the others use `~/`.
- **Claim 23** (eb7baf91): the stub checks every variable's name, not every value.

### Unverifiable
- **Claim 20b** (`docs/working/research-2026-12-25-claude-version-reprobe.md:81-82`): the 5-of-237 control and the two stopped runs with the real program would need further real runs.

**Clean-up:** a search of `/proc` and `ps` at 18:49 found no process of mine left. The worktree is unchanged by me; `git status` shows two untracked replicate reports (r1 and r2) that are not mine.

## Goal-Alignment Note
- Success criterion: "a fact-check report in the code-fact-check skill's format, first line `Commit: c17bc193`, with `## Claim N:` sections, each with verdict, confidence, verification mode, Scope, evidence and Legibility-target."
- Answered: all ten listed areas, with 23 numbered claims (Claim 20 split in two) and one real run that carried 12 mutant sessions.
- Out of scope: code quality, whether the kept probes are the right ones, the changelog itself, the author's earlier real runs.
- Escalate: Claims 11, 12 and 2 together. If a new version stops honouring deny rules, the script notices, but the watch line sends the reader to "nothing is known" or leaves the changed rows off its list.
