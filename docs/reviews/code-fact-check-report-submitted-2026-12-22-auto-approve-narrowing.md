Commit: 0a88f681

# Code Fact-Check Report

**Repository:** /workspace/.worktrees/wt-2026-12-22-auto-approve-narrowing
**Scope:** Seven submitted claims only (S1-S7) about `hooks/auto-approve-allowed-commands.sh`, tested on `git show 0a88f681:…`. No other claims were extracted.
**Checked:** 2026-12-22
**Total claims checked:** 7
**Summary:** 7 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable

**Files and runs**
- E3 = `/tmp/claude-1000/s/710998377279/scratchpad/2026-12-22-auto-approve-narrowing/review/e3`.
- `E3/new.sh` is the committed hook and `E3/old.sh` is 48f27327.
- Every run started in cwd E3. Each script then worked in its own mktemp dir under E3, with HOME inside it, and removed that dir at the end.
- Versions: bash 5.2.15, jq 1.6, git 2.39.5, shfmt 3.13.1.
- I read the whole hook, so every enclosing unit cited below was read to its last line.
- No claim matches an entry in `docs/reviews/hallucination-patterns.md`, and there is nothing to add to it.
- The worktree already had uncommitted edits to the hook, the bats file and the research doc. They are not covered here.

| Log | Command | Start (UTC) | Exit |
|---|---|---|---|
| `E3/s1.log` | `timeout 400 bash ./s1.sh` | 2026-12-22T02:31:34Z | 0 |
| `E3/s234.log` | `timeout 400 bash ./s234.sh` | 2026-12-22T02:32:07Z | 0 |
| `E3/s567.log` | `timeout 400 bash ./s567.sh` | 2026-12-22T02:33:20Z | 0 |
| `E3/extra.log` | `timeout 100 bash ./extra.sh` | 2026-12-22T02:33:48Z | 0 |

---

## Submitted Claims

## Claim 1: "In setups where a folder poses as, points at or sits inside a trusted repository, its `Bash(touch:*)` project rule is not approved: [listed setups]. A real linked worktree, and a session started through a symlink to a trusted folder, are still approved." (S1)

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:194-240`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers every setup the claim lists plus four variants, each with the rule in `settings.json` and again in `settings.local.json`, for `touch x`; does not establish that no other spoofing layout exists, that Claude Code computes the same key, or behaviour with GIT_DIR/GIT_WORK_TREE set or for submodules.
**Legibility-target:** for-orchestrator-synthesis

- **Spoofs:** all gave no output, exit 0. The old hook approved every one of them, so the fixtures do reach the rule. The trusted repository also held the `touch` rule, so a leak through its rules would have shown.
- **Still approved:** the real worktree, a session through a symlink to the trusted folder, and one through a symlink to its worktree.
- **Control:** trusting two of the untrusted folders themselves (the plain repository and the symlinked-`.git` one) flips them to `allow`, so trust is what decides there.
- **Extra variants, also silent:** a fake main that is a symlink to the trusted repo; a worktree entry symlinked to the trusted repo's own entry; a back link to the trusted worktree; a nested borrowed gitdir.

Two checks do the work. The back link must return to the folder itself:

```bash
# :206-207
  back=$(cd -- "$wt" && cd -- "${back%/.git}" && pwd -P) || return 0
  if [[ "$back" == "$1" ]]; then printf '%s' "${wt%/.git/worktrees/*}"; fi
```
(excerpt ends :207; `trust_key` closes at :208, read)

The rules folder must also be the session's own folder or repository root:

```bash
# :237-238
      [[ "$root" == "$pdir" ]] && shared=allow
      [[ "$root" == "$proot" ]] && user_local=allow
```
(excerpt ends :238; `settings_files` continues to :255, read)

**Evidence:** `hooks/auto-approve-allowed-commands.sh:183-255`, `E3/s1.sh`, `E3/s1.log` (50 rows, 0 mismatches)

---

## Claim 2: "Folder names with shell or subscript metacharacters (`a]b`, `$(touch PWNED)`, backticks, `@`, `*`, `-n`, a lone backslash, a tab, byte 0xFF) neither run code nor lose the Edit deny." (S2)

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:216-255`
**Type:** Invariant / Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the nine listed names plus `a[$(touch PWNED)]b` and a mixed-quote name, each as a path component in four roles (current repo root, session folder, session repo root, main checkout of a worktree); does not establish other names, names containing a newline (a separate refusal at :314), or bash versions other than 5.2.15.
**Legibility-target:** for-orchestrator-synthesis

