#!/usr/bin/env python3
"""override-log-prefilter: print the override-log rows a code review must consider.

Called by the code-review skill at Step 3.5 (skills/code-review/SKILL.md) in
place of reading docs/reviews/override-log.md whole, which is about 470 KB.
It is a cost-saving pre-step: it never decides that a row applies, it only
drops rows that cannot meet the step's match rules, and the model judges the
rest. Design and measurements: docs/working/research-2026-12-14-override-log-prefilter.md.

Usage:
  override-log-prefilter.py --range RANGE [--log PATH] [--branch NAME]

RANGE is the review scope as a git range (main...HEAD, <stamp>..HEAD). The
script runs `git diff` and `git rev-list` on it itself. --branch defaults to
the checked-out branch. --log defaults to docs/reviews/override-log.md under
the repository root.

A row is printed when any of these holds (the tag after its line number says
which):
  path       the row names a changed file: the full path, a trailing part of
             it (code-review/SKILL.md, SKILL.md), or a directory holding it
  subsystem  the row names a file in the same directory as a changed file
             (Step 3.5's category rule needs a file in the same subsystem);
             per-unit record directories (docs/working/, docs/reviews/) are
             left out, since every unit adds a file there
  ident      the row names, as a whole word, a function or class the diff
             defines or edits (Step 3.5's substantive rule, for a function
             that moved file)
  branch     the row's PR ref is the branch under review (overrides from
             earlier passes of the same review-fix loop)
  commit     the row names a commit in RANGE by a 7+ character hash prefix
             (Accepted-immutable rows about this branch's messages)
  nopath     the row names no file at all, so no path rule could reach it

The log is only read, never written. Every row is printed verbatim, after
`L<line> <tags> `, so a citation can name the log line.

Exit codes. 0: the rows are printed, after a `#` summary line (zero rows is
a valid result, stated in that line). 2: the pre-filter could not run (bad
arguments, git failed, an empty diff, a missing log, a log with no entries
table or a row it cannot read); a line on stderr names the gap and the
caller reads the log in full. The skill records which of the two happened in
the rubric. A filter that cannot read its input never returns "no rows", the
FP-070 and FP-120 shape in docs/failure-patterns.md.
"""

import argparse
import os
import re
import subprocess
import sys

DEFAULT_LOG = "docs/reviews/override-log.md"
# Every unit adds its own research doc and rubric here, so "same directory"
# says nothing about the subsystem. Exact path matches still apply.
RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}
# The review's own output (rubrics, critic reports, this log) cites every
# path the log does; a path it names says nothing about the change.
REVIEW_DIR = "docs/reviews/"
ROW_RE = re.compile(r"^\| ?\d{4}-\d\d-\d\d ?\|")
# A path-like token: at least one slash, or a bare file name with a known
# extension. The look-behind keeps "x/y" inside a longer token from matching.
PATH_RE = re.compile(
    r"(?<![\w./~-])((?:[\w.~-]+/)+[\w.-]*|[\w.-]+\.(?:sh|py|md|bats|bash|json|"
    r"txt|ya?ml|toml|js|ts|tsx|jsx|cfg|conf|ini|lock|env))"
)
SHA_RE = re.compile(r"(?<![0-9a-fA-F])([0-9a-f]{7,40})(?![0-9a-fA-F])")
# Definitions in the languages this repo holds: python, bash and bats.
DEF_RES = (
    re.compile(r"\b(?:def|class)\s+([A-Za-z_]\w*)"),
    re.compile(r"\bfunction\s+([A-Za-z_][\w-]*)"),
    re.compile(r"^\s*([A-Za-z_][\w-]*)\s*\(\)\s*\{"),
)
# Prose and markup files have no definitions; their hunk headers and lines
# are sentences, which the patterns above would misread.
PROSE_EXT = (".md", ".txt", ".json", ".yml", ".yaml", ".toml")
# Names every bats file or script defines: matching them says nothing.
COMMON_IDENTS = {"setup", "teardown", "setup_file", "teardown_file", "main",
                 "usage", "init", "run"}
SNAKE_RE = re.compile(r"(?<![\w-])([A-Za-z][A-Za-z0-9]*_[A-Za-z0-9_]*[A-Za-z0-9])(?![\w-])")
HUNK_RE = re.compile(r"^@@ [^@]* @@ ?(.*)$")
MIN_IDENT = 4


class PrefilterError(Exception):
    """The pre-filter cannot vouch for its output; the caller reads in full."""


def git(args, cwd):
    try:
        res = subprocess.run(
            ["git", *args], cwd=cwd, capture_output=True, text=True,
            encoding="utf-8", errors="replace", check=False,
        )
    except OSError as exc:
        raise PrefilterError(f"git could not run: {exc}") from exc
    if res.returncode != 0:
        msg = res.stderr.strip().splitlines()
        raise PrefilterError(
            f"git {' '.join(args)} exited {res.returncode}: "
            f"{msg[-1] if msg else 'no message'}"
        )
    return res.stdout


