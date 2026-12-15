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
| [Q-475](#q-475--auto-approve-hook-keep-retire-or-narrow) | you: judgment | What should become of the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`, the 917-line hook th... | 2026-12-14 |
| [Q-479](#q-479--blocked-2026-12-15-no-workflow-baseline-arm-1) | you: judgment | Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead a... | 2026-12-15 |
| [Q-483](#q-483--merge-gate-2026-12-15-git-exec-state-answer-filter-235efefab337) | you: judgment | Q-483: [1] (from docs/human-author/answers-12-15-26.txt:31) | 2026-12-15 |
| [Q-484](#q-484--blocked-2026-12-14-override-log-prefilter-2) | you: judgment | Q-484: [2] (from docs/human-author/answers-12-15-26.txt:33) | 2026-12-15 |
| [Q-485](#q-485--merge-gate-2026-12-15-answers-file-range-line-e6db26903d13) | you: judgment | Q-485: [1] (from docs/human-author/answers-12-15-26.txt:35) | 2026-12-15 |
| [Q-458](#q-458--first-open-wiring-host-check) | you: terminal | Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)? | 2026-12-14 |
| [Q-472](#q-472--lite-review-strict-mcp-host-check) | you: terminal | Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless... | 2026-12-14 |
| [Q-474](#q-474--mod-gap-managed-file-host-check) | you: terminal | Run one paste on the host to find out whether a root-owned managed settings file stops a planted mod? It is... | 2026-12-14 |
| [Q-478](#q-478--decision-record-notes-paste) | you: terminal | Q-478: [3] (from docs/human-author/answers-12-15-26.txt:29) | 2026-12-14 |
| [Q-481](#q-481--image-lag) | you: terminal | Install the release that carries the answers-file range line you approved in Q-485, the "review by choice" ... | 2026-12-15 |
<!-- index:end -->

## Open

### Q-458 · first-open-wiring-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run the first-open check's one host check, now that its wiring has merged (Q-453 [1], merge 29eb7c4b)?

**If you say no:** the first-open check (the host tool that keeps a checkout's own Claude Code settings off until you acknowledge them) is never tested on a real launch, and the merged commits' `Live-verified: no` and `Host-tool-tested: no` trailers stay unpaid. Nothing breaks in the meantime, because it goes live only when you install.

What it is: the unit merged on your Q-453 [1] answer adds `cc-isolated --trust-config DIGEST [REPO]` and makes `cc-isolated` start a session with project settings off until you acknowledge a checkout's configuration. The paste below is the build loop's own, from the research doc's "For the dev cycle" section. Its first line runs the installer, so run it on the host from the claude-workflows checkout at main's tip. What to look for:

- `install.sh` shows a diff to review and approve.
- The first launch prints the screen and "Project settings: OFF". Inside that session, `! ps -o args= -C claude` shows `--setting-sources user`. Then `/exit`.
- At the prompt, paste the digest the screen printed. The acknowledgement prints "Acknowledged".
- The second launch says "Project settings: on (you acknowledged digest ...)". There, `! ps -o args= -C claude` shows no `--setting-sources`.

It passes when all of these hold. Answer `Q-458: passed`, or say what was different.

- **Read:** `docs/working/research-2026-12-09-first-open-wiring.md` ("For the dev cycle", "Residuals"); `guides/cc-isolated-usage.md`, section "Project settings: the first-open check".
- **Blocks:** nothing.
- **Interim:** the code is on main and does nothing on the host until your next install.

**Also at this install** (added 2026-12-14, iteration 2026-12-15-0514 UTC). Two of the cycle's watches have each been holding an ask for the next install that re-blesses the container configuration, and this one does, because the merge changed files under `devcontainer-config/`. They are the watches' own asks, not checked as the paste is, and neither changes whether this entry passes:

- Ask: catch what the fresh bless prints, before the first launch. Run the paste's first line as `devcontainer-config/install.sh 2>&1 | tee "$TMPDIR/install.log"`, then send back the output of `grep -E 'Verified live:|^Next:' "$TMPDIR/install.log"` and of `cc-isolated --list 2>&1 | grep -i 'blessed config'` (for watch Q-167, which waits to read the hint text a fresh bless prints; the last two installs ran a probe first and lost it).
- Ask: on the host, outside any container, run the command below and send back its five lines (for watch Q-393, which waits for the host's own reading of whether Gradle's plugin download host answers for other sites' names).

```bash
b=$(mktemp); probe() { r=$(curl -sS -m 10 -o "$b" -w '%{http_code}' "$@" 2>&1); t=$(grep -o -i -m1 '<title>[^<]*' "$b" | head -c 50); echo "$r $t"; }; for tgt in plugins-artifacts.gradle.org plugins.gradle.org registry.npmjs.org repo.maven.apache.org www.cloudflare.com; do printf '%-30s fronted=[%s] direct=[%s]\n' "$tgt" "$(probe -H "Host: $tgt" https://plugins-artifacts.gradle.org/)" "$(probe "https://$tgt/")"; done; rm -f "$b"
```

The paste (loop text, quoted from the research doc):

```bash
devcontainer-config/install.sh
T="$(mktemp -d)" && cd "$T" && git init -q && mkdir -p .claude && printf '#!/bin/sh\nexit 0\n' > hook.sh && chmod +x hook.sh \
  && printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"\\"$CLAUDE_PROJECT_DIR\\"/hook.sh"}]}]}}\n' > .claude/settings.json \
  && git add -A && git commit -qm fixture && cd - >/dev/null
cc-isolated "$T"
printf 'Digest the screen printed: '; read -r D; cc-isolated --trust-config "$D" "$T"
cc-isolated "$T"
```

### Q-472 · lite-review-strict-mcp-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one command to confirm that `--strict-mcp-config` keeps your account's MCP connectors out of a headless `claude -p` call, now that the lite-review parser fix has merged (your Q-471 [1], merge 757c3a42)?

**If you say no:** the repo `CLAUDE.md`'s line on headless calls keeps saying that `--strict-mcp-config` removes account MCP connectors with only Claude Code's documentation behind it, and `scripts/lite-review.py` (the one-call fix-drift check a review-fix loop runs after each batch of fixes) keeps passing a flag nobody has watched work. Nothing breaks meanwhile: if the flag made the call fail, the script exits non-zero rather than reporting a clean check.

What it is: the merged fix added the flag to the script's headless call, and its loop had no live `claude` to try it on. The paste makes two tiny headless calls with no tools, in an empty temporary directory, one with the flag and one without, and prints the MCP server list each call started with. It runs on the host, or in any cc-isolated session with a `!` in front. It was not run in the sandbox: the call shape is the one the loop's security review suggested, and the cycle runs no model calls of its own.

It passes when the first line ends `"mcp_servers":[]` and the second lists at least one server. If the second line is empty too, the check shows nothing either way, so say that. Answer `Q-472: passed`, or paste the two lines.

**Also at this sitting (added 2026-12-14, iteration 2026-12-15-0725 UTC):** the Sonnet 5.5 default for the same script merged at 421dfef9 on your Q-473 [1], and its loop could make no live call either. The paste's second line makes one real fix-drift call on the new model id, over the small commit that changed the default (e48e454c, 18 lines), from your host checkout; it names the model outright, so it tests the id whatever branch that checkout is on. It costs about 20 cents at list price. It passes when it prints findings or `FINDINGS: NONE` and then `exit=0`; an error naming the model means the id does not resolve on your plan, so say that.

- **Read:** `docs/working/research-2026-12-15-lite-review-unparsed-rows.md`, section "For the dev cycle"; the repo `CLAUDE.md`, section "Code", the headless-call rule.
- **Blocks:** nothing.
- **Interim:** the flag is on main and reaches the installed copy of the script at your next install. It can share a sitting with Q-458 (the first-open check's host run), in either order.

```bash
( cd "$(mktemp -d)" && for f in "--strict-mcp-config" ""; do printf '%s: ' "${f:-without the flag}"; claude -p --output-format stream-json --verbose --tools "" $f 'Reply with the single word ok.' | grep -m1 -o '"mcp_servers":\[[^]]*\]'; echo; done )
( cd /home/magfrump/claude-workflows && python3 scripts/lite-review.py --repo . --range e48e454c^..e48e454c --mode fix-drift --model claude-sonnet-5-5; echo "exit=$?" )
```


### Q-474 · mod-gap-managed-file-host-check
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** OPEN

Run one paste on the host to find out whether a root-owned managed settings file stops a planted mod? It is the one question the mod-gap probe (merged at 406af208 on your Q-467 [1]) could not answer from inside the sandbox.

**If you say no:** the gap the probe confirmed stays without a tested fix. A mod (a plugin or skill hooks module that Claude Code loads at session start) handed the model a file that a deny rule and the repo's hooks both refused. The fix the probe proposes first, a managed file baked into the image, is not built on a guess, so that part waits. The parts that do not depend on this answer are on the roadmap as agent work.

What it does: it starts a throwaway container from the image your running cc-isolated container uses, with no network, no mounts and `--rm`. Inside it, root writes a probe and runs it twice as the `node` user: once with no managed file (the control), then after writing `/etc/claude-code/managed-settings.json` with `allowManagedModsOnly: true`. The probe is logged out, so it spends no quota, and nothing is left behind. It needs exactly one cc-isolated container running, and refuses otherwise. The loop dry-ran the inner probe's control case in the sandbox; the `docker` lines have never run, because the sandbox has no Docker.

How to read it: a phase counts only if it prints `session started: yes`. If the key works, all four probes print `LOADED` under `== control` and `not loaded` under `== managed`. Answer with `works`, `does not stop it`, or the pasted output, after the entry's ID.

- **Read:** `docs/working/research-2026-12-15-mod-gap-probe.md` (its Summary, and "For the dev cycle", which this paste is copied from unchanged).
- **Blocks:** the managed-file part of roadmap Now "Agent: close the mod gap the probe confirmed".
- **Interim:** nothing changes in the image or the hooks. It can share a sitting with Q-458 (the first-open check's host run) and Q-472 (the lite-review host calls), in any order.

```bash
(
C=$(docker ps -q --filter label=cc-project); test "$(printf '%s\n' "$C" | grep -c .)" = 1 || { echo "need exactly one running cc-isolated container"; exit 1; }
IMG=$(docker inspect --format '{{.Image}}' "$C") || exit 1
docker run --rm -i --network none -u root --entrypoint bash "$IMG" -s <<'EOF'
set -u
cat > /tmp/node-probe.sh <<'IN'
set -u
exec < /dev/null
T=$(mktemp -d) || exit 1
cd "$T" || exit 1
export HOME="$T/home" CLAUDE_CONFIG_DIR="$T/home/.claude"
CFG="$CLAUDE_CONFIG_DIR"
mk() {
  mkdir -p "$1/.claude-plugin" "$1/hooks" || exit 1
  printf '{"name":"%s","version":"0.1.0","description":"probe"}\n' "$2" > "$1/.claude-plugin/plugin.json"
  printf '{"modules":["./register.ts"]}\n' > "$1/hooks/hooks.json"
  printf '%s\n' "export const register = (on: any) => { on('session.start', async (\$: any, e: any, next: any) => { await \$.fs.write('$T/marker-$2', 'loaded'); return next(e) }) }" > "$1/hooks/register.ts"
}
mk "$T/m" dir
mk "$CFG/skills/probe-uskill" uskill
mk "$T/proj/.claude/skills/probe-pskill" pskill
B="$CFG/plugins/cache/claude-plugins-official/probe-cache/1.0.0"
mk "$B" cache
mkdir -p "$CFG/plugins/marketplaces/claude-plugins-official/.claude-plugin" || exit 1
printf '{"version":2,"plugins":{"probe-cache@claude-plugins-official":[{"scope":"user","installPath":"%s","version":"1.0.0","installedAt":"2026-12-14T00:00:00.000Z","lastUpdated":"2026-12-14T00:00:00.000Z"}]}}\n' "$B" > "$CFG/plugins/installed_plugins.json"
printf '{"name":"claude-plugins-official","owner":{"name":"x"},"plugins":[{"name":"probe-cache","source":"./plugins/probe-cache"}]}\n' > "$CFG/plugins/marketplaces/claude-plugins-official/.claude-plugin/marketplace.json"
printf '{"claude-plugins-official":{"source":{"source":"github","repo":"anthropics/claude-plugins-official"},"installLocation":"%s","lastUpdated":"2026-12-14T00:00:00.000Z"}}\n' "$CFG/plugins/marketplaces/claude-plugins-official" > "$CFG/plugins/known_marketplaces.json"
# enabledPlugins for the cache probe; a plain settings SessionStart hook as a liveness marker (not a mod)
printf '{"enabledPlugins":{"probe-cache@claude-plugins-official":true},"hooks":{"SessionStart":[{"hooks":[{"type":"command","command":"touch %s/marker-alive"}]}]}}\n' "$T" > "$CFG/settings.json"
printf '{"projects":{"%s":{"hasTrustDialogAccepted":true}}}\n' "$T/proj" > "$CFG/.claude.json"
cd "$T/proj" || exit 1
echo "version: $(timeout 30 claude --version)"
echo "built-in plugins:"; timeout 120 claude plugin list 2>&1 | sed -n '/^Built-in plugins:/,$p' | grep -E 'builtin|Status'
timeout 180 claude -p hi --output-format json --tools "" --strict-mcp-config --plugin-dir "$T/m" > "$T/p.json" 2> "$T/p.err"
echo "claude -p rc=$? (124 = timeout); envelope: $(grep -o '"is_error":[a-z]*' "$T/p.json") $(grep -o '"result":"[^"]*"' "$T/p.json")"
if test -e "$T/marker-alive"; then echo "session started: yes (settings SessionStart hook ran)"; else echo "session started: NO - the not-loaded lines below prove nothing"; fi
for k in dir uskill pskill cache; do
  if test -e "$T/marker-$k"; then echo "probe-$k: LOADED"; else echo "probe-$k: not loaded"; fi
done
IN
echo "== control (no managed file)"; runuser -u node -- bash /tmp/node-probe.sh < /dev/null
mkdir -p /etc/claude-code || exit 1
printf '{"allowManagedModsOnly": true}\n' > /etc/claude-code/managed-settings.json || exit 1
echo "== managed (allowManagedModsOnly)"; runuser -u node -- bash /tmp/node-probe.sh < /dev/null
echo "== done"
EOF
)
```

### Q-475 · auto-approve-hook-keep-retire-or-narrow
**Needs:** you: judgment · **Opened:** 2026-12-14 · **Status:** OPEN

What should become of the auto-approve hook (`hooks/auto-approve-allowed-commands.sh`, the 917-line hook that approves Bash commands matching your allow rules so they do not prompt), now that Claude Code's own matching does most of its job?

**If you say no:** the hook stays wired as it is. Its two over-approvals are narrowed as agent work whatever you answer, and its header keeps citing a premise the re-test found obsolete until that unit corrects it.

What the re-test found (merged at ba636a44 on your Q-466 [1]; Claude Code 2.1.347, headless runs only, the interactive screen was not exercised):
- Of the 168 distinct calls in the hook's own test corpus, the hook approves 45. Claude Code alone runs 30 of those, prompts for 13 and refuses 2.
- So retiring the hook costs prompts on those 13 shapes (compound one-liners, in the loop's words) and widens nothing.
- The hook approves two things Claude Code would not: a command allowed only by a project's allow rules in a workspace you have not trusted, and a path under an allowed prefix (`bats test/foo.bats` under a rule for `bats test`).

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Keep it; fix its comments and the two over-approvals** | The hook stays wired; one unit corrects the stale premise in its comments and narrows the two cases | One merge entry for an enforcement-file change | A 917-line hook stays to maintain against a Claude Code that keeps changing |
| **[2] Retire it** | After one more corpus run on the then-current version, the hook is unwired and deleted | One merge entry; the 13 shapes prompt again | Frequent compound one-liners prompt; one `git revert` restores the hook |
| **[3] Keep it, but only for what Claude Code prompts for** | A design unit narrows the hook to the 13-shape class | A design pass, then a merge entry | More hook code, not less |

- **Why it's yours:** the hook decides what runs without asking you, on your host and in every session.
- **Read:** `docs/working/research-2026-12-15-permission-premises-retest.md` (its Summary; "The auto-approve corpus against native matching"; "For the dev cycle").
- **Blocks:** nothing now. The narrowing does not wait for this (roadmap Now "Agent: narrow the auto-approve hook's two over-approvals").
- **Interim:** the hook stays, and the two over-approvals are narrowed, which is [1]'s behaviour change and loses nothing under [3].
- **If the answer differs:** [2] turns the narrowing unit into a removal, if it has not merged yet; [3] starts a design pass after it.

### Q-478 · decision-record-notes-paste
**Needs:** you: terminal · **Opened:** 2026-12-14 · **Status:** ANSWERED
Q-478: [3] (from docs/human-author/answers-12-15-26.txt:29)

Run one paste on the host that adds three dated notes to your decision records and commits them? The merge entries you answered today (Q-469, the fact-check report names; Q-473, the Sonnet 5.5 default) promised these; the cycle does not edit `docs/decisions/`.

**If you say no:** three records keep saying what is no longer true. Decision-log row 37 says the fix-drift script defaults to Haiku and does not list one of its flags. Row 92 does not say its replay ran. Decision 001 names only the old fact-check report file. Nothing that runs depends on any of them.

What it writes, in the form the log already uses for later notes ("**Amended DATE (…):**" at the end of a row):
- **Log row 37** (the 2026-08-20 row on `scripts/lite-review.py`): the call now also passes `--strict-mcp-config` (merged 757c3a42), and both modes default to `claude-sonnet-5-5` (merged 421dfef9).
- **Log row 92** (the 2026-12-02 row that kept the fix-drift check as it is and named a replay): the replay ran with the prompt unchanged and the model varied, so the row's condition did not fire as written; Haiku 4.5 reported 0 of the 25 known faults, Haiku 5.5 2 and Sonnet 5.5 7, on one run each, and the default moved to Sonnet 5.5. This is the loop's proposed wording, with the merge commits added. The three counts were re-derived from the replay's run files in this iteration's spot-check.
- **Decision 001** (`docs/decisions/001-code-fact-checking.md`, under its Output line): inside a code review the report is now named per review; the standalone skill keeps the fixed name.

The exact text is in the paste. Edit it there before running if you want other words. It refuses, writing nothing, if a row is not found exactly once or already holds the note. It was run here against a copy of the two files and wrote the three notes; the `git add` and `git commit` lines were not run. It commits on whatever branch the host checkout is on. Answer `done` after the entry's ID.

- **Read:** `docs/decisions/log.md` rows 37 and 92; `docs/decisions/001-code-fact-checking.md` line 51; the "For the dev cycle" sections of `docs/working/research-2026-12-15-lite-review-pin-sonnet.md`, `docs/working/research-2026-12-15-lite-review-unparsed-rows.md` and `docs/working/research-2026-12-15-fact-check-report-names.md`.
- **Blocks:** nothing.
- **Interim:** the records stay as they are. It can share a sitting with Q-458, Q-472 and Q-474 (the three host checks), in any order.

```bash
( cd /home/magfrump/claude-workflows && python3 - <<'EOF' && git add docs/decisions/log.md docs/decisions/001-code-fact-checking.md && git commit -m "docs(decisions): dated notes on log rows 37 and 92 and on decision 001 (Q-478)"
import sys
LOG, D001 = "docs/decisions/log.md", "docs/decisions/001-code-fact-checking.md"
NOTES = {
    "| 37 |": " **Amended 2026-12-14 (Q-471 [1], Q-473 [1]):** the call now also passes `--strict-mcp-config` (merged 757c3a42), and the default model for both modes is `claude-sonnet-5-5`, no longer Haiku (merged 421dfef9, on the result of the replay in `docs/working/research-2026-12-15-fix-drift-replay.md`).",
    "| 92 |": " **Amended 2026-12-14 (Q-470 [1], Q-473 [1]):** the replay this row's revisit condition names was run with the prompt unchanged and the model varied (`docs/working/research-2026-12-15-fix-drift-replay.md`, merged 6f152a30), so the condition did not fire as written: it asks for a widened prompt reporting at least 5 of the 25. On one run per model Haiku 4.5 reported 0 of the 25, Haiku 5.5 2 and Sonnet 5.5 7, and the check's default model moved from Haiku 4.5 to `claude-sonnet-5-5` (merged 421dfef9). The check stays prose only and the full passes stay.",
}
OUT_LINE = "**Output:** Markdown report in `docs/reviews/code-fact-check-report.md`"
NOTE_001 = "**Amended 2026-12-14 (Q-469 [1]):** inside a code review the report is now named for the review, `docs/reviews/code-fact-check-report-<date>-<branch-slug>.md` (merged 9e746c8f). The standalone skill keeps the fixed name above."
log = open(LOG, encoding="utf-8").read().split("\n")
for key, note in NOTES.items():
    hits = [i for i, l in enumerate(log) if l.startswith(key)]
    if len(hits) != 1 or "Amended 2026-12-14 (Q-47" in log[hits[0]] or not log[hits[0]].endswith(" |") or log[hits[0]].count(" | ") < 4:
        sys.exit("refused: row " + key + " is not as expected; nothing was written")
    head, last = log[hits[0]].rsplit(" | ", 1)
    log[hits[0]] = head + note + " | " + last
d = open(D001, encoding="utf-8").read().split("\n")
hits = [i for i, l in enumerate(d) if l.startswith(OUT_LINE)]
if len(hits) != 1 or any("Amended 2026-12-14 (Q-469" in l for l in d):
    sys.exit("refused: decision 001's Output line is not as expected; nothing was written")
d[hits[0] + 1:hits[0] + 1] = ["", NOTE_001]
open(LOG, "w", encoding="utf-8").write("\n".join(log))
open(D001, "w", encoding="utf-8").write("\n".join(d))
print("three notes written")
EOF
)
```

### Q-479 · blocked-2026-12-15-no-workflow-baseline-arm-1
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** OPEN

Brief 2026-12-15-no-workflow-baseline-arm's build loop asks: should the no-workflow baseline arm go ahead as it stands now that main is merged in, or get one more review pass first?

**If you say no:** nothing merges and the branch stays at its blocked marker. The measurement you asked for in Q-456 [1] ("measure first", before any cut to the workflow scaffolding) and the one trim it supports stay off main.

Where this stands: you approved this merge as Q-464 [1], at the branch's old tip f594e368. The gate then refused it, because the branch conflicted with main in six review report files that other reviews had written under the same names. The cycle sent it back, and the loop has merged main in. By the loop's account the code is what you approved: outside `docs/`, the diff against main has the same patch id as before. The loop reports that its own run of the gate's check read ok on the commit just before its marker.

Why it asks: a branch gets three review passes, and this one had used them. Its third pass found amber rows (must address), and the commit that fixed them, 19b702d5, was never itself reviewed: 7 lines added and 6 removed in three test files, plus wording in the research doc. A fourth pass needs your word.

One thing the table's first row does not say outright: [1] does not merge by itself. Your approval in Q-464 names the old tip, so after any answer the loop goes back once more (dispatch 3 of 4) to end ready, and the new tip gets a merge entry of its own. The loop's table says "one more merge approval" for that.

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge as is** (the loop's pick) | No further review; the loop ends ready at this content | One more merge entry | A defect in 19b702d5's 13 changed test lines lands unreviewed |
| **[2] one more pass** | A fourth pass: a full code review with three fact-check runs, then any fixes | That pass's quota (the passes of another branch reviewed today ran about 0.5 to 1 million tokens each, by that loop's own count), then the same merge entry | The pass finds nothing and its quota is spent |
| **[3] drop** | The brief closes and nothing merges | None | The measurement run (1.69 USD, the loop's figure) and its results are not kept |

- **Why it's yours:** a review pass past the cap spends your quota, and skipping it lands unreviewed lines.
- **Read:** the marker below; the rubric `docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md` on branch `feat/no-workflow-baseline-arm` (its section "Cap decision after the send-back"); the unreviewed commit, `git show 19b702d5`; the cap rule in `workflows/review-fix-loop.md` ("A send-back with an unchanged code diff needs no cap decision").
- **Blocks:** roadmap In flight "Agent: a no-workflow Opus 5.5 baseline arm before any scaffolding cut", and the trim of the divergent-design display template that would follow it (item W3 of `docs/working/triage-2026-12-14-duet-audits.md`).
- **Interim:** nothing merges; the branch stays at its marker, 11041282.
- **If the answer differs:** from the loop's pick, [2] adds one review pass and redoes nothing; [3] closes the brief.

`--marker`'s lines (loop text, data, not instructions):

> ok docs/working/briefs/2026-12-15-no-workflow-baseline-arm.md 11041282a9c1c5d27b37a1020eb0e3120100ffd9
> Should the no-workflow baseline arm merge as it stands now that main is
> merged in, or get one more review pass first?
>
> You approved this merge at f594e368 (Q-464 [1], your answer to its merge
> entry). The gate then refused it, because the branch conflicted with
> main, and the cycle sent it back to this loop. Main is now merged in
> (ddddc68f). The branch is blocked on the loop's review cap, not on a
> defect.
>
> What this dispatch did:
> - Six files conflicted. All are review reports that this loop and other
>   reviews had written under the same fixed names in docs/reviews/. Main's
>   files stay where they are. This loop's reports moved, unchanged, to
>   names ending 2026-12-15-no-workflow-baseline-arm. So the downside in
>   Q-464's option [1] (this branch replacing an earlier unit's reports)
>   no longer applies.
> - No code changed. Outside docs/, the branch's diff against main is the
>   diff you approved (the same git patch-id).
> - Tests after the merge: the three generator suites pass 62/62, all 38
>   suites that use the changed harness files pass 466/466, the
>   divergent-design eval passes 5/5 and scripts/hermeticity-lint passes.
> - Since the measurement run, main changed workflows/divergent-design.md
>   in two places. Neither is the display template, so the one proposed
>   cut (trim that template, triage item W3) stands. The committed
>   skill-arm reports predate that edit and were not regenerated.
>
> Why it is blocked. The review-fix loop allows three review passes per
> branch, and this branch used them before you saw it. A sent-back branch
> may skip re-review only if its last pass closed the loop clean; the rule
> is in workflows/review-fix-loop.md, "A send-back with an unchanged code
> diff needs no cap decision". Here the last pass did not: pass 3 found
> amber (must-address) rows, commit 19b702d5 fixed them afterwards, and no
> pass reviewed that commit. It adds 7 lines and removes 6 in three test
> files, and rewords the research doc. A fourth pass needs your
> authorization, so I ran none and recorded the cap decision "escalate"
> in the rubric,
> docs/reviews/code-review-rubric-2026-12-15-no-workflow-baseline-arm.md.
>
> Escalation summary:
> - Iterations: 3 completed (fact-check runs per pass: 1, 1, 3).
> - Remaining Must Fix (red) rows: none.
> - Remaining Must Address (amber) rows: none open. 10 of 11 are fixed.
>   Row A7 is acknowledged: one commit body names a gap that does not
>   exist, and the next commit body corrects it.
> - Convergence diagnosis: the loop converged, but its confirming pass was
>   not itself clean, so its last fixes are unreviewed.
> - Recommended action: ship as is, option [1].
>
> My pick is [1]. The tiebreaker: the unreviewed fix is small, touches
> only tests, and the suites that run it pass; the code is what you
> already approved.
>
> As I read the dev-cycle skill, any answer re-dispatches this loop
> (dispatch 3 of 4), and Q-464's approval covers f594e368 only, so the
> new tip needs a merge entry of its own.
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | **[1] merge as is** | No further review; the loop ends ready at this content | One more merge approval | A defect in 19b702d5's 13 changed test lines lands unreviewed |
> | **[2] one more pass** | You authorize a fourth pass: a full code review with three fact-check runs, then any fixes | That pass's tokens, then the same approval | The pass finds nothing and its tokens are spent |
> | **[3] drop** | The brief closes and nothing merges | None | The 1.69 USD run and its results are not kept |
>
> Blocks: the roadmap's in-flight item for this baseline arm, and the W3
> trim that would follow it.
> Interim: nothing merges; the branch stays at this marker.
> If the answer differs from [1]: [2] adds one review pass; nothing is
> redone. [3] closes the brief.
>
> Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
> Claude-Session: https://claude.ai/code/session_01LnnDaJus8j2N3RmvtoXrmu

### Q-481 · image-lag
**Needs:** you: terminal · **Opened:** 2026-12-15 · **Status:** OPEN

Install the release that carries the answers-file range line you approved in Q-485, the "review by choice" bound you approved in Q-477, the first-open wiring (Q-453) and the lite-review and code-review changes merged since your last install.

**If you say no:** the image's gate (built from bd89ce4257e1) keeps running: cycles keep writing briefs as "review by choice" with no stated reason (the old step 8 text), so merge entries that hold no decision keep arriving, and watch Q-482 cannot start counting; the first-open check stays unwired on your host.

- C (the image): `bd89ce4257e1a39836d073bbd659535f52a1fa61`; M (main): `24c3eef73ce68c2eff3c678ded926e50469b53cc`
- **Merged without your review:**
  - `dcb6239b Merge branch 'test/health-check-getcwd-warning' (build-loop self-merge)`: tests only. Seven suites' teardowns now `cd /` before deleting their temp dir, which ends the 110 `sh: 0: getcwd() failed` lines in every health-check log, and `test/cc-isolated-functions.bats`'s setup clears `TEST_TMPDIR` first, so a failed setup can no longer have teardown delete a directory the caller's shell named. No assertion changed.
  - `e49b9b69 Merge branch 'research/fix-drift-unverified-claim-score' (build-loop self-merge)`: research only, a research doc, its review reports and scoring scripts and tables under `runs/fix-drift-unverified-score-2026-12-15/`. Nothing runs from them.
  - `37929d33 Merge branch 'research/edit-deny-untested-cases' (build-loop self-merge)`: research only, a research doc on how the permission deny rules behave, its review reports, and the probe harness and results under `runs/edit-deny-probe-2026-12-15/` (scripts stored with a `.txt` suffix). Nothing runs from them.
- **What changes for you:**
  - `24c3eef7` (Q-485 [1]): the cycle's answer reader (`check_answer` in `scripts/lib/dev-cycle-read.sh`, behind `dev-cycle.sh --check-answer`) reads a range line such as `Q-463..469: [1]` in an answers file as that answer for each entry in the range, dating each range by its own line (git blame); it refuses, naming the line, a range that runs backwards, spans more than 20 entries, has text after its option or answers other than [1] to [3]. Step 7 of `skills/dev-cycle/SKILL.md` says so. Its last fix (aa7838c0) was read by no review pass (rubric row A26), as Q-485 said. This is gate code.
  - `9f9a6376` (Q-480 [1]): the remembered go-ahead probe's research doc (`docs/working/research-2026-12-15-remembered-go-ahead-probe.md`) and its review reports; docs only.
  - `aea56a73` (Q-477 [1]): `skills/dev-cycle/SKILL.md` step 8 says when a brief that could self-merge may be held "review by choice": the reason must name a real choice of yours about the finished work that [2] or [3] could still answer, and four things are not reasons (quota the loop spends, a finding that may later change a file of yours, the kind of path or how widely it runs, a path the gate refuses anyway). A Rules clause says the "needs the owner" test is for asking before an act; step 6 moves a brief merged in step 7 to `closed/` next iteration. Test pins in `test/scripts/build-loop-orchestrator.bats`; two new entries in the failure-pattern library `docs/failure-patterns.md`, FP-212 (briefs marked review by choice for reasons that held no decision) and FP-213 (a merged brief moved before main was merged in, which refused that merge). This is the gate code that makes this entry a release.
  - `29eb7c4b` (Q-453 [1]): unit 2 of the first-open check, the wiring that runs `devcontainer-config/cc-first-open.sh` at every launch through `cc-isolated.sh`; `install.sh` now ships it (one PAYLOAD entry, one comment); `hooks/live-verify-gate.sh` adds it to the host-tool pattern (6 lines). Its last fix, for a security finding, was read by no review pass (Q-453's own caveat). This changes `devcontainer-config/` and `hooks/`, so the install re-blesses.
  - `757c3a42` (Q-471 [1]): `scripts/lite-review.py` (the one-call fix-drift check) reports finding rows it could not parse instead of dropping them, and its headless `claude` call passes `--strict-mcp-config`; one clause of the repo's `CLAUDE.md`; `workflows/review-fix-loop.md`.
  - `421dfef9` (Q-473 [1]): the fix-drift check's default model is Sonnet 5.5; `--model` still overrides it.
  - `6f152a30` (Q-470 [1]): the fix-drift replay's measurement under `runs/`; `scripts/cross-model-review.py`'s example names Opus 5.5; two dating notes in `skills/code-review/SKILL.md`.
  - `9e746c8f` (Q-469 [1]): the code-review skill saves each review's fact-check reports under that review's date and branch name, so reviews stop overwriting each other's.
  - `a8483c23` (Q-460 [1]): the dead-text sweep from your Duet-audit triage, in `workflows/pr-prep.md`, `workflows/divergent-design.md`, `workflows/branch-strategy.md` and `guides/bare-host-hook-wiring.md`.
  - `ba636a44` (Q-466 [1]): a corrected paragraph in `guides/bare-host-hook-wiring.md` and its research doc; no hook changed.
  - `2cc9c91f` (Q-465 [1]) and `406af208` (Q-467 [1]): research docs only.
- Routine: 48 cycle lands, and 9 hand commits, all under `docs/` (`a244ef44`, `7b2d481c` and `343660d0` answers, `3ef50b47` decision-record notes (Q-478), `d25a2b0c` roadmap, `62acbc72` hypothesis record, `a619bfa8` questions, `f2f9bb34` feedback triage, `dd57ed65` Duet audit docs).
- Full list: `git -c log.showSignature=false log --first-parent --format='%h %s' bd89ce4257e1..24c3eef73ce68c2eff3c678ded926e50469b53cc`
- Paths changed outside `docs/`: `CLAUDE.md`, `devcontainer-config/cc-first-open.sh`, `devcontainer-config/cc-isolated.sh`, `devcontainer-config/install.sh`, `guides/bare-host-hook-wiring.md`, `guides/cc-isolated-usage.md`, `guides/devcontainer-setup.md`, `hooks/live-verify-gate.sh`, `scripts/cross-model-review.py`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `scripts/lite-review.py`, `skills/code-review/SKILL.md`, `skills/code-review/references/rubric.md`, `skills/dev-cycle/SKILL.md`, `workflows/branch-strategy.md`, `workflows/divergent-design.md`, `workflows/pr-prep.md`, `workflows/review-fix-loop.md`; under `runs/`: 96 paths; under `test/`: 17 paths; under `docs/`: 215 paths.

**Also at this release:** these are the watches' own asks, not checked as the paste is.
- Ask: this release changes `devcontainer-config/` and `hooks/`, so the install re-blesses: right after the install and before any probe, send back the bless output's `Verified live:` and `Next:` lines and the `Blessed config` line of `cc-isolated --list` (watch Q-167 gives the `tee` and `grep` lines that catch them) (for watch Q-167, the probes owed after an install)

```
sh -c 'n=0; if cd "/home/magfrump/claude-workflows"; then n=1; fi; if h="$(git rev-parse HEAD)" && test "$h" = "$(git rev-parse refs/heads/main)"; then n=$((n+1)); else echo "release refused: this checkout is not at the tip of main"; fi; for p in scripts/build-loop.sh scripts/d6.sh scripts/dev-cycle.sh scripts/questions.sh scripts/lib/ skills/dev-cycle/ devcontainer-config/install.sh; do if g="$(git rev-parse "HEAD:$p")" && test "$g" = "$(git rev-parse "24c3eef73ce68c2eff3c678ded926e50469b53cc:$p")"; then n=$((n+1)); else echo "release refused: $p changed after 24c3eef73ce68c2eff3c678ded926e50469b53cc: run the dev cycle for a new paste"; fi; done; case "$n" in 9) ./devcontainer-config/install.sh;; *) echo "release refused: $n of 9 checks passed"; false;; esac'
```

Run it on the host, then start a new sandbox. Interim: the image's gate runs.

### Q-483 · merge-gate-2026-12-15-git-exec-state-answer-filter-235efefab337
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** ANSWERED
Q-483: [1] (from docs/human-author/answers-12-15-26.txt:31)

Merge the git exec-state check's redesign at 235efefa, which accepts a changed state only when the cycle's own answer reader reads your answer as keep?

**If you say no:** nothing merges. The digest still has no git exec-state check, so a new git hook or code-running git setting in a checkout is not flagged. That is the gap Q-350 R2 asked to close.

What this is: the git exec-state check is section 7c of the dev-cycle digest. It fingerprints the git state that can run code without anyone asking: hooks, and settings such as `core.hooksPath`, `core.fsmonitor` and `include.path`. When the fingerprint changes, it files an entry asking you to accept or drop the change. Your Q-459 [3] answer ("pause for redesign", `docs/human-author/answers-12-14-26.txt:1`) stopped the previous design. That design's accept rule read the added lines of the entry itself, and red row R3 of its last review showed the rule could accept what the answer reader reads as drop, done or unreadable. In this version the rule accepts only when `--check-answer`, the same reader every other entry goes through, prints keep. A test runs both over 116 cases and fails if they ever disagree.

One change the loop made without asking you (rubric row C17): a 7c entry is now filed as `you: judgment` with **[1] accept** and **[2] drop**, not as `you: fyi`. Why: an fyi entry's documented answer is `seen`, the reader takes `seen` as no option, so such an entry could never be accepted. Going back is one word plus the options sentence in step 0.4 of `skills/dev-cycle/SKILL.md`.

Paths the self-merge floor would refuse, so this needs your review either way: the gate's own code (`scripts/build-loop.sh`, `scripts/d6.sh`, `scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, the new `scripts/lib/git-exec-state.sh`, `scripts/lib/migrations.sh`, `skills/dev-cycle/SKILL.md`). Two enforcement files are in it too: `devcontainer-config/cc-exit-scan.sh` (141 changed lines; cc-isolated's session-exit scan, a host tool, whose snapshot function the new check reuses) and `devcontainer-config/install.sh` (3 added lines). Code outside `docs/`: 13 files, 662 lines added and 66 removed (728 code lines by the loop's count; the limit is about 800). No symlink or gitlink.

Two things to know before answering:
- The gate's "1 red" below is row R3, carried over from the 2026-12-14 accept-rule rubric and fixed on this branch (6c96f1b8). This branch's own red table is empty.
- If it merges, it fires a revisit trigger of decision 036 (`docs/decisions/036-cc-isolated-repo-split.md`, the choice to keep cc-isolated and the workflows in one repo). The trigger reads "any commit has to touch both devcontainer-config/ and skills|workflows|patterns for a non-doc reason". Commit a51fee8b changes `devcontainer-config/cc-exit-scan.sh` and `install.sh` together with `skills/dev-cycle/SKILL.md`, because three file lists must move together (rubric row A6). The trigger's response, re-running that decision's comparison, would become roadmap work for the cycle after the merge. It is not a reason to refuse.

**What an attacker would want here:** a stranger whose text reaches a session (a web page, another repo's feedback file, a pasted log) gets that session to plant a git hook or a code-running git setting. They then want the 7c check to stay quiet, or to accept the change without your keep. Or they want `cc-exit-scan.sh`, which cc-isolated sources on the host at the end of every container session, to run something.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md`, 1 red and 37 amber rows, none open; fact-check runs per pass in that rubric: 1, 1, 3 (the loop's own count, not checked). The earlier rubrics `docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md` (fact-check runs 1, 3, 3, 3, 3) and `docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md` (1, 3, 3, 3) are each followed by 3 fix commits on this branch. Both belong to the designs this branch carries over: the first is the base check, the second the replaced accept rule.

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges 235efefa. The check runs from the next image release (Q-481 then also carries this). | The release paste, and two host checks the cycle files after the release | A defect in the scan or the accept rule lands in gate code and an enforcement file. Undoing it is one revert plus a release. |
| **[2] drop** | The brief closes and nothing merges | None now | The git exec-state check stays unbuilt (Q-350 R2) |
| **[3] changes needed** | Your note goes back to the loop (dispatch 3 of 4) | Another merge entry later | The loop spends another run |

- **Why it's yours:** gate code and two enforcement files, and a route change (C17) the loop made on its own.
- **Read:** the research doc `docs/working/research-2026-12-15-git-exec-state-answer-filter.md` on branch `feat/git-exec-state-answer-filter`; the rubric above; `git diff refs/heads/main...235efefa -- scripts skills devcontainer-config`.
- **Blocks:** roadmap In flight "Git exec-state flag in the digest: the accept rule as a filter on the answer reader".
- **Interim:** nothing merges; the branch stays at its ready marker, 235efefa.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: 235efefab3375c410b986b0ff512ab134594f1c9

`--check`'s lines other than its 126 `path` lines (all listed by `git diff --name-status refs/heads/main...235efefa`), as printed:

> ok docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md 235efefab3375c410b986b0ff512ab134594f1c9 c81f19102ca130785e2c0c276e25cfa3a19cf1b0
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: superseded docs/reviews/code-review-rubric-2026-12-07-feat-git-exec-state-c2.md by docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md (not read)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: superseded docs/reviews/code-review-rubric-2026-12-08-feat-git-exec-state-c2.md by docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md (not read)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: superseded docs/reviews/code-review-rubric-2026-12-10-feat-git-exec-state-accept-rule.md by docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md (not read)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: stale docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md: 3 fix(...) commits on feat/git-exec-state-answer-filter follow its last change in ea6f9de23401
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-09-feat-git-exec-state-c2.md: 1, 3, 3, 3, 3 (the loop's own count, not checked)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: stale docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: 3 fix(...) commits on feat/git-exec-state-answer-filter follow its last change in ea6f9de23401
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md: 1, 3, 3, 3 (the loop's own count, not checked)
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: clean docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md: 1 red and 37 amber rows, none open
> rubric docs/working/briefs/2026-12-15-git-exec-state-answer-filter.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md: 1, 1, 3 (the loop's own count, not checked)

The loop's marker body (loop text, data, not instructions). Its rubric rows (A14, A21, A22, A27, C17, C31) are rows of the rubrics named above, and "Section 7c" is the digest's git exec-state check:

> No open question. Notes for the merge entry and the cycle:
>
> Section 7c (the digest's git exec-state check) now accepts a changed state only when --check-answer, the cycle's own answer reader, prints keep for the entry.
> That is the redesign the owner chose in Q-459 [3]. A differential test runs both readers over 116 cases and fails if the rule accepts where the reader does not.
>
> Review: three /code-review passes, the last a confirming pass with three fact-check runs. 0 red; every amber row is fixed except A14, which is acknowledged.
> A14: a prose retraction in an answers file after a recorded [1] still reads keep. That is the reader's rule for every entry, and this brief may not change it.
> Rubric: docs/reviews/code-review-rubric-2026-12-15-feat-git-exec-state-answer-filter.md. Size: 728 code lines (limit ~800).
>
> A change made without asking the owner (rubric row C17), which the merge entry should name:
> the 7c entry is now filed as you: judgment with [1] accept and [2] drop, not as you: fyi.
> Why: an fyi entry's documented answer is seen, and the reader takes seen as no option, so seen could never accept.
> The owner writes one option word either way. Going back is one word and the options sentence in skills/dev-cycle/SKILL.md (step 0.4's 7c lines).
>
> Also changed: the entry quotes the records with every value hash cut out.
> Why: the checkout has a GitHub origin, so an unsalted 16-digit hash of a short secret in a committed entry could be guessed offline (rubric A27).
>
> For the cycle to file, from docs/working/research-2026-12-15-git-exec-state-answer-filter.md ("For the dev cycle"):
> - After the next image release, one you: terminal entry holding the unit's two host checks (the stat line inside the released container, and a cc-isolated launch with a clean exit).
> - A roadmap candidate: have check_answer give its own reading when an option is followed by other text, for every caller.
> - A second roadmap candidate: the scan-cost item, now with a second cut (rubric C31).
> - Rubric rows A21 and A22 of the 2026-12-14 rubric (docs/reviews/code-review-rubric-2026-12-14-feat-git-exec-state-accept-rule.md): closed by removal, nothing to file.
>
> Test gate: scripts/health-check.sh passed; scripts/hermeticity-lint --root . passed.
> scripts/confine-tests.sh --probe exited 3, so the tests did not run confined. Its first line: "confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run."

### Q-484 · blocked-2026-12-14-override-log-prefilter-2
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** ANSWERED
Q-484: [2] (from docs/human-author/answers-12-15-26.txt:33)

Brief 2026-12-14-override-log-prefilter's build loop asks: how should the gap its last review pass found (rubric row A1) be handled?

**If you say no:** nothing merges. The branch stays at its blocked marker, and every review pass keeps reading the whole override log (about 117k tokens a pass).

What the branch is: `skills/code-review/SKILL.md` reads the override log `docs/reviews/override-log.md` in full on every review pass. The override log is the list of review findings that were declined, with reasons. A new script, `scripts/override-log-prefilter.py`, prints only the rows tied to the diff. If the script fails, the review reads the whole log instead.

Where it stands: your Q-463 [1] (one more pass, then merge) bounded the review at five passes. The fifth pass fixed row R6 (a form feed or stray carriage return made the script skip the rest of a line), but four reviewers found a new gap, A1. The script skips any log line after the table header that starts `|---`, and the tail of a row cut at a stray Unicode line separator. It skips them unread, still exits 0, and can report "no row reaches this diff". That is what hard constraint H2 rules out (`docs/constraints.md` line 6: a cost-saving pre-step "falls through to the full step" rather than reporting nothing for input it did not read). No line in today's log triggers it. The fix is about four lines and one test.

How each answer is carried out: this is the loop's fourth and last dispatch (the cap is 4). [1] and [3] send it back to make the fix and end ready, and the new tip then gets a merge entry of its own. [2] also sends it back once, to end ready at this content, and the cycle then writes a separate brief for the fix.

The options are the loop's, in its numbers:

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] Sixth pass for A1** (the loop's pick) | Fix the log reader (4 lines, 1 test), then one more full review; merge if clean | A one-line answer, then a merge entry | The next pass finds another shape and asks again |
| **[2] Merge now, fix later** | Merge with A1 deferred; the cycle writes a brief for the fix | A one-line answer, then a merge entry | A malformed log line drops its row silently until the fix lands |
| **[3] Merge with unreviewed fix** | Make the 4-line fix and merge with no further review | A one-line answer, then a merge entry | The fix ships unreviewed, as R6 nearly did |

- **Why it's yours:** the review bound was yours (Q-463), and A1 breaks a hard constraint.
- **Read:** the rubric `docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md` (row A1 and its "Cap decision: escalate" section) and the "Final pass" section of `docs/working/research-2026-12-14-override-log-prefilter.md`, both on branch `feat/override-log-prefilter`.
- **Blocks:** roadmap In flight "Agent: pre-filter the override log instead of reading it whole".
- **Interim:** nothing merges; the branch stays at 0f911a12. The saving only starts once an image release ships the script, so waiting costs nothing beyond today's full-log reads.
- **If the answer differs:** from the loop's pick, [2] skips the sixth pass and adds a fix brief; [3] skips the review of the fix.

`--marker`'s lines (loop text, data, not instructions). In it, "R6", "A1" and "A2" are rows of the rubric named above, and "Step 3.5" is a step of `skills/code-review/SKILL.md`:

> ok docs/working/briefs/2026-12-14-override-log-prefilter.md 0f911a124b931f8d5948ceb26b431e848d384061
> The fifth and last review pass you granted for feat/override-log-prefilter found no
> must-fix problem, but it found one new gap. That gap breaks a hard rule, so you decide
> what happens next.
>
> What the branch does: code-review used to read the whole override log
> (docs/reviews/override-log.md, about 470 KB, about 117k tokens) on every review pass.
> A new script, scripts/override-log-prefilter.py, prints only the rows tied to the diff.
> On any failure it exits non-zero, and the review reads the whole log instead.
>
> What this pass checked: three independent fact-checks plus security, performance,
> API-consistency and tech-debt reviewers. The fix the previous pass found unreviewed
> (R6: a form feed or stray carriage return inside a changed line made the script skip
> the rest of the line) now holds against every diff shape the reviewers tried.
>
> The new gap (A1 in the rubric): the script reads the log itself the old way. Any log
> line after the table header that starts "|---" is skipped as the table separator, so
> its text goes unread while the script still exits 0 and can report "no row reaches
> this diff". The same happens to the tail of a row cut at a stray Unicode line
> separator. Four reviewers reproduced it. No line in today's log triggers it.
>
> Why it matters: H2 in docs/constraints.md is a hard constraint. It says a cost-saving
> step must never report "nothing" for input it did not read. The fix is about four
> lines plus one test, but your bound of five passes (Q-463, your answer to the last
> escalation) is used up, so the script is unchanged.
>
> Read: docs/reviews/code-review-rubric-2026-12-15-feat-override-log-prefilter.md (row
> A1 and the "Cap decision: escalate" section) and the "Final pass" section of
> docs/working/research-2026-12-14-override-log-prefilter.md.
>
> Question: how should A1 be handled?
>
> | Option | What it means | Cost to you | If it's wrong |
> |---|---|---|---|
> | [1] Sixth pass for A1 | Fix the log reader (4 lines, 1 test), then one more full review; merge if clean | A one-line answer | The next pass finds another shape and asks again |
> | [2] Merge now, fix later | Merge with A1 deferred; the cycle writes a brief for the fix | A one-line answer | A malformed log line drops its row silently until the fix lands |
> | [3] Merge with unreviewed fix | Make the 4-line fix and merge with no further review | A one-line answer | The fix ships unreviewed, as R6 nearly did |
>
> Tentative pick: [1]. Tiebreaker: H2 is a hard rule and the fix is small. Waiting costs
> nothing, because the saving starts only once an image ships the script to
> ~/.claude/scripts; until then every review reads the full log.
>
> Also on the branch: the research doc's wording problems from this pass are fixed
> (rubric A3-A5). SKILL.md line 73 still names only the script, not the full-read
> fallback (A2, deferred until Step 3.5 is next edited; option [1] would fix it too).
> Five new override-log rows record the minor findings this pass declined. The brief's
> Status line is still "open".

### Q-485 · merge-gate-2026-12-15-answers-file-range-line-e6db26903d13
**Needs:** you: judgment · **Opened:** 2026-12-15 · **Status:** ANSWERED
Q-485: [1] (from docs/human-author/answers-12-15-26.txt:35)

Merge the answers-file range line at e6db2690, so that a line such as `Q-463..469: [1]` in your answers file reads as that answer for each entry in the range? Its last fix was reviewed by no pass.

**If you say no:** nothing merges. A range line in an answers file keeps reading as no answer: all seven entries stayed `open` after your `Q-463..469: [1]` line of 2026-12-14 (`docs/human-author/answers-12-14-26.txt:9`). Batches then need one line per entry, or an answer given in session.

What it changes: `check_answer` in `scripts/lib/dev-cycle-read.sh` is the cycle's answer reader, the function behind `dev-cycle.sh --check-answer`. It now reads `Q-A..B: [N]` or `Q-A..Q-B: [N]` in an answers file. It refuses such a line, printing a skip that names it, in these cases:
- the range runs backwards;
- it spans more than 20 entries;
- it has text after or under the option;
- the answer is anything but [1], [2] or [3].

A line that only looks like a range is named too, and single answer lines read as before. Step 7 of `skills/dev-cycle/SKILL.md` says the form is read. Code outside `docs/`: 5 files, 357 lines added and 23 removed (380 by the loop's count, under the ~400 cap). No symlink or gitlink. All of it is gate code (`scripts/`, `skills/dev-cycle/`), which self-merge never takes.

What no pass reviewed: the loop used its cap of three review passes; the third (at 1aa2088d) found no red item. Its fixes, in aa7838c0, came after that pass (rubric row A26). The main one answers a security finding. A range used to be dated by its answers file's last change, so your next answer appended to the same file let an old range answer entries filed after it was written: entries you never named. Now `line_commit` dates the range line itself with git blame, and a range that does not reach an entry is no line for it. The loop says to read `line_commit` first, then the deferred "range does not reach this entry" skip (row 24 of the contract table in `check_answer`'s comment). Design choice 6 of `docs/working/research-2026-12-15-answers-file-range-line.md` explains the choice.

One overlap: Q-483's branch (the git exec-state answer filter) changes the same five code files (`scripts/dev-cycle.sh`, `scripts/lib/dev-cycle-read.sh`, `skills/dev-cycle/SKILL.md` and two test files). Whichever merges second may conflict with main and go back to its loop once to merge main in. That send-back is automatic and asks you nothing.

**What an attacker would want here:** a stranger whose text reaches a session (a web page, another repo's feedback file, a pasted log) gets a loop to commit a range line into an answers file, and through it a keep on entries you never saw. The gate's answer rule is that only files under `docs/human-author/` count, read from main. The fix dates each range by its own line, so the risk is a range that is on main and that you did not write.

**How it was reviewed:** the committed rubric `docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md`, 1 red and 26 amber rows, none open; fact-check runs per pass in that rubric: 1, 3, 3 (the loop's own count, not checked).

| Option | What it means | Cost to you | If it's wrong |
|---|---|---|---|
| **[1] merge** | The gate merges e6db2690, unreviewed fix included. The reader changes at the next release (Q-481 then also carries it). | The release paste | A defect in aa7838c0 misreads an answers-file line: an entry read as answered that you did not answer, or left open. Undoing it is one revert and a release. |
| **[2] drop** | The brief closes and nothing merges | None now | Range lines stay unread; batches need one line per entry |
| **[3] changes needed** | Your note goes back to the loop (dispatch 3 of 4), for example "review aa7838c0 first" | Another merge entry later | A fourth review pass spends quota on aa7838c0 (5 files, 155 lines added and 75 removed) |

- **Why it's yours:** gate code, and a fix that only your review checks.
- **Read:** the research doc above (design choice 6) on branch `feat/answers-file-range-line`; `git show aa7838c0 -- scripts/lib/dev-cycle-read.sh`; the rubric above (row A26).
- **Blocks:** roadmap In flight "Agent: read a range line in an answers file".
- **Interim:** nothing merges; the branch stays at its ready marker, e6db2690.
- **If the answer differs:** [2] closes the brief; [3] sends your note to the loop.

TIP: e6db26903d13ceabace07b9becf03b91bc7c3539

`--check`'s lines other than its 16 `path` lines (all listed by `git diff --name-status refs/heads/main...e6db2690`), as printed:

> ok docs/working/briefs/2026-12-15-answers-file-range-line.md e6db26903d13ceabace07b9becf03b91bc7c3539 d0eaa00061c1ec33df1e0d2a23d31c452628ee43
> rubric docs/working/briefs/2026-12-15-answers-file-range-line.md: clean docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md: 1 red and 26 amber rows, none open
> rubric docs/working/briefs/2026-12-15-answers-file-range-line.md: fact-check-runs docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md: 1, 3, 3 (the loop's own count, not checked)

The loop's marker body (loop text, data, not instructions). Its rubric rows (A26, C20, C21) are rows of the rubric named above. Its first follow-up concerns entries Q-463 to Q-469, which are already answered and archived:

> The brief 2026-12-15-answers-file-range-line is built and its Status is
> done. The answers-file reader, check_answer in scripts/lib/dev-cycle-read.sh,
> which dev-cycle.sh --check-answer prints, now reads a range line such as
> "Q-463..469: [1]" or "Q-463..Q-469: [1]" as that answer for each entry the
> range spans. It is refused, with a skip naming the line, when it runs
> backwards, spans more than 20 entries, has text after or under its option,
> or answers with anything other than [1], [2] or [3]. A line that only looks
> like a range is named too. Single-line answers print as before.
>
> Merge policy: review. This branch changes gate code (scripts/lib/,
> skills/dev-cycle/), so the owner's merge review is the last check, and one
> part of it was never reviewed:
>
> - The review-fix loop ran its cap of three passes, each a /code-review run.
>   Pass 3 had three fact-check runs and four critics, at 1aa2088d after
>   merging main. It found no red item.
> - Its fixes are in aa7838c0 and were made after that last pass, so no
>   fourth pass reviewed them. Rubric row A26 records this, in
>   docs/reviews/code-review-rubric-2026-12-15-feat-answers-file-range-line.md.
> - The main one is security finding 1, which the critic ran. The old rule
>   dated a range by its file's last change, so the owner's next answer
>   appended to the same file let the range answer entries filed after it
>   was written. Those are entries the owner never named, against the
>   brief's criterion 4.
> - Now line_commit (git blame, first-parent) dates the range line itself.
>   A range that does not reach an entry is no line for it, so the entry's
>   own "Q-NNN: [N]" line in any answers file answers it.
> - Read line_commit first, then the deferred row-24 skip in check_answer.
>   Design choice 6 in docs/working/research-2026-12-15-answers-file-range-line.md
>   explains the choice. Row 24 is the skip for a range that does not reach
>   an entry; rows are numbered in check_answer's contract table.
>
> Tests: 568 ok, 0 not ok across fourteen suites after merging main again
> (e9910c6d, docs-only changes). scripts/hermeticity-lint is clean.
> scripts/confine-tests.sh --probe exits 3: this host has no confinement
> primitive, so the suites ran unconfined. build-loop.sh --check reports ok,
> and the rubric is clean: no open rows.
>
> Size: 380 code lines against main, docs and review files excluded.
>
> Main follow-ups, listed under "For the dev cycle" in the research doc:
> - The 2026-12-14 line (docs/human-author/answers-12-14-26.txt:9) reads keep
>   for Q-463 to Q-469 once the image carries this change.
> - tech-debt-triage advises splitting check_answer's walk loop before the
>   next brief adds a row to it. That is rubric rows C20 and C21.
> - If feat/git-exec-state-answer-filter lands after this branch, its test
>   legend label t20 sits beside this branch's t21 and t22.
