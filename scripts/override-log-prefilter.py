#!/usr/bin/env python3
"""override-log-prefilter: print the override-log rows a code review must consider.

Step 3.5 of skills/code-review/SKILL.md runs this in place of reading
docs/reviews/override-log.md whole (about 470 KB). It only drops rows that
none of the rules below can reach; the model applies Step 3.5's match rules to
the rest. The log is never written. Design, measurements and recall check:
docs/working/research-2026-12-14-override-log-prefilter.md.

Usage: override-log-prefilter.py --range RANGE [--log PATH] [--branch NAME]
RANGE is the review scope (main...HEAD, <stamp>..HEAD); the script runs git
diff and git rev-list on it. --branch defaults to the checked-out branch,
--log to docs/reviews/override-log.md at the repository root.

Each printed row is verbatim after `L<line> <rules> `. The rules:
  path       names a changed file, a trailing part of its path, or a directory
             holding it (Step 3.5's location rule)
  subsystem  names a file in a changed file's directory (the category rule's
             "same subsystem"); docs/working/ and docs/reviews/ do not count
  mention    names a path that a changed line names, outside docs/reviews/
             (the substantive rule, for a design doc about code it does not
             change)
  ident      names a function the diff defines or edits, or a snake_case word
             on a changed code line (the substantive rule's moved function)
  branch     its PR ref is the branch under review (earlier loop passes)
  commit     names a commit in RANGE (Accepted-immutable rows)
  nopath     names no file, so no path rule could reach it

Exit 0: a `#` summary line, then the table header and rows. Exit 2: it could
not run (bad arguments, git failed, an empty diff, an unreadable log, an
undated line in its table); a stderr line names the gap, and the caller reads
the log in full. Unread input is never "no rows" (FP-070, FP-120).
"""

import argparse
import os
import re
import subprocess
import sys

DEFAULT_LOG = "docs/reviews/override-log.md"
# Every unit adds its own records here, so sharing the directory says nothing.
RECORD_DIRS = {"docs/working", "docs/working/briefs", "docs/reviews"}
# Review output (rubrics, reports, this log) cites every path the log does.
REVIEW_DIR = "docs/reviews/"
ROW_RE = re.compile(r"^\| ?\d{4}-\d\d-\d\d ?\|")
# A path: a token with a slash, or a bare file name with a known extension.
PATH_RE = re.compile(
    r"(?<![\w./~-])((?:[\w.~-]+/)+[\w.-]*|[\w.-]+\.(?:sh|py|md|bats|bash|json|"
    r"txt|ya?ml|toml|js|ts|tsx|jsx|cfg|conf|ini|lock|env))"
)
SHA_RE = re.compile(r"(?<![0-9a-fA-F])([0-9a-f]{7,40})(?![0-9a-fA-F])")
# Definitions in python, bash and bats, and snake_case or SCREAMING_CASE words.
NAME_RES = (
    re.compile(r"\b(?:def|class)\s+([A-Za-z_]\w*)"),
    re.compile(r"\bfunction\s+([A-Za-z_][\w-]*)"),
    re.compile(r"^\s*([A-Za-z_][\w-]*)\s*\(\)\s*\{"),
    re.compile(r"(?<![\w-])([A-Za-z][A-Za-z0-9]*_[A-Za-z0-9_]*[A-Za-z0-9])(?![\w-])"),
)
# Prose has no definitions: its hunk headers and lines are sentences.
PROSE_EXT = (".md", ".txt", ".json", ".yml", ".yaml", ".toml")
COMMON_IDENTS = {"setup", "teardown", "setup_file", "teardown_file", "main", "usage"}
HUNK_RE = re.compile(r"^@@ [^@]* @@ ?(.*)$")


class PrefilterError(Exception):
    """The pre-filter cannot vouch for its output; the caller reads in full."""


def git(args, cwd):
    try:
        res = subprocess.run(["git", *args], cwd=cwd, capture_output=True,
                             text=True, encoding="utf-8", errors="replace")
    except OSError as exc:
        raise PrefilterError(f"git could not run: {exc}") from exc
    if res.returncode != 0:
        last = (res.stderr.strip().splitlines() or ["no message"])[-1]
        raise PrefilterError(f"git {' '.join(args)} exited {res.returncode}: {last}")
    return res.stdout


def diff_facts(diff_text):
    """Changed paths, other paths the changed lines name, and identifiers
    (from code files only: names defined, and snake_case words)."""
    paths, mentions, idents = set(), set(), set()
    prose, review_record = True, False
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
                mentions |= clean_paths(PATH_RE.findall(text))
        else:
            continue
        if not prose:
            idents.update(n for rx in NAME_RES for n in rx.findall(text)
                          if distinctive(n))
    return paths, mentions - paths, idents