def diff_facts(diff_text):
    """Changed paths, paths the changed lines name, and code identifiers.

    Identifiers come from code files only: the names a hunk header or a
    changed line defines (DEF_RES), and the snake_case or SCREAMING_CASE
    words on changed lines (SNAKE_RE), which are distinctive enough to name
    one function or variable.
    """
    paths, mentions, idents = set(), set(), set()
    prose = True
    review_record = False
    for line in diff_text.splitlines():
        if line.startswith("diff --git "):
            prose = True
            continue
        if line.startswith(("--- ", "+++ ")):
            name = line[4:].strip()
            if name != "/dev/null" and name[:2] in ("a/", "b/"):
                paths.add(name[2:])
                prose = name.endswith(PROSE_EXT)
                review_record = name[2:].startswith(REVIEW_DIR)
            continue
        m = HUNK_RE.match(line)
        if m:
            text = m.group(1)
        elif line[:1] in ("+", "-"):
            text = line[1:]
            if not review_record:
                mentions.update(clean_paths(PATH_RE.findall(text)))
        else:
            continue
        if prose:
            continue
        names = SNAKE_RE.findall(text)
        for rx in DEF_RES:
            names += rx.findall(text)
        idents.update(n for n in names if distinctive(n))
    return paths, mentions - paths, idents


def distinctive(name):
    """A name that prose does not use as a word: plain words such as `land`
    or `check` are function names here too, but they match half the log."""
    return (len(name) >= MIN_IDENT and name not in COMMON_IDENTS
            and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))


def clean_paths(found):
    out = {t.rstrip(".,;:)") for t in found}
    out.discard("")
    return out


def names_any(tokens, paths):
    """True when a row token is one of paths, a trailing part of one, or a
    directory holding one."""
    for tok in tokens:
        bare = tok.rstrip("/")
        if bare and any(p == bare or p.endswith("/" + bare)
                        or p.startswith(bare + "/") for p in paths):
            return True
    return False


def read_rows(log_path):
    try:
        with open(log_path, encoding="utf-8") as fh:
            lines = fh.read().splitlines()
    except (OSError, UnicodeDecodeError) as exc:
        raise PrefilterError(f"cannot read the log {log_path}: {exc}") from exc
    try:
        start = lines.index("## Entries")
    except ValueError as exc:
        raise PrefilterError(f"no '## Entries' heading in {log_path}") from exc
    rows, header = [], None
    for i in range(start + 1, len(lines)):
        line = lines[i]
        if header is None:
            if line.startswith("| Date |"):
                header = (line, lines[i + 1] if i + 1 < len(lines) else "")
            continue
        if not line.strip() or line.startswith("|---"):
            continue
        if not ROW_RE.match(line):
            # A row this script cannot date is a row it might drop wrongly.
            raise PrefilterError(
                f"{log_path}:{i + 1} is not a dated table row; read the log in full"
            )
        rows.append((i + 1, line))
    if header is None:
        raise PrefilterError(f"no entries table header ('| Date |') in {log_path}")
    return header, rows


def row_tags(row, facts, branch, commits):
    paths, mentions, dirs, idents = facts
    cells = row.split("|")
    pr_ref = cells[2].strip().strip("`") if len(cells) > 2 else ""
    tags = []
    tokens = clean_paths(PATH_RE.findall(row))
    if names_any(tokens, paths):
        tags.append("path")
    elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):
        tags.append("subsystem")
    if names_any(tokens, mentions):
        tags.append("mention")
    for name in idents:
        if re.search(r"(?<![\w-])" + re.escape(name) + r"(?![\w-])", row):
            tags.append("ident")
            break
    if branch and pr_ref == branch:
        tags.append("branch")
    for sha in SHA_RE.findall(row):
        if any(c.startswith(sha) for c in commits):
            tags.append("commit")
            break
    if not tokens:
        tags.append("nopath")
    return tags


def main(argv):
    ap = argparse.ArgumentParser(description=__doc__.split("\n", 1)[0])
    ap.add_argument("--range", required=True, dest="rng")
    ap.add_argument("--log")
    ap.add_argument("--branch")
    try:
        args = ap.parse_args(argv)
    except SystemExit:
        print("override-log-prefilter: bad arguments; read the log in full",
              file=sys.stderr)
        return 2
    try:
        if args.rng.startswith("-"):
            raise PrefilterError(f"range {args.rng!r} looks like an option")
        top = git(["rev-parse", "--show-toplevel"], os.getcwd()).strip()
        log = args.log or os.path.join(top, DEFAULT_LOG)
        branch = args.branch
        if branch is None:
            branch = git(["branch", "--show-current"], top).strip()
        diff = git(["diff", "--no-color", "--no-ext-diff", args.rng, "--"], top)
        if "..." in args.rng:
            rev = ["rev-list", "--right-only", args.rng, "--"]
        else:
            rev = ["rev-list", args.rng, "--"]
        commits = git(rev, top).split()
        paths, mentions, idents = diff_facts(diff)
        if not paths:
            raise PrefilterError(
                f"git diff {args.rng} names no changed file; read the log in full"
            )
        dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}
        header, rows = read_rows(log)
    except PrefilterError as exc:
        print(f"override-log-prefilter: {exc}", file=sys.stderr)
        return 2
    out = []
    for lineno, row in rows:
        tags = row_tags(row, (paths, mentions, dirs, idents), branch, commits)
        if tags:
            out.append(f"L{lineno} {','.join(tags)} {row}")
    body = "\n".join([header[0], header[1], *out]) + "\n"
    size = os.path.getsize(log)
    print(
        f"# override-log-prefilter: {len(out)} of {len(rows)} rows "
        f"(log {size} bytes, rows below {len(body.encode())} bytes); "
        f"range {args.rng}, {len(paths)} changed paths, {len(commits)} commits, "
        f"branch {branch or '(none)'}"
    )
    if not out:
        print("# no row names a changed path, its directory, an edited "
              "identifier, this branch or its commits")
    sys.stdout.write(body)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
