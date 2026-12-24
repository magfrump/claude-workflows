# API Consistency Review: fix/loops-stuck-on-approval

**Commit:** 003f19555

**Scope:** `git diff main...HEAD` at 003f19555 (10 files)
**Date:** 2026-12-23
**Based on:** `docs/reviews/code-fact-check-report-2026-12-23-fix-loops-stuck-on-approval.md` ("Claims Requiring Attention" on). I read the code and docs. I did not run the guard.

### Baseline Conventions

- **Decision output.** `guard-trusted-writes.py` answers through one `emit(decision, reason)` JSON envelope, or stays silent for "no opinion". The other blocking hook, `live-verify-gate.sh`, uses stderr and exit 2. `auto-approve-allowed-commands.sh` emits only `allow`.
- **Deny texts.** Each says what matched, states the rule, then gives a way round per situation. The hard Bash deny states its rule outright ("Bash can't write these") and offers a script only as a read route. The comment above it (`hooks/guard-trusted-writes.py:689-692`) records that as a deliberate choice.
- **Ask texts.** They address a reviewer ("Review it for ... before allowing") and end with the fetch list. The unreadable-marker ask also says how to stop the asks.
- **Input fields.** All are read with `data.get(...)`, and a missing or odd value never raises.
- **Agent-facing docs.** `global-instructions/CLAUDE.md:331` sends an agent that meets a denial to `guides/sandbox-tool-map.md`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `SUBAGENT_BASH` | module constant (reason text) | `WRITE_PRIMITIVE`, `SOFT_FRAG`, `HARD_FRAG` | `hooks/guard-trusted-writes.py` | Consistent: upper-case, public-style. It is the first reason text held in a constant; the others are inline in `emit(...)`. |
| `subagent_bash` | parameter of `soft_gate` | `what`, `review`, `limit=200` (`_clean`) | `hooks/guard-trusted-writes.py` | Consistent: snake_case, optional, last. The other `soft_gate` caller is unaffected. |
| `agent_id` | hook input field read | `session_id`, `tool_name`, `tool_input` | `hooks/guard-trusted-writes.py` `main()` | Consistent: Claude Code's own name. No other file in `hooks/` reads it. |

### Findings

#### 1. "Breaks the same rule" refers to a rule the new text never states, and the script route is wider than in the sibling deny

**Severity:** Inconsistent
**Location:** `hooks/guard-trusted-writes.py:283-287` (excerpt truncated inside the string)
**Move:** 4, error consistency
**Confidence:** High on the wording, Medium on the effect
**Legibility-target:** for-author

Evidence:
```
"write as two separate commands, or read it with the Read tool. Put text that names it (a "
"script, a brief, a commit message) in a file with the Write tool and pass that file by "
"path, as in `git commit -F <file>`. If the command does change a policy file, make that "
"change with the Edit or Write tool, which asks the owner: a script that writes these "
"files breaks the same rule. If no one may be there to answer, leave the file as it is, "
```

In the hard deny (`:693-701`), "the same rule" points back to "Bash can't write these". That deny also limits its script route: "that route is for reads only". The new text took the closing phrase but not the rule or the limit. It suggests putting a script in a file two sentences before saying some scripts are a breach. The refused agent acts on this text alone, so the one line that closes the script bypass should be the clearest.

**Recommendation:** State the rule and limit the script route. For example: "Bash must not change a policy file in this session, directly or through a script. ... A script that only reads or names these files may go in a file with the Write tool and be run by path."

#### 2. The guide agents consult on a denial has no row for this refusal

**Severity:** Minor
**Location:** `guides/sandbox-tool-map.md:43` and `:16-25`
**Move:** 3, documentation drift
**Confidence:** High that the row is missing, Medium on its value
**Legibility-target:** for-author

Evidence: `| git commit -m with < / > in the message | Write the message to a $TMPDIR file, then git commit -F <file> | Known guard-trusted-writes false positive: ...` (backticks dropped, truncated).

This is the guard's only row, and it covers one shape. The branch updated the README and two operator guides, but not the document the global instructions name for a denial. Nothing there is false. The deny text carries its own way round, so the cost is small.

**Recommendation:** Add one row for a subagent's Bash command that writes something and names a skill or instruction file after a web fetch. Its equivalents are to split the read from the write, use the Read tool, or put the text in a file.

#### 3. The guard's own descriptions of the fetch list still say it belongs to an ask

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:62-63`, `:204-206`; `guides/cc-isolated-usage.md:204-205`
**Move:** 3, documentation drift
**Confidence:** High
**Legibility-target:** for-author

Evidence:
```
          The ask lists the session's last few fetches from the marker's log