For all 11 names in all 4 roles:
- With the deny, `cp a $X` got no answer.
- With the deny, literal `cp a b` was still approved, so the silence is the deny and not a crash.
- Without the deny, `cp a $X` was approved.

No `PWNED` file was created anywhere under the fixture tree. The names reach the associative subscript through one expansion:

```bash
# :249-250
    if [[ -n "$dir" && -z "${seen[$dir]:-}" ]]; then
      seen[$dir]=1
```
(excerpt ends :250; `settings_files` continues to :255, read)

**Evidence:** `hooks/auto-approve-allowed-commands.sh:216-255`, `:295-330`, `E3/s234.sh`, `E3/s234.log` (section S2, 132 checks, 0 mismatches)

---

## Claim 3: "With an Edit deny in the session's folder, `cp a $X` gets no answer when git is absent, git exits 128 (at the root or in a subfolder), the current folder is deleted, CLAUDE_PROJECT_DIR is unset, or HOME is unset with a config dir set." (S3)

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:221-245, 295-330, 362-383`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each listed failure one at a time, with the allow rule in the user's settings; does not establish combinations of failures or a git that hangs, and in the CLAUDE_PROJECT_DIR-unset case the hook assumes a deny rather than reading one.
**Legibility-target:** for-orchestrator-synthesis

- **All listed cases:** `cp a $X` gave no output, exit 0, while `cp a b` was still approved under the same failure.
- **git 128:** tested with a stub and with a real dubious-ownership failure from git (exit 128 recorded).
- **Deny is read, not assumed:** with git absent, git 128, cwd deleted, or HOME unset, removing the deny made `cp a $X` approved again.
- **CLAUDE_PROJECT_DIR unset:** `cp a $X` stays silent with or without a deny, by design:

```bash
# :245
  if [[ -z "$key" ]]; then printf '%s\0' assume-edit-deny ""; fi
```
(excerpt ends :245; `settings_files` continues to :255, read)

- **git failure:** the hook falls back to the physical cwd, and the session's folders are still found from CLAUDE_PROJECT_DIR:

```bash
# :221
  root=$(git rev-parse --show-toplevel 2>/dev/null || pwd -P; printf .)
```
(excerpt ends :221; the unit continues to :255, read)

- **Extra cases:** when the deleted cwd is itself the session folder, `cp a $X` is also silent. With HOME and the config dir both unset, even `cp a b` gets no answer.

**Evidence:** `hooks/auto-approve-allowed-commands.sh:216-255`, `:295-330`, `:362-383`, `E3/s234.sh`, `E3/s234.log` (section S3)

---

## Claim 4: "Non-literal cp, tee, `sed -i` and `cd`-beside-writer spellings get no answer under an Edit deny, among them [listed spellings]." (S4)

**Submitted by:** security-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:749-764, 805-809`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers all the listed spellings and about 65 others for cp, tee, sed -i, cd, mv, install and ln; does not establish the header's recorded residuals (other writers such as dd and rsync, a sed that gets `-i` from an expansion, sed's `w` command) or that no unlisted spelling escapes.
**Legibility-target:** for-orchestrator-synthesis

- **Main table:** 54 non-literal lines, all silent under the deny. All were approved without it, and all were approved by the old hook with it, so the new check causes the silence.
- **Extra run:** 22 more spellings, all silent under the deny. That run had no no-deny control, and some are refused by the shape check regardless of the deny (for example `cp a $(x)`).
- **Literal controls:** 11 lines stayed approved under the deny, among them `cp a ~/x`, `sed -n p $D`, and `cd - && ls` with no writer.

```jq
# :806-809
   elif $edit_deny and any($calls[]; writer)
        and any($calls[]; (writer and any(words; unresolved))
                or (cmd_name == "cd" and any(words; unresolved or lit_word == "-")))
     then "write to a target that is not a literal path, under an Edit deny rule"
```
(excerpt ends :809; `SHAPE_FILTER` continues to :818, read)

**Evidence:** `hooks/auto-approve-allowed-commands.sh:716-818`, `:900-940`, `E3/s234.log` (section S4), `E3/extra.log` (section "S4 extra")

---

## Claim 5: "The trust key is found with file tests, cd and read; trust_key and the upward .git walk start no external command." (S5)

