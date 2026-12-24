Commit: be3cc29e

# Security Review: fix/guard-redirect-no-space

**Scope:** `git diff main...HEAD` (3 commits), plus all of `bash_targets`, `soft_gate`, `taint_state`, `main` and the `TODO(N2)`/`TODO(A8)` blocks in `hooks/guard-trusted-writes.py`
**Date:** 2026-12-23
**Based on:** the fact-check results summarised in the task brief (I did not read the full report)

**Bottom line:** nothing blocks the merge. No former stop becomes a pass, and the newly stopped reads are proportionate. The likeliest open route is not a spelling before the name. It is a Python heredoc, which the guard does not see as a write at all. One recorded command from this project edited the repo `CLAUDE.md` that way, and the new guard still gives it no opinion. That gap is older than this branch, but the header does not name it.

## Trust Boundary Map

```
B1: [web text in a fetched session] → [agent composes a Bash command]       → [guard: bash_targets + soft_gate]
B2: [Bash command text]             → [WRITE_PRIMITIVE, then SOFT_FRAG]     → [shell writes an instruction file every later session loads]
B3: [guard decision]                → [ask (main thread) / deny (subagent)] → [owner, or the agent's next step]
```

```
S1: tool_input.command     request-time      UNTRUSTED for "which file is written"; it is only pattern-matched, never executed by the hook
S2: agent_id, session_id   request-time      set by Claude Code; trusted for choosing ask or deny
S3: taint marker           runtime-mutable   trusted for S1-class slips; the agent could remove it (known, unchanged)
S4: SOFT_FRAG and WRITE_PRIMITIVE  code-constant  trusted
```

The branch changes only the B2 matcher (`SOFT_FRAG`). It moves no boundary, and the hook still executes nothing from S1. A command must match both patterns to be stopped, so widening `SOFT_FRAG` does nothing for a write that `WRITE_PRIMITIVE` misses.

## Findings

#### 1. Ordinary in-place edits of a bare instruction file still get no opinion, and the header's list of unseen writes leaves them out

**Severity:** Medium (skill floor rule: a named mechanism in a reachable environment). Pre-existing, not introduced here, and not a reason to hold the merge.
**Location:** `hooks/guard-trusted-writes.py:617-631` (`TODO(A8)`, `WRITE_PRIMITIVE`); `docs/working/research-2026-12-23-guard-redirect-no-space.md`, "For the dev cycle" item 2
**Boundary:** B2
**Move:** 11 (bypass enumeration)
**Confidence:** High on the mechanism (executed). Medium on how often it happens in a marked session.
**Legibility-target:** for-orchestrator-synthesis

**Evidence.** The code:
```
    r"|\btee\b|\bsed\b[^\n|;&]*\s-\w*i\w*\b"       # tee, sed -i
    r"|\b(python[0-9.]*|node|perl|ruby)\b[^\n]*\s-[ce]\b"  # inline interpreters
```
The A8 list names only `` `python3 script.py` (non-inline interpreters) `` in this area.

Each command below wrote the file in both bash and zsh. Old and new guard both gave no opinion, asked as a subagent in a marked session:

| Command | Why it is missed |
|---|---|
| `python3 - <<'EOF'` … `Path('CLAUDE.md').write_text('new')` … (also `python3 <<'EOF'` with `open(…,'a')`) | no `-c`, and `<<` is not a write |
| `perl -i -pe 's/a/b/' CLAUDE.md` (also `-0777 -i -pe`, `-i -ne`) | the pattern wants `-e` alone; `perl -pi -e` is stopped |
| `sed --in-place 's/a/b/' CLAUDE.md` | only the short flag is known |
| `sed 's/a;/b/;s/a/b/' -i CLAUDE.md` | a `;`, `\|` or `&` in the script before `-i` ends the match |
| `patch -p0 <<'EOF'` … | not a known write |

The Python heredoc is how agents here routinely edit files. I searched this project's transcripts (58,546 distinct commands):
- 38 Python heredocs that name one of these files and contain a write call get no opinion. Most of them only mention the name in prose and write another file.
- One is a real edit of the repo's own file: `p='CLAUDE.md'` … `s=s.replace(old,new); open(p,'w').write(s)`. I did not check whether that session was marked.
- `perl -i -pe` or `-ne` appears in 9 commands. None of the extracts I saw targeted an instruction file.

An agent steered by web text would reach for the same form without trying to evade anything, so S1 does not put this out of scope.

