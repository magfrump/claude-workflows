# Research: record the egress probe results in `android.txt`

Brief: `docs/working/briefs/2026-11-24-egress-android-probe-results.md` (at a49ab14f). Branch: `fix/egress-android-probe-results`.

Failure-pattern grep: `rg -n -i 'egress|stale' docs/failure-patterns.md` — no entry for a stale comment in an egress list (FP-081 is a UDP egress bypass, unrelated).
Failure-pattern skip: the change is comment and guide text only (`docs(...)` commits, no `fix(...)` commit); no bug was fixed, so nothing earns an FP entry.

## Findings

- `devcontainer-config/egress/android.txt` lines 56-58 said "Fronting: NOT YET PROBED" for `plugins-artifacts.gradle.org`.
- Result 1 (fronting): 2026-11-07, all four foreign-Host probes (www.google.com, www.python.org, www.cloudflare.com, github.com) through the name returned 403 Forbidden. Source: `docs/working/history-terminal-entries-2026-11-18.md` (Q-255 as it stood before the 2026-11-18 rewrite) and the Q-255 entry in `docs/working/questions-archive.md`.
- Result 2 (herald): 2026-11-20, Q-255 answered "passed": 0 rejected addresses, 0 `FAIL sni=dl.google.com`, 40 `host-record` lines, `BUILD SUCCESSFUL` (owner's file `docs/human-author/answers-11-20-26.txt`, commit 7df4654d). The build is not described as cold in the answer, so the comment says "a debug build", not "a cold build".
- Other places stating the probe as pending: `guides/cc-isolated-usage.md` "Not yet probed" bullet under domain fronting, updated in the same change (acceptance 5). `docs/roadmap.md` also quotes the phrase, but the dev cycle owns the roadmap (brief, out of scope). `docs/decisions/log.md` row 76 says the probe "is queued with the release"; left unchanged on purpose, since it is a dated decision record, not a live claim.

## Review

One fact-check review of dfe3c19b: no must-fix. Applied: the should-fix (name the 2026-10-28 fix as the resolver pin, decision 039, so the herald result is not read as a plugins-artifacts result), "recorded as passed" for the recorder's verdict, the guide line rewrap, and this doc's `devcontainer-config/install.sh` path and log-row note.

## Bless and hash

`devcontainer-config/install.sh` copies the config payload to the host config dir and runs `cc-isolated.sh --bless`, which hashes the payload (egress lists included). Any byte change to `android.txt`, comments included, changes the hash, so the next release's install re-blesses. `hooks/live-verify-gate.sh` lets a comment-only egress edit pass without a trailer (`test/hooks/live-verify-gate.bats`, "a comment-only edit to an egress list passes without a trailer"); the commit carries `Live-verified: no` anyway, as the brief asks.

## Design choices

No choice with 3+ viable options. One-line notes:
- Where the herald result goes: in the replaced Fronting comment (as the brief says), not the ROTATION paragraph; keeps the edit to one comment block.
- No host name added, removed or reordered: `git diff` touches only `#` lines.

## Tests

- `scripts/confine-tests.sh --probe` exit 3, first line: `confine-tests: NO CONFINEMENT PRIMITIVE AVAILABLE — refusing to run.` So the suites ran unconfined via bats, plus the hermeticity lint.
- Suites that read egress lists: `test/init-firewall-rules.bats`, `test/cc-isolated-functions.bats`, `test/hooks/live-verify-gate.bats`, `test/install-host.bats`, `test/cc-verify.bats`. None pins the real list's hash or comment text (they build fixture lists or match host names), so no expected value changed.
