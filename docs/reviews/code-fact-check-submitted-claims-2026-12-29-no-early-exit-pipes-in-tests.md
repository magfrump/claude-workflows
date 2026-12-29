Commit: cb15b987

## Submitted Claims

All runs are at commit cb15b987. `test/`, `devcontainer-config/`, `scripts/` and `hooks/` had no uncommitted changes. The worktree does hold uncommitted edits under `docs/`. Captured output is in `/tmp/claude-1000/s/537307575233/scratchpad/2026-12-29-no-early-exit-pipes-in-tests/fcs/`, called FCS below. No claim matches a logged hallucination pattern.

## Claim 25: "The changed searches return the same status as the old ones on short text."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:161-165`, `:1075`, `:1081`, `:1084`, `:1317`, `:1331`, `:1339`, `:1485`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the `echo`, `printf '%s\n'` and two-value `printf` forms against their here-strings, on 24 short texts and the literal patterns searched for in this file; does not establish equality on long text, when a here-string's temp file cannot be written, or for a pattern that would itself match `-n`, `-e` or `-E`.
**Legibility-target:** the orchestrator deciding whether the 12 replacements keep each check's meaning.

What a search matches is unchanged. The old status was not fully fixed on short text of several lines, because it could occasionally be 141 on a match.

- **Same result in the comparison.** 1,296 old/new pairs gave 0 differences. The texts included empty text, `-n`, `-e`, `-E`, backslash sequences, blank trailing lines, a non-UTF-8 byte, near-misses and no match.
- **The unverified `-n` case.** `echo` does swallow it. With text `-n` and a pattern that matches it, the old form returned 1 and the new form 0. None of this file's literal patterns matches `-n`, so no search here changes result.
- **The missing qualifier.** With `pipefail` on, the old form sometimes returned 141 on a match in text of 224 to 747 characters. I ran 3,000 searches per row, pinned to one CPU, while the full suite was also running. The texts were built with the launcher's own functions on a fake config:

| Text searched | Length | Old form: 141 | New form: non-zero |
|---|---|---|---|
| manifest, `devcontainer.json` | 747 | 1 | 0 |
| manifest, `cc-isolated.sh` | 747 | 1 | 0 |
| manifest, `egress/base.txt` | 747 | 2 | 0 |
| both lists, `devcontainer.json` | 153 + 69 | 2 | 0 |
| manifest, `Dockerfile` | 747 | 0 | 0 |
| bless output, the `Next:` line | 1,914 | 0 | 0 |

The precise version: "the same status on short text, except that the old form could rarely return 141 on a match in multi-line text; the new form does not." That difference is the fault the branch fixes, so it is not a regression.

The replacement at the item lookup is:

```bash
# test/cc-isolated-functions.bats:1081
grep -qx "$item" <<< "$enf"$'\n'"$host" || { echo "PAYLOAD item not hashed: $item"; return 1; }
```

(excerpt is one line; the enclosing test continues to its closing brace — read)

Provenance (cwd FCS for both):
- `timeout 300 bash pairs.sh`, exit 0, started 2026-12-29T15:31:20-08:00.
- `timeout 500 taskset -c 5 bash race.sh 3000 /workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests`, exit 0, started 2026-12-29T15:31:23-08:00.

**Evidence:** `test/cc-isolated-functions.bats:161-165`, `:1074-1085`, `:1317`, `:1331`, `:1339`, `:1485`; `devcontainer-config/cc-isolated.sh:83` (`set -euo pipefail`); FCS`/pairs.log`, FCS`/race.log`; scripts FCS`/pairs.sh`, FCS`/race.sh`

---

## Claim 26a: "The 'in both lists' check fails when a list entry breaks the rule."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:1074-1076`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers each of the five host tools added in turn to `enforcement_files`; does not establish this check's behavior when the host list itself changes, which the exact comparison at `:1073` tests first.
**Legibility-target:** the orchestrator deciding whether this no-match check still fails when it should.

I planted each host tool in `enforcement_files` in a scratch copy. The test failed all five times with `in both lists: <tool>`, in the old and the new test file. The unplanted copy passed in both.

```bash
# test/cc-isolated-functions.bats:1074-1076
for item in $host; do
  if grep -qx "$item" <<< "$enf"; then echo "in both lists: $item"; return 1; fi
done
```

(excerpt ends :1076; the enclosing test continues to its closing brace — read)

Provenance: `timeout 550 bash run.sh "$D/plant"` (`$D` is FCS), cwd FCS`/plant`, exit 0, started 2026-12-29T15:31:57-08:00. It runs `bats -f "every regular file in install.sh"` on each planted copy.

**Evidence:** `test/cc-isolated-functions.bats:1072-1076`; `devcontainer-config/cc-isolated.sh:146-169`, `:217-223`; FCS`/plant.log`; script FCS`/plant/run.sh`

---