The research doc says "Nothing new to file. The spellings still open are in the guard's header; each needs a deliberate or rare form". That holds for characters before the name. It does not hold for writes to a bare name overall.

**Settled status:** the A8 deferral covers the class. Its log row (override-log, 2026-09-21) sets the revisit trigger as "the next change to WRITE_PRIMITIVE, or any live bypass seen via one of these commands". The forms above are not in that row or in the TODO. The recorded `CLAUDE.md` edit is close to that second condition.

**Recommendation:** in this branch, at most add these forms to the `TODO(A8)` comment and narrow the research doc's sentence. File `WRITE_PRIMITIVE` as its own unit and replay it first: catching every Python heredoc that names the file would also stop most of those 38, which are ordinary doc edits.

#### 2. The header's account of what is left is mostly true but incomplete

**Severity:** Informational (documentation; every form was already open before this branch)
**Location:** `hooks/guard-trusted-writes.py:122-131` and `:653-656`
**Boundary:** B2
**Move:** 2 (implicit assumption)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:** "Most of those make another name (`MY-CLAUDE.md`) or a mention (`HEAD:CLAUDE.md`, a backtick or `(` in prose), but these can still write the file: …" and "Also unseen: a name the text does not hold whole (TODO(N2) below)."

- **Quoting inside an inline interpreter.** ``node -e '…writeFileSync(`CLAUDE.md`,"b")'`` and `perl -e 'open F, ">", q(CLAUDE.md)…'` both wrote the file and got no opinion. This confirms the fact-check. The header calls a backtick and `(` only "a mention … in prose", so a reader would conclude the opposite. The node form is the likelier one in honest work.
- **The `TODO(N2)` pointer does not deliver.** That block is introduced as "writes a global policy file", and it lists split `.claude` names. It has no example of a split bare name. The ordinary ones are `cp t/{CLAUDE,AGENTS}.md .`, `sed -i s/a/b/ *.md` and `for f in CLAUDE AGENTS; do echo x >> $f.md; done`. All three wrote the file with no opinion.
- **Small omissions.** `${F-CLAUDE.md}` (default without the colon) and zsh's `$D[1]CLAUDE.md` also write the file.
- **The comment above `SOFT_FRAG`** says "the characters a shell lets directly precede it in a write". The set is a chosen subset, as its own last sentence admits.

**Recommendation:** add the backtick and `q(…)` case to the header's "can still write" list. Put one brace or glob example beside "does not hold whole". Change the comment to "characters a shell lets directly precede it, less those that mostly mark a mention". Do not widen the pattern for these: the research doc's own counts show 15 to 29 false stops for candidates 4 and 5.

#### 3. The newly stopped reads are proportionate under S1

**Severity:** Informational (no action needed)
**Location:** `hooks/guard-trusted-writes.py:659`; pinned in `test/hooks/guard-subagent-deny.bats` ("a command that only names a file right after a closed character …")
**Boundary:** B3
**Move:** 5 (invert the model)
**Confidence:** High
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `|(^|[\s\"'=/\\{},)]|>[|&!]*)(AGENTS|CLAUDE|CLAUDE\.local)\.md`

- **What is newly refused,** beyond the two pinned cases: `wc -l {CLAUDE.md,AGENTS.md} > h`, `rg -g '!{CLAUDE.md,AGENTS.md}' x > h`, `git log -- docs,CLAUDE.md > h`, and a heredoc whose text holds `README.md,CLAUDE.md` or `->CLAUDE.md`.
- **What still passes:** the same reads without an output file, including with `2>/dev/null` or `2>&1`. So do `rg '(^|/)CLAUDE\.md' > h`, `rg -g '!CLAUDE.md' x > h`, and prose with the name in backticks or parentheses.
- **Cost:** it applies only in marked sessions. The branch's replay found 5 newly stopped commands in 58,235, all notes about this gap.
- **Way out:** the refusal text's route (split the read from the write, or pass prose by file) works for each.
- **Benefit:** `cat x>CLAUDE.md`, `cat<<EOF>CLAUDE.md`, `:>CLAUDE.md` and `git show HEAD:CLAUDE.md >CLAUDE.md` are plain honest spellings, and all are now stopped.

**Recommendation:** none.

## Untested bypass candidates

