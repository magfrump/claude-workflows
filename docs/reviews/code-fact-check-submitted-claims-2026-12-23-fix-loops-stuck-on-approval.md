# Code Fact-Check Report

**Commit:** c6514336

**Repository:** /workspace/.worktrees/wt-2026-12-23-loops-stuck-on-approval
**Scope:** nine submitted claims, branch at c6514336 against refs/heads/main (the "## Submitted claims" mode)
**Checked:** 2026-12-23
**Total claims checked:** 9
**Summary:** 7 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

No claim is refuted outright. Claims 4 and 8 each have a counterexample that narrows them. No claim matches an entry in `docs/reviews/hallucination-patterns.md`.

**Shared provenance.** `S` = `/tmp/claude-1000/s/756918319133/scratchpad/2026-12-23-loops-stuck-on-approval/sub3`. Both commands were started from the worktree; each script makes its own temp directory under `S`, changes into it and aborts on failure.

- **Run A** (claims 1-5, 7, 8): `timeout 120 python3 $S/probe.py > $S/probe.log 2>&1`, exit 0, 2026-12-23T17:39:17 to 17:39:48, Python 3.11.2.
  - Main's guard came from `git show refs/heads/main:hooks/guard-trusted-writes.py`. HOME and CC_WEB_TAINT_DIR were inside the temp directory.
  - It sent 1636 inputs to both guards and compared exit code, decision, reason, raw stdout and stderr. 819 of them had an absent or falsy `agent_id`.
  - Expected relation: identical, except that main's Bash "ask" becomes HEAD's "deny" when `agent_id` is truthy. Unexpected differences: 0.
- **Run B** (claims 6, 9): `timeout 120 python3 $S/replay_perf.py > $S/replay_perf.log 2>&1`, exit 0, 2026-12-23T17:39:48 to 17:39:56.

---

## Submitted Claims

## Claim 1: "HEAD's guard differs from main's only by turning a subagent's Bash 'ask' into 'deny'"

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:298-318`, `:714-720`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the decision for Bash, Edit, Write, MultiEdit, NotebookEdit and Read across eight taint-marker states and with CLAUDE_CONFIG_DIR unset, empty and set to an absolute directory; does not establish a relative CLAUDE_CONFIG_DIR, what Claude Code really sends as `agent_id`, or identical text in the internal-error deny (see claim 4).

The code diff adds one new branch, reached only from the Bash call site:

```python
# hooks/guard-trusted-writes.py:304-307
    if subagent_bash and (err or tainted):
        why = (...)
        emit("deny", SUBAGENT_BASH.format(why=why)
```
(first lines of the branch, `why` expression elided; excerpt ends :307; enclosing soft_gate() continues to :318 — read)

```python
# hooks/guard-trusted-writes.py:720
                      subagent_bash=bool(data.get("agent_id")))
```

The two inputs the author had not run (main → HEAD):

| Input | main thread | subagent |
|---|---|---|
| MultiEdit, config dir set | ask 22, deny 3, none 29: all identical | same counts: all identical |
| MultiEdit, default or empty config dir | ask 32, deny 12, none 64: all identical | same counts: all identical |
| Bash, config dir set | ask 22, deny 14, none 12: all identical | 22 ask→deny; 14 deny and 12 none unchanged |

In the default config, 88 subagent Bash asks became denies; 40 denies and 83 "none" were unchanged. No input went from ask or deny to "none".

`agent_id` is judged by truthiness: absent, `null`, `""`, `0`, `false` and `[]` keep the ask; `"0"`, `" "`, `7` and `["x"]` are denied.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `:665-773`; `S/probe.log`

---

## Claim 2: "The subagent refusal is built without the fetch log's URLs and queries"

**Submitted by:** security-reviewer
**Location:** `hooks/guard-trusted-writes.py:304-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all 110 subagent refusals in Run A, including unreadable markers and a 2000-line log; does not establish that the text holds no session-specific data, since the error form includes the OS error and marker path (claim 3).

