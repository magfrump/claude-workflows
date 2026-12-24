Commit: 71f3b57f

# API Consistency Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (one commit): the wiring schema and its comment, the installed hook set, the image's tools, and the documents that describe them
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md` (30 claims)

### Baseline Conventions

- **Wiring schema.** `hooks/wiring.json` has `_comment`, `hooks` (event, then groups of `matcher` and `hooks`) and `permissions` (mode, then rule strings). Commands are `bash|python3 {{CLAUDE_DIR}}/hooks/<file>`. The merge contract is defined in `hooks/lib/wiring-merge.jq` and restated in the guide's §2.
- **Hook set.** A hook appears in four places: `hooks/`, `wiring.json`, the README's Hooks list and its tests. Adding or removing one touches all four.
- **Image tools.** A pinned download has `ARG <TOOL>_VERSION`, then a digest either pinned as an ARG or fetched beside the asset, and a comment that names the layer whose practice it follows.
- **Decision records.** An amendment is a lettered, dated section, also listed in the header. A body sentence that has gone out of date gets an inline dated note (`*(2026-09-18: …)*`, decision 023 lines 104 and 173).
- **Decision log.** A later row states which rows it retires. The retired rows stay unmarked (row 93 retired row 57 this way).

### Name-Pattern Audit

The diff adds no hook, command, flag, schema key, event, permission rule or image variable. The new reader-facing labels are:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Amendment C (2026-12-24): …` | record section | `Amendment A (2026-07-30): …`, `Amendment B (2026-07-30): …` | `docs/decisions/023-wire-hooks-from-the-image.md` | Consistent, header line updated too |
| Row 97, "The auto-approve hook is removed: …" | log row | row 93 "… is retired and removed: …", rows 95 and 96 | `docs/decisions/log.md` | Consistent: names what goes and which rows it retires |
| "the retired auto-approve hook leaves already-merged settings; …(Q-475)" | test name | "legacy Write(path) deny rules are pruned; the user's other Write rules survive", "… for the credentials file (Q-077)" | `test/link-claude-home-wiring.bats` | Consistent |

Removed names: `auto-approve-allowed-commands.sh`, `SHFMT_VERSION`, `SHFMT_SHA256_AMD64`, `SHFMT_SHA256_ARM64`, and the `shfmt` binary.

### Findings

#### 1. Amendment C reaffirms two statements about the merge contract that this branch corrects elsewhere

**Severity:** Inconsistent
**Location:** `docs/decisions/023-wire-hooks-from-the-image.md:179-180`
**Move:** Trace the consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Line 180: `is history; the rest stands.`
- Line 43: `per event key, as `(existing - ours) + ours`. Array subtraction is deep equality, so the`
- Line 99: `- **Editing `wiring.json` strands the old entry.** Idempotency is by exact match on the`
- `hooks/wiring.json:26-27`, as changed here: `"Hook groups are matched by where their commands live, so a hook edited or removed",` / `"below leaves an already-merged settings.json at the next run. Permission rules are",`

The record and the schema's own comment now give opposite answers to "what happens to an old entry when I edit the wiring?", and the record's answer is dated today. `wiring.json` sends readers to decision 023, so they will meet both. This is fact-check claim 3.

**Recommendation:** Name the exception in amendment C: hook groups have been matched by location since FP-161, so lines 43 and 99 no longer hold for them. An inline dated note at line 99 would follow the record's own practice.

#### 2. The guide and the schema comment describe the credentials rules differently

**Severity:** Inconsistent
**Location:** `guides/bare-host-hook-wiring.md:212-213`
**Move:** Look for the asymmetry
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Guide: `- Where no sandbox runs (cc-isolated has none), the shell backstop for the credentials` / `file is the `Bash(*.credentials.json*)` deny rule alone. Claude Code applies it even`
- `hooks/wiring.json:45-46`: `"A Read() rule is not made to cover every shell read of the file, and cc-isolated has",` / `"no sandbox to deny the rest, so this rule refuses any command that names it, such as",`

Both texts were rewritten in this commit. The comment says that `Read()` covers some shell reads; the guide says that the `Bash` rule stands alone. The fact-check ran it (claim 16): a `Read()` deny also blocks `cat` and `head`, but not `curl -d @`. The guide understates the protection, so nothing is loosened, but a bare-host reader could conclude that the `Read()` rule does nothing for the shell.

**Recommendation:** Drop "alone" and use the comment's wording: the `Read()` rule stops some shell reads, and the `Bash` rule refuses any command that names the file.

#### 3. The schema comment promises more than the merge does

**Severity:** Minor
**Location:** `hooks/wiring.json:25-29`
**Move:** Trace the consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `"Re-running the linker is idempotent and keeps entries this file did not put there.",`
- `hooks/lib/wiring-merge.jq`: `| reduce (($wiring.hooks // {}) | keys_unsorted[]) as $ev (`
- Guide, lines 51-52: `something under `~/.claude/hooks/` are replaced by the current wiring's (FP-161); a group` / `of ours under an event the wiring no longer has stays until you remove it. Each wiring`

There are two exceptions (fact-check claim 21). A user's own group whose commands all sit under the config dir's `hooks/` is dropped. A group of ours stays if its event key leaves the wiring. The guide states both correctly and the comment states neither. The second one matters to whoever next removes a hook: this removal works because `PreToolUse` is still in the file, but removing both `UserPromptSubmit` hooks along with their key would strand them. The comment does point to the merge program for the exact rules, which limits the harm.

