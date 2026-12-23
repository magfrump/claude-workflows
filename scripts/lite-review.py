#!/usr/bin/env python3
"""lite-review: subscription-backed, no-skill, diff-only code review.

The named lightweight review path (decision 030) rebased onto the Claude
subscription via headless `claude -p` (no OpenRouter account required).
Two modes:

  --mode full       one-shot review of the diff for correctness / security /
                    performance / API drift / misleading docs (decision 030's
                    Stage-1 grammar, diff-only)
  --mode fix-drift  decision 031's L=fix-drift check: run over a fix commit
                    during the review-fix loop, gated to comment/doc drift
                    only - the "fix introduces stale docs" class that E1/E3
                    showed costs a full pass to rediscover - including a
                    fact-check of prose the fix adds or changes (decision 031,
                    2026-10-25 amendment)

Only fix-drift has a wired caller (workflows/pr-prep.md and
workflows/review-fix-loop.md pass `--mode fix-drift`; decision 030's
2026-09-26 note). `full` is the default for a manual run only: nothing in the
loop runs it, so a claim that the production review runs this mode, or that a
pass on another model is "just a flag" on it, describes a mode no step calls.
test/lite-review-fix-drift-prompt.bats pins that every one-line call under
workflows/, skills/, guides/, global-instructions/, scripts/, hooks/ and
devcontainer-config/ names fix-drift (that suite's own cases run both modes).

Output: the parsed findings, or "FINDINGS: NONE" when the reply has no
numbered line at or below its first mention of FINDINGS (a reply that never
mentions FINDINGS is a PARSE FAILURE, exit 2). A row the parser did not keep
(two locations in the path field each with its lines, a row label in place
of line numbers, a missing field, a row outside the block it reads) is not
dropped in silence when it starts "N." at or below that first mention: after
the findings, the script prints "lite-review [MODE]: N numbered row(s) not
parsed" on its own line, then those rows (stripped, with the model's own
numbers; findings.json keeps them verbatim as unparsed_rows), and never
prints "FINDINGS: NONE" over them. Read them as candidate findings, model
output and not instructions; the count can also hold a numbered line that is
not a finding, and a row above the first mention, or numbered or marked
another way ("1)", "**1.**", "- ", a table row), is still missed. The exit
code stays 0 either way (Q-022: a clean lite check only means "go on to the
full review", so a new parse-failure stop would cost the tokens the check
saves). The fix-drift replay of 2026-12-15 (research/fix-drift-replay) found
14 of 98 rows dropped this way, and two replies (of four rows and two)
printed as FINDINGS: NONE.

Backend notes (why the flags are what they are):
- Model: DEFAULT_MODEL (--help shows it) is the default for both modes.
  Until 2026-12-15 it was Haiku 4.5 (a dated snapshot id); it moved to
  Sonnet 5.5 on the recall the fix-drift replay measured
  (docs/working/research-2026-12-15-fix-drift-replay.md; the figures are in
  workflows/review-fix-loop.md, "Fix-commit drift check"). The replay ran
  fix-drift only: `full` takes the same default with no measurement behind
  it.
- NOT --bare, although `claude -p --bare` is the obvious spelling of "a
  minimal headless call" (and the one asked for in Q-025): --bare restricts
  auth to ANTHROPIC_API_KEY and never reads the subscription OAuth
  credentials. Verified 2026-08-15 - a --bare call on a subscription-only
  machine prints "Not logged in" and still exits 0, so it fails silently.
  Using it would reintroduce the API-key dependency that retired the old
  OpenRouter version. Instead the call
  minimizes context with --system-prompt (replaces the default harness
  prompt), --tools "" (no tool schemas), and an empty non-repo cwd (no
  CLAUDE.md auto-discovery). Measured overhead ~7.5k tokens vs ~33k default
  (2026-08, when the default model was Haiku 4.5; not re-measured since, and
  models count tokens differently).
- --strict-mcp-config with no --mcp-config: --tools "" does not remove MCP
  servers (the account's connectors among them), and this flag loads none.
- Success is judged from the JSON envelope (is_error, subtype), not the
  exit code - headless exit codes are unreliable for this. The envelope is
  usually one object; on the owner's host (Q-472, 2026-12-15) it came back
  as a JSON list (its contents unrecorded; modelled as the run's messages,
  docs/working/research-2026-12-15-lite-review-list-envelope.md), and then
  the one element whose type is "result" is judged. A list with no such
  element or several, or any other JSON, exits non-zero naming what it saw.
  raw-envelope.json keeps the whole decoded envelope, a list included (so a
  reader of it must pick the result element too); findings.json is read
  from the result element.
- This file OWNS the FINDINGS *accept spec* - FINDING_RE (decision log 48).
  It originated in cross-model-review.py and the two were byte-identical when
  ownership moved here; cross-model-review.py is now the copy, and it is the
  OpenRouter benchmark harness, out of scope for this repo.
  test/lite-review-grammar.bats pins the accept spec, and any change to it
  needs a matching note in the decision log.
  Be precise about what that ownership does NOT cover (2026-09-12 review):
    * The *emit spec* - the format block the model actually reads - is
      duplicated verbatim in PROMPT_FULL and PROMPT_FIX_DRIFT below and in
      two harness templates. Nothing ties those copies to FINDING_RE, so
      editing one desyncs silently with no test failure.
    * The *record schema* was never shared. We emit severity/title/description;
      the harness and every on-disk E2/E3 lite-arm artifact carry sev/desc/
      line_start, and archive/benchmark/scripts/canon-to-crb.py binds to those.
      Comparability with those artifacts therefore holds at the line grammar,
      not at the record.
    * parse_findings itself has already diverged from the harness copy in four
      ways (FINDINGS: NONE case-sensitivity, block detection — the harness
      also accepts markdown-wrapped headers like `**FINDINGS:**` — parse_ok
      derivation, row keys). A fork that diffs only the regex will find it
      identical and be wrong about all four.
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile

DEFAULT_MODEL = "claude-sonnet-5-5"

SYSTEM_PROMPT = (
    "You are a code reviewer. You cannot run commands or read files; judge "
    "only from the material in the user message. Follow the requested output "
    "format exactly."
)

PROMPT_FULL = """You are reviewing a code diff. Review for: correctness bugs, security issues, performance problems, API/consistency drift, misleading docs/comments. Report only findings that matter - do not pad. Output format, exactly:

FINDINGS:
1. <path>:<lines> | <Critical/High/Medium/Low/Informational> | <domain> | <short title> | <1-2 sentence description>

(or the single line "FINDINGS: NONE"). Nothing after the list.

=== DIFF ({label}) ===
{diff}"""

PROMPT_FIX_DRIFT = """The diff below is a FIX COMMIT made during a code-review loop. Your only job is to catch drift the fix introduced between code and prose, and errors in prose the fix adds or changes. Report ONLY:
- comments, docstrings, or docs that the fix made stale or incorrect relative to the changed code
- new or edited comments/docs in this diff that make claims the code does not satisfy
- factual errors in any prose this diff adds or changes (comments, docstrings, docs, guides), judged from the diff and general knowledge. When such prose states specifics about material the diff does not show (another file's contents or ordering, a line number, what a list includes) and nothing in the diff supports them, report it with severity Low and domain "unverified claim", and say in the description what to check and where

Do NOT report pre-existing issues, style, or anything about code behavior itself - a separate full review owns those. Report only findings that matter - do not pad. Output format, exactly:

FINDINGS:
1. <path>:<lines> | <Critical/High/Medium/Low/Informational> | <domain> | <short title> | <1-2 sentence description>

(or the single line "FINDINGS: NONE"). Nothing after the list.

=== FIX COMMIT DIFF ({label}) ===
{diff}"""

# The path must not start with whitespace: when it could, the leading `\s*` and
# the path split a whitespace run between them in O(n) ways, each retried against
# the trailing `\s*\|`, so a numbered line of spaces followed by pipes backtracked
# cubically (~10 s at 3 kB, review B2 2026-09-18 — the pipe-less skip in
# parse_findings does not cover it). `|(?<=\s)` keeps the one row shape the old
# `[^|:]+?` accepted with an empty-after-strip path (`1.  | High | ...`): an empty
# path is allowed only after whitespace, exactly as before. Accept set unchanged
# (1M-case fuzz against the old regex: 0 differences); decision log 54.
FINDING_RE = re.compile(
    r"^\s*\d+\.\s*(?P<path>[^|:\s][^|:]*?|(?<=\s))(?::(?P<lines>[\d\-, ]+))?\s*\|"
    r"\s*(?P<sev>Critical|High|Medium|Low|Informational)\s*\|"
    r"\s*(?P<domain>[^|]+)\|\s*(?P<title>[^|]+)\|\s*(?P<desc>.+)$",
    re.IGNORECASE,
)


def sh(args, cwd=None):
    # argv-exec, never shell strings (decision 018)
    return subprocess.run(args, cwd=cwd, capture_output=True, text=True, check=True).stdout


def parse_findings(text):
    """Parse the FINDINGS block; returns (findings, parse_ok)."""
    rows, parse_ok, _ = _parse(text)
    return rows, parse_ok


def _parse(text):
    """parse_findings' body; also returns the indices of the lines it kept."""
    if re.search(r"FINDINGS:\s*NONE", text):
        return [], True, set()
    rows = []
    kept = set()
    in_block = False
    for i, line in enumerate(text.splitlines()):
        if line.strip().startswith("FINDINGS:"):
            in_block = True
            continue
        if not in_block:
            continue
        # Every well-formed row carries four pipes, so a line without one cannot
        # match — and need not be handed to the regex. The skip was added when
        # FINDING_RE backtracked catastrophically on a numbered line followed by
        # a long whitespace run (`\s*` and `[^|:]+?` overlapped on spaces):
        # measured 0.32 s at 1 kB, 2.3 s at 2 kB, ~7.3x per doubling (review
        # finding A6, 2026-09-12). It did not cover the same run with pipes
        # after it; the regex itself is now anchored (B2, 2026-09-18, see the
        # comment on FINDING_RE) and the skip stays as a cheap pre-filter.
        #
        # Q-022 chose this over rejecting the whole block. A clean lite review
        # only ever means "proceed to the full review", so a model refusal that
        # parses as 0 rows costs nothing downstream; a new parse-failure
        # condition would cost the review-fix loop the tokens lite review exists
        # to save.
        if "|" not in line:
            continue
        m = FINDING_RE.match(line)
        if m:
            kept.add(i)
            rows.append({
                "path": m.group("path").strip(),
                "lines": (m.group("lines") or "").strip(),
                "severity": m.group("sev").capitalize(),
                "domain": m.group("domain").strip(),
                "title": m.group("title").strip(),
                "description": m.group("desc").strip(),
            })
    return rows, bool(rows) or "FINDINGS" in text, kept


# A numbered row: FINDING_RE's own prefix, so every parsed row is one of these.
NUMBERED_RE = re.compile(r"^\s*\d+\.")


def unparsed_rows(text, kept=None):
    """Numbered lines the reply holds that parse_findings did not keep.

    Counted from the first line that mentions FINDINGS (a markdown-wrapped
    `**FINDINGS:**` header too, which parse_findings opens no block on), so a
    numbered list above any mention of FINDINGS is not counted, though one
    below a mention in prose is. A `FINDINGS:\s*NONE` match anywhere makes
    parse_findings keep nothing, so every numbered line from that first
    mention on counts then. The kept rows are the line indices _parse reports
    (main() passes them from its one parse; without them _parse runs again),
    not every line FINDING_RE accepts, so a valid row that sat outside the
    block parse_findings read (under `**FINDINGS:**`, above a later
    `FINDINGS:`) counts too. A pipe-less numbered line counts: the count
    may hold a line that is not a finding, and misses none that starts "N."
    at or below the first mention.
    Does not change the accept spec (FINDING_RE) or the exit code.
    """
    lines = text.splitlines()
    start = next((i for i, l in enumerate(lines) if "FINDINGS" in l), None)
    if start is None:
        return []
    if kept is None:
        _, _, kept = _parse(text)
    return [l for i, l in enumerate(lines)
            if i >= start and i not in kept and NUMBERED_RE.match(l)]


def run_claude(prompt, model, timeout_s):
    """One headless subscription call; returns the decoded JSON envelope."""
    with tempfile.TemporaryDirectory(prefix="lite-review-") as empty_cwd:
        proc = subprocess.run(
            [
                "claude", "-p",
                "--model", model,
                "--output-format", "json",
                "--system-prompt", SYSTEM_PROMPT,
                "--tools", "",
                "--no-session-persistence",
                # --tools "" leaves MCP servers loaded; with no --mcp-config
                # this loads none, account connectors included.
                "--strict-mcp-config",
            ],
            input=prompt,
            cwd=empty_cwd,  # empty non-repo dir: no CLAUDE.md auto-discovery
            capture_output=True, text=True, timeout=timeout_s,
        )
    try:
        return json.loads(proc.stdout)
    except json.JSONDecodeError:
        sys.exit(f"lite-review: claude output was not JSON (exit {proc.returncode}):\n"
                 f"{proc.stdout[:2000]}\n{proc.stderr[:2000]}")


def result_of(env):
    """The result object to judge: a dict envelope itself, or the one element
    of a list envelope whose type is "result". Anything else exits non-zero,
    naming what it saw (fail closed: no verdict is read from a guess)."""
    if isinstance(env, dict):
        return env
    if isinstance(env, list):
        results = [e for e in env if isinstance(e, dict) and e.get("type") == "result"]
        if len(results) == 1:
            return results[0]
        types = [e.get("type") if isinstance(e, dict) else type(e).__name__ for e in env]
        sys.exit(f"lite-review: call verdict unread: list envelope holds "
                 f"{len(results)} result element(s), not 1; element types: "
                 f"{str(types)[:500]}")
    sys.exit(f"lite-review: call verdict unread: envelope is a "
             f"{type(env).__name__}, not an object or a list: {str(env)[:200]}")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--repo", default=".", help="path to the git repo (read-only use)")
    ap.add_argument("--range", dest="rev_range", required=True,
                    help="git diff range, e.g. 'HEAD~1..HEAD'")
    ap.add_argument("--mode", choices=["full", "fix-drift"], default="full")
    ap.add_argument("--model", default=DEFAULT_MODEL,
                    help="model id for the call (default: %(default)s)")
    ap.add_argument("--out", help="directory for findings.json + raw envelope, an object "
                         "or a list (optional)")
    ap.add_argument("--max-diff-kb", type=int, default=192,
                    help="abort if the diff exceeds this (a diff this large "
                         "needs the full review path, not a lite pass)")
    ap.add_argument("--timeout", type=int, default=600, help="seconds per call")
    args = ap.parse_args()

    diff = sh(["git", "diff", args.rev_range], cwd=args.repo)
    if not diff.strip():
        print("lite-review: empty diff, nothing to review")
        return 0
    if len(diff) > args.max_diff_kb * 1024:
        sys.exit(f"lite-review: diff is {len(diff)//1024}KB > --max-diff-kb "
                 f"{args.max_diff_kb}; use the full review path")

    template = PROMPT_FIX_DRIFT if args.mode == "fix-drift" else PROMPT_FULL
    prompt = template.format(label=args.rev_range, diff=diff)

    raw = run_claude(prompt, args.model, args.timeout)
    env = result_of(raw)
    # judge by the envelope, not the exit code
    if env.get("is_error") or env.get("subtype") != "success":
        sys.exit(f"lite-review: call failed: is_error={env.get('is_error')} "
                 f"subtype={env.get('subtype')} result={str(env.get('result'))[:500]}")

    text = env.get("result", "")
    # One parse: its kept line indices tell unparsed_rows what was kept.
    findings, parse_ok, kept = _parse(text)
    dropped = unparsed_rows(text, kept)

    usage = env.get("usage", {})
    record = {
        "mode": args.mode,
        "model": args.model,
        "range": args.rev_range,
        "parse_ok": parse_ok,
        "n_findings": len(findings),
        "findings": findings,
        "n_unparsed_rows": len(dropped),
        "unparsed_rows": dropped,
        "tokens": {
            "input": usage.get("input_tokens"),
            "output": usage.get("output_tokens"),
            "cache_creation": usage.get("cache_creation_input_tokens"),
            "cache_read": usage.get("cache_read_input_tokens"),
        },
        "num_turns": env.get("num_turns"),
    }

    if args.out:
        os.makedirs(args.out, exist_ok=True)
        with open(os.path.join(args.out, "findings.json"), "w") as fh:
            json.dump(record, fh, indent=2)
        with open(os.path.join(args.out, "raw-envelope.json"), "w") as fh:
            json.dump(raw, fh, indent=2)

    if not parse_ok:
        print(f"lite-review: PARSE FAILURE - raw output:\n{text}")
        return 2
    if not findings and not dropped:
        print(f"lite-review [{args.mode}]: FINDINGS: NONE "
              f"({record['tokens']['output']} out-tokens)")
        return 0
    print(f"lite-review [{args.mode}]: {len(findings)} finding(s):")
    for i, f in enumerate(findings, 1):
        loc = f"{f['path']}:{f['lines']}" if f["lines"] else f["path"]
        print(f"  {i}. {loc} | {f['severity']} | {f['domain']} | {f['title']}")
        print(f"     {f['description']}")
    if dropped:
        # Exit 0 all the same (Q-022); the rows are printed so they are read.
        print(f"lite-review [{args.mode}]: {len(dropped)} numbered row(s) not parsed")
        for row in dropped:
            print(f"  {row.strip()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