`fetch_summary` is called in only one place, the main-thread ask: `"before allowing." + fetch_summary(TAINT_DIR / sid))` (`hooks/guard-trusted-writes.py:318`). The refusal's only variable part is `why`: a fixed phrase, or `({err})` from `taint_state`, which calls `os.stat(TAINT_DIR / sid)` (`:271`) and never opens the file.

A planted URL and query appeared in 0 of the 110 refusals. Main's ask showed them in 45 of the same cases, so the check could have detected a leak. A taint directory whose name contains `{why}` was not re-expanded.

**Evidence:** `hooks/guard-trusted-writes.py:223-276`, `:282-318`; `S/probe.log`

---

## Claim 3: "With a readable marker the refusal contains neither the logged fetch URL nor the marker's path"

**Submitted by:** security-reviewer (pass 2)
**Location:** `hooks/guard-trusted-writes.py:304-309`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers markers that can be stat'ed (normal, 2000-line, empty, and mode 000); does not establish the same when the stat fails, where the refusal does print the marker's full path.

With a readable marker, `why` is the constant `"this session fetched web content"` (`hooks/guard-trusted-writes.py:306`). None of those refusals held the URL or path.

When the stat fails, the path is shown: `PermissionError: [Errno 13] Permission denied: '<taint dir>/sess'`. This happened in all 40 refusals with an unsearchable directory or a taint "dir" that is a file, and in the one with a 300-character session id. The claim's qualifier excludes these, and the URL was absent there too.

**Evidence:** `hooks/guard-trusted-writes.py:258-276`, `:304-309`; `S/probe.log`

---

## Claim 4: "Main-thread output (exit code, decision, reason) is identical on main and HEAD"

**Submitted by:** security-reviewer (pass 2)
**Location:** `hooks/guard-trusted-writes.py:298-318`, `:160-191`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers exit code, decision, reason and stderr for 819 main-thread inputs plus six malformed or deeply nested ones; does not establish other internal-error routes, such as a missing working directory.

All 819 were byte-identical, including an `--agent` session (`agent_type` only). Malformed JSON, a BOM, a list and bad UTF-8 were also identical.

**Counterexample:** JSON nested 200,000 deep. Both guards exit 0 and deny, but the reason says `hit an error at line 640` on main and `line 677` on HEAD. The error handler prints its own source line: `f"line {where} before it could judge this call ({what}), so it refuses the "` (`hooks/guard-trusted-writes.py:183`). The cause is only that lines moved.

Precise version: identical, except for the source line number in the internal-error deny.

**Evidence:** `hooks/guard-trusted-writes.py:160-191`, `:677`; `S/probe.log`

---

## Claim 5: "The refusal and the guide row name the folders to avoid, and the row has the route for a real change"

**Submitted by:** api-consistency-reviewer
**Location:** `guides/sandbox-tool-map.md:44`, `hooks/guard-trusted-writes.py:292-296`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the wording of both texts and that the five named folders are the ones where a scratch `.txt` Write asks; does not establish that avoiding the folders is enough, because file names matter too.

- Refusal: "not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too" (`hooks/guard-trusted-writes.py:292-293`).
- Row: "(not below a folder named `.claude`, `skills`, `memories`, `commands` or `agents`)" and "For a real change use Edit or Write, which still asks, or leave it and report it" (`guides/sandbox-tool-map.md:44`).
- Run: a subagent's Write of `m.txt` asked below each of the five folders, and got no opinion in the scratch root, `notes/` and `hooks/`.

**Residue:** a scratch file named `CLAUDE.md` or `x.mdc` in an ordinary scratch folder also asks. Neither text says so.

**Evidence:** `guides/sandbox-tool-map.md:44`, `hooks/guard-trusted-writes.py:282-296`, `:416-430`; `S/probe.log`