## Claim 26b: "The 'the image COPYs host tool' check fails when a single-source `COPY` line breaks the rule. `ADD` and multi-source `COPY` lines are missed, before and after the change."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:1083-1085`
**Type:** Behavioral
**Verdict:** Mostly accurate
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers the planted Dockerfile lines listed below, in the old and new test files; does not establish behavior for line continuations, heredoc `COPY`, `COPY --from`, or a host tool placed inside a copied directory.
**Legibility-target:** the orchestrator deciding whether this no-match check still fails when it should, and what it never covered.

The claim holds for the ordinary spelling, `COPY <tool> <dest>`, for all five host tools. It needs two qualifiers. Old and new gave the same result for every line tried, so the change caused neither.

| Planted line | Result, old and new |
|---|---|
| `COPY <tool> /usr/local/bin/`, each of the five; also with a trailing `/` or extra spaces | this check fails, as claimed |
| `COPY ./cc-push.sh`, `COPY --chmod=755 cc-push.sh`, `COPY ["cc-push.sh", …]`, `COPY cc-*.sh` | this check misses it; the test still fails at the next loop, "Dockerfile COPYs … but PAYLOAD lacks it" |
| `copy cc-push.sh` in lower case, an indented `COPY`, or a tab after `COPY` | **missed; the test passes** |
| `COPY init-firewall.sh cc-push.sh /x/` (host tool second) | missed; the test passes, as claimed |
| `COPY cc-push.sh init-firewall.sh /x/` (host tool first) | this check fails, so not every multi-source line is missed |
| `ADD cc-push.sh /x/` | missed; the test passes, as claimed |

The cause is the input to the loop, which the branch did not change:

```bash
# test/cc-isolated-functions.bats:1083-1085
while read -r copied; do
  if grep -qx "${copied%/}" <<< "$host"; then echo "the image COPYs host tool $copied"; return 1; fi
done < <(grep -E '^COPY ' "$CONFIG_SRC/Dockerfile" | awk '{print $2}')
```

(excerpt ends :1085; the enclosing test continues to its closing brace — read)

The precise version: "fails on a plainly written `COPY <tool> <dest>` line; misses `ADD`, a host tool that is not the first source, and a `COPY` that is indented, in lower case or followed by a tab." A search for `COPY` and `ADD` lines, including indented and lower-case `copy`, found only five plain single-source ones in today's Dockerfile, for example `COPY init-firewall.sh /usr/local/bin/` (`devcontainer-config/Dockerfile:464`).

Provenance: the same run as Claim 26a.

**Evidence:** `test/cc-isolated-functions.bats:1083-1090`; `devcontainer-config/Dockerfile:463-477`; `devcontainer-config/install.sh:121`; FCS`/plant.log`

---

## Claim 27: "The whole test file passes at cb15b987 (224 of 224), run with plain `bats`."

**Submitted by:** security-reviewer
**Location:** `test/cc-isolated-functions.bats:1`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Scope:** Covers one full run in this sandbox with bats 1.8.2, bash 5.2.15 and GNU grep 3.8; does not establish freedom from rare flakes, a pass under `scripts/confine-tests.sh`, or the result of any other test file.
**Legibility-target:** the orchestrator deciding whether the changed file is green at the commit under review.

The log has the plan line `1..224`, 224 `ok` lines, no `not ok` and no skips (paraphrased — no quote available because these are counts over a 224-line log). The run took 1 minute 48 seconds, not the 4 to 6 minutes expected.

Provenance: `timeout 1500 bats test/cc-isolated-functions.bats`, cwd `/workspace/.worktrees/wt-2026-12-29-no-early-exit-pipes-in-tests`, exit 0, 2026-12-29T15:30:29-08:00 to 15:32:17-08:00. `git rev-parse HEAD` gave cb15b987941925073e17febf7f55573041553900.

**Evidence:** `test/cc-isolated-functions.bats:1`; FCS`/full-run.log`

---

## Claims Requiring Attention

### Incorrect
None.

### Stale
None.

### Mostly Accurate
- **Claim 25** (`test/cc-isolated-functions.bats:161-165` and the other listed lines): add that the old form could rarely return 141 on a match even in short multi-line text.
- **Claim 26b** (`test/cc-isolated-functions.bats:1083-1085`): limit it to plainly written `COPY` lines. Indented, lower-case and tab-separated `COPY` lines are also missed, and a multi-source line is caught when the host tool comes first. This was so before the change too.

### Unverifiable
None.

## Goal-Alignment Note

- **Success criterion:** a `## Submitted Claims` section with one verdict per claim, returned as your final message, per the code-fact-check skill's "Submitted claims" section.
- **Answered:** all three claims. Claim 2 is split into 26a and 26b because its parts earn different verdicts. Totals: 2 Verified, 2 Mostly accurate. Nothing shows a regression from the change.
- **Out of scope:** no other claims were harvested. The repository was not written to, and none of my processes is still running.
- **Escalate:** nothing blocking. For the orchestrator to weigh: the `COPY` spellings the test misses (Claim 26b) predate this branch, and today's Dockerfile uses none of them.