def distinctive(name):
    """Plain words such as `land` or `check` name functions here too, but
    each matches dozens of rows' prose, so a name needs _, -, a digit or an
    inner capital."""
    return (len(name) >= 4 and name not in COMMON_IDENTS
            and bool(re.search(r"[_\-0-9]|.[A-Z]", name)))


def clean_paths(found):
    return {t.rstrip(".,;:)") for t in found} - {""}


def names_any(tokens, paths):
    """A token is one of paths, a trailing part of one, or a directory of one."""
    return any(p == b or p.endswith("/" + b) or p.startswith(b + "/")
               for b in (t.rstrip("/") for t in tokens) if b for p in paths)


def read_rows(log_path):
    try:
        with open(log_path, encoding="utf-8") as fh:
            lines = fh.read().splitlines()
    except (OSError, UnicodeDecodeError) as exc:
        raise PrefilterError(f"cannot read the log {log_path}: {exc}") from exc
    if "## Entries" not in lines:
        raise PrefilterError(f"no '## Entries' heading in {log_path}")
    rows, header = [], None
    for i in range(lines.index("## Entries") + 1, len(lines)):
        line = lines[i]
        if header is None:
            if line.startswith("| Date |"):
                header = (line, lines[i + 1] if i + 1 < len(lines) else "")
        elif line.strip() and not line.startswith("|---"):
            if not ROW_RE.match(line):  # a row it cannot date, it might drop wrongly
                raise PrefilterError(
                    f"{log_path}:{i + 1} is not a dated table row; read the log in full")
            rows.append((i + 1, line))
    if header is None:
        raise PrefilterError(f"no entries table header ('| Date |') in {log_path}")
    return header, rows


def row_tags(row, facts, branch, commits):
    paths, mentions, dirs, idents = facts
    cells = row.split("|")
    tokens = clean_paths(PATH_RE.findall(row))
    tags = []
    if names_any(tokens, paths):
        tags.append("path")
    elif any("/" in t.rstrip("/") and os.path.dirname(t) in dirs for t in tokens):
        tags.append("subsystem")
    if names_any(tokens, mentions):
        tags.append("mention")
    if any(re.search(r"(?<![\w-])" + re.escape(n) + r"(?![\w-])", row) for n in idents):
        tags.append("ident")
    if branch and len(cells) > 2 and cells[2].strip().strip("`") == branch:
        tags.append("branch")
    if any(c.startswith(sha) for sha in SHA_RE.findall(row) for c in commits):
        tags.append("commit")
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
    except SystemExit as exc:
        if exc.code == 0:  # --help
            return 0
        print("override-log-prefilter: bad arguments; read the log in full",
              file=sys.stderr)
        return 2
    try:
        if args.rng.startswith("-"):
            raise PrefilterError(f"range {args.rng!r} looks like an option")
        top = git(["rev-parse", "--show-toplevel"], os.getcwd()).strip()
        log = args.log or os.path.join(top, DEFAULT_LOG)
        branch = (args.branch if args.branch is not None
                  else git(["branch", "--show-current"], top).strip())
        diff = git(["diff", "--no-color", "--no-ext-diff", args.rng, "--"], top)
        # A...B lists both sides' commits unless asked for the right side only.
        side = ["--right-only"] if "..." in args.rng else []
        commits = git(["rev-list", *side, args.rng, "--"], top).split()
        paths, mentions, idents = diff_facts(diff)
        if not paths:
            raise PrefilterError(
                f"git diff {args.rng} names no changed file; read the log in full")
        dirs = {os.path.dirname(p) for p in paths} - RECORD_DIRS - {""}
        header, rows = read_rows(log)
    except PrefilterError as exc:
        print(f"override-log-prefilter: {exc}", file=sys.stderr)
        return 2
    facts = (paths, mentions, dirs, idents)
    tagged = ((n, row, row_tags(row, facts, branch, commits)) for n, row in rows)
    out = [f"L{n} {','.join(tags)} {row}" for n, row, tags in tagged if tags]
    body = "\n".join([header[0], header[1], *out]) + "\n"
    print(
        f"# override-log-prefilter: {len(out)} of {len(rows)} rows "
        f"(log {os.path.getsize(log)} bytes, rows below {len(body.encode())} bytes); "
        f"range {args.rng}, {len(paths)} changed paths, {len(commits)} commits, "
        f"branch {branch or '(none)'}"
    )
    if not out:
        print("# no row reaches this diff by any rule")
    sys.stdout.write(body)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
