Commit: a962abd8

# API Consistency Review — fix/guard-redirect-no-space

**Scope:** `git diff main...HEAD` (5 commits), self-read; surface = the guard's decisions, refusal text, header, guides, FP entries, test and `runs/` conventions
**Date:** 2026-12-23
**Based on:** the pass's merged fact-check result (summary in `shared3.md`)

Method: reading and grep only. I ran neither the guard nor the bats suites; behaviour claims rest on the fact-check. `shared3.md` did not exist at my first read. I read it whole once it was written, before reviewing the diff.

### Baseline Conventions
- **Decisions:** a SOFT Bash hit asks on the main thread and denies in a subagent, only when the session is tainted. HARD is decided first. "No opinion" is exit 0 with no output.
- **Vocabulary in the guard:** "trusted-policy file" or "policy file" in reasons. The guides also say "instruction file".
- **Header:** documents each tier; open gaps are cross-referenced by `TODO(N2)` and `TODO(A8)`.
- **FP entries:** `- **FP-NNN** date symptom: cause: fix: ref:`, hyphenated and sequential. The file defines a starter vocabulary and a later table of "the categories".
- **Tests:** full-sentence titles; `snake_case` helpers fill an UPPERCASE array; `expect "0 <decision>" cmd session [agent]`.
- **Runs:** `runs/<topic>-<date>/`, scripts stored as `.txt`, output under `results/`.

### Name-Pattern Audit

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `unspaced_writes` / `UNSPACED` | test helper | `harmless_shapes`/`HARMLESS`, `real_writes`/`REAL` | `test/hooks/guard-subagent-deny.bats:62-90` | Consistent |
| 3 new `@test` titles | test | "a scratch write beside a policy file's name: …", "a write the text rules catch never passes: …" | same file, `:92-101` | Consistent |
| `runs/guard-redirect-no-space-2026-12-23/` | run dir | `guard-subagent-deny-2026-12-23`, `guard-taint-check-2026-12-15` | `runs/guard-*` | Consistent |
| `run-live.sh.txt`, `results/live.txt` | run files | same names | `runs/guard-*/` | Consistent (same arguments too) |
| `enumerate.py.txt`, `measure.py.txt`, `spell.sh.txt` | run files | `replay.py.txt` | `runs/guard-subagent-deny-2026-12-23/` | Names consistent; output not stored (finding 4) |
| "instruction file" | refusal term | "trusted-policy file", "policy file" | `hooks/guard-trusted-writes.py:289-308` | Inconsistent within one message (finding 1) |
| FP-220 to FP-225 | entry IDs | FP-217 to FP-219 | `docs/failure-patterns.md:360-362` | Consistent; no other local branch uses these numbers |
| `cause:race-condition`, `cause:incomplete-regex`, `fix:extend-regex`, `fix:fix-boundary`, `fix:invalidate-cache` | FP field values | `guard-misses-subject`, `rekey-the-guard`, `invalidate-state` | `docs/failure-patterns.md` vocabulary sections | Defined, but first use in the log (finding 3) |

### Findings

