Commit: 8d8a2b70

# API Consistency Review (loop pass 1): fix/lite-review-list-envelope

Saved by the orchestrator from the critic's returned report (condensed).

Name audit: `result_of`, `raw`, `stub_list_reply`, `RESULT_OK`, the `lite-review: call verdict unread:` prefix all follow existing conventions. No flag, exit code or findings.json field changed.

#### 1. raw-envelope.json can now be a list, and an in-repo reader assumes an object
**Severity:** Minor · **Location:** `scripts/lite-review.py:345-346`; reader `runs/fix-drift-unverified-score-2026-12-15/extract-replay-rows.py:18,23` · **Confidence:** High (mechanism) / Low (impact) · **Legibility-target:** for-author
**Evidence:** `json.dump(raw, fh, indent=2)` and `for line in env.get("result", "").splitlines():`
Recommendation: say "object or list" in the `--out` help, or give readers a non-raw source; do not fix the finished runs/ script.

#### 2. `--help` presents the modelled list contents as observed
**Severity:** Minor · **Location:** `scripts/lite-review.py:69-72` · **Confidence:** High · **Legibility-target:** for-author
**Evidence:** `as a list of the run's messages, and then the one element whose type is`
Recommendation: reword as modelled, pointing at the research doc.

#### 3. New error label "call verdict unread" beside "call failed"
**Severity:** Informational · **Location:** `scripts/lite-review.py:276-280` · **Confidence:** Medium · **Legibility-target:** for-author
**Evidence:** `sys.exit(f"lite-review: call verdict unread: list envelope holds "`
Recommendation: none required; the distinct label is justified.

## Goal-Alignment Note
- Success criterion (restated verbatim): An API-consistency review structured per the api-consistency-reviewer skill, returned whole as your final message (not written to a file).
- Answered: yes
- Out of scope: flags, model, prompts (per the brief); security and performance.
- Escalate: none
