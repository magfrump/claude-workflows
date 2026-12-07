Commit: dce0aea3

# Code Fact-Check Report

**Repository:** claude-workflows (worktree `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`)
**Scope:** branch `docs/removal-stale-comments`, `git diff 0853c71f...HEAD` (7 files), plus commit messages `0853c71f..HEAD` (d2f4decc, 7542bc8f, dce0aea3)
**Checked:** 2026-12-06
**Commit:** dce0aea3
**Replication:** final confirming pass, replicate r1 of k=3
**Total claims checked:** 20
**Summary:** 18 verified, 2 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

I read the hallucination-pattern log (`docs/reviews/hallucination-patterns.md`, 7 real entries) first. No claim below matches a logged pattern. The closest class is "a specific count quoted from an artifact" (Claim 13's 10,764 / 11,010), and those counts reproduce exactly.

---

## Claim 1: "`scripts/lib/si-morning-summary.sh` consumed both as METRIC rows for script-evaluator precondition gating (decision 012), until the self-improvement loop that ran it was retired at dc54a442 (2026-12-06); their `duration_ms`, `total_tokens` and `via` fields now have no reader, and `scripts/skill-usage-report.sh` still counts the events by name."

**Location:** `docs/spikes/invocation-logger-hook-point.md:29`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers five things: the past consumer; that the self-improvement loop ran it; that both were deleted in 9c392ac1, an ancestor of merge dc54a442 dated 2026-12-06; that no file in the repo outside `docs/` and `test/` reads `duration_ms`, `total_tokens` or `via`; and that `skill-usage-report.sh` counts by `.event`/`.name`. It does not establish readers outside the repo (ad-hoc user scripts reading `~/.claude/logs/usage.jsonl`), or the "precondition gating" purpose beyond the code shown.
**Legibility-target:** for-orchestrator-synthesis

Past consumer, read at the parent of the removal commit:

```
# git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1246-1254 (excerpt; enclosing jq program continues past :1254 — read to :1260)
        (if (.event == "skill" and .via == "skill_tool")
            or (.event == "workflow" and .via == "file_read") then
        ...
        # Emit METRIC rows for any non-null duration_ms / total_tokens
                and (.duration_ms? // null) != null)
```

The loop ran it: `git show 9c392ac1^:scripts/self-improvement.sh:291-292` has `# shellcheck source=lib/si-morning-summary.sh` / `source "$SCRIPT_DIR/lib/si-morning-summary.sh"`. `git show --stat 9c392ac1` lists both `scripts/lib/si-morning-summary.sh | 1678 ---` and `scripts/self-improvement.sh | 2052 ---`. `git merge-base --is-ancestor 9c392ac1 dc54a442` succeeds, and `dc54a442` is `Sun Dec 6 20:32:58 2026 -0800 Merge branch 'chore/retire-self-improvement'`.

Current readers: `rg -l 'usage\.jsonl|USAGE_LOG'` over the repo, excluding `docs/` and `.git`, finds only `scripts/skill-usage-report.sh`, `hooks/lib/usage-common.sh` (the writer's log path), `README.md` (a table row) and tests. In `scripts/` and `hooks/`, `duration_ms`/`total_tokens` appear only in the writer `hooks/log-usage-post.sh:25-66`, and `via` only in the writer `hooks/log-usage.sh:29-47`. That part is paraphrased, with no quote available, because the claim covers the absence of code: there are no reader hits. The report's reader keys on name only:

```
# scripts/skill-usage-report.sh:114-115 (excerpt; the pipeline continues to the awk aggregation at :116-135 — read)
usage_data=$(jq -rR --arg pf "$PROJECT_FILTER" \
  'fromjson? | objects | select(.event and .name and (if $pf != "" then .project == $pf else true end)) | [.event, .name, .ts, .project] | @tsv' "$USAGE_LOG" \
```

Its other jq passes (`:147-148`, `:179-180`) read only `.ts`, `.name` and `.branch`. This fixes the error that review pass 1 found (p1 Claim 1b).

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:29`, `scripts/skill-usage-report.sh:109-181`, `hooks/log-usage-post.sh:25-66`, `hooks/log-usage.sh:29-47`, `git show 9c392ac1^:scripts/lib/si-morning-summary.sh:1219-1260`, `git show 9c392ac1^:scripts/self-improvement.sh:291-292`

---

## Claim 2: "`_resolve_basename_in_dirs` in `scripts/hermeticity-lint` (lines ~582-602) runs the relative lookup and then, unconditionally, the basename search over every `search_dirs` entry, so the search is additive … The lint's own docstring (line 569, 'as the fallback') is outside Paths"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:13`
**Type:** Behavioral / Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers all of `_resolve_basename_in_dirs` (`:561-602`), its caller `closure()` (`:808-829`) and the line-569 text. "~582-602" is the loop body, and the `def` is at `:561`. It does not establish the `_segments`/`_command_of` tokenization beyond what `_shell_refs` returns.
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/hermeticity-lint:581-602
    out = []
    exts = cfg.get("extensions", [""])
    for tok in _shell_refs(text, cfg):
        # (1) literal, relative to the referring file — only for a plain path
        # (no $VAR / brace expansion, which we cannot evaluate statically).
        if re.fullmatch(r"[A-Za-z0-9_./-]+", tok):
            base_dir = root if tok.startswith("/") else f.parent
            for ext in exts:
                cand = base_dir / (tok.lstrip("/") + ext)
                if cand.is_file() and _inside(cand, root):
                    out.append(cand.resolve())

        # (2) basename, in the search dirs
        base = os.path.basename(tok)
        if not base:
            continue
        for d in cfg.get("search_dirs", []):
            for ext in exts:
                cand = root / d / (base + ext)
                if cand.is_file():
                    out.append(cand.resolve())
    return out
```

Step (2) does not depend on (1); the only thing that skips it is an empty basename. The docstring at `:569` reads `2. BASENAME IN \`search_dirs\`, as the fallback for a path built from a variable`. `closure()` adds every returned path to its queue (`:826-828`), so nothing downstream turns (2) back into a fallback.

**Evidence:** `scripts/hermeticity-lint:527-602`, `scripts/hermeticity-lint:808-829`

---

## Claim 3: "`docs/failure-patterns.md:310` FP-168 is 'bare-bang-grep-cannot-fail-a-bats-test'; FP-023 (`:165`) is `run !` without a version floor."

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:14`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers both entries' line numbers and symptoms. FP-060 (`:202`) is a bare-*word* grep, a different shape, and `:109-110` groups FP-060, FP-156 and FP-168 under the bare `! grep`/unanchored family. It does not rank which of those is the best label.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/failure-patterns.md:165
- **FP-023** 2026-07-14 symptom:bw02-run-bang-assertion-ambiguous-without-version-floor cause:vacuous-assertion ...
# docs/failure-patterns.md:310
- **FP-168** 2026-09-17 symptom:bare-bang-grep-cannot-fail-a-bats-test-vacuous-assertion cause:vacuous-assertion ...
```

**Evidence:** `docs/failure-patterns.md:109-110`, `docs/failure-patterns.md:165`, `docs/failure-patterns.md:202`, `docs/failure-patterns.md:310`

---

## Claim 4: "`test/skills/generate-reports.bash` has one `claude` invocation (line 286)."

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:15`
**Type:** Reference / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers every `claude` token in the generator. It does not establish counts in other `test/skills/*.bash` files, though a command-position grep over them found no other invocation.
**Legibility-target:** for-orchestrator-synthesis

`grep -n claude test/skills/generate-reports.bash` returns comments, the `claude_args` array and one command position:

```
# test/skills/generate-reports.bash:227
  local -a claude_args=(-p --system-prompt-file "$SKILL_FILE"
# test/skills/generate-reports.bash:286
    | claude "${claude_args[@]}" \
```

The only other non-comment hit is `:358`, `echo "  WARNING: claude succeeded but printed an empty report"`, which is a string and not an invocation.

**Evidence:** `test/skills/generate-reports.bash:227-291`, `test/skills/generate-reports.bash:358`

---

## Claim 5: A17: "Changed to past tense, naming the retirement merge dc54a442 and that the events' `duration_ms`, `total_tokens` and `via` fields now have no reader; `scripts/skill-usage-report.sh` still counts the events by name"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:16`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers whether the description matches the spike-doc edit in the diff. The edit's own accuracy is Claim 1.
**Legibility-target:** for-orchestrator-synthesis

The diff replaces `consumes both` with `consumed both … until the self-improvement loop that ran it was retired at dc54a442 (2026-12-06); their \`duration_ms\`, \`total_tokens\` and \`via\` fields now have no reader, and \`scripts/skill-usage-report.sh\` still counts the events by name` (`docs/spikes/invocation-logger-hook-point.md:29`).

**Evidence:** `docs/spikes/invocation-logger-hook-point.md:29`, branch diff hunk for that file

---

## Claim 6: "`bash.json` also said, in the present tense, that the 4d39475 suite 'sourced self-improvement.sh'; kept as history with '(deleted since, with the self-improvement loop)'."

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:19`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the pre-branch and post-branch `_comment` text. It does not establish what the author meant by "present tense".
**Legibility-target:** for-author

The old text was already in the past tense, `4d39475 was INDIRECT: the suite sourced self-improvement.sh, which held the live \`claude -p\`` (diff, removed line of `bash.json:24`). What was stale is that it named the script without saying the file no longer exists, not the tense. The edit itself (`sourced self-improvement.sh (deleted since, with the self-improvement loop)`) is correct. A precise version would say that `bash.json` named `self-improvement.sh` as if it still existed.

**Evidence:** `scripts/hermeticity/adapters/bash.json:24`, branch diff hunk for that file

---

## Claim 7: Design notes: README wording "matching the newer paragraph at ~line 69 ('searched as well, by basename, for every reference')"; spike doc "the 2026-09-24 re-verification note already records the file's removal"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:24-25`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers where the cited text sits. The removal sentence is inside the paragraph headed "Re-verification note (2026-09-24)" (`:9`), but it was added on 2026-12-06. It does not establish that the note was dated when that sentence was written.
**Legibility-target:** for-orchestrator-synthesis

```
# scripts/hermeticity/adapters/README.md:70-71
the way the runtime does, relative to the referring file. The adapter's `search_dirs` list is searched as
well, by basename, for every reference (literal ones included), and its matches are added to the closure; it
# docs/spikes/invocation-logger-hook-point.md:19-20
`scripts/lib/si-morning-summary.sh` was removed on 2026-12-06 with the self-improvement
loop, and left Relevant paths then: the METRIC rows below no longer have a reader.
```

**Evidence:** `scripts/hermeticity/adapters/README.md:69-73`, `docs/spikes/invocation-logger-hook-point.md:7-20`

---

## Claim 8: Verification: "`bats test/hermeticity-lint.bats`: 52/52 ok", "`scripts/hermeticity-lint --root .`: exit 0", "`bash.json` parses as JSON"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:29-31`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This verdict covers the three commands at dce0aea3 in this worktree. It does not establish the rest of the suite or `scripts/confine-tests.sh`.
**Legibility-target:** for-orchestrator-synthesis

The commands ran in cwd `/workspace/.worktrees/wt-2026-12-06-removal-stale-comments`, from 2026-12-07T04:44:44Z to 04:45:30Z UTC (local date 2026-12-06):
- `timeout 120 scripts/hermeticity-lint --root .` → exit 0
- `timeout 30 python3 -c 'import json;json.load(open("scripts/hermeticity/adapters/bash.json"));print("ok")'` → exit 0, `ok`
- `timeout 550 bats test/hermeticity-lint.bats` → exit 0, with plan `1..52`, 52 lines starting `ok` and 0 starting `not ok`

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r1/lint.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r1/json.txt`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r1/bats.txt`

---

## Claim 9: "No behaviour change: only a JSON `_comment` string, Markdown, and a bats comment changed." (and d2f4decc's "Comment and doc changes only")

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:32`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the seven-file branch diff and whether any repo code reads `bash.json`'s `_comment` key. It does not establish what out-of-repo tools do with that key.
**Legibility-target:** for-orchestrator-synthesis

The diff changes one `_comment` value in `bash.json` (`:24`), one `#` line in `test/hermeticity-lint.bats:897`, and otherwise only Markdown. That is paraphrased, with no quote available, because the claim is about the diff's file structure. A grep of `scripts`, `hooks` and `test` for `_comment` (excluding `_strip_comments` and the `_search_dirs_comment` key) finds only the settings-wiring jq and its tests (`hooks/lib/wiring-merge.jq:18`, `` `_comment` never lands in settings``), which operate on `settings.json` templates, not adapters.

**Evidence:** `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/diff.txt`, `hooks/lib/wiring-merge.jq:18`

---

## Claim 10: For the dev cycle, item 1: replace the `:569` docstring with "2. BASENAME IN `search_dirs`, searched for every reference as well as (1); it is the only lookup that resolves a path built from a variable"

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:38`
**Type:** Reference / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers whether the quoted current text is at `:569` and whether the replacement matches the code in Claim 2. It does not establish the "not editable on a self-merge brief" policy statement.
**Legibility-target:** for-orchestrator-synthesis

`scripts/hermeticity-lint:569` reads `    2. BASENAME IN \`search_dirs\`, as the fallback for a path built from a variable`. The replacement is accurate: (1) is gated by `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (`:586`), so a `$`-bearing token reaches only (2). Claim 18 shows this executed.

**Evidence:** `scripts/hermeticity-lint:569-571`, `scripts/hermeticity-lint:586-601`

---

## Claim 11: Item 2: removal research doc `:135` and `:139` label a bare `! grep` FP-023; it should be FP-168

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:39`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the two cited lines and the proposed text. It does not establish whether the `:135` grep-hit list should be rewritten at all, since it records what a grep returned.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/working/research-2026-12-06-retire-self-improvement-removal.md:135
Failure-pattern grep: FP-008, FP-023, FP-024 (keywords: `hermeticity|anchor|vacuous|removal|deleted file`)
# same doc :139
- FP-023 (a bare `! grep` in bats is ambiguous): the indirect anchor's negative check
```

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:133-140`, `docs/failure-patterns.md:310`

---

## Claim 12: Item 3: removal research doc "`:20-21` and `:117-124` … list pass 1's three CLAUDE.md additions; pass 2 reworded them to 'live ones:' and '(lite-review.py does not pass it yet)'."

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:40`
**Type:** Reference
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the cited lines, the pass-2 commit 36f4deee's `CLAUDE.md` hunk and the current `CLAUDE.md:10`. It does not establish what the removal doc should say instead, beyond "quote or point at the line".
**Legibility-target:** for-author

The line references are right:

```
# docs/working/research-2026-12-06-retire-self-improvement-removal.md:20-21
- **Rewords** `CLAUDE.md` line 10 with section 4's wording, plus three clauses review pass 1
  added (see Design choices).
# same doc :117
**`CLAUDE.md` line 10.** Section 4's wording (Path A there), with three additions from
```

"Reworded them" is the wrong verb. Commit 36f4deee ("address review pass 2") added two clauses and left pass 1's three in place. Its hunk changes `(\`scripts/lite-review.py\`, …)` to `(live ones: \`scripts/lite-review.py\`, …)`, and `\`--strict-mcp-config\` does;` to `\`--strict-mcp-config\` does (\`scripts/lite-review.py\` does not pass it yet);`. The pass-1 clauses are still present in the current `CLAUDE.md:10`: `(Bash counts as one unless \`--disallowedTools\` denies it)`, `\`--tools\` does not remove account MCP connectors`, and `(\`is_error\`, plus \`subtype\` where it is read)`. So the removal doc is incomplete, not wrong. A precise version: "they list pass 1's three additions but not pass 2's two ('live ones:', '(lite-review.py does not pass it yet)')". The source rubric row A18 uses this framing.

**Evidence:** `docs/working/research-2026-12-06-retire-self-improvement-removal.md:18-23`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md:117-124`, `CLAUDE.md:10`, `git show 36f4deee -- CLAUDE.md`, `docs/reviews/code-review-rubric-2026-12-06-chore-retire-self-improvement.md:45`

---

## Claim 13: Item 4: "`docs/decisions/log.md` row 93 (A19): '~10,600-line deletion' is the 2026-12-03 estimate; the removal's deleted files held 10,764 lines (`git show --numstat --diff-filter=D 9c392ac1`, summed), and the removal commit 9c392ac1 deleted 11,010 lines in all."

**Location:** `docs/working/research-2026-12-06-removal-stale-comments.md:41`
**Type:** Reference / Configuration
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This verdict covers the row's wording, the source of the ~10,600 estimate and both counts. It does not establish the branch-wide count (11,016 per pass 1), which the claim does not make.
**Legibility-target:** for-orchestrator-synthesis

```
# docs/decisions/log.md:116 (row 93, excerpt)
... ~10,600-line deletion. The loop had not run since June 2026 ...
# docs/working/research-2026-12-03-retire-self-improvement-research.md:204 (excerpt)
The deletions above come to about 10,600 counted lines (2052 + 2725 + 4408 + 383 + 414 + 280
```

I ran these in the worktree cwd at about 2026-12-07T04:44Z; both exited 0, and their output is quoted verbatim here:
- `git show --shortstat --format= 9c392ac1` → `60 files changed, 101 insertions(+), 11010 deletions(-)`
- `git show --numstat --format= --diff-filter=D 9c392ac1 | awk '{s+=$2} END{print s}'` → `10764`

There is no separate capture file, because each is a one-line git summary reproduced verbatim above. The removal research doc corroborates 10,764 (`research-2026-12-06-retire-self-improvement-removal.md:26`: `33 files, 10,764 deleted lines`).

**Evidence:** `docs/decisions/log.md:116`, `docs/working/research-2026-12-03-retire-self-improvement-research.md:204`, `docs/working/research-2026-12-06-retire-self-improvement-removal.md:26-28`

---

## Claim 14: README closure bullet: "resolves relative to the referring file first …, and also searches the token's basename in `search_dirs`, for every reference and on top of the first lookup — that search exists because a source path is usually built from a variable … and cannot be resolved literally"

**Location:** `scripts/hermeticity/adapters/README.md:50-54`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This verdict covers `_resolve_basename_in_dirs` and `_shell_refs` in full, plus a direct call on a fixture tree. "First" is append order only, since both results are kept. "Every reference" omits the empty-basename skip (a token ending in `/`). It does not establish the order of deduplicated closure output.
**Legibility-target:** for-orchestrator-synthesis

The code is quoted at Claim 2. To confirm it, I loaded the lint as a module with `SourceFileLoader` and called `_resolve_basename_in_dirs` with the real `bash.json` config on a temp tree containing `test/x.sh`, `scripts/x.sh`, `scripts/y.sh` and `test/suite.bats`. Command: `timeout 60 python3 -I probe.py`, cwd `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r1`, 2026-12-07T04:43:46Z, exit 0:

```
literal ref (x.sh next to suite AND in scripts/) -> ['test/x.sh', 'scripts/x.sh', 'test/x.sh']
variable-built ref -> ['scripts/y.sh']
tokens for variable ref: ['$BATS_TEST_DIRNAME/../scripts/y.sh']
```

A literal reference that resolves next to the suite still gets the `search_dirs` hit (`scripts/x.sh`), so the search is additive. The variable-built token resolves only through `search_dirs`.

**Evidence:** `scripts/hermeticity-lint:527-602`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r1/probe.py`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r1/probe-out.txt`

---

## Claim 15: "(`test/skills/` was: 20 suites `load` from it, and the generator inside it holds a live `claude -p`.)"

**Location:** `scripts/hermeticity/adapters/README.md:69`
**Type:** Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the changed clause, a single `claude -p` in `test/skills/generate-reports.bash`. It does not establish the unchanged "20 suites" count.
**Legibility-target:** for-orchestrator-synthesis

See Claim 4: `claude_args=(-p --system-prompt-file …` (`test/skills/generate-reports.bash:227`) and the one invocation `| claude "${claude_args[@]}"` (`:286`).

**Evidence:** `test/skills/generate-reports.bash:227`, `test/skills/generate-reports.bash:286`

---

## Claim 16: "4d39475 was INDIRECT: the suite sourced self-improvement.sh (deleted since, with the self-improvement loop), which held the live `claude -p`."

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Reference / Staleness
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers what 4d39475 touched, that those suites sourced the script, that the script held `claude -p` calls, and that 9c392ac1 deleted it. "The suite" is singular, while 4d39475 touched two suites; both sourced it. It does not establish which suite the author meant.
**Legibility-target:** for-orchestrator-synthesis

`git show --stat 4d39475` → `fix(test): stub the claude CLI in suites that reach finalize_round_log`, touching `test/round-log-functions.bats` and `test/scripts/self-improvement-smoke.bats`.

```
# git show 4d39475:test/round-log-functions.bats:12
  source "$BATS_TEST_DIRNAME/../scripts/self-improvement.sh"
# git show 4d39475:test/scripts/self-improvement-smoke.bats:22
  source "$REPO_ROOT/scripts/self-improvement.sh"
# git show 4d39475^:scripts/self-improvement.sh:457
    claude -p "Follow the divergent-design workflow in ~/.claude/workflows/divergent-design.md.
```

`ls scripts/self-improvement.sh` → `No such file or directory`. `git log --diff-filter=D -- scripts/self-improvement.sh` → `9c392ac1 … chore: retire and remove the self-improvement loop (Q-423 [2])`.

**Evidence:** `git show --stat 4d39475`, `git show 4d39475:test/round-log-functions.bats:12`, `git show 4d39475^:scripts/self-improvement.sh:457`, `git show --stat 9c392ac1`

---

## Claim 17: "Resolution is relative to the referring file first …, and search_dirs is searched as well, by basename, for every reference: it is the only lookup that resolves a variable-built path."

**Location:** `scripts/hermeticity/adapters/bash.json:24`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** This verdict covers the shell resolver this adapter selects (`"resolve": "basename_in_dirs"`, `bash.json:25`) and the probe in Claim 14. It does not establish the Python `module_path` resolver, which this adapter does not use.
**Legibility-target:** for-orchestrator-synthesis

The code is at Claim 2. Step (1)'s guard `re.fullmatch(r"[A-Za-z0-9_./-]+", tok)` (`scripts/hermeticity-lint:586`) rejects any `$`, `{` or quote, so only step (2) (`:593-601`) can match a variable-built token. The probe in Claim 14 shows `$BATS_TEST_DIRNAME/../scripts/y.sh` resolving to `scripts/y.sh` through (2) alone. The comment now agrees with the sibling key `_search_dirs_comment`: `The lookup is additive, not a fallback: every reference's basename is searched in every dir listed here (literal references included) on top of the resolution relative to the referring file`.

**Evidence:** `scripts/hermeticity-lint:583-602`, `scripts/hermeticity/adapters/bash.json:24-30`, `/tmp/claude-1000/s/476936678491/scratchpad/2026-12-06-removal-stale-comments/review-final/cfc-r1/probe-out.txt`

---

## Claim 18: "Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns."

**Location:** `test/hermeticity-lint.bats:897`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the FP label and the claim that the following lines fail explicitly. It does not establish the test's positive assertion beyond the fact that the suite passes (Claim 8).
**Legibility-target:** for-orchestrator-synthesis

```
# test/hermeticity-lint.bats:891-902 (whole @test)
@test "anchor: the closure of generate-reports.bats reaches generate-reports.bash, a claude call site" {
  ...
  echo "$output" | grep -qE '^test/skills/generate-reports\.bash[[:space:]]+spawns:.*claude'
  # Not a bare `! grep` (FP-168): fail explicitly if the suite's own line spawns.
  if echo "$output" | grep -qE '^test/generate-reports\.bats[[:space:]]+spawns:'; then
    echo "generate-reports.bats itself is reported as a spawn site: the anchor is no longer indirect" >&2
    return 1
  fi
}
```

FP-168 is the bare-bang-grep pattern (Claim 3).

**Evidence:** `test/hermeticity-lint.bats:891-902`, `docs/failure-patterns.md:310`

---

## Claim 19: Commit messages (d2f4decc, 7542bc8f, dce0aea3)

**Location:** `git log --format=%B 0853c71f..HEAD`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers each message's factual clauses. d2f4decc's "the spike doc consumer is retired" describes the retirement, not the d2f4decc wording of the spike line, which 7542bc8f later narrowed. It does not establish the "Confidence: high" self-assessments.
**Legibility-target:** for-orchestrator-synthesis

The three commits check out as follows:
- **d2f4decc:** "search_dirs is additive, not a fallback" is Claim 2. "FP-168, not FP-023" is Claim 3. "one live claude -p in the generator" is Claim 4. "Comment and doc changes only" is Claim 9. "out-of-path rows … listed in the research doc" matches research doc `:36-41`.
- **7542bc8f:** "scripts/skill-usage-report.sh still counts the usage events by name, so only their duration_ms, total_tokens and via fields lost their reader" is Claim 1. "the 10,764 figure counts deleted files only (the removal commit deleted 11,010 lines)" is Claim 13. `git diff --stat d2f4decc 7542bc8f` shows only the spike doc (2 ±) and the research doc (4 ±).
- **dce0aea3:** "core critics skipped as copy-only diff (rubric lists signals)" matches the rubric's "Skipped Core Critics" table.

That summary is paraphrased, with no quote available, because it spans three commit bodies already quoted in the brief and in `git log`.

**Evidence:** `git log --format=%B 0853c71f..HEAD`, `git diff --stat d2f4decc 7542bc8f`, `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:51-57`

---

## Claim 20: Review artifacts' internal consistency (p1 fact-check report, pass-1 rubric)

**Location:** `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:1-7`
**Type:** Reference
**Verdict:** Verified
**Confidence:** High
**Verification mode:** static
**Scope:** This verdict covers the claims these records make about the branch: commit, file count, the A1/A2 findings and their "Fixed at 7542bc8f" status. It does not re-verdict the p1 report's own claims, which are records.
**Legibility-target:** for-orchestrator-synthesis

The rubric header reads `Commit: d2f4decc` / `Fact-check runs: 1` and `0853c71f...d2f4decc, 5 files`, and `git diff --stat 0853c71f d2f4decc` → `5 files changed, 49 insertions(+), 7 deletions(-)`. A1 (the spike "no reader" sentence) and A2 (the 10,764 measure) match the p1 report's Claims 1b and 8, and the current text has both fixes (Claims 1 and 13 above). The p1 report's Claim 8 location (`research…:60`) referred to the pre-7542bc8f numbering. As a record, that does not count against it.

**Evidence:** `docs/reviews/code-review-rubric-2026-12-06-docs-removal-stale-comments.md:1-31`, `docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-p1.md:47-67`, `git diff --stat 0853c71f d2f4decc`

---

## Claims Requiring Attention

### Incorrect
- (none)

### Stale
- (none)

### Mostly Accurate
- **Claim 6** (`docs/working/research-2026-12-06-removal-stale-comments.md:19`): the old `bash.json` text was already past tense ("sourced"). What was stale was naming a deleted file without saying so. Change "in the present tense" to "without noting the file is gone".
- **Claim 12** (`docs/working/research-2026-12-06-removal-stale-comments.md:40`): pass 2 (36f4deee) *added* "live ones:" and "(… does not pass it yet)". It did not reword pass 1's three clauses, which remain in `CLAUDE.md:10`. Say the removal doc omits pass 2's two additions.

### Unverifiable
- (none)

## Goal-Alignment Note
- Success criterion (restated verbatim): A code-fact-check report saved at /workspace/.worktrees/wt-2026-12-06-removal-stale-comments/docs/reviews/code-fact-check-report-2026-12-06-removal-stale-comments-final-r1.md, structured per the code-fact-check skill, with `Commit: dce0aea3` at the top, and its full content also returned in your final message.
- Answered: all seven brief items.
  - (1) The `search_dirs` basename search is additive, runs for every reference, and is the only variable-path lookup: Verified, with execution (Claims 2, 14, 17).
  - (2) There is a single live `claude -p` in the generator: Verified (Claims 4, 15).
  - (3) 4d39475's suites sourced the now-deleted `self-improvement.sh`: Verified (Claim 16).
  - (4) The label is FP-168, not FP-023: Verified (Claims 3, 18).
  - (5) The spike note is Verified, including that the only remaining reader is `skill-usage-report.sh`, which reads by name, and that no repo file reads `duration_ms`/`total_tokens`/`via` (Claim 1).
  - (6) The research doc's line references and corrections are Verified, with two wording nits rated Mostly accurate (Claims 6, 12).
  - (7) The commit messages are Verified (Claim 19).
  - The executed gates (bats 52/52, lint exit 0, JSON parse) reproduce at dce0aea3.
- Out of scope: readers of `usage.jsonl` outside the repo; other `test/skills/` files beyond a command-position grep; whether the proposed out-of-path edits are worth making. I added no hallucination-pattern entry, because no claim was rated Incorrect.
- Escalate: none. Both Mostly-accurate items are one-phrase wording nits in a working research doc, with no effect on code or gate behaviour. My probes (lint, JSON parse, bats, probe.py) all ran under `timeout` and exited before this report was written. A separate `timeout 550 bats test/hermeticity-lint.bats` process tree seen at 04:47Z belongs to another session (it started after mine exited) and was left alone.
