Commit: 95cd814a

HEAD of the worktree moved to 3d2e9e7b, a docs commit, while I worked. My probes still ran the script and lib of 95cd814a: `git rev-parse 95cd814a:<file>` equals `git hash-object <file>` for both `scripts/questions.sh` (45443572…) and `scripts/lib/dev-cycle-read.sh` (5695b01b…).

**Result:** 4 submitted claims checked: 4 verified, 0 mostly accurate, 0 stale, 0 incorrect, 0 unverifiable. None resembles an entry in `docs/reviews/hallucination-patterns.md`.

**Provenance shared by all four claims**
- `SUB` = `/tmp/claude-1000/s/895734355848/scratchpad/2026-12-29-questions-script-two-fixes/sub3`. `NEW` = `/workspace/.worktrees/wt-2026-12-29-questions-script-two-fixes/scripts/questions.sh`. `OLD` = `SUB/../oldtree/scripts/questions.sh`.
- Every command was started in `SUB`. The probes then work in a temp directory they create there.
- **Run A:** `timeout 200 bash unit.sh $NEW $OLD > unit.log 2>&1`, exit 0, 2026-12-30T02:47:10Z to 02:47:14Z. Output: `SUB/unit.log`.
- **Run B:** `timeout 280 python3 matrix.py $NEW new > matrix-new.log 2>&1`, exit 0, 02:47:14Z to 02:47:56Z. Output: `SUB/matrix-new.log`.
- **Run B-old:** the same with `$OLD old > matrix-old.log`, exit 0, 02:47:56Z to 02:48:33Z. Output: `SUB/matrix-old.log`.
- **Run C:** `timeout 100 bash $SUB/ug.sh $NEW > $SUB/ug.log 2>&1`, exit 0, started 02:48:55Z. Output: `SUB/ug.log`. It puts ugrep 7.8.4 in place of grep.
- **Run D:** `timeout 280 python3 matrix2.py $NEW new2 > matrix-new2.log 2>&1`, exit 0, started 02:49:02Z. Output: `SUB/matrix-new2.log`. It is run B again, with the reasons for refusals listed.
- Runs A, B and D used GNU grep 3.8 and bash 5.2.15.

## Submitted Claims

