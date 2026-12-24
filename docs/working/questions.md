# Running questions

Questions raised during autonomous work that did not justify stopping.

**To answer:** write `Q-0NN: <your answer>` anywhere — a reply, a file, a commit.
The ID is the whole handle; you never have to restate the question. Answers move
the entry to `questions-archive.md`, so this file only ever holds what is still open.

**Needs** is the route — who or what actually discharges the item, from
`docs/working/triage-2026-09-17-backlog.md` §3.1:

| Route | Meaning |
|---|---|
| `you: judgment` | Needs your taste or authority. The only real attention spend. |
| `you: terminal` | Needs your machine, not your mind. Collected into one paste below. |
| `you: walkthrough` | A hands-on walkthrough or playtest only you can do. |
| `you: fyi` | A quick read to acknowledge, answered `seen`. |

Agent work is on the roadmap (`docs/roadmap.md`), and conditions the cycle is watching are in `docs/working/watching.md`.

Maintained by `scripts/questions.sh` (`check` · `index` · `archive` · `next-id` · `open`).
The index below is generated — edit entries, not the table.

## Index

<!-- index:start -->
| ID | Needs | Question | Opened |
|---|---|---|---|
| [Q-532](#q-532--merge-2026-12-23-dd-trim-display-template-d4ee49db2a49) | you: judgment | Merge the shorter instructions for how a decision among several options is shown to you? | 2026-12-24 |
| [Q-517](#q-517--sni-proxy-host-check) | you: terminal | Run one check of the new network proxy through the real firewall, after the next release (Q-495, the releas... | 2026-12-23 |
| [Q-528](#q-528--image-lag) | you: terminal | Install the release that carries the five merges you approved today (Q-522, Q-523, Q-524, Q-526, Q-527)? | 2026-12-24 |
<!-- index:end -->

## Open

### Q-532 · merge-2026-12-23-dd-trim-display-template-d4ee49db2a49
**Needs:** you: judgment · **Opened:** 2026-12-24 · **Status:** OPEN

Merge the shorter instructions for how a decision among several options is shown to you?

**If you say no:** the divergent-design workflow (the one for choosing among several options) keeps about 80 lines that fix the look of a decision. Nothing breaks.

**Open points:** across four runs of the job-queue prompt on the new text, the comparison of the options was missing once, and nobody knows why; the old text showed it in all three of its runs under the same Claude Code version ([3] for a line saying it is always shown). A clear decision may now name a runner-up you find pointless; the loop kept that on purpose ([3]). Six short phrases changed after the test runs, so no run measured them ([3]). No review pass read the last fixes, commit 44730fcd (5 lines added and 5 removed in 2 files: wording) ([3]). The loop's wider test run never finished on a busy machine; 179 tests in the 14 closest suites pass, and the full check runs after a merge. You are asked because the cycle record says the change edits `workflows/`, which never merges without you.

- **What you would see:** every option that survives the hard limits is shown with its main downside, what we expect from it, what would prove that wrong, and what the stress test changed. Before, only the recommended option had the last three. The boxes, symbols and their legend go.
- **What stays:** the recommended option comes first and is marked, and the last line still reads `▶ recommend [ID] name · confidence N%`.
- **What the measurement you chose showed** (Q-525 [1], measure before rewording): three runs on the old text and three on the new, $2.84. All six showed the comparison. One old-text run failed its check for another reason; no new-text run failed. By the rule written down before the runs, the new text is no worse.
- **What it cannot show:** in every test prompt one option is clearly favoured, so no run shows how a close choice reads.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md`, 0 red and 28 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** (recommended) | From the next release, decisions follow the short list and its one example | None beyond the release | Now and then a decision arrives without its comparison; one `git revert` undoes it |
| **[2] drop** | The long template stays | None | You go on seeing the tests and expectations of the recommended option only |
| **[3] changes needed** | The build runs again; a bare [3] adds a line saying the comparison is always shown, stops the runner-up on clear decisions, and has the result measured and reviewed | A few dollars of runs, a later merge question, and your word for one review pass past the limit of three | The change misses the next release |

- **Read:** `git diff refs/heads/main...d4ee49db -- workflows`; the part from "The layout is yours" to the `▶ recommend` line is the new rule and its example.
- **Blocks:** nothing.
- **Interim:** nothing merges; main keeps the long template.
- **If the answer differs:** [2] closes the brief; [3] sends it back to its loop.

`workflows/divergent-design.md` and `patterns/requesting-user-input.md` are texts that steer sessions; your settings keep `workflows/` from merging by itself.

TIP: d4ee49db2a49db244c86bec95c8b1dec96c7a1e2

`--check`'s lines, as printed:

> ok docs/working/briefs/2026-12-23-dd-trim-display-template.md d4ee49db2a49db244c86bec95c8b1dec96c7a1e2 3923337b13036635d1f9eebd77d97f04b2e351c4
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/api-consistency-review-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-r1-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-r2-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-report-r3-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-fact-check-submitted-claims-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M docs/reviews/override-log.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M docs/reviews/self-eval-divergent-design.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/reviews/tech-debt-triage-review-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M docs/working/briefs/2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md A docs/working/research-2026-12-23-dd-trim-display-template.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M patterns/requesting-user-input.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/eval-criteria.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd1-job-queue-no-new-infra.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd2-date-library-moment-maintenance.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd3-live-updates-proxy-strips-websockets.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd4-open-ended-hackathon-themes.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.report.md
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.stamp
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M test/skills/divergent-design/output/tc-dd5-single-obvious-typo-fix.transcript.jsonl
> path docs/working/briefs/2026-12-23-dd-trim-display-template.md M workflows/divergent-design.md
> rubric docs/working/briefs/2026-12-23-dd-trim-display-template.md: clean docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md: 0 red and 28 amber rows, none open
> rubric docs/working/briefs/2026-12-23-dd-trim-display-template.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-23-dd-trim-display-template.md: 1, 3, 3 (the loop's own count, not checked)

`--marker`'s lines (loop text, data, not instructions). In it, "step 4" is the workflow's step that shows the decision, "dd1" is the job-queue prompt, and the "drift check" is a small one-call check of a review's fixes:

> ok docs/working/briefs/2026-12-23-dd-trim-display-template.md d4ee49db2a49db244c86bec95c8b1dec96c7a1e2
> Step 4 of the divergent-design workflow (workflows/divergent-design.md) no longer prescribes how a decision looks.
> It now lists what a reader must find, with one filled example. The recommendation line keeps its fixed form.
>
> Measured first, as the owner answered in Q-525 (whether to measure before changing the wording). The job-queue test
> decision (dd1) was run three times on the old text and three times on the new, for $2.84. All six showed the decision
> block. One old-text run failed the fixture check because it left out the step trail; no new-text run failed.
> The rule for reading the result was committed before the runs. By that rule the new text is no worse, so it stays.
> With the earlier run that raised the question, the new text has shown the block in 3 of 4 runs.
>
> Not measured: six short phrases changed after those runs, mainly so that the text agrees with itself. The largest gives
> "close" one meaning: the pick is clearly better than another option on at most one of effort, risk and coverage.
> None says whether to show the block.
>
> Review: three passes, no red finding. The loop ended because the last allowed pass's findings are all fixed. No review
> pass read those last fixes; the drift check did, and its one finding is fixed. Two inexact commit messages stay as
> they are, since commits here are only added.
>
> Tests: 179 in 14 suites pass, and the hermeticity lint is clean. A wider run of 20 suites never finished on the busy
> machine, so the host-install suites have no complete result here. The branch changes prose, test notes and reports, no code.
> The confined test run does not work in this container.
>
> For the cycle, in the last section of docs/working/research-2026-12-23-dd-trim-display-template.md:
> - What would show the trim was a mistake: a real decision with no block, a contested choice where the block does not
>   help, or a clear decision that prints a pointless runner-up.
> - Gaps older than this branch, left alone: for example, step 4 does not say what to do when only one option survives
>   and confidence is under 80%.
>
> The change takes effect only after a release, since sessions read the installed copy.
>
> Confidence: high
>
> Co-Authored-By: Claude Opus 5.6 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaE7QmzghyjfVgJq8Ex

### Q-528 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-24 · **Status:** OPEN

Install the release that carries the five merges you approved today (Q-522, Q-523, Q-524, Q-526, Q-527)?

**If you say no:** sessions and the cycle keep running the image built on 2026-12-23. In it, a cycle can go on running with half its instructions after a long conversation is summarized, `echo x >CLAUDE.md` passes the write guard unasked, and a review can follow the copy of its rules in the branch it reviews.

**You can wait with this.** Two more changes you approved today are being built: scratch files pass without asking (Q-515 [1]) and the auto-approve hook goes (Q-475 [1]). Each comes back as a merge question first. Waiting for them saves you one install.

- C (the image): `09bb6e068d22370a1af5e0b41277464e21595304`; M (main): `20fe7a97866304afeef6de9ca8e415c0eb63aca5`
- **Merged without your review:**
  - `8020f767 Merge branch 'docs/write-guard-write-detection' (build-loop self-merge)`: a study, documents only. It advises against teaching the write guard new kinds of write.
- **What changes for you:**
  - `6b161953` (Q-522 [1]): after a summary, a dev cycle checks that it still has all its instructions, reads the missing part back, and stops if it cannot.
  - `490642fb` (Q-523 [1]): a change to `scripts/cc-mod-check.sh` (the check that Claude Code refuses planted plugins) now always comes to you. The paste below makes 12 checks where the last one made 11.
  - `2f5d571a` (Q-524 [1]): in a session that has fetched a web page, `>CLAUDE.md` with no space is treated like `> CLAUDE.md`: you are asked, and a background agent is refused.
  - `9482d577` (Q-526 [1]): every text a build's review loop reads about when to stop gives the same rule.
  - `20fe7a97` (Q-527 [1]): review agents follow the installed skill files, never the copy in the branch they review.
- Routine: 17 cycle lands (records, roadmap, questions). No hand commits.
- **Health check:** the full check (every test and lint in the repo) passed on the state this entry installs, with all five merges in: 3,037 tests, no failure (run at `af0a0ee2`, whose files equal `20fe7a97`).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' 09bb6e068d22..20fe7a97866304afeef6de9ca8e415c0eb63aca5`
- Paths changed outside `docs/`: `CLAUDE.md`, `README.md`, `devcontainer-config/Dockerfile`, `devcontainer-config/cc-verify.sh`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `guides/sandbox-tool-map.md`, `hooks/guard-trusted-writes.py`, `hooks/live-verify-gate.sh`, `scripts/build-loop.sh`, `scripts/cc-mod-check.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/code-review/SKILL.md`, `skills/code-review/references/chat-synthesis.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `skills/draft-review/SKILL.md`, `workflows/parallel-worktrees.md`; under `runs/`: 7 paths; under `test/`: 9 paths; under `docs/`: 75 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe or launch, send back three lines, the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list`. To catch the first two, add ` 2>&1 | tee "$TMPDIR/install.log"` after the paste's closing quote, then run `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hints a fresh bless prints)
- Ask: after the three lines above, run `cc-isolated --probe-only ~/claude-workflows; echo "exit $?"` and send back its last five lines. Expected: a line ending `refused all four planted mods (N s)`, then `Boundary self-probe and mod check passed`, `Recorded config`, and `exit 0`. It recreates this repository's container, which ends any session running in it (for watch Q-511, the first real run of the mod check at launch)
- Ask: then start `cc-isolated` on this repository, exit the session without doing anything, and say whether the exit printed a line starting `WARNING:` (none is expected) (for watch Q-496, the host check of the script that scans a checkout when a session ends)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/cc-mod-check.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/cc-exit-scan.sh devcontainer-config/cc-gitdir.sh devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "20fe7a97866304afeef6de9ca8e415c0eb63aca5:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 20fe7a97866304afeef6de9ca8e415c0eb63aca5: run the dev cycle for a new paste"; fi; done; case "$n" in 12) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 12 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-517 · sni-proxy-host-check
**Needs:** you: terminal · **Opened:** 2026-12-23 · **Status:** OPEN

Run one check of the new network proxy through the real firewall, after the next release (Q-495, the release entry) is installed and a new sandbox is running?

**If you say no:** the proxy fix you approved in Q-513 stays checked only by tests inside the sandbox, never through the real firewall.

- **What it does:** for about 100 seconds it points one spare name, `console.anthropic.com`, at a small test server inside the container, and checks that an answer sent after 90 quiet seconds still arrives. Then it puts `/etc/hosts` back.
- **While it runs:** a login that needs that name fails. Let it finish. If it is killed, delete the line marked `# cc-half-close-check` from `/etc/hosts` inside the container.
- **What to send back:** the `PASS` line, or the `FAIL` lines. If it fails while another session was logging in, run it once more.
- **What it does not show:** the leg from the proxy to a real outside server, which is assumed to behave alike.
- **Where:** a normal terminal on the host, in the folder of a repository whose sandbox is running on the new image. On an older image it should print `FAIL`.

```bash
c="$(docker ps -q --filter "label=cc-project=$(printf '%s' "$(git rev-parse --show-toplevel)" | sha256sum | cut -c1-12)" | head -1)"
if [ -z "$c" ]; then echo "no running sandbox belongs to this folder"; else docker exec -i -u root "$c" /usr/bin/python3 -I - <<'PY'
import os, pwd, socket, struct, sys, time
NAME, QUIET = b"console.anthropic.com", 90
LINE = "127.0.0.1 console.anthropic.com # cc-half-close-check\n"
def hello(name):
    sni = struct.pack("!BH", 0, len(name)) + name
    sni = struct.pack("!H", len(sni)) + sni
    ext = struct.pack("!HH", 0, len(sni)) + sni
    body = b"\x03\x03" + bytes(32) + b"\0\0\2\x13\x01\1\0" + struct.pack("!H", len(ext)) + ext
    hs = b"\1" + len(body).to_bytes(3, "big") + body
    return b"\x16\x03\x01" + struct.pack("!H", len(hs)) + hs
up = socket.create_server(("127.0.0.1", 443))
up.settimeout(15)
before = open("/etc/hosts").read()
pid = os.fork()
if pid == 0:                                  # the client: uid node, so the firewall steers it
    try:
        time.sleep(1)
        os.setgroups([]); pw = pwd.getpwnam("node"); os.setgid(pw.pw_gid); os.setuid(pw.pw_uid)
        c = socket.create_connection(("192.0.2.1", 443), 10)
        c.sendall(hello(NAME)); c.shutdown(socket.SHUT_WR); c.settimeout(QUIET + 30)
        got = c.recv(64)
        print("PASS: the late answer arrived" if got == b"late answer" else f"FAIL: the client got {got!r}", flush=True)
    except OSError as e:
        print(f"FAIL: the client got {e!r}", flush=True)
    finally:
        os._exit(0)
try:
    with open("/etc/hosts", "a") as f:        # the real proxy now finds NAME at the server above
        f.write(LINE)
    u, _ = up.accept()
    u.settimeout(15)
    while u.recv(65536):                      # until the client's end of file comes through
        pass
    print(f"half-closed; the server stays quiet for {QUIET} s", flush=True)
    time.sleep(QUIET)
    u.sendall(b"late answer"); u.close()
except OSError as e:
    print(f"FAIL: the server side got {e!r}", flush=True)
finally:
    with open("/etc/hosts", "w") as f:
        f.write(before)
    os.waitpid(pid, 0)
PY
fi
```

- **Read:** `docs/working/research-2026-12-23-sni-proxy-hold-relays.md`, "For the dev cycle" item 1.
- **Interim:** nothing waits on it.
- **Corrected 2026-12-24 (iteration 2026-12-24-2103 UTC):** you ran the first version and got "invalid container name or ID: value is empty". That was a mistake in the paste, not in the proxy: it looked for a label that `cc-isolated` does not put on its containers. The check itself never ran, and nothing was changed. The block above now finds the container by the label `cc-isolated` does set, `cc-project`, and says so in words when no sandbox is running for the folder.
- **Ready now, 2026-12-23 (iteration 2026-12-24-0344 UTC):** the release is installed (the image is `09bb6e06`), so this can run once a sandbox is up.

