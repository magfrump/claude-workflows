# Tech Debt Triage: fix/loops-stuck-on-approval vs main (confirming pass)

**Commit:** e5a0d1c2

**Commit:** e5a0d1c2a

**Result:** one new item, minor, and it does not block the merge. The stored replay script cannot detect the failure that the post-release check is meant to catch. The fix is a few sentences in the research doc. I have no other new debt to file, and C7 to C10 stand as dispositioned.

## Tech Debt Triage: the post-release replay passes by construction

**Severity:** Minor. **Confidence:** High (code read whole, behaviour executed). **Legibility-target:** for-author

**Location:**
- `runs/guard-subagent-deny-2026-12-23/replay.py.txt:33-34` and `:69`
- `docs/working/research-2026-12-23-loops-stuck-on-approval.md:124`, `:129` and `:220`

**Nature:** testing / measurement. The check supplies the input it is supposed to verify.

**Evidence:**
- Script (excerpt of `decision`, truncated):
  ```
      if with_id:
          data["agent_id"] = call["agent"]
  ```
- Script, line 69: `counts[call["name"], answer, wait] += 1`
- Doc, line 220 (truncated): `replay that session's subagent calls through the image's guard, with each call's `agent_id` set. Expect no Bash `ask`.`
- Doc, line 129 (truncated): `if Claude Code drops or renames `agent_id`, or if more than 50 commands a session are refused.`

**Two gaps:**
1. **The replay cannot find a hang.** It writes `agent_id` into every call itself, so this guard answers `deny` whatever Claude Code really sent. If a release renamed the field, loops would hang again and the replay would still show no `ask`.
   - I ran it on a made-up transcript: one soft command that waited 20 minutes and then ran, as if it had been asked. The output was `Bash deny 1200 agent-x`.
   - It does still catch an image that shipped without the new guard.
2. **The default output cannot answer the "more than 50 refused" trigger.** Hard and soft refusals share `deny`; the doc says so but gives no way to separate them.
   - The script can already do it. With `--no-agent-id`, the same soft command prints as `ask` and the hard one stays `deny`, so the Bash `ask` count is the number of soft commands.
   - That count is an upper bound, because the script treats every call as made after a fetch.

**Cost of Deferral:** `+1 uninformative pass per post-release check`

### Carrying Cost: Low
Nothing breaks today, and the script is sound for what it was built for: reproducing the "Measured" table and showing the guard's answers. The cost is a false reassurance. Line 124 makes this replay the falsifying test for the chosen option, and it cannot falsify the `agent_id` assumption that option rests on.

### Fix Cost
- **Scope:** localized, the research doc (optionally the script's header)
- **Effort:** minutes
- **Risk:** low. No guard change, so no new live run.
- **Incremental?** yes

### Urgency Triggers
- The first dev cycle after the next release, when line 220 asks for this check.

### Recommendation

**Recommendation:** Fix now

It is cheap, and the trigger is the next release. Change line 220, and line 124 to match, to say:
- The replay checks only the image's guard. Whether Claude Code still sends `agent_id` is shown by a repeat of `run-live.sh.txt`, or by the refusal's own text ("you are a subagent, whose prompt can wait unseen") appearing as a tool result in new subagent transcripts.
- For the 50-command trigger, run with `--no-agent-id` and read the Bash `ask` rows.

If this branch gets no further edits, put the same two sentences in the dev cycle's follow-up entry.

## Triage Summary

| # | Debt item | Carrying cost | Cost of deferral | Failure cost | Fix cost | Urgency | Recommendation |
|---|---|:---:|:---:|:---:|:---:|:---:|---|
| 1 | The post-release replay passes by construction | Low | +1 uninformative pass per post-release check | | Minutes | Next release | Fix now |

## Coverage note (for-orchestrator-synthesis, not a finding)
The new row at `guides/sandbox-tool-map.md:44` is one more copy of the refusal's advice, the kind of duplication pass 1 covered in its debt item 1 and C8. If you fix the fact-check's point that a Write below a policy folder can itself ask, edit `SUBAGENT_BASH` and this row together. Changing `SUBAGENT_BASH` changes the guard blob, so it needs another live run and `Live-verified:` trailer.

## Goal-Alignment Note
- **Success criterion:** "a tech-debt triage of what this diff adds, in the skill's format, returned as your final message."
- **Answered:** debt that pass 1 missed or that e5a0d1c2 added, including the stored replay script, the new refusal text and the new guide row.
- **Out of scope:** C6 to C10 as already dispositioned, the fact-check's findings on the replay's coverage (untimed rows, nested transcripts), and debt older than the branch. I ran only the replay script on a made-up transcript in my scratch directory. I did not run the test suite or the live script, and changed nothing in the checkout.
- **Escalate:** nothing.