---

## Claim 6: "replay.py.txt: an unknown flag and an unparsable --until exit 2 with a message; '--until TIME' with a space is accepted; the summary line prints the cutoff"

**Submitted by:** api-consistency-reviewer
**Location:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:30-37`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the four stated behaviours on a four-call transcript I made; does not establish handling of a parsable `--until` without a timezone, which crashes, or the correctness of the recorded counts in `results/`.

The parser is strict: `ap = argparse.ArgumentParser(allow_abbrev=False)` and `ap.add_argument("--until", type=parse)` (both in `replay.py.txt`).

| Input | Result |
|---|---|
| `--bogus`, `-x`, `--unti=…`, extra positional | exit 2, "unrecognized arguments: …" |
| `--until yesterday`, `--until=`, `--until 2026-13-45T00:00:00Z` | exit 2, "argument --until: invalid parse value: …" |
| `--until` with no value | exit 2, "expected one argument" |
| `--until 2026-12-23T12:30:00Z` (space) and `--until=…` | exit 0, same output, 3 of 4 calls kept, "until 2026-12-23 12:30:00+00:00" |
| no `--until` | exit 0, "until the end" |

**Residue:** `--until 2026-12-23` and `--until 2026-12-23T12:30:00` (no timezone) exit 1 with a traceback: `TypeError: can't compare offset-naive and offset-aware datetimes`, at line 65, `if until is None or at < until:`. These values parse, so they fall outside the claim, but the usage text says only `ISO_TIME`.

**Evidence:** `runs/guard-subagent-deny-2026-12-23/replay.py.txt:26-37`, `:65`; `S/replay_perf.log`

---

## Claim 7: "The refusal uses the existing emit envelope, and subagent_bash defaults to off, so the file-tool caller of soft_gate is unaffected"

**Submitted by:** api-consistency-reviewer
**Location:** `hooks/guard-trusted-writes.py:298`, `:307`, `:769-770`
**Type:** Architectural / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the envelope's keys and both `soft_gate` callers in this file; does not establish how Claude Code presents the deny to a subagent, or that a subagent's file-tool ask gets answered.

The signature is `def soft_gate(sid: str, what: str, review: str, subagent_bash: bool = False):` (`:298`). The refusal goes through `emit("deny", …)` (`:307`). The file-tool caller passes no fourth argument:

```python
# hooks/guard-trusted-writes.py:769-770
            soft_gate(sid, f"this write targets a trusted-policy file ({name})",
                      "injected instructions")
```
(excerpt ends :770; enclosing main() continues to :773 — read)

Every refusal had the same JSON keys as main's ask. All 162 subagent asks from Edit, Write and MultiEdit stayed asks with identical reasons.

**Evidence:** `hooks/guard-trusted-writes.py:197-202`, `:298-318`, `:714-720`, `:768-770`; `S/probe.log`

---

## Claim 8: "'git commit -F <file>' by path gets no opinion for a subagent in a marked session, even when the file is named CLAUDE.md in a /tmp folder or lies below ~/.claude/jobs"

**Submitted by:** api-consistency-reviewer
**Location:** `hooks/guard-trusted-writes.py:613-662`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the guard's answer to the command text for 21 spellings; does not establish that the earlier Write of that file is unasked (a file named `CLAUDE.md` asks, claim 5), or that git accepts the file.

It holds for the plain form, because `git commit -F` matches no write pattern: `if not has_write: return None` (`:649-650`, joined). "No opinion" was confirmed for:
- `/tmp/scratch/CLAUDE.md`, a quoted path with a space, and `--file=`
- `~/.claude/jobs/j1/CLAUDE.md` and `~/.claude/jobs/j1/hooks-msg.txt`
- a chain with `git add -A &&`
- `2>&1`, `2>/dev/null` and `2>&1 | tail -3`