#### 1. The refusal uses a third, undefined term for the files it protects

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:304-305`
**Move:** #2 naming, #4 error consistency
**Confidence:** Medium
**Legibility-target:** for-author

Precedent: "trusted-policy file (a skill, memory, …)" and "policy file" used in `hooks/guard-trusted-writes.py:289-308`

**Evidence:** `"in `git commit -F <file>`. Keep that file in your scratch directory, not named like an "` / `"instruction file and not below a folder named .claude, skills, memories, commands or agents: there a Write can ask too. If the "`

The message opens by defining "a trusted-policy file (…)" and ends with "a policy file". "Instruction file" appears only in the new clause, and no other hook reason uses it. A subagent acts on this text alone and must guess that it means CLAUDE.md, CLAUDE.local.md or AGENTS.md. It would not infer `*.mdc` or `managed-settings.json`, which also ask (the fact-check's caveat). The clause does match `guides/sandbox-tool-map.md:44`, so guide and refusal now agree.

**Recommendation:** At the hook's next edit, say "not named CLAUDE.md, CLAUDE.local.md, AGENTS.md or *.mdc". It changes an enforcement file and needs another live run, so it is not worth a commit by itself. Rewrap line 305 then: it is 133 characters, where the message's other lines are about 100 or less.

#### 2. The header sends readers to a TODO that does not hold the two forms it names

**Severity:** Minor
**Location:** `hooks/guard-trusted-writes.py:131-133`, against the `TODO(N2)` block
**Move:** #3 documentation drift
**Confidence:** High (the fact-check's finding; I confirmed it by reading both)
**Legibility-target:** for-author

**Evidence:** `not hold whole (`{CLAUDE,AGENTS}.md`, `*.md`; TODO(N2) below)`

`TODO(N2)` is scoped to "command TEXT that writes a global policy file" with no indicator token, and lists split `.claude` names, the `/opt` payload path and whole-tree copies. It has no bare-name glob or brace form. The branch did extend `TODO(A8)` to match its own pointer, so the two pointers are treated differently. Someone who closes N2 from its own list would leave these open.

**Recommendation:** Add one bullet to `TODO(N2)`, or drop the pointer, at the same later edit as finding 1.

#### 3. The new FP entries use starter-list categories the log has never used

**Severity:** Informational
**Location:** `docs/failure-patterns.md:363-368`
**Move:** #2 naming
**Confidence:** Medium
**Legibility-target:** for-orchestrator-synthesis

Precedent: `cause:guard-misses-subject` (25 entries), `fix:rekey-the-guard` (26), `fix:invalidate-state` (11) used in `docs/failure-patterns.md`

**Evidence:** `cause:incomplete-regex fix:extend-regex ref:docs/working/research-2026-12-23-guard-redirect-no-space.md`

On main, `race-condition`, `incomplete-regex`, `extend-regex`, `fix-boundary` and `invalidate-cache` each match no entry. All five are in the starter lists, so the entries are valid. The later section says of its own table, "The categories below are **the** categories — reuse one rather than coining a new token". Someone grepping earlier guard gaps by `cause:guard-misses-subject` will not find FP-225. The file's two vocabularies cause this, not the branch.

**Recommendation:** Keep the entries: the terms fit and are documented, and the log is append-only once merged. Reconciling the two lists is separate work.

#### 4. The replay behind the "nothing lost" claim is not stored, unlike the sibling run's

**Severity:** Minor
**Location:** `runs/guard-redirect-no-space-2026-12-23/`; `docs/working/research-2026-12-23-guard-redirect-no-space.md:128`
**Move:** #7 asymmetry
**Confidence:** High that it is absent; Medium that it matters
**Legibility-target:** for-author

**Evidence:** `- **Replay** of 58,235 recorded commands through both guards: 5 went from no opinion to stopped (those above), and no other answer changed. [observed]`

The sibling `runs/guard-subagent-deny-2026-12-23/` holds `replay.py.txt` and `results/replay.txt`. Here `results/` holds only `live.txt`, and no stored script compares two guards. `measure.py.txt` loads one guard and counts candidate patterns. The replay supports invariant C2 and commit 7145e206's "nothing that was stopped passes". A `diffreplay.py` sits in the session scratchpad and looks like the source by its name; I did not open it. The enumeration and spelling outputs are not stored either.

**Recommendation:** Add the replay script as `.txt` with its counts under `results/`. Check first that the output has no transcript extracts. This is a docs-only commit.

#### 5. The bare-host guide says only an "obfuscated" write gets past; the guard now lists ordinary ones

**Severity:** Minor
**Location:** `guides/bare-host-hook-wiring.md:203-204`, against `TODO(A8)` and the header
**Move:** #3 documentation drift
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** `The guard's Bash write detection is regex heuristics, not a shell parse, so an` / `obfuscated write can get past it.`

