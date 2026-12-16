Commit: e5b2be82

# API Consistency Review (final confirming pass): fix/lite-review-list-envelope

Saved by the orchestrator from the critic's returned report (condensed). Names, exit codes, flags and the findings.json schema are consistent and unchanged; pass 1's two Minor findings are closed.

#### 1. A "verdict unread" exit leaves no raw envelope, even under `--out`
**Severity:** Informational · **Location:** `scripts/lite-review.py:279-283,345-350` · **Confidence:** High (mechanism) / Low (impact) · **Legibility-target:** for-author
**Evidence:** `sys.exit(f"lite-review: call verdict unread: list envelope holds "`
Same as the existing `call failed` path; not a regression. Recommendation: none; on a host failure, capture with the research doc's stream-json paste.

#### 2. The `--out` help's "an object or a list" sits next to "directory"
**Severity:** Informational · **Location:** `scripts/lite-review.py:295-296` · **Confidence:** Medium · **Legibility-target:** for-author
**Evidence:** `ap.add_argument("--out", help="directory for findings.json + raw envelope, an object "`
Recommendation: optional "(raw-envelope.json: an object or a list)"; fine as is.

## Goal-Alignment Note
- Success criterion (restated verbatim): An API-consistency review structured per the api-consistency-reviewer skill, returned whole as your final message (not written to a file), with `Commit: e5b2be82` at the top.
- Answered: yes
- Out of scope: flags, model, prompts, check scope; workflows/; the finished runs/ reader.
- Escalate: none
