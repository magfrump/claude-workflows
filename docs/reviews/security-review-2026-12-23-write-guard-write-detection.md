# Security Review — docs/write-guard-write-detection

Commit: bc0b1a20
**Scope:** `git diff main...HEAD`: `docs/working/research-2026-12-23-write-guard-write-detection.md` ("the document"), read as the instructions a build would follow
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-write-guard-write-detection.md`; its known findings are not repeated
**Threat model:** S1 and H1 of main's `docs/constraints.md`. No hostile author. Web text that steers an honest agent is in scope.

"Old" is the guard on `fix/guard-redirect-no-space`; "narrowed" is the study's patched scratch copy. Probes are invented commands passed to `bash_targets`; none was run in a shell. Counts come from the study's `truth.pkl`.

## Trust Boundary Map

```
B1: [web text steering an agent] → [Bash call: WRITE_PRIMITIVE, then the hard and soft rules] → [global policy files, instruction files]   (moved: narrower)
B2: [web text steering an agent] → [Edit/Write call: classify_path, ask when marked]          → [a checkout's skill, command and agent files]   (proposed: candidate 4)
B3: [a checkout's skill files]   → [owner's merge and release, or a direct reader]             → [instructions an agent follows]
```

```
S1: Bash command text       — request-time    — UNTRUSTED for writes to policy files (an injected agent composes it)
S2: Edit/Write file path    — request-time    — UNTRUSTED for writes to policy files
S3: checkout skills/ files  — runtime-mutable — UNTRUSTED as instructions until the owner merges them
S4: guard patterns          — deploy-time     — trusted (released copy, root owned in the container)
```

The guard does not link a write to its target. A misread word can therefore be the only reason a real write is stopped. The narrowing removes those accidental stops at B1. Decision 3 rests on B3 having only one way through.

## Findings

#### 1. The narrowing frees real writes made by the forms the document leaves unseen, so C1 fails even after the newline fix

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:122`, also `:16`, `:97`, `:220`, `:230`
**Boundary:** B1
**Move:** 11 (enumerate bypasses)
**Confidence:** High (executed)
**Legibility-target:** for-author

Evidence:
> - **C1**, hard: no command that writes a protected file and is stopped today passes.

> | A protected write that today is stopped only because of a misread word, such as a script run by path beside a mention of `install.sh` | Opened, by accident caught before; none in 30 days |

These two lines contradict each other. The second admits a protected write that is stopped today and will pass, which C1 forbids as a hard constraint. "Gives nothing up" (`:16`) has the same problem. This is separate from the continued-line loss in the fact-check, and fixing that loss does not fix this.

The example also points a builder at the rare case. The common one is a Python script on standard input, the document's most frequent unseen form (3,690 calls), in which `>=` is ordinary code:

| Invented command | Old | Narrowed |
|---|---|---|
| `python3 - <<'EOF'` script with an `if len(d)>=1` that writes the live `settings.json` | **hard** | none |
| The same kind of script writing a bare `CLAUDE.md` | soft | none |
| A script on standard input, `perl -i -pe` or `sed --in-place` that puts the text `install.sh` into `CLAUDE.md` | soft | none |
| `patch` whose hunk for `CLAUDE.md` holds `>=` | soft | none |
| The `settings.json` script without a `>=` | none | none |

The first row loses a refusal that applies in every session. In the container the live `settings.json` is writable by the agent (`devcontainer-config/link-claude-home.sh`: "`node` can still edit the merged result"). The last row shows the loss is small: the same script without a comparison already passes. In the replay, 7 of the 102 freed commands are scripts on standard input, and none of the 102 writes a protected file.

The narrowing is still reasonable under S1, which accepts a relaxation that states its residual risk. The document has to state it.

**Recommendation:** Reword C1 to what the pick meets: "no command is freed whose write the pattern recognises as a write; writes caught only by a misread word are a stated loss". Drop "gives nothing up". In the bypass table, lead that row with a script on standard input containing `>=`, and say it includes hard refusals. Add C1's success test to acceptance criterion 4, which now only "lists what is freed by count": no freed command may write a protected file.

#### 2. Decision 3's reason, that a checkout's skill file steers nobody before release, is not true of two readers

**Severity:** Medium
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:198`, also `:192`, `:199`, `:271`
**Boundary:** B2, B3
**Move:** 1 (trace the trust boundaries)
**Confidence:** High on the readers (read, not run); Medium on how often they matter
**Legibility-target:** for-author

Evidence:
> so a checkout's `skills/x/SKILL.md` steers nobody until it is merged and released.

- **This repo's own eval runner.** `test/skills/generate-reports.bash` sets `SKILL_FILE` to the checkout's `skills/<skill>/SKILL.md` and passes it as `--system-prompt-file` to a live `claude -p`. A build that edits a skill and regenerates its reports runs that text before any merge. The runner limits the damage: a temp directory, a restricted tool list, `--safe-mode`. "Steers nobody" is still wrong.
- **Links from a project into a checkout.** The README tells users of other tools to run `ln -s ~/claude-workflows/skills /path/to/project/skills`. For them an edit in that checkout is live at once.

The second reader matters most for candidate 4, which the document offers to the owner. Its exception covers a path under `.claude/` or one "the config folder points to". It does not cover a project whose own `.claude/skills` is a link to its `skills/` folder. There an Edit of `skills/x/SKILL.md` is live in that project, is not spelled under `.claude/`, and is not reached from the config folder. A build following the line as written would drop the ask on a live skill file in a marked session.

Leaving the disagreement alone, the actual pick, is not affected.

**Recommendation:** Say "in this repo, no interactive session loads it before a release; the eval runner does, with restricted tools". For candidate 4 (`:192`, `:271`), widen the exception to any skill folder that a `.claude/` folder links to, the project's own included, or limit the line to this repository. The owner should see that condition before choosing.

#### 3. The watch that would reopen decision 1 has nothing to run it

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:272`, also `:34`, `:150`, `:170`
**Boundary:** B1
**Move:** 3 (check the error path)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
> 4. **Watch:** a shell edit of a bare `CLAUDE.md`, `CLAUDE.local.md` or `AGENTS.md` in a marked session. One seen reopens decision 1, with candidate 5 as the start.

> - The scripts were scratch and are not kept.

Not widening is sound under S1, partly because one bad case would reopen it. The case being watched for is one the guard gives no opinion on, so nothing records it when it happens. Seeing it means replaying transcripts with the write-target reader, and that reader is being discarded. The sample is also thin: "in a marked session" means 6 sessions, so zero cases says little about a rare event. The document concedes the second point at `:151` but not the first.

**Recommendation:** Name what performs the watch, or call the decision final on present evidence. A cheap version is a transcript search for a marked session whose shell command holds both a bare instruction-file name and a script on standard input, run when the narrowing's own one-month check is due.

#### 4. The must-stay-stopped cases test only the ask, while the narrowing mostly changes refusals

**Severity:** Low
**Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:219`
**Boundary:** B1
**Move:** 5 (invert the access control model)
**Confidence:** High
**Legibility-target:** for-author

Evidence:
> `/usr/bin/python3 -c`, `install -m 644 a CLAUDE.md`, `/usr/bin/install a CLAUDE.md`, and `awk 'NR>=2' a >CLAUDE.md` stay stopped.

All three commands written out in full name a bare `CLAUDE.md`, which is the soft rule. Yet 53 of the 56 firing stops removed are hard refusals. The existing suite pins `cp` and `mv` on global files, but a search of it found no `rsync` case, and no interpreter reached through a `node/` folder. That last one is where the `/` lookahead could go wrong: `/home/node/.nvm/versions/node/v20/bin/node -e` must skip two `node/` folders and still match the third `node`. The scratch pattern does this correctly (hard on both guards). No criterion would catch a build that does not.

**Recommendation:** Add must-stay-hard cases on `~/.claude/settings.json` or `~/.claude/hooks/`: `rsync`, `install`, an `awk` with `>=` and a real redirect, and a `node -e` reached through a `node/` folder.

## Untested bypass candidates

- **The author's planned one-match-per-line search that keeps the newline.** Not in the reviewed commit. It needs its own check on continued lines.
- **The same commands through the live hook in Claude Code.** Only `bash_targets` was called. Criterion 6's `Live-verified:` trailer covers this at build time.

Tested, and still stopped by the narrowed copy: `cp` with a brace list, a tab, a continued line, `./` and `--`; `git mv`; `busybox cp`; `xargs cp`; `find -exec cp`; `$(which cp)`; `python3.12 -c` by path; `python3 -c` under a `python/` folder; `node -e` after a `cd` into `/home/node`. On global files, `cp`, `mv`, `install`, `rsync`, inline interpreters by path and an `awk` redirect all stay hard.

Tested, and freed: `/home/node/.venv/bin/pytest -c` and `bash /home/node/x.sh -c`, each naming `CLAUDE.md`. Both go from hard to none. Neither is a write in itself, so this is the intended effect.

## Answers to the questions asked

| Question | Answer |
|---|---|
| Does a narrowing lose a stop an ordinary command needs? | Not where the misread word is the writing command: every such form tried stays stopped. Yes where another unseen form does the writing (finding 1). |
| Is not widening sound? | Yes under S1: the wider forms are mostly wrong, and other open routes remain. Its reopening condition needs a means (finding 3). |
| Does decision 3 describe the protection correctly? | Not fully (finding 2, and the fact-check's note on reference files). The pick stands. |
| Is the bypass table complete enough? | After the continued-line row and finding 1's rewording, yes for the forms tried here. |
| Does the document leak transcript text? | None found on a full read. It holds counts, generic paths, a repo file name and short flag fragments. It was not compared by machine against the records. |

## Endorsement Claims

- **Claim:** On the 102 recorded commands the narrowing frees, the study's target reader finds no protected file written.
  **Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:12`
  **Evidence:** executed
  **Verified:** the replay was re-run through the narrowed copy and gives 102; the fact-check (Claim 3a) found no protected or unresolved target among them.
  **Not verified:** writes made by a script those commands run by path.
  **route: code-fact-check**

- **Claim:** The document's text shows no quoted transcript command.
  **Location:** `docs/working/research-2026-12-23-write-guard-write-detection.md:1-273`
  **Evidence:** read-static
  **Verified:** the whole file and the branch's one commit message were read.
  **Not verified:** a machine comparison of its code spans with the recorded commands.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The diff is prose and one pattern sketch, with no exec, fetch, deserialization or path-building call.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Narrowing frees real writes by unseen forms; C1 contradicts the bypass table | Medium | B1 | `:122`, `:230` | High |
| 2 | Checkout skill files have readers before release; candidate 4's exception misses project links | Medium | B2, B3 | `:198`, `:192` | High / Medium |
| 3 | The watch that reopens decision 1 has nothing to run it | Low | B1 | `:272` | High |
| 4 | Must-stay-stopped cases cover only the soft rule | Low | B1 | `:219` | High |

## Overall Assessment

The three decisions hold up: do not widen, narrow the three misreadings, leave the skill-file rule for the owner. All four findings can be fixed by editing the document. None needs a different choice. Finding 1 matters most, because a builder is told that nothing stopped today will pass, and that is false for the most common way agents edit files here. No findings beyond these within the code paths read; the endorsement claims are scoped as stated.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to /workspace/.worktrees/wt-2026-12-23-write-guard-write-detection/docs/reviews/security-review-2026-12-23-write-guard-write-detection.md, structured per the security-reviewer skill.
- **Answered:** all five questions, with probes on both guards and counts from the study's records.
- **Out of scope:** the guard's current gaps, which names it protects, a hostile author (constraints S1), and the fact-check's known findings.
- **Escalate:** nothing now. If candidate 4 is offered with Q-515 (whether the guard should go on asking), the owner should see finding 2's condition with it.