**Recommendation:** Add "under an event still listed here" to the sentence on hooks, and say that a group running only files under the config dir's `hooks/` counts as ours.

#### 4. "It stays wired only if" leaves out cases the same guide lists

**Severity:** Minor
**Location:** `guides/bare-host-hook-wiring.md:221-223`
**Move:** Trace the consumer contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- `  `install.sh` unwires it (its review shows an `UNWIRE hook:` line). It stays wired only if` / `  you put a hook of your own inside the same group, or merge by hand: then each shell`
- §2, lines 64-65: `goes to `~/.claude/.claude-workflows-backup/<stamp>/settings.json`. Nothing is written` / `when the file is a symlink, unreadable or not one JSON object, `jq` is missing, `wiring.json``

When the merge cannot run, the old entry stays too (fact-check claim 13). A reader who sees the missing-file error and has neither listed cause is left without an explanation, although §2 has it.

**Recommendation:** Add "or the merge could not run (§2)" to the sentence.

#### 5. `shfmt` leaves an image that other projects share

**Severity:** Informational
**Location:** `devcontainer-config/Dockerfile` (deleted layer, formerly after the uv `ENV` lines); `docs/decisions/log.md:120`
**Move:** Assess the versioning impact
**Confidence:** Low
**Legibility-target:** for-orchestrator-synthesis

**Evidence:** Row 97: `and the image's `shfmt` layer, which nothing else used.`

The search behind "nothing else used" covered this repository. The image also runs sessions for other projects, where `shfmt` was on the `PATH`. I found no text outside old records that offered it to them as a tool, so no documented contract breaks. Whether another project calls it cannot be seen from here.

**Recommendation:** Say "nothing else in this repo used". No code change is needed.

#### 6. The removal notice sits under "Known accepted gaps"

**Severity:** Informational
**Location:** `guides/bare-host-hook-wiring.md:216-223`
**Move:** Check naming against the grain (section placement, not a name)
**Confidence:** Medium
**Legibility-target:** for-author

**Evidence:** `## Known accepted gaps` (line 192) and `- **No hook here approves a command.** `auto-approve-allowed-commands.sh` did, and was` (line 216)

The other bullets list what the protections miss. This one is an upgrade note. A reader who sees the missing-file error is more likely to look in §1 or §2, which already explain exit 127 and `UNWIRE hook:`.

**Recommendation:** Optional: move the upgrade sentences to the end of §2.

### What Looks Good

- All four places that list the hook change together: script, wiring, README and tests. My search of live files found no other text that presents it as installed, apart from the roadmap and watch entries under Escalate.
- The remaining `Bash` group keeps its shape and matcher. No deny rule changes, and no schema key is added or removed.
- Already-merged settings need no hand edit in the normal case, and a new test covers that upgrade with a user's own hook beside ours. I ran `test/link-claude-home-wiring.bats` and two link/index suites: 20 of 20 pass.
- `UNWIRE hook:` in the guide matches the text `install.sh` prints (`devcontainer-config/install.sh:1081`).
- The two hooks the comment names as blocking match the README's descriptions of them.
- The elan comment now stands by itself. No `SHFMT_*` variable is left in the Dockerfile or `devcontainer.json`.
- Row 97 follows row 93's form for a retirement, and says what would bring the hook back.
- The prompts that return outside `auto` mode are a behaviour change the owner chose (Q-475 [1]). Row 97 and the guide both state it, so it is not filed as a breaking change.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | Amendment C reaffirms two outdated merge statements | Inconsistent | `docs/decisions/023-wire-hooks-from-the-image.md:179-180` | High |
| 2 | Guide and schema comment differ on the credentials rules | Inconsistent | `guides/bare-host-hook-wiring.md:212-213` | High |
| 3 | Schema comment promises more than the merge does | Minor | `hooks/wiring.json:25-29` | High |
| 4 | "It stays wired only if" is incomplete | Minor | `guides/bare-host-hook-wiring.md:221-223` | High |
| 5 | `shfmt` leaves an image other projects share | Informational | `docs/decisions/log.md:120` | Low |
| 6 | Removal notice sits under "Known accepted gaps" | Informational | `guides/bare-host-hook-wiring.md:216-223` | Medium |

### Overall Assessment

The change is consistent with the repository's conventions for removing a hook, and nothing here breaks an existing consumer beyond the behaviour the owner chose to give up. The schema, matchers, rule strings and command form are untouched. The findings are all prose: texts that describe the same merge or the same deny rule in ways that do not agree. Findings 1 and 2 are worth fixing before the merge, because this commit wrote both sides of each disagreement. Each fix is a sentence or two in place.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/api-consistency-review-2026-12-24-retire-auto-approve-hook.md, structured per the api-consistency-reviewer skill.
- **Answered:** the wiring schema and its comment, the installed hook set, the image's tools, and the documents that describe them were checked against each other and the merge program. No breaking finding; two inconsistent, two minor, two informational.
- **Out of scope:** the write guard's behaviour, the older #39344 explanation in `hooks/wiring.json` (fact-check claim 23, not changed here), the research doc's cause list (claim 10), and old records. The image was not built.
- **Escalate:** open work still assumes the hook exists: watch Q-492 (has Claude Code moved past the probed version?) asks for a re-run of the hook's trust probes, and two roadmap ideas ("Claude Code can drop a whole settings file the hook accepts" and "The hook reads project settings from its working directory's git root") propose changes to it. The dev cycle should close or reword them when this merges.