## Claim 36: "`next-id` runs no command and raises no arithmetic error on a malformed heading, where the old script ran the hidden command in `### Q-041 + LIVE[$(touch HIT)] · a`."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:655-672`
**Type:** Behavioral / Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers heading text reaching `cmd_next_id` through GNU grep 3.8 (17 heading shapes, plus the matrix's ID payloads) and ugrep 7.8.4 (4 headings); does not establish behavior under BSD or busybox grep, or under a `grep` that ignores `-o` and passes whole lines on, nor that every malformed heading yields an ID (one over 18 digits is refused).

Only the matched prefix leaves grep, and sed then cuts it to its digits:

```bash
# scripts/questions.sh:661-663
ids="$(grep -ahoE '^ {0,3}#+[[:blank:]]+Q-[0-9]+' -- "${files[@]}")" || (( $? == 1 )) \
    || die "cannot read one of ${files[*]}; no ID given"
max="$(sed 's/.*Q-//' <<<"$ids" | sort -n | tail -1)"
```
(excerpt ends :663; enclosing `cmd_next_id()` continues to :672, read)

The value's first uses are a length test, `(( ${#max} <= 18 ))` (:665), and `$(( 10#${max:-0} + 1 ))` (:669). Both therefore receive digits or nothing.

- **Run A, old script:** the claim's exact heading created `HIT`, then gave a syntax error, exit 1.
- **Run A, new script:** the same heading gave `Q-042`, exit 0, with no `HIT`. None of the 17 headings ran a command or raised an arithmetic error.
- **Run A, refusals:** 2 of the 17 were refused with the script's own message. They are `Q-9999999999999999999` and a 25-digit zero-padded `41`.
- **Run B:** all 294 `next-id` runs gave `Q-042`, with 0 hits and 0 arithmetic errors. Run B-old gave 24 hits and 60 arithmetic errors, all from `next-id`, so the detector works.
- **Run C (the critic's "another grep"):** ugrep gave the same answers and no hit.

**Evidence:** `scripts/questions.sh:655-672`, `SUB/unit.log`, `SUB/matrix-new.log`, `SUB/matrix-old.log`, `SUB/ug.log`

---

## Claim 37: "`check`, `index`, `next-id`, `open`, `counts`, `archive` and `migrate` run no payload placed in an entry's ID, slug, route, date, status or body."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:408-1090`
**Type:** Invariant
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers four payload forms (`LIVE[$(touch HIT)]`, `$(touch HIT)`, backquotes, quoted `;touch HIT;`) singly in each field and in pairs across two fields, in the live, archive and watching files; does not establish that the commands handle such entries correctly, that every later line was reached at run time (many `counts` and some `migrate` runs stop early), or anything about hostile file paths, git configuration or three or more payloads at once.

- **Run B:** 2,058 runs over the seven commands, 0 hits and 0 arithmetic errors. Of these, 1,176 had one payload. The other 882 had payloads in two fields, which closes the critic's "not verified" gap for the 21 field pairs, with two payload pairings each. A payload in the section heading was included too.
- **Control:** run B-old found 24 hits with the same harness, all in `next-id`.

The run-time reach is limited in two places, so the verdict there rests on reading:

- **`counts`:** 188 of its 294 runs stopped at the validation, and 106 printed the table. The validation comes before any use of the ID as a subscript or in arithmetic:
  ```bash
  # scripts/questions.sh:1027-1028
  if [[ ! "$id" =~ ^Q-[0-9]+$ || ! "$route" =~ ^($VALID_ROUTES)$ || ! "$status" =~ ^(OPEN|ANSWERED)$ \
        || ! "$opened" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || ! date -u -d "$opened" >/dev/null 2>&1; then
  ```
  (excerpt ends :1028; enclosing `cmd_counts()` continues to :1090, read)
- **`migrate`:** 40 of its 294 runs exited 1, all with a payload in the route. The other 254 finished.

On reading, the remaining uses are inert:

- Raw IDs index associative arrays only: `local -A sect=() tableless=()` (:411) and `local -A cut=()` (:759).
- Entry text reaches `printf` as an argument to a fixed format, for example `printf '%s  %-16s  %s\n' "$id" "$route" "$slug"` (:844).
- The script has no `eval`, `sh -c` or awk `system(` (paraphrased — no quote available because the claim covers absence of code: a grep for these found nothing).

**Evidence:** `scripts/questions.sh:408-561`, `scripts/questions.sh:564-672`, `scripts/questions.sh:757-846`, `scripts/questions.sh:982-1090`, `SUB/matrix-new.log`, `SUB/matrix-old.log`, `SUB/matrix-new2.log`

---

## Claim 38: "`next-id` leaves stdout empty and exits non-zero when one of its files is unreadable or a tool in its pipeline (grep, sed, sort, tail) fails."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:655-672`
**Type:** Error-handling
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers permission-denied files, I/O errors at the first and at a later read, and each of the four tools failing with a status that means failure for it; does not establish the outcome when a broken or wrapped grep fails with status 1 (that is read as "no heading" and prints `Q-001`), when a tool returns wrong output with status 0, or that a message is printed when sed, sort or tail fails (none was).

- **grep:** any status but 0 and 1 reaches `die`, by `|| (( $? == 1 )) || die "cannot read one of …"` (:661-662).
- **sed, sort, tail:** `set -euo pipefail` (:85) ends the script at the assignment on :663, before the only write to stdout, `printf 'Q-%03d\n'` (:669). `max` is declared on its own line (:656), so `local` does not mask the status.

Run A, all with empty stdout:

| Fault | Exit |
|---|---|
| grep: exit 2, partial output then exit 2, exit 127, killed | 1 each |
| sed, sort, tail: the same four faults | 2, 2, 127, 137 |
| sed, sort, tail: exit 1 | 1 |
| live, archive or watching file at mode 000 | 1 each |
| I/O error at the first read (`/proc/self/mem` as the watching file) | 1 |
| I/O error at the second read of a 200 KB archive (preload shim) | 1 |

The last row closes the critic's "read error partway" gap. Without the shim, the same file gave `Q-100`.

**Limit, observed in run A:** a stub `grep` that exits 1 made `next-id` print `Q-001` with exit 0, although Q-003 was in use. Status 1 is grep's own "no match" status. Real read errors gave status 2 here, so I do not count this against the claim.

**Evidence:** `scripts/questions.sh:85`, `scripts/questions.sh:655-672`, `SUB/unit.log`, `SUB/ug.log`

---

## Claim 39: "A judgment entry with slug `approve-$(touch HIT)` is counted once, in the `build go` row, and runs nothing."

**Submitted by:** security-reviewer
**Location:** `scripts/questions.sh:959-967`, `scripts/questions.sh:1025-1083`
**Type:** Behavioral
**Verdict:** Verified
**Confidence:** High
**Verification mode:** executed
**Legibility-target:** for-orchestrator-synthesis
**Scope:** Covers a well-formed `you: judgment` entry with that slug inside the window, open in the live file or answered and committed in the archive; "once" means one row, and an answered entry adds 1 to both that row's Opened and Answered cells; does not establish counting for an entry outside the window, or for one answered but not archived or committed (listed as undated).

The slug is only the subject of a pattern match:

```bash
# scripts/questions.sh:965
elif [[ "$2" == approve-* || "$2" == reapprove-* ]]; then printf 'build go'
```
(excerpt ends :965; enclosing `ask_class()` continues to :967, read)

The fixed name it returns indexes the counters, as in `opn[$class]=$(( ${opn[$class]:-0} + 1 ))` (:1036). The slug itself never enters arithmetic.

Run A, with the probed entry the only one in the files:

| Case | Result |
|---|---|
| live, OPEN | `build go \| 1 \| 0 \| 0`; all other rows zero |
| archive, ANSWERED | `build go \| 1 \| 1 \| 1 \| 2 \| 2`; all other rows zero |
| `reapprove-2-LIVE[$(touch HIT)]`, archive | same as above |
| tab after the prefix (`approve-a<TAB>$(touch HIT)`) | same as above |
| tab before the prefix (`<TAB>approve-…`) | exit 1, "no slug in its heading; nothing counted" |

No case created `HIT`. The last two rows cover the critic's "slug holding a tab" gap: the entry is either counted once or the whole count is refused.

**Evidence:** `scripts/questions.sh:959-967`, `scripts/questions.sh:1025-1083`, `SUB/unit.log`

## Claims Requiring Attention

None is Incorrect, Stale, Mostly accurate or Unverifiable.

## Goal-Alignment Note

- **Success criterion:** a "## Submitted Claims" section in the code-fact-check skill's format with a verdict on each of the four claims, returned as your final message (not written to a file).
- **Answered:** all four claims, numbered 36 to 39, each Verified by execution within its stated Scope. Each critic "not verified" gap was probed: ugrep, two payloads in one entry, a read error partway through a file, and a slug holding a tab.
- **Out of scope:** I harvested no claims from the diff, and did not read the critic's scratch directory. I edited no tracked file and started no subagents. My probe files remain in `SUB`, and none of my processes is still running.
- **Escalate:** nothing blocks. There are three things to know:
  - HEAD is now 3d2e9e7b. The script is unchanged, but the research doc differs from the diff in the shared context.
  - The `grep` exit 1 limit is under claim 38.
  - Outside the four claims, `migrate` exits 1 with no message when an entry's route is not a known one. By reading, `route_home` returns non-zero at :783 and `set -e` ends the run. Run B-old shows the same 40 exits, so this change did not introduce it.