**Submitted by:** performance-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:194-208, 223-233`
**Type:** Performance / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers `trust_key` and the walk at :227-233 only; does not establish zero process cost (the `$(...)` calls still fork bash subshells), and excludes the `git rev-parse` at :221 and the `jq` in `workspace_trusted` at :186, which are external.
**Legibility-target:** for-orchestrator-synthesis

With `PATH=/nonexistent`, the extracted code still returned the right key for a main checkout, a worktree root, a folder two levels below a worktree root, and a folder outside any repository. An xtrace of `settings_files` from a worktree subfolder shows only `[[`, `case`, assignments, `cd`, `pwd`, `read` and `printf` in the claimed ranges. The one external command in that trace is the `git rev-parse` before them. (The `:builtin` label on each trace line is an artefact of my PS4 and is not evidence.) strace was not available.

```bash
# :228
    while [[ -n "$proot" && ! -e "$proot/.git" ]]; do proot=${proot%/*}; done
# :204
  wt=$(cd -- "$1" && cd -- "$link" && pwd -P) || return 0
```
(excerpts end :228 and :204; their units continue to :255 and :208, read)

**Evidence:** `hooks/auto-approve-allowed-commands.sh:183-255`, `E3/s567.log` (section S5), `E3/extra.log` (section "trace")

---

## Claim 6: "The write-target check runs inside the existing shape jq, not in a new process." (S6)

**Submitted by:** performance-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:716-818, 900-940`
**Type:** Performance / Architectural
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the process count of the write-target check; does not establish the added run time of the larger filter, or that the branch adds no process elsewhere (it does: one trust jq when the current repo root has a settings file and a key is found).
**Legibility-target:** for-orchestrator-synthesis

I counted processes with PATH shims, using user rules only:
- **Approved calls:** old and new hook both start 4 jq, 1 git and 1 shfmt, with or without an Edit deny.
- **Refused `cp a $X` under a deny:** the new hook starts 3 jq, because it stops before extraction.
- **Trusted project rules present:** jq calls go from 4 (old) to 5 (new). That is `workspace_trusted`, not this check.

The deny flag is an argument to the one shape call:

```bash
# :910
  if ! out=$(jq -r --argjson edit_deny "$EDIT_DENY" "$SHAPE_FILTER" <<<"$ast"); then
```
(excerpt ends :910; `refuses_construct` continues to :940, read)

**Evidence:** `hooks/auto-approve-allowed-commands.sh:716-818`, `:900-940`, `:183-189`, `E3/s567.log` (section S6)

---

## Claim 7: "The session's other folders are de-duplicated and read by the same single settings jq, so the list is at most nine files." (S7)

**Submitted by:** performance-reviewer
**Location:** `hooks/auto-approve-allowed-commands.sh:242-254, 295-330`
**Type:** Performance / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the file count and the single settings-jq call; does not establish de-duplication of the global file against a project file (a session in HOME passes the same file twice), or a size limit on the files read.
**Legibility-target:** for-orchestrator-synthesis

The bound is 1 global file plus 2 files for each of at most 4 folders (`root`, `pdir`, `proot`, `key`), which is 9. It is reached: a session in a worktree subfolder whose cwd moved to another repository passed 9 distinct files to one jq call. The cap comes from the fixed set of four folders; de-duplication lowers the usual count.

| Setup | Files passed |
|---|---|
| One folder, or a session through a symlink | 3 |
| Worktree root | 5 |
| Session in the main checkout, cwd in another repository | 5 |
| Worktree subfolder | 7 |
| Session folder is HOME | 3 (2 distinct) |

Every row used exactly one settings-jq call.

```bash
# :247-248
  seen[$root]=1
  for dir in "$pdir" "$proot" "$key"; do
# :329
  jq -nj "$SETTINGS_RULES_JQ" "${files[@]}" --args "${files[@]}" "${uses[@]}" 2>/dev/null
```
(excerpts end :248 and :329; their units continue to :255 and :330, read)

**Evidence:** `hooks/auto-approve-allowed-commands.sh:216-255`, `:295-330`, `E3/s567.log` (section S7)

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
None.

### Unverifiable
None.

## Goal-Alignment Note
- **Success criterion:** "A markdown report in the skill's format with one verdict per submitted claim, each with evidence, verification mode and Scope line."
- **Answered:** yes.
- **Out of scope:** claims not submitted; the uncommitted worktree edits; whether Claude Code itself computes the same trust key.
- **Escalate:** nothing. If S6 is quoted in the rubric, keep its scope: the branch does add one trust jq when the current repo root has a settings file.
- **Decisions I made:** I kept S7 as one Verified claim, because de-duplication, the single call and the cap of nine all hold; only the "so" is loose.
