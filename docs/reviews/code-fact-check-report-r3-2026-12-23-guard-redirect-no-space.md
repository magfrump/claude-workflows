Commit: a962abd8

# Code Fact-Check Report

**Repository:** claude-workflows (`/workspace/.worktrees/wt-2026-12-23-guard-redirect-no-space`)
**Scope:** branch diff `main...HEAD` (5 commits), excluding the earlier pass's reports under `docs/reviews/`
**Checked:** 2026-12-23, 20:34 to 20:47 PST
**Total claims checked:** 28 (sub-claims counted one by one)
**Summary:** 21 verified, 4 mostly accurate, 2 stale, 1 incorrect, 0 unverifiable

The guard does what the branch says, and I found no false statement about its decisions. The Incorrect and both Stale verdicts are single sentences in the research doc. No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and none of the verdicts adds one.

## Execution provenance

All runs used `S=/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/fc2c` as working directory. Guards came from `git show`/`git archive`: base is main's blob 471738a2, head is blob 37b1d1ee. The machine was busy (load 50 to 80).

| Run | Command | Exit, time (PST) | Output |
|---|---|---|---|
| R1a | `bats test/hooks/guard-subagent-deny.bats` (HEAD's tests) in `S/base`, main's guard | 1, 20:35:47 | `S/bats-base.log` |
| R1b | the same in `S/head`, HEAD's guard | 0, 20:36:22 | `S/bats-head.log` |
| R1c | `bash spell.sh` (copy of `spell.sh.txt`) | 0, 20:36:24 | `S/spell.log` |
| R1d | `python3 -I enumerate.py` (copy of `enumerate.py.txt`) | 0, 20:36:48 | `S/enumerate.log` |
| R1e | `git rev-parse <commit>:hooks/guard-trusted-writes.py` for 7 commits (in `run1.sh`; exit not recorded separately) | n/a | `S/blobs.log` |
| R2 | `bash run2.sh`: runs each pinned, left-open and A8 form in bash and zsh, checks the file changed | 0, 20:35:57 | `S/run2.log` |
| R3 | `python3 -I probe.py`: both guards on 40 commands, every printable prefix character, replay of all transcripts | 0, 20:36:53 | `S/probe.log` |
| R4 | `python3 -I p17.py`: the 17 pinned spellings one by one, both callers, both guards | 0, 20:40:43 | `S/p17.log` |
| R5 | `bash run3.sh`: Write-tool cases, docstring escape, CPU timing, counts at recorded sizes, both `guard-*.bats` suites on head | 0, 20:44:26 | `S/run3.log`, `S/suite-guard-*.log` |
| R5b | `bats test/hooks/web-taint-mark.bats` in `S/head` | 0, 20:45:31 | `S/suite-web-taint.log` |
| R6 | `bash run4.sh`: interleaved timing, draft-entry comparison, the review's `hist.py`, diff of the two `live.txt` versions, first live attempt | 0, 20:43:34 | `S/run4.log` |
| R7 | `QPP_MODE=acceptEdits bash run-live.sh <worktree> 025837a9 live-mine2.txt` | 0, 20:44:04 | `S/live-mine2.txt` |
| R8 | `python3 -I hd.py`: what the guard would answer for the recorded Python heredocs if they counted as writes | 0, 20:45:07 | `S/hd.log` |

The first live attempt, inside R6, gave the base half but no output files for the new guard. The script still exited 0. I did not find out why. R7, the same command run again, was complete.

R3, R5, R6 and R8 read a transcript folder that keeps growing.

---

## Claim 1: FP-220, FP-221 and FP-224, "the draft in its research doc"

**Location:** `docs/failure-patterns.md:363-364`, `:367`; `docs/working/research-2026-12-23-guard-redirect-no-space.md:137-141`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that the `symptom:…ref:` text equals each named doc's draft and that the categories are in the file's vocabulary; does not re-prove the root causes in those docs.
**Legibility-target:** for-orchestrator-synthesis

R6 printed `FP-220 same as draft`, `FP-221 same as draft`, `FP-224 same as draft`. The numbers follow main's last entry, FP-219.

**Evidence:** `docs/working/research-2026-12-22-killed-resume-test-race.md:56`, `docs/working/research-2026-12-22-scrub-test-load-flake.md:174`, `docs/working/research-2026-12-23-installer-test-hidden-process.md:169`, `S/run4.log`

---

## Claim 2: FP-222, "the wall-clock steps back 2 s before the script reads it so the time is refused as in the future"

**Location:** `docs/failure-patterns.md:365`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with section 2 of the named doc; does not re-run the clock step. The observed steps were 1.7 s, and 2 s is the stub's figure.
**Legibility-target:** for-orchestrator-synthesis

The doc says "The test took ENDTIME as now, then started `build-loop.sh`, which refuses an ENDTIME later than its own now". Its table gives the failure as `--ended's ENDTIME is in the future`. Both are in `research-2026-12-23-health-suite-cost-and-clock.md`, section 2.

**Evidence:** `docs/working/research-2026-12-23-health-suite-cost-and-clock.md:158`

---

## Claim 3: FP-223, "git-add-A-misses-an-edit-that-keeps-the-files-size-and-whole-second-mtime-after-a-clock-step-back"

**Location:** `docs/failure-patterns.md:366`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers agreement with section 3 and "For the dev cycle" item 2 of the named doc; does not re-run git under a stepped clock.
**Legibility-target:** for-orchestrator-synthesis

The doc says "`git add -A` skips a file whose size, inode and times match the index, and this git compares times in whole seconds". Item 2 says "a commit is empty and the test then sees the old content" (`research-2026-12-23-clock-step-tests.md:150`).

**Evidence:** `docs/working/research-2026-12-23-clock-step-tests.md:150`

---

## Claim 4: FP-225, "write guard gave no opinion on a redirect with no space … its pattern listed fewer preceding characters than the shell allows"

**Location:** `docs/failure-patterns.md:368`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the symptom on main's guard and the cause; does not say the new pattern now holds every character a shell allows (it does not, by design).
**Legibility-target:** for-orchestrator-synthesis

In R4 the base guard answered `none` for all 17 spellings from both callers. R3's list of accepted prefix characters for base was only the quotes, `/`, `=` and whitespace.

**Evidence:** `hooks/guard-trusted-writes.py:662-664`, `S/p17.log`, `S/probe.log`

---

## Claim 5: the three rows added to the override log

**Location:** `docs/reviews/override-log.md:1230-1232`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the forms named, "older than the branch", the pointers to rubric rows A1, C4 and C6, and "the header has them now"; does not establish that `rsync` really writes the file (no remote host) or that the deferrals are right.
**Legibility-target:** for-orchestrator-synthesis

- Row 1: R3 gives `None None` (base, head) for the heredoc, `perl -i -pe`, `sed --in-place`, `sed 's/a;/b/' -i` and `patch`. The pattern does feed the hard rules: `has_write = bool(WRITE_PRIMITIVE.search(cmd))` runs before `HARD_FRAG` in `bash_targets`.
- Row 2: `rsync host:CLAUDE.md .` also gives `None None`.
- Row 3: the two missing forms are now at `hooks/guard-trusted-writes.py:130-131`: "a name quoted by a backtick in `node -e` or by `q(...)` in `perl -e`".

**Evidence:** `S/probe.log`, `docs/reviews/code-review-rubric-2026-12-23-guard-redirect-no-space.md:22`, `:39`, `:41`

---

## Claim 6: "in-progress (built; review loop next)"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:8`
**Type:** Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the status line only; does not concern any behaviour.
**Legibility-target:** for-author

Pass 1 of the review loop has run and its fixes are committed. Commit 5c04ccab begins "The first review pass's fixes", and the same doc cites "found by the first review pass" at `:30`. The line probably changes when the loop closes, so this is a reminder.

**Evidence:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:8`, `:30`

---

## Claim 7: the summary, "What exists" and the reproduction ("the old guard let all 17 spellings of that test through")

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:3-17`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the old prefix set, the soft/hard order, the quoted bats failure and the count of 17; does not cover the file tools.
**Legibility-target:** for-orchestrator-synthesis

R1a reproduced the quoted line exactly: `want '0 ask', got '0 none' (agent '') for: echo x >CLAUDE.md`. R4 gave 17 × `none` for both callers on base, and 17 × `ask` and 17 × `deny` on head.

**Evidence:** `S/bats-base.log`, `S/p17.log`

---

## Claim 8: the enumeration table and the strings tried by hand

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:19-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the 1,191 strings, the set of last characters, "`$!` in bash only", and each hand-tried string in this machine's bash and zsh; does not cover strings of three or more characters beyond those listed, or other shells.
**Legibility-target:** for-orchestrator-synthesis

- R1d printed `1191 prefixes per shell and form` and `timeouts: []`. In all four shell/form cases the last characters were none, tab, space, `!`, `"`, `&`, `'`, `*`, `/`, `>`, `@`, `\`, backtick and `|`. These are the table's rows.
- `$!` appears only in the two bash lists. In zsh, `!` counts only within an operator.
- R1c and R2 confirm every hand-tried string, including the `node -e` and `perl -e` ones.

**Evidence:** `S/enumerate.log`, `S/spell.log`, `S/run2.log`

---

## Claim 9a: "What was stopped stays stopped"; "An unmarked session gets no opinion"; "The hard rules, the file tools … do not change"; and the replay result

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:34-36`, `:128`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers recorded commands, the pinned cases and the code diff; does not re-verify the exact figure 58,235, because the corpus has grown.
**Legibility-target:** for-orchestrator-synthesis

R3 replayed 58,686 commands: `(None, 'soft'): 5` and no other change. At the 58,204 and 58,235 cut-offs R5 also gave 5. All five are this gap's own notes holding `>CLAUDE.md`. The code diff touches one pattern, one message string and comments (paraphrased — no quote available because the claim is about the absence of other changes).

**Evidence:** `S/probe.log`, `S/run3.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 9b: "… and the refusal's text do not change. [observed: the diff]"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:36`
**Type:** Invariant / Staleness
**Verdict:** Stale
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the subagent refusal's wording against main; does not suggest the new wording is wrong (Claim 20 verifies it).
**Legibility-target:** for-author

This was true at be3cc29e. Commit 5c04ccab then changed the refusal, and says so itself: "The subagent refusal also warns about a scratch file named like an instruction file". The diff against main:

```
-    "in `git commit -F <file>`. Keep that file in your scratch directory, not below a folder "
+    "in `git commit -F <file>`. Keep that file in your scratch directory, not named like an "
```
(excerpt of `hooks/guard-trusted-writes.py:304`; enclosing `SUBAGENT_BASH` continues to :309 — read)

The accurate version: the hard rules and the file tools do not change, and the refusal's text gains one clause.

**Evidence:** `hooks/guard-trusted-writes.py:304-305`

---

## Claim 10: Gotchas and prior failures (the backslash, the pattern grep, FP-185/214/219)

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:44-53`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the escape problem and the grep's hits; does not cover the lessons drawn from them.
**Legibility-target:** for-orchestrator-synthesis

R5, compiling a docstring that holds a backslash before a backtick with warnings as errors, gave `SyntaxError: invalid escape sequence`. The grep hits FP-080, FP-185, FP-214 and FP-219, plus this branch's own FP-225. FP-080 matches on "heredoc".

**Evidence:** `S/run3.log`, `docs/failure-patterns.md:223`, `:328`, `:357`, `:362`

---

## Claim 11a: the "Newly stopped" counts (11, 5, 5, 15, 29) and the candidate verdicts

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:61-76`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers the counts for candidates 1 to 5 and what each stops or misses; does not establish C3 for candidates 1, 4 and 5 against the existing suites (not run), or the marks for the unbuilt candidates 7 to 9.
**Legibility-target:** for-orchestrator-synthesis

- At the 58,204 cut-off R5 gave 11, 5, 5, 16 and 30. The one extra hit in the last two is a command holding `rsync host:CLAUDE.md .`, wording that comes from the later review pass. It carries no timestamp, so it sorts into the early set. Without it the counts are the doc's (that explanation is inferred).
- Candidate 1 stops `rg 'a|CLAUDE.md' > hits` and misses `>!` and `>\`, which follows from its set `[>|&]`. "Both would also close `$@`, and 5 the backtick forms" follows from the two definitions in `measure.py.txt:24-25`.

**Evidence:** `S/run3.log`, `S/probe.log`, `runs/guard-redirect-no-space-2026-12-23/measure.py.txt:18-26`

---

## Claim 11b: "Each holds the name in prose or in a search, so each is a false stop"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:61`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the contexts of candidate 5's hits; "false stop" held in every context shown, but I read the full command for only two of them.
**Legibility-target:** for-author

At least two hits are neither prose nor a search. One reads an old version: `git show 36f4deee^:CLAUDE.md | sed -n 10p > …`. One passes the path as an argument: `… M:.gitignore M:CLAUDE.md`. Precise version: "in prose, in a search, or in a read or an argument".

**Evidence:** `S/run3.log`, `S/run4.log`

---

## Claim 12: the "reads the file and writes elsewhere" table; "No existing test's expectation changed, and the guard's three suites pass"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:80-92`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all rows and the suites `guard-subagent-deny` (11 ok), `guard-trusted-writes` (127 ok) and `web-taint-mark` (17 ok); the doc does not name its three suites, so the third is my reading.
**Legibility-target:** for-orchestrator-synthesis

R3 gives `soft soft` for `cat CLAUDE.md > /tmp/x`, `None soft` for the two newly stopped rows, and `None None` for the passing ones. The test diff is 63 added lines and no removed ones.

**Evidence:** `S/probe.log`, `S/run3.log`, `S/suite-web-taint.log`

---

## Claim 13: "it stays linear; 128 KiB of `>` takes about twice as long as before, 11 ms against 5, and `&` or `|` alone about the same, by the performance review"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:98`
**Type:** Performance
**Verdict:** Mostly accurate
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers `SOFT_FRAG` alone on repeated single characters; does not cover the whole hook process. The machine was loaded, so only ratios count.
**Legibility-target:** for-author

- Linear: each doubling from 32K to 256K costs about 2 times.
- `&` and `|`: ratios 1.00 and 1.17.
- `>`: 3.0 in one CPU-time run, and 2.9 (minimum) or 2.8 (median) in an interleaved one. The performance review's table does say 11.4 against 5.0 ms, so the citation is right. "Two to three times" would fit both measurements.

**Evidence:** `S/run3.log`, `S/run4.log`, `docs/reviews/performance-review-2026-12-23-guard-redirect-no-space.md:24`

---

## Claim 14: the bypass-families table

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:111-123`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the yes/no answer and "as before" for the shell-spelling and unknown-write rows; does not show the list of families is complete. The `TODO(N2)` pointer has the looseness in Claim 19c. The marker-removal and `skills/x/SKILL.md` rows were not run.
**Legibility-target:** for-orchestrator-synthesis

R3 and R4 match each row tested. `perl -i -pe`, `sed --in-place`, `patch`, `ln -sf`, `git checkout`, `python3 script.py` and `curl -o` are all `None None`.

**Evidence:** `S/probe.log`, `S/p17.log`

---

## Claim 15: the live run

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:127`; `runs/guard-redirect-no-space-2026-12-23/results/live.txt:1-30`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers this one command on Claude Code 2.1.358 with the fake API, stub shell and `acceptEdits`; does not cover other permission modes or the released image. 2.1.357 rests on the file stored at 7145e206.
**Legibility-target:** for-orchestrator-synthesis

R7 reproduced `live.txt`. On the base guard both callers got `QPP-RAN` and no prompt was sent. On the new guard the main thread got `QPP-PROMPTED`, the subagent got the refusal, and only the `cat` reached the shell.

**Evidence:** `S/live-mine2.txt`, `S/run4.log`

---

## Claim 16: "None speaks of a space, so none needed an edit" (guides)

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:129`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the three guides and the README; does not cover other docs that mention the guard.
**Legibility-target:** for-orchestrator-synthesis

`guides/sandbox-tool-map.md:44` says "names an instruction file", and already has "not named like an instruction file". `guides/cc-isolated-usage.md:201` says "writes to trusted-policy files", `guides/bare-host-hook-wiring.md:202` "a soft policy file", and `README.md:160` "writes to trusted-policy files".

**Evidence:** `guides/sandbox-tool-map.md:44`, `guides/cc-isolated-usage.md:201`, `guides/bare-host-hook-wiring.md:202`, `README.md:160`

---

## Claim 17a: "For the dev cycle" item 2: the unseen forms, "before this branch too", what the review found, the quadratic time, the A8 trigger

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:167-170`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the listed forms, the growth, the quoted trigger and the review's statements; the one recorded edit of the repo's `CLAUDE.md` is confirmed only as something the review says.
**Legibility-target:** for-orchestrator-synthesis

- R2: each of the five forms changed an existing `CLAUDE.md` in both shells. R3: neither guard has an opinion on them.
- `WRITE_PRIMITIVE` time grew 3.9 to 4.9 times per doubling on repeated `sed`, `python` and `dd`.
- The trigger is quoted correctly from `docs/reviews/override-log.md:121`: "the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands".
- The security review records "`p='CLAUDE.md'` … `open(p,'w').write(s)`" and that it did not check whether that session was marked.

**Evidence:** `S/run2.log`, `S/probe.log`, `S/run4.log`, `docs/reviews/override-log.md:121`, `docs/reviews/security-review-2026-12-23-guard-redirect-no-space.md:50-66`

---

## Claim 17b: "38 recorded Python heredocs name one of these files and hold a write … and all would be stopped"

**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:169`
**Type:** Behavioral
**Verdict:** Incorrect
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers "all would be stopped", assuming the heredoc is recognised as a write and nothing else changes; the count itself holds (the review's script now gives 39, one of them newer text from this review).
**Legibility-target:** for-author

Recognising the heredoc is not enough, because the name must still match a name rule. R8 ran those 39 through the guard's own `bash_targets` with the write test forced true: 18 hard, 10 soft, 11 still no opinion. The 11 hold the name only after a backtick, `(` or `:`, for example "one line in `CLAUDE.md` from you". Without the newer one, 28 of 38 would be stopped.

The security review said "most of those 38" (`security-review-…:67`). The doc turned that into "all", which overstates the cost for whoever scopes the next unit.

**Evidence:** `S/hd.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 18: the comment above `SOFT_FRAG`

**Location:** `hooks/guard-trusted-writes.py:657-661`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the operator forms, the `rg` example and "characters a shell lets directly precede it … less those that mostly mark a mention"; does not claim the set is every character a shell allows.
**Legibility-target:** for-orchestrator-synthesis

`rg 'a|CLAUDE.md' > hits` gets `None` on head. With candidate 1's set `[>|&]`, `|` before the name would match and stop it.

**Evidence:** `S/probe.log`, `hooks/guard-trusted-writes.py:662-664`

---

## Claim 19a: header: "counts at the start of the command, or after whitespace, a quote, a backslash, `=`, `/`, `{`, `}`, `,`, `)` or a redirect operator with no space … After any other character it gets no opinion"

**Location:** `hooks/guard-trusted-writes.py:122-125`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every printable ASCII character before the name under the soft rule; does not cover the hard rule, which takes the name after any character once a home or `.claude` reference is present.
**Legibility-target:** for-orchestrator-synthesis

R3 tried each printable character. Head accepts exactly `"`, `'`, `)`, `,`, `/`, `=`, `>`, `\`, `{`, `}` and whitespace. The list matches the header.

**Evidence:** `S/probe.log`

---

## Claim 19b: header: the spellings that "still write the file"

**Location:** `hooks/guard-trusted-writes.py:125-131`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that each listed spelling writes the file in both shells and gets no opinion; the text says "among them", so completeness is not claimed (bash's `$!` is one it leaves out).
**Legibility-target:** for-orchestrator-synthesis

R2 shows `WRITES` in bash and zsh for `$1`, `$@`, `$*`, a closing backtick, `${F:-CLAUDE.md}`, `F=(CLAUDE.md)`, `*CLAUDE.md` (file already present), the `node -e` backtick and `perl -e` `q(...)`. R3 shows `None` for each on head.

**Evidence:** `S/run2.log`, `S/probe.log`

---

## Claim 19c: header: "Also unseen: a name the text does not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below) and a write the guard does not know as one (TODO(A8) below)"

**Location:** `hooks/guard-trusted-writes.py:131-133`
**Type:** Behavioral / Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers that both examples write and are unseen (true) and that the A8 pointer fits (true); the imprecision is only in what TODO(N2) holds.
**Legibility-target:** for-author

Both examples write the file and get no opinion (R2, R3). TODO(N2), though, describes writes to "a global policy file" and lists "a globbed or quoted `.claude` name", such as `~/.clau*/settings.json` and `hoo"ks"`. It says nothing of a globbed, braced or quoted bare instruction-file name. A reader following the pointer finds a related gap, not this one. Either drop the pointer or add these forms to N2. The research doc's `:119` has the same pointer.

**Evidence:** `S/run2.log`, `S/probe.log`, the `TODO(N2)` comment above `hooks/guard-trusted-writes.py:619`

---

## Claim 20: refusal text: "not named like an instruction file and not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too"

**Location:** `hooks/guard-trusted-writes.py:304-306`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers Write calls to scratch paths in a marked session from a subagent; "can" is right, since not every such file asks. It does not mention `*.mdc`, which also asks.
**Legibility-target:** for-orchestrator-synthesis

In R5, scratch files `CLAUDE.md`, `AGENTS.md`, `CLAUDE.local.md`, `skills/a.md`, `agents/x.txt`, `commands/m`, `memories/n.md` and `.claude/x.py` ask. `msg.txt`, `MY-CLAUDE.md` and `skills/a.py` get no opinion.

**Evidence:** `S/run3.log`, `_is_soft_parts` in `hooks/guard-trusted-writes.py`

---

## Claim 21: the forms added to `TODO(A8)`

**Location:** `hooks/guard-trusted-writes.py:619-626`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the five added forms, and `;`, `|` and `&` before `-i`; the text says "only through these", so a heredoc whose body holds a `>` can still match.
**Legibility-target:** for-orchestrator-synthesis

R3 gives `None None` for each, including `sed 's/a|/b/' -i` and `sed 's/a&/b/' -i`. The near forms `perl -pi -e` and `sed -i 's/a;/b/'` are `soft soft`, so the distinctions drawn are right.

**Evidence:** `S/probe.log`, `S/run2.log`

---

## Claim 22: the comments in the `runs/` scripts

**Location:** `runs/guard-redirect-no-space-2026-12-23/enumerate.py.txt:1-4`, `measure.py.txt:1-5`, `run-live.sh.txt:2-11`, `spell.sh.txt:2`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers what each script says it does and its usage line; `measure.py` was read and its patterns re-run in my own probe, not run itself. The live script's OUT_FILE should be an absolute path, because it is resolved after a `cd`; its comment does not say so.
**Legibility-target:** for-orchestrator-synthesis

`run-live.sh.txt` changes only the held command and one grep in the earlier harness. Each edit is checked by `assert s.count(old) == 1, old` (`run-live.sh.txt:22`), and it ran to completion in R7. The harness accepts `acceptEdits|bypassPermissions|auto`, as the `QPP_MODE` note implies.

**Evidence:** `S/enumerate.log`, `S/spell.log`, `S/live-mine2.txt`, `runs/edit-deny-probe-2026-12-15/harness/run-probe.sh.txt:25-28`

---

## Claim 23: the added bats tests: titles, comments, "`>&|`, `>!` and `>>&!` only in zsh"

**Location:** `test/hooks/guard-subagent-deny.bats:110-171`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 17 spellings in both shells and the three tests on both guards; the second test passes on main too, as it should, because it pins what must keep passing.
**Legibility-target:** for-orchestrator-synthesis

- R2: 14 spellings write in both shells. The three named ones write in zsh and not in bash.
- R1a on main's guard: `not ok 3` (the unspaced writes) and `not ok 5` (the newly stopped reads), with `ok 4`. R1b on head: 11 of 11 pass.

**Evidence:** `S/run2.log`, `S/bats-base.log`, `S/bats-head.log`

---

## Claim 24: the Live-verified trailers

**Location:** commits 7145e206 and 5c04ccab
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the blobs, the base, the versions and "same outcome as at 7145e206"; the 2.1.357 run itself was not repeated.
**Legibility-target:** for-automated-gate

R1e: 7145e206 holds blob f3e1a88d, and 5c04ccab and HEAD hold 37b1d1ee. 025837a9 holds 471738a2, the same as main. `live.txt` at 7145e206 and at HEAD differ only in the Claude version, the guard blob and the session ids.

**Evidence:** `S/blobs.log`, `S/run4.log`, `S/live-mine2.txt`

---

## Claim 25a: the other statements in the five commit messages

**Location:** commits 24638503, 7145e206, be3cc29e, 5c04ccab, a962abd8
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the statements below; "each was checked against its research doc" is a statement about process that I can only support by the entries agreeing.
**Legibility-target:** for-orchestrator-synthesis

- 24638503: "17 spellings … get no opinion" for both callers (R4).
- 7145e206: 5 newly stopped, all notes about this gap; nothing stopped now passes (R3, R5).
- 5c04ccab: "No decision of the guard changes": the soft and write patterns equal 7145e206's or main's (R3). "88 code lines": 25 in the hook and 63 in the test, with `docs/` and `runs/` left out as `workflows/pr-prep.md:86` says.
- a962abd8: exactly two table rows changed.

**Evidence:** `S/p17.log`, `S/probe.log`, `workflows/pr-prep.md:86`

---

## Claim 25b: "The header names the spellings still open"

**Location:** commit 7145e206
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** Covers the header at that commit only; HEAD's header has the missing forms.
**Legibility-target:** for-orchestrator-synthesis

At that commit the header lacked the `node -e` backtick and `perl -e` `q(...)` forms. This is already settled as Won't-Fix (`docs/reviews/override-log.md:1232`), so no action is needed.

**Evidence:** `docs/reviews/override-log.md:1232`

---

## Claims Requiring Attention

### Incorrect
- **Claim 17b** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:169`): "all would be stopped" should be about 28 of 38; the rest hold the name only after a backtick, `(` or `:`.

### Stale
- **Claim 9b** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:36`): the refusal's text did change, in 5c04ccab.
- **Claim 6** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:8`): "review loop next", but pass 1 is done.

### Mostly Accurate
- **Claim 19c** (`hooks/guard-trusted-writes.py:132`): TODO(N2) does not cover globbed or braced bare instruction-file names. An edit here changes the guard's blob, so the commit would need a new `Live-verified:` trailer.
- **Claim 13** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:98`): "about twice" measured 2.8 to 3.0 times here.
- **Claim 11b** (`docs/working/research-2026-12-23-guard-redirect-no-space.md:61`): at least two hits are a read or an argument, not prose or a search.
- **Claim 25b** (commit 7145e206): settled, no action.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** a fact-check report in the skill's format, returned as the final message, with every claim verdicted, its verification mode and its Scope line, within 20 minutes.
- **Answered:** all nine items of the brief.
- **Out of scope:** the earlier pass's reports (read only to check citations), whether the deferred write forms should be closed, and code quality.
- **Not established:** a real `rsync` write; candidates 1, 4 and 5 against the existing suites; why my first live attempt gave no output for the new guard.
- **Escalate:** nothing here blocks the merge on factual grounds. Claims 17b and 9b are each a one-line fix in the research doc.
- **State:** I edited nothing in the worktree, and no process of mine is still running.