# ── fetch log: name the web reads behind a taint ask ───────────────────────
# marker's EXISTENCE alone; this only enriches the ask text, so it reads the tail
the guard's review prompt
lists the last five and points at that file for the rest. The main thread is asked;
```

The new deny appends the same `fetch_summary(...)` (`:299-300`). These lines sit beside the ones in fact-check claims 23 and 31 but are not in that report's attention list.

**Recommendation:** Say "ask or subagent deny" in the two hook places and "prompt or refusal" in the guide, in the same edit that fixes claims 21, 23 and 31.

#### 4. On an unreadable marker, the ask says how to fix the cause and the deny does not

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:297-306`
**Move:** 7, asymmetry
**Confidence:** High on the difference, Medium on impact
**Legibility-target:** for-author

Evidence:
```
        why = (f"the guard could not read whether this session fetched web content ({err})"
               if err else "this session fetched web content")
...
                    f"before allowing. To stop these asks, fix what the error names, "
                    f"outside Claude (for example a web-taint directory, {TAINT_DIR}, "
```

The subagent's way round still works in this state. But the fault is persistent and only the owner can fix it. When asked, the owner saw both the error and the remedy. Now the error stops at the subagent, which is told to report only a policy change it skipped.

**Recommendation:** When `err` is set, append a sentence such as "Name this error in your report: it has to be fixed outside Claude."

#### 5. The prose route leaves out `--body-file`

**Severity:** Informational
**Location:** `hooks/guard-trusted-writes.py:285`, compared with `:703-704`
**Move:** 4, error consistency
**Confidence:** High
**Legibility-target:** for-author

Evidence: new text, "path, as in `git commit -F <file>`"; sibling, "pass it with `git commit -F <file>` " "or `--body-file <file>`."

An agent can generalise from the one example.

**Recommendation:** Add `or --body-file <file>` if the string is edited for finding 1. It is not worth an edit alone.

### Documents checked and still right for a subagent
(for-orchestrator-synthesis)

- **`guides/bare-host-hook-wiring.md:170-177`**: the check that expects `ask` sends a `Write` with no `agent_id`.
- **`guides/bare-host-hook-wiring.md:208-211`**: the false-positive note is about hard paths.
- **`hooks/wiring.json:30-31`** and **`docs/decisions/023-wire-hooks-from-the-image.md:64`**: both say the guard "denies writes".
- **`scripts/build-loop.sh:757`**: describes the hard deny.
- **`docs/roadmap.md:344-349`**: says the guard emits `ask` for a soft Bash write. That now holds for the main thread only. It is a dated planning note, so I am not filing it.
- **`workflows/`, `skills/`, `patterns/`, `global-instructions/`, `AGENTS.md`**: my searches found no description of the guard's ask.

### What Looks Good

- The deny uses the existing `emit` envelope and adds no second output format.
- The new parameter is optional and last, so the file-tool caller of `soft_gate` keeps its behaviour.
- An absent, null or empty `agent_id` falls back to the ask. The tests pin this. (route: code-fact-check)
- The new text says the guard "cannot tell from the text which file is written". That is more accurate than the main-thread ask, which says the command "writes to a trusted-policy file".
- No version step is needed. The contract narrows from ask to deny for one caller, and the README and both operator guides say so.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | "Same rule" has no stated rule; script route wider than the sibling's | Inconsistent | `hooks/guard-trusted-writes.py:283-287` | High / Medium |
| 2 | Denial guide has no row for this refusal | Minor | `guides/sandbox-tool-map.md:43` | High / Medium |
| 3 | Fetch-list descriptions still say "ask" only | Minor | `hooks/guard-trusted-writes.py:62-63`, `:204-206`; `guides/cc-isolated-usage.md:204-205` | High |
| 4 | Unreadable-marker deny gives no remedy or reporting step | Minor | `hooks/guard-trusted-writes.py:297-306` | High / Medium |
| 5 | `--body-file` omitted | Informational | `hooks/guard-trusted-writes.py:285` | High |

### Overall Assessment

The change fits the guard's existing contract: same envelope, same style of way round, a tolerant field read and a compatible signature. Nothing breaks a consumer beyond the intended ask-to-deny change. Finding 1 matters most, because the refusal text is the whole interface for a subagent and its anti-bypass sentence lost its referent. All five are text edits. Those to the hook change an enforcement file, so the commit needs a fresh `Live-verified:` trailer, and the blob hash recorded in `results/live.txt` will no longer match the guard.

## Goal-Alignment Note

- **Success criterion:** "an API consistency review in the skill's format, returned as your final message."
- **Answered:** the new refusal was compared with the guard's other deny and ask texts and with the other hooks that give a decision. The input field and function signature were checked, and the repo was searched for documents that describe the ask.
- **Out of scope:** exploitability of the script gap, the behaviour the fact-check already ran, and dated records under `docs/working/`, `docs/reviews/`, `archive/` and `runs/`, which I left out of the main document search. I changed nothing in the checkout.
- **Escalate:** nothing.