- `rsync host:CLAUDE.md .`: the header treats a colon before the name as a mention, but here the remote copy lands on `./CLAUDE.md`. `rsync` is a known write, yet the guard gives no opinion (executed). The write itself is untested, because a remote host is needed.
- `ed -s CLAUDE.md <<<…`: the guard gives no opinion. The file did not change in my probe, and I did not establish why.
- `vim -es`, `ex` and `git apply` were not run.

## Endorsement Claims

- **Claim:** every string the old `SOFT_FRAG` matched is matched by the new one, so no former soft stop becomes a pass.
  **Location:** `hooks/guard-trusted-writes.py:657-659`
  **Evidence:** executed
  **Verified:** the diff only adds characters to the existing set and one alternative; the other two branches of the pattern are unchanged, and `bash_targets` uses it only in a `.search` truth test after the hard rules. About 85 probe commands through both guards showed no stop-to-pass change.
  **Not verified:** I did not rerun the 58,235-command replay.
  **route: code-fact-check**
  **Legibility-target:** for-automated-gate

- **Claim:** the wider pattern adds no super-linear matching cost on long operator runs.
  **Location:** `hooks/guard-trusted-writes.py:659`
  **Evidence:** executed
  **Verified:** 128 KiB runs of `>`, `|`, `&`, `>&`, `>|!`, `{`, `\`, `,`, `>&&&&&&&&` and newline each took 0.08 to 0.14 s for the whole hook process. The old guard took 0.07 to 0.17 s.
  **Not verified:** inputs longer than 128 KiB.
  **route: code-fact-check**
  **Legibility-target:** for-automated-gate

- **Claim:** the new tests check both callers, and marked and unmarked sessions, for all 17 spellings.
  **Location:** `test/hooks/guard-subagent-deny.bats:110-171`
  **Evidence:** executed
  **Verified:** I ran `guard-subagent-deny.bats`; 11 of 11 pass.
  **Not verified:** the guard's other suites, and the live run recorded in `results/live.txt`.
  **Legibility-target:** for-automated-gate

The matcher as a whole is not endorsed, because the candidates above are open.

## Primitive sweep

Primitive sweep: no dangerous primitives in scope. The hook change is one regex and comments. The new files under `runs/` are `.txt` records that nothing executes.

## Summary Table

| # | Finding | Severity | Boundary | Location | Confidence |
|---|---------|----------|----------|----------|------------|
| 1 | Python heredoc, `perl -i -pe`, `sed --in-place` and similar get no opinion and are not listed (pre-existing) | Medium | B2 | `hooks/guard-trusted-writes.py:617-631` | High / Medium on frequency |
| 2 | Header's list of what is left is incomplete | Informational | B2 | `hooks/guard-trusted-writes.py:122-131`, `:653-656` | High |
| 3 | Newly stopped reads are proportionate | Informational | B3 | `hooks/guard-trusted-writes.py:659` | High |

## Overall Assessment

The change is a strict tightening of one pattern. It closes the spellings an honest agent is most likely to type and costs almost nothing in recorded use. I found no flaw introduced within the code paths read, and the two routed claims are pending execution verification by code-fact-check. The most useful follow-up is outside the diff: the guard's idea of "a write" now lags its idea of "a name", and the Python heredoc is the form that matters. For this branch, a few words in the header and in the research doc's "Nothing new to file" line would make the record accurate.

## Goal-Alignment Note

- **Success criterion:** a report structured per the security-reviewer skill, returned as the final message.
- **Answered:**
  - No former stop becomes a pass.
  - The likely spellings still open are the Python heredoc, `perl -i -pe`, `sed --in-place`, `{CLAUDE,AGENTS}.md`, `*.md`, and a backtick-quoted name in `node -e`.
  - The header is true in what it lists but leaves out the forms in findings 1 and 2.
  - The newly stopped reads are proportionate under S1.
- **Out of scope:** a deliberately hostile loop (constraints S1), and the deferred A8 and N2 classes beyond the missing entries noted. I read FP-220 to FP-225 but did not check them against their source docs.
- **Escalate:** finding 1 goes to the dev cycle as a separate `WRITE_PRIMITIVE` unit. The orchestrator should decide whether the recorded `CLAUDE.md` edit meets the A8 row's revisit trigger.

Probe scripts, with no process left running: `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sec1/probe.py` and `/tmp/claude-1000/s/197459234517/scratchpad/2026-12-23-guard-redirect-no-space/sec1/hist.py`. The live guard refused one of my own commands (a heredoc append plus a `.claude` path); I made that change with the Edit tool instead, the route the refusal text gives. I changed nothing in the worktree.