**Counterexamples:** the write pattern matches words anywhere in the text, including inside the path: `r"|\b(cp|mv|install|rsync)\b"` (`:619`).

| Command | main | HEAD |
|---|---|---|
| `git commit -F /tmp/install/CLAUDE.md` | ask | deny |
| `git commit -F /tmp/fix-install-docs/CLAUDE.md` | ask | deny |
| `git commit -F ~/.claude/jobs/cp-fix/CLAUDE.md` | deny | deny |
| `git commit -F ~/.claude/jobs/install-1/hooks.txt` | deny | deny |
| `git commit -F /tmp/s/CLAUDE.md > log` or `\| tee log` | ask | deny |

The matching is the same on main; HEAD changes only what follows from it. A neutral file name avoided it: `~/.claude/jobs/install-1/msg.txt` got no opinion.

Precise version: no opinion, unless the command redirects or tees to a file, or the path holds a write word (`cp`, `mv`, `install`, `rsync`, `tee`, …) along with a policy file name.

**Evidence:** `hooks/guard-trusted-writes.py:613-662`; `S/probe.log`

---

## Claim 9: "The branch adds no measurable time per guard call" (ordinary, soft on the main thread, soft in a subagent)

**Submitted by:** performance-reviewer
**Location:** `hooks/guard-trusted-writes.py:298-318`, `:714-720`
**Type:** Performance
**Verdict:** Verified
**Confidence:** Medium
**Verification mode:** executed
**Scope:** Covers whole-process time for three Bash cases at 40 interleaved runs per guard, on a busy machine; does not establish that a difference below about 2 ms is absent, or cover file-tool calls.

| Case | Median main / HEAD (ms) | Paired difference, median | Mean ± standard error |
|---|---|---|---|
| ordinary (`ls -la`) | 25.10 / 25.17 | -0.11 | +0.88 ± 1.10 |
| soft, main thread | 29.10 / 28.61 | -0.33 | -0.92 ± 0.81 |
| soft, subagent | 22.88 / 22.45 | -0.33 | +0.27 ± 0.68 |

Each mean is within about 1.2 standard errors of zero. Confidence is Medium because the load average was 17 to 19. The code agrees: the added work is one dictionary lookup at `:720`, a branch, and one string format on the refusal path, which skips the log read at `:318`.

**Evidence:** `hooks/guard-trusted-writes.py:298-318`, `:714-720`; `S/replay_perf.log`

---

## Claims Requiring Attention

### Incorrect
- None.

### Stale
- None.

### Mostly Accurate
- **Claim 4** (`hooks/guard-trusted-writes.py:183`): the internal-error deny prints a source line number, 640 on main and 677 on HEAD. Everything else tested is identical.
- **Claim 8** (`hooks/guard-trusted-writes.py:619`): a path holding a word such as `install` or `cp` plus a policy file name is refused, as is a redirect or `tee` to a file.

### Unverifiable
- None.

## Goal-Alignment Note

- **Success criterion:** "a verdict on each of the nine submitted claims, in the skill's format, returned as your final message."
- **Answered:** yes, all nine, each by execution with inputs of my own. MultiEdit and CLAUDE_CONFIG_DIR were both run for claim 1.
- **Out of scope:** what Claude Code really sends as `agent_id` (I did not run `run-live.sh.txt`), real transcripts, the recorded counts in `results/`, and a relative CLAUDE_CONFIG_DIR. I changed nothing in the checkout. `git status` showed four modified `docs/reviews/code-fact-check-report-…` files (the merged report and r1 to r3) before I ran any probe; they are not mine.
- **Escalate:** nothing blocking. Three small points for you to judge:
  1. The refusal recommends `git commit -F <file>`, which is itself refused when the path pairs a write word with a policy file name (claim 8).
  2. Neither text says that a scratch file *named* like a policy file makes Write ask (claim 5).
  3. `replay.py.txt --until` with no timezone ends in a traceback, exit 1 (claim 6).
