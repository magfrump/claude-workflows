Commit: 5e026a41

# API Consistency Review — chore/retire-auto-approve-hook

**Scope:** `git diff main...HEAD` (71f3b57f and 5e026a41): the wiring schema and its comment, the installed hook set, the image's tools, and the documents that describe them
**Date:** 2026-12-24
**Based on:** `docs/reviews/code-fact-check-report-2026-12-24-retire-auto-approve-hook.md` (k=3, 38 claims)

This is the confirming pass and replaces pass 1's report. Rubric rows C8 to C10 are dispositioned in `docs/reviews/override-log.md` and are not raised again.

### Baseline Conventions

- **Wiring schema.** `hooks/wiring.json` has `_comment`, `hooks` (event, then groups of `matcher` and `hooks`) and `permissions` (mode, then rule strings). Commands are `bash|python3 {{CLAUDE_DIR}}/hooks/<file>`. `hooks/lib/wiring-merge.jq` defines the merge; the guide's §2 restates it.
- **Hook set.** A hook appears in `hooks/`, `hooks/wiring.json`, the README's Hooks list and its tests. Adding or removing one touches all four.
- **Reading settings.** A user's settings may hold hook entries of any kind. The merge program treats a missing command as an empty string (`.command // ""`).
- **Image tools.** A pinned download has `ARG <TOOL>_VERSION` and per-architecture digests, with a comment saying why.
- **Decision records.** An amendment is a lettered, dated section, also listed in the header. A log row that retires earlier rows names them; the earlier rows stay unmarked.

### Name-Pattern Audit

The diff adds no hook, command, flag, schema key, event, permission rule or image variable. The new reader-facing labels are:

| New name | Category | Closest existing | Precedent path | Verdict |
|---|---|---|---|---|
| `Amendment C (2026-12-24): …` | record section | `Amendment A (2026-07-30): …`, `Amendment B (2026-07-30): …` | `docs/decisions/023-wire-hooks-from-the-image.md` | Consistent, header line updated too |
| Row 97, "The auto-approve hook is removed: …" | log row | row 93 "… is retired and removed: …", rows 95 and 96 | `docs/decisions/log.md` | Consistent: names what goes and which rows it retires |
| "the retired auto-approve hook leaves already-merged settings; …(Q-475)" | test name | "legacy Write(path) deny rules are pruned; the user's other Write rules survive", "… for the credentials file (Q-077)" | `test/link-claude-home-wiring.bats` | Consistent |

Removed names: `auto-approve-allowed-commands.sh`, `SHFMT_VERSION`, `SHFMT_SHA256_AMD64`, `SHFMT_SHA256_ARM64` and the `shfmt` binary.

### Findings

#### 1. The release check fails on a hook entry with no `command`, which the merge accepts

**Severity:** Minor
**Location:** `docs/working/research-2026-12-24-retire-auto-approve-hook.md:105`
**Move:** Verify the nullability contract
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Line 105: `jq '[.hooks[][]?.hooks[]?.command | select(contains("auto-approve"))] | length' ~/.claude/settings.json`
- `hooks/lib/wiring-merge.jq`: `| all((.command // "")`

The merge allows for an entry with no `command`, such as a user's own `prompt` hook; the check does not. I ran it on a settings file holding one such entry beside the old hook: jq exits 5 with `null (null) and string ("auto-approve") cannot have their containment checked` and prints no count. The document explains only `0`, `1` and "Anything but `0`", so the reader would be sent to delete an entry that may already be gone. Nothing shipped is affected, and no entry this repo wires lacks a command. The fact-check escalated the same command.

**Recommendation:** Write `.command // ""` before the `select`. With that change the same file gives `1`.

#### 2. The guide and the wiring comment give different version ranges for issue #39344

**Severity:** Informational
**Location:** `guides/bare-host-hook-wiring.md:94`
**Move:** Trace the consumer contract (documentation drift)
**Confidence:** High
**Legibility-target:** for-author

**Evidence:**
- Guide, line 94: `On Claude Code 2.1.347, in a headless run, a deny rule held against a hook "ask" for`
- `hooks/wiring.json:41-42`: `"#39344 reported that a hook 'ask' overrides permissions.deny (it did not in headless",` / `"runs on 2.1.347 to 2.1.354, but the guard still defers). The deny rules below are what",`

Both are true and lead to the same conclusion. The comment, updated on this branch, has the later evidence; the guide, whose paragraph the branch did not touch, names only the first version tested.

**Recommendation:** Optional: use the comment's range in the guide the next time that paragraph changes.

### What Looks Good

- **Pass 1's findings are closed.** Amendment C now names both outdated merge statements (finding 1). The guide no longer calls the `Bash` rule the backstop "alone" (2). The wiring comment limits the merge to "each event below" and says which groups it replaces (3). The guide lists the other reasons an old entry can stay (4). Row 97 says "nothing else in this repo used" (5).
- **The merge contract now reads the same** in the program, the wiring comment, the guide's §2 and amendment C.
- **The hook set agrees.** Eight scripts in `hooks/`, the same eight wired and the same eight in the README. No live text presents the removed hook as installed, apart from the rows already deferred.
- **The schema is untouched.** The remaining `Bash` group keeps its shape and matcher, and no permission rule changes.
- **Upgrades are covered.** `test/link-claude-home-wiring.bats` passes, 18 of 18, including the case that starts from the old merged settings.
- **`UNWIRE hook:`** in the guide matches what `devcontainer-config/install.sh:1081` prints.
- **The `ln -sf` bullet picks the right example.** Given simulated calls, the guard denied `cp` and `install` onto the settings file and gave no answer for `ln -sf`.
- **The image is clean.** No `SHFMT_*` name is left under `devcontainer-config/`, and elan's build arguments still match `devcontainer.json`.
- **The behaviour change is stated.** Prompts that return outside `auto` mode were the owner's choice (Q-475 [1]); row 97 and the guide both say so. It is not filed as breaking.

### Summary Table

| # | Finding | Severity | Location | Confidence |
|---|---------|----------|----------|------------|
| 1 | The release check fails on a hook entry with no `command` | Minor | `docs/working/research-2026-12-24-retire-auto-approve-hook.md:105` | High |
| 2 | Guide and wiring comment give different version ranges for #39344 | Informational | `guides/bare-host-hook-wiring.md:94` | High |

### Overall Assessment

The change is consistent with how this repository removes a hook, and it breaks no consumer beyond the behaviour the owner chose to give up. The disagreements pass 1 found between documents are resolved. What is left is a one-token fix to a check command in a working document, and an optional wording update. Neither needs to hold the merge.

## Goal-Alignment Note

- **Success criterion:** A markdown report saved to docs/reviews/api-consistency-review-2026-12-24-retire-auto-approve-hook.md, structured per the api-consistency-reviewer skill.
- **Answered:** the wiring schema and its comment, the installed hook set, the image's tools and the documents that describe them were checked against each other, the merge program and `install.sh`. No breaking or inconsistent finding; one minor, one informational.
- **Out of scope:** the write guard's behaviour, old records, the dispositioned rows C8 to C10, and the research doc's inaccuracies the fact-check already holds (claims 9, 10a, 10b, 13a, 13b, 14). The image was not built.
- **Escalate:** nothing beyond finding 1, which the dev cycle would meet when it runs the check after the release.