This branch adds `python3 - <<'EOF'`, `perl -i -pe`, `sed --in-place` and `patch` to `TODO(A8)`. The research doc calls them "ordinary edits". The guide's "Known accepted gaps" section therefore understates the gap to a bare-host maintainer. The wording predates the branch, but the branch checked this guide and concluded it needed no edit, because it looked only for mentions of a space. This is about the guide's wording, not the deferred gap.

**Recommendation:** Change it to "so an obfuscated write, and some ordinary ones (`patch`, a Python heredoc), can get past it". This is a guide edit, so no hook change or live run.

#### 6. Two known research-doc errors would mislead the next unit

**Severity:** Minor
**Location:** `docs/working/research-2026-12-23-guard-redirect-no-space.md:36` and `:169`
**Move:** #3 documentation drift
**Confidence:** High (the fact-check's verdicts, not re-measured)
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** `- The hard rules, the file tools and the refusal's text do not change. [observed: the diff]`

The diff changes `SUBAGENT_BASH`, so line 36 contradicts the branch's own surface change. Line 169's "all would be stopped" is refuted (28 of 39), and the next unit is told to plan from it. Already rows of the fact-check: do not count them twice.

**Recommendation:** Correct both in the same docs commit as findings 4 and 5.

### What Looks Good
- **Decision contract kept.** The change adds alternatives to `SOFT_FRAG` only. Tiers, output shape, HARD-first order and the subagent split are untouched, so an unspaced write now gets the same answer as a spaced one.
- **The narrowing is documented.** Newly stopped reads (`cat ${D}CLAUDE.md >f`, `grep '>CLAUDE.md' … >f`) are pinned as such, and the refusal's existing way round (split the read from the write) covers them.
- **Guide and refusal align.** `guides/sandbox-tool-map.md:44` already said "not named like an instruction file"; the refusal now says it too.
- **Other restatements hold.** README `:160`, `guides/cc-isolated-usage.md:199-210` and `guides/bare-host-hook-wiring.md:200-202` stay true.
- **FP grammar.** All six entries match the schema, number in sequence, and are no longer than existing symptoms (96 to 167 characters; existing ones reach 276).
- **Run reuse.** `run-live.sh.txt` patches the sibling harness, keeps its arguments, and asserts each replacement matches once.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---|---|---|---|
| 1 | Undefined third term in the refusal | Minor | `hooks/guard-trusted-writes.py:304-305` | Medium |
| 2 | Header pointer to `TODO(N2)` does not resolve | Minor | `hooks/guard-trusted-writes.py:131-133` | High |
| 4 | Replay script and output not stored | Minor | `runs/guard-redirect-no-space-2026-12-23/` | High |
| 5 | Guide says only obfuscated writes get past | Minor | `guides/bare-host-hook-wiring.md:203-204` | Medium |
| 6 | Research doc contradicts the diff (known rows) | Minor | research doc `:36`, `:169` | High |
| 3 | First use of five starter-list categories | Informational | `docs/failure-patterns.md:363-368` | Medium |

### Overall Assessment
The change is consistent with the guard's existing contract, and I found nothing Breaking or Inconsistent. The consumer impact is intended: agents in a tainted session see an ask or refusal for spellings that used to pass, with an unchanged way to proceed. The remaining issues are wording and record-keeping. Findings 4, 5 and 6 fit one docs-only commit. Findings 1 and 2 touch an enforcement file and would need another live run, so I recommend leaving them for the next hook edit with an override-log row.

No claim here needs `route: code-fact-check`.

## Goal-Alignment Note
- **Success criterion restated:** an API-consistency report in the skill's structure, returned as the final message and not saved to a file, within 20 minutes.
- **Answered:** which commands are asked or refused, the refusal text, the header, all four restating documents, the FP grammar, and the test and `runs/` conventions, each checked against repo precedent and against each other.
- **Out of scope:** the deferred A8 and N2 write gaps themselves, `WRITE_PRIMITIVE` cost, hook file length, and shared test setup.
- **Escalate:** to the orchestrator, whether findings 1 and 2 justify a hook edit now (my recommendation: defer).
