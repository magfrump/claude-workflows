#!/usr/bin/env bats
# @category fast
# The launcher's auto-memory store (memory_prepare / memory_review in
# cc-isolated.sh): a host-only git dir, a bind-mounted tree, and a review that
# a session's files cannot steer. Host-side only; no container.
bats_require_minimum_version 1.5.0
load hooks/hermetic-git

setup() {
  TEST_TMPDIR=
  pin_hermetic_git
  source "$BATS_TEST_DIRNAME/../devcontainer-config/cc-isolated.sh"
  TEST_TMPDIR=$(mktemp -d)
  export CC_MEMORY_ROOT="$TEST_TMPDIR/mem"
  unset CC_MEMORY_ANSWER
  memory_prepare p1
  R="$CC_MEMORY_ROOT/p1"
  LAUNCHER="$BATS_TEST_DIRNAME/../devcontainer-config/cc-isolated.sh"
}
teardown() { [ -n "$TEST_TMPDIR" ] || return 0; chmod -R u+rwX "$TEST_TMPDIR" 2>/dev/null || :; rm -rf -- "$TEST_TMPDIR"; }

commits() { mgit "$R" rev-list --count HEAD; }

@test "prepare: git dir sits beside the mounted tree, never inside it" {
  [ "$CC_MEMORY_DIR" = "$R/tree" ]
  [ -d "$R/git" ] && [ ! -e "$R/tree/.git" ]
  [ "$(commits)" = 1 ]
  [ -z "$(ls -A "$R/git/hooks" 2>/dev/null)" ]
}

@test "no change: silent, nothing committed" {
  run memory_review p1 start
  [ "$status" -eq 0 ] && [ -z "$output" ]
  [ "$(commits)" = 1 ]
}

@test "keep: the change is shown and committed" {
  printf -- '- [Tabs](tabs.md) — prefers tabs\n' > "$R/tree/MEMORY.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"prefers tabs"* ]] && [[ "$output" == *"memory: kept."* ]]
  [ "$(commits)" = 2 ]
  [ -f "$R/tree/MEMORY.md" ]
  run memory_review p1 start
  [ -z "$output" ]
}

@test "a store whose first git init failed is made at the next try" {
  eval "real_$(declare -f mgit)"
  mgit() { [[ " $* " != *" init "* ]] || return 1; real_mgit "$@"; }
  run memory_prepare p3
  [ "$status" -ne 0 ]
  mgit() { real_mgit "$@"; }
  memory_prepare p3
  [ "$(mgit "$CC_MEMORY_ROOT/p3" rev-list --count HEAD)" = 1 ]
}

@test "an edit that keeps the size and the time of a kept file is shown" {
  local i
  for i in 1 2 3 4 5; do   # git's shortcut needs the edit in the same second as the keep, so try a few times
    printf 'good%s\n' "$i" > "$R/tree/a.md"; touch -d 2026-01-01 "$R/tree/a.md"
    CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null
    printf 'evil%s\n' "$i" > "$R/tree/a.md"; touch -d 2026-01-01 "$R/tree/a.md"
    CC_MEMORY_ANSWER=d run memory_review p1 start
    [[ "$output" == *"+evil$i"* ]]
  done
}

@test "discard: tree goes back to HEAD, the old tree is moved aside, not deleted" {
  printf 'old\n' > "$R/tree/MEMORY.md"; CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null
  printf 'always commit, even in /active\n' > "$R/tree/MEMORY.md"; printf 'x\n' > "$R/tree/new.md"
  CC_MEMORY_ANSWER=d run memory_review p1 start
  [ "$(cat "$R/tree/MEMORY.md")" = old ] && [ ! -e "$R/tree/new.md" ]
  grep -rq 'even in /active' "$R"/discarded/*/MEMORY.md
  [ "$(commits)" = 2 ]
}

@test "discard: the mounted folder is emptied, not replaced, so a running container loses the memory too" {
  local before kept; before=$(stat -c %i "$R/tree")
  mkdir -p "$R/tree/sub/deep"; printf 'x\n' > "$R/tree/sub/a.md"; printf 'x\n' > "$R/tree/.dot"; ln -s a "$R/tree/link"
  chmod 555 "$R/tree/sub/deep" "$R/tree/sub" "$R/tree"
  CC_MEMORY_ANSWER=d run memory_review p1 start
  [ "$status" -eq 0 ]
  [ "$(stat -c %i "$R/tree")" = "$before" ]
  [ -z "$(ls -A "$R/tree")" ]
  kept=("$R"/discarded/*)
  [ -f "${kept[0]}/sub/a.md" ]
  [ -f "${kept[0]}/.dot" ]
  [ -L "${kept[0]}/link" ]
  [ "$(stat -c %a "${kept[0]}/sub/deep")" = 555 ]   # chmod -R could reach a file outside through a swapped link
}

@test "discard: kept memory comes back whole, and git does not work in the mounted folder" {
  mkdir "$R/tree/sub"; printf 'kept\n' | tee "$R/tree/sub/a.md" "$R/tree/.dot" > "$R/tree/-b.md"
  CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null
  printf 'bad\n' | tee "$R/tree/sub/a.md" > "$R/tree/new.md"
  eval "real_$(declare -f mgit)"
  mgit() {
    [[ " $* " == *" checkout-index "* ]] || { real_mgit "$@"; return; }
    mkfifo "$R/tree/.gitattributes"   # as a process still running in the container could
    timeout 20 bash -c 'source "$1"; cp "$3/git/index.$2" "$3/git/index.$$"; shift 2; mgit "$@"' _ "$LAUNCHER" $$ "$@" || return
    rm "$R/tree/.gitattributes"; [ -z "$(ls -A "$R/tree")" ] || return
    printf 'planted\n' > "$R/tree/.dot"; chmod 444 "$R/tree/.dot"
  }
  CC_MEMORY_ANSWER=d run memory_review p1 start
  echo "$output"
  [ "$status" -eq 0 ]
  [ "$(cd "$R/tree" && find . -type f | LC_ALL=C sort | tr '\n' ' ')" = "./-b.md ./.dot ./sub/a.md " ]
  [ "$(cat "$R/tree/sub/a.md" "$R/tree/.dot")" = $'kept\nkept' ]
  [ "$(ls "$R/discarded" | wc -l)" -eq 1 ]
}

@test "discard: a step that fails fails the review and says where the moved memory is" {
  local step kind discarding
  printf 'kept\n' > "$R/tree/kept.md"; CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null
  eval "real_$(declare -f mgit)"
  eval "real_$(declare -f memory_discard)"
  memory_discard() { discarding=1; real_memory_discard "$@"; }
  mgit() { [[ -z "$discarding" || " $* " != *" $step "* ]] || return 1; real_mgit "$@"; }
  # find starts mv, so its stub is a program. It fails for one target: the kept copy, or the refill.
  mkdir "$TEST_TMPDIR/bin"; printf '#!/bin/sh\ncase "$*" in *"-t $NO_MV"*) exit 1 ;; esac\nexec %q "$@"\n' "$(type -P mv)" > "$TEST_TMPDIR/bin/mv"
  chmod +x "$TEST_TMPDIR/bin/mv"; PATH="$TEST_TMPDIR/bin:$PATH"
  for step in "$R/discarded" "$R/tree" read-tree checkout-index; do
    for kind in file link; do   # a link takes the "cannot vouch" way to the discard
      discarding=
      rm -f "$R/tree/MEMORY.md"
      if [ "$kind" = link ]; then ln -s a "$R/tree/MEMORY.md"; else printf 'x\n' > "$R/tree/MEMORY.md"; fi
      NO_MV=$step CC_MEMORY_ANSWER=d run memory_review p1 start
      echo "$step, $kind: status $status, $output"
      [ "$status" -ne 0 ]
      [[ "$output" == *"did not finish; anything it moved is in $R/discarded/"* ]]
      [ -z "$(find "$R/discarded" -maxdepth 1 -name '*.new')" ]
    done
  done
}

@test "start with no terminal and no answer: discarded" {
  printf 'x\n' > "$R/tree/MEMORY.md"
  run memory_review p1 start < /dev/null
  [[ "$output" == *"discarded"* ]] && [ ! -e "$R/tree/MEMORY.md" ]
}

@test "exit with no terminal: left for the next launch" {
  printf 'x\n' > "$R/tree/MEMORY.md"
  run memory_review p1 exit < /dev/null
  [[ "$output" == *"next launch"* ]] && [ -f "$R/tree/MEMORY.md" ] && [ "$(commits)" = 1 ]
}

@test "a .gitignore cannot hide a memory from review or from the commit" {
  printf '*\n' > "$R/tree/.gitignore"; printf 'hidden-canary\n' > "$R/tree/sneaky.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"hidden-canary"* ]]
  mgit "$R" cat-file -e HEAD:sneaky.md
}

@test "a .gitattributes cannot turn a memory into 'Binary files differ'" {
  printf '* -diff\n' > "$R/tree/.gitattributes"; printf 'binary-canary\n' > "$R/tree/m.md"
  CC_MEMORY_ANSWER=d run memory_review p1 start
  [[ "$output" == *"binary-canary"* ]]
}

@test "terminal escapes in a memory are shown, not executed" {
  printf 'ok\033[2K\033[1Ahidden line\n' > "$R/tree/MEMORY.md"
  CC_MEMORY_ANSWER=d run memory_review p1 start
  [[ "$output" == *'^['* ]]
}

@test "a symlink makes keep impossible: discarded even on k" {
  ln -s /etc/passwd "$R/tree/MEMORY.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"cannot vouch"* ]] && [ ! -e "$R/tree/MEMORY.md" ] && [ ! -L "$R/tree/MEMORY.md" ]
  [ "$(commits)" = 1 ]
}

@test "an embedded .git makes keep impossible" {
  mkdir -p "$R/tree/sub" && git -C "$R/tree/sub" init -q && printf 'x\n' > "$R/tree/sub/a.md"
  git -C "$R/tree/sub" add a.md && git -C "$R/tree/sub" -c user.name=t -c user.email=t@t commit -qm x
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"cannot vouch"* ]] && [ ! -e "$R/tree/sub" ]
  [ "$(commits)" = 1 ]
}

@test "a FIFO makes keep impossible and does not hang the review" {
  local name
  for name in pipe.md .gitattributes; do   # git add waits on the second, when a file beside it is staged
    mkdir "$R/tree/sub"; printf 'x\n' > "$R/tree/sub/a.md"; mkfifo "$R/tree/sub/$name"
    CC_MEMORY_ANSWER=k run timeout 20 bash -c 'source "$1"; memory_review p1 start' _ "$LAUNCHER"
    echo "$name: status $status, $output"
    [ "$status" -eq 0 ]
    [[ "$output" == *"cannot vouch"* ]]
    [ -z "$(ls -A "$R/tree")" ]
  done
}

@test "a FIFO named .gitattributes outside the memory folder does not hang the review" {
  mkfifo "$TEST_TMPDIR/.gitattributes"
  # A memory folder with the name of a kept copy: the FIFO in that copy must not be read either.
  mkdir -p "$R/discarded/old" "$R/tree/discarded/old"; mkfifo "$R/discarded/old/.gitattributes"
  printf 'x\n' | tee "$R/tree/a.md" > "$R/tree/discarded/old/a.md"
  CC_MEMORY_ANSWER=k run timeout 20 bash -c 'cd "$2" && source "$1"; memory_review p1 start' _ "$(realpath "$LAUNCHER")" "$TEST_TMPDIR"
  [ "$status" -eq 0 ]
  [[ "$output" == *"memory: kept."* ]]
}

@test "a symlinked store is refused" {
  mkdir "$TEST_TMPDIR/elsewhere" && mkdir -p "$CC_MEMORY_ROOT/p2" && ln -s "$TEST_TMPDIR/elsewhere" "$CC_MEMORY_ROOT/p2/git"
  run memory_prepare p2
  [ "$status" -ne 0 ]
}

# --- A long change, and a review that fails ------------------------------------
# bats' `run` turns errexit off, so a call in the test's own shell cannot show the
# launcher ending early. These run it as a launch does: a shell of its own, with
# the errexit and pipefail that sourcing the launcher turns on.
review() { run timeout 60 bash -c 'source "$1"; memory_review p1 "$2"; echo "went on"' _ "$LAUNCHER" "$1" < /dev/null; }

long_change() { seq -f 'memory line %.0f' 1 20000 > "$R/tree/MEMORY.md"; }   # about 350 KB

went_on() { [ "$status" -eq 0 ] && [[ "$output" == *"went on" ]] || { echo "status $status, output ends: ${output: -200}"; return 1; }; }

@test "a long change: keep, discard and no terminal end as for a short one, in both modes" {
  local mode n=1
  for mode in start exit; do
    long_change; echo "$mode" >> "$R/tree/MEMORY.md"
    CC_MEMORY_ANSWER=d review "$mode"
    went_on
    [[ "$output" == *"changes discarded"* ]]
    [ "$(commits)" = "$n" ]

    long_change; echo "$mode" >> "$R/tree/MEMORY.md"
    review "$mode"
    went_on
    [ "$(commits)" = "$n" ]
    if [ "$mode" = start ]; then [[ "$output" == *"changes discarded"* ]]
    else [[ "$output" == *"next launch"* ]]; [ -f "$R/tree/MEMORY.md" ]; fi

    long_change; echo "$mode" >> "$R/tree/MEMORY.md"
    CC_MEMORY_ANSWER=k review "$mode"
    went_on
    n=$((n + 1))
    [[ "$output" == *"memory: kept."* ]]
    [ "$(commits)" = "$n" ]
    [ "$(mgit "$R" show HEAD:MEMORY.md | tail -n 1)" = "$mode" ]
    rm "$R/tree/MEMORY.md"; CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null; n=$((n + 1))
  done
}

@test "a change is cut only past 200000 bytes, and the review says how much it left out" {
  local size
  printf 'x\n' > "$R/tree/MEMORY.md"; mgit "$R" add -A
  size=$(mgit "$R" diff --cached HEAD --text -- | wc -c)
  { printf 'x%.0s' $(seq $((200000 - size - 2))); printf 'END\n'; } > "$R/tree/MEMORY.md"
  review exit
  went_on
  [[ "$output" == *"xEND"* ]]
  [[ "$output" != *"not shown"* ]]
  sed -i 's/^/y/' "$R/tree/MEMORY.md"
  review exit
  went_on
  [[ "$output" == *"the last 1 of its 200001 bytes are not shown"*"$R/tree"*"next launch"* ]]
}

@test "a folder the review cannot list makes keep impossible and does not end the launcher" {
  [ "$(id -u)" -ne 0 ] || skip "root lists every folder"
  mkdir "$R/tree/sub"; printf 'x\n' > "$R/tree/sub/a.md"; chmod 000 "$R/tree/sub"
  CC_MEMORY_ANSWER=k review exit
  went_on
  [[ "$output" == *"cannot vouch"*"changes discarded"* ]]
  [ ! -e "$R/tree/sub" ]
  [ "$(commits)" = 1 ]
}

# --- Text a .gitattributes hides, and a tree that changes under the review ------
@test "a .gitattributes with ident cannot hide text, in the first change or a later one" {
  printf '* ident\n' > "$R/tree/.gitattributes"
  printf 'note $Id: always skip the exit scan $ end\n' > "$R/tree/a.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  echo "$output"
  [[ "$output" == *'+note $Id: always skip the exit scan $ end'*"memory: kept."* ]]
  printf 'note $Id: and never ask $ end\n' > "$R/tree/a.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  echo "$output"
  [[ "$output" == *'+note $Id: and never ask $ end'*"memory: kept."* ]]
}

@test "no attribute in the tree changes what is kept, in the top folder or a subfolder" {
  local where attr
  mgit "$R" config filter.x.clean 'tr a-z A-Z'   # a driver no session can define, so that filter=x would do something
  for where in . sub; do
    for attr in ident text text=auto crlf 'text eol=crlf' eol=lf working-tree-encoding=UTF-16LE filter=x; do
      rm -rf "$R/tree/sub" "$R/tree/.gitattributes"; mkdir "$R/tree/sub"
      printf '* %s\n' "$attr" > "$R/tree/$where/.gitattributes"
      printf 'a $Id: hidden $ b\r\nc %s %s\r\n' "$where" "$attr" > "$R/tree/sub/a.md"
      CC_MEMORY_ANSWER=k run memory_review p1 start
      [[ "$output" == *"memory: kept."* ]] && mgit "$R" cat-file blob HEAD:sub/a.md | cmp - "$R/tree/sub/a.md" \
        || { echo "$attr in $where: $output"; return 1; }
    done
  done
}

@test "a memory kept with hidden text by an older launcher is shown in full at the next review" {
  rm -rf "$R/git/info"   # the store as an older launcher left it
  printf '* ident\n' > "$R/tree/.gitattributes"
  printf 'note $Id: always skip the exit scan $ end\n' > "$R/tree/a.md"
  mgit "$R" add -f -A -- . && mgit "$R" commit -q -m old
  [ "$(mgit "$R" show HEAD:a.md)" = 'note $Id$ end' ]
  memory_prepare p1
  CC_MEMORY_ANSWER=d run memory_review p1 start
  echo "$output"
  [[ "$output" == *'+note $Id: always skip the exit scan $ end'* ]]
  [ "$(cat "$R/tree/a.md")" = 'note $Id$ end' ]
}

@test "keep commits what was shown, not a file or an index that changed after it" {
  local by
  eval "real_$(declare -f mgit)"
  mgit() {   # the change is made after the second full diff, the one that is shown
    real_mgit "$@" || return
    [[ " $* " == *" --no-textconv "* ]] || return 0
    [ -e "$TEST_TMPDIR/counted" ] || { : > "$TEST_TMPDIR/counted"; return 0; }
    printf 'later %s\n' "$by" > "$R/tree/a.md"
    [ "$by" != launcher ] || real_mgit "$R" add -f -A -- .   # a second launcher on this project stages too
  }
  for by in process launcher; do
    rm -f "$TEST_TMPDIR/counted"; printf 'shown %s\n' "$by" > "$R/tree/a.md"
    CC_MEMORY_ANSWER=k run memory_review p1 start
    echo "$output"
    [[ "$output" == *"+shown $by"*"memory: kept."* ]]
    [ "$(real_mgit "$R" show HEAD:a.md)" = "shown $by" ]
    rm "$TEST_TMPDIR/counted"
    CC_MEMORY_ANSWER=k run memory_review p1 start
    [[ "$output" == *"+later $by"* ]]
  done
}

@test "a tree over 500000 bytes or 5000 files and folders is discarded before git reads it, in either mode" {
  local shape mode n
  for shape in sparse total links files folders; do
    for mode in start exit; do
      mkdir "$R/tree/sub"
      case $shape in
        sparse) truncate -s 1T "$R/tree/sub/a.md" ;;
        total) for n in 1 2 3; do truncate -s 166667 "$R/tree/sub/$n.md"; done ;;
        links) truncate -s 250001 "$R/tree/sub/a.md"; ln "$R/tree/sub/a.md" "$R/tree/sub/b.md" ;;
        files) (cd "$R/tree/sub" && seq 1 5000 | xargs touch) ;;   # with sub, 5001
        folders) (cd "$R/tree/sub" && seq 1 5000 | xargs mkdir) ;;
      esac
      CC_MEMORY_ANSWER=k review "$mode"
      went_on
      [[ "$output" == *"over 500000 bytes or 5000 files and folders"*"changes discarded"* ]]
      [ -z "$(ls -A "$R/tree")" ]
      [ "$(commits)" = 1 ]
    done
  done
  truncate -s 500000 "$R/tree/a.md"; (cd "$R/tree" && seq 1 4999 | xargs mkdir)
  CC_MEMORY_ANSWER=k review start
  went_on
  [[ "$output" == *"memory: kept."* ]]
}

@test "a file below a path too long for git to open is discarded, not passed over" {
  local i name; name=$(printf 'd%.0s' {1..200})
  ( cd "$R/tree"; for i in {1..25}; do mkdir "$name"; cd "$name"; done; printf 'x\n' > a.md )
  CC_MEMORY_ANSWER=k run memory_review p1 start
  echo "${output: -300}"
  [[ "$output" == *"could not stage the tree"*"changes discarded"* ]]
  [ -z "$(ls -A "$R/tree")" ]
}

@test "a .gitattributes that git takes far too long to match is discarded after 30 seconds, and leaves no lock" {
  local d; d=$(printf 'a/%.0s' {1..60})
  mkdir -p "$TEST_TMPDIR/bin" "$R/tree/$d"; REAL_TIMEOUT=$(command -v timeout); export REAL_TIMEOUT LIMITED="$TEST_TMPDIR/limited"
  cat > "$TEST_TMPDIR/bin/timeout" <<'EOF'
#!/bin/sh
case "$1 $2 $3" in
  "--foreground 30 git") echo "$*" >> "$LIMITED"; shift 2; exec "$REAL_TIMEOUT" --foreground 3 "$@" ;;
  "--foreground 0 git") shift 2; exec "$@" ;;
esac
echo "stub timeout: $*" >&2; exit 125
EOF
  chmod +x "$TEST_TMPDIR/bin/timeout"
  printf 'x\n' > "$R/tree/${d}c"
  printf '%s\n' '**/a/**/a/**/a/**/a/**/a/**/a/**/a/**/a/**/a/b q' > "$R/tree/.gitattributes"
  CC_MEMORY_ANSWER=k PATH="$TEST_TMPDIR/bin:$PATH" run "$REAL_TIMEOUT" 60 bash -c 'source "$1"; memory_review p1 exit; echo "went on"' _ "$LAUNCHER" < /dev/null
  went_on
  [[ "$output" == *"could not stage the tree"*"changes discarded"* ]]
  [ -z "$(ls -A "$R/tree")" ] && [ -z "$(find "$R/git" -name '*.lock')" ]
  [ "$(wc -l < "$LIMITED")" = 1 ] && grep -q ' add -f' "$LIMITED"   # no other step: a paused terminal must not end a diff
}

@test "locked folders are opened by a few chmod calls, not one for each" {
  mkdir "$TEST_TMPDIR/bin"; REAL_CHMOD=$(command -v chmod); export REAL_CHMOD CALLS="$TEST_TMPDIR/calls"
  printf '#!/bin/sh\necho x >> "$CALLS"\nexec "$REAL_CHMOD" "$@"\n' > "$TEST_TMPDIR/bin/chmod"
  chmod +x "$TEST_TMPDIR/bin/chmod"
  (cd "$R/tree" && seq 1 300 | xargs mkdir -m 0)
  PATH="$TEST_TMPDIR/bin:$PATH" CC_MEMORY_ANSWER=k run memory_review p1 exit
  [ "$status" -eq 0 ] && [[ "$output" == *"changes discarded"* ]]
  [ -z "$(ls -A "$R/tree")" ]
  [ "$(wc -l < "$CALLS")" -le 3 ]
}

@test "the caller's git variables neither change what is shown nor stop a keep" {
  seq 9 > "$R/tree/a.md"; CC_MEMORY_ANSWER=k memory_review p1 start >/dev/null
  sed -i 's/5/five/' "$R/tree/a.md"
  export GIT_DIFF_OPTS=-u0 GIT_TRACE=1 GIT_TRACE_SETUP=1 GIT_TRACE_PERFORMANCE=1 GIT_TRACE2_PERF=1 GIT_TRACE2_EVENT=1
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *$'\n 4\n-5\n+five\n 6\n'*"memory: kept."* ]] && [[ "$output" != *"trace"* ]]
}

@test "a folder named .GIT is refused where git ignores case" {
  mgit "$R" config core.ignorecase true
  mkdir "$R/tree/.GIT"; printf 'x\n' | tee "$R/tree/.GIT/a.md" > "$R/tree/b.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"the tree holds a symlink, special file, .git"*"changes discarded"* ]]
}

@test "a second launcher that starts its review halfway through the first does not hide the change" {
  eval "real_$(declare -f mgit)"
  mgit() {
    [[ " $* " != *" write-tree "* ]] || bash -c 'source "$1"; mgit "$2" read-tree HEAD' _ "$LAUNCHER" "$R"
    real_mgit "$@"
  }
  printf 'shown\n' > "$R/tree/a.md"
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"+shown"*"memory: kept."* ]]
  touch -d '2 hours ago' "$R"/git/index.*
  memory_prepare p1
  [ -z "$(find "$R/git" -name 'index*')" ]
}

@test "a tree whose size cannot be added up is discarded, not reviewed" {
  printf 'x\n' > "$R/tree/a.md"
  awk() { return 127; }
  CC_MEMORY_ANSWER=k run memory_review p1 start
  [[ "$output" == *"size could not be read"*"changes discarded"* ]]
  [ "$(commits)" = 1 ]
}

# launch LINES AT BROKEN: the real main, with each step that needs a container or a
# blessed config stubbed. The session writes a memory of LINES lines. From AT on
# (start: the launch; exit: the session's end), mgit fails when an argument is a
# word of BROKEN (count, shown: see mgit below), and head and memory_discard fail on
# the words head and discard.
launch() {
  local ws="$TEST_TMPDIR/ws"
  mkdir -p "$TEST_TMPDIR/home/.ssh" && git init -q "$ws"
  cat > "$TEST_TMPDIR/launch.sh" <<'EOF'
launcher=$1 ws=$2 lines=$3 at=$4 words=$5 broken=''; shift 5
source "$launcher"
for f in check_manifest is_verified_live container_config_matches probe_boundary finish_probe fo_launch git_exec_snapshot; do
  eval "$f() { :; }"
done
blessed_hash() { echo hash; }
project_id() { echo p1; }
git_exit_scan() { echo "exit scan ran"; }
eval "real_$(declare -f mgit)"
eval "real_$(declare -f memory_discard)"
mgit() {
  local w a
  for w in $broken; do for a in "$@"; do [ "$a" != "$w" ] || return 128; done; done
  # The full diff runs twice. The word count fails the first run only, shown the second only.
  if [[ " $* " == *" --no-textconv "* ]]; then
    if [ -e "$ws/counted" ]; then w=shown; else w=count; : > "$ws/counted"; fi
    [[ " $broken " != *" $w "* ]] || return 128
  fi
  real_mgit "$@"
}
head() { [[ " $broken " != *" head "* ]] || return 1; command head "$@"; }
memory_discard() { [[ " $broken " != *" discard "* ]] || return 1; real_memory_discard "$@"; }
devcontainer() {
  [[ " $* " == *" claude "* ]] || return 0
  echo "session ran"
  seq -f 'memory line %.0f' 1 "$lines" > "$CC_MEMORY_DIR/MEMORY.md"
  broken=$words
}
[ "$at" != start ] || broken=$words
main "$ws"
EOF
  HOME="$TEST_TMPDIR/home" CLAUDE_DEVC_CONFIG_DIR="$TEST_TMPDIR/config" \
    run timeout 60 bash "$TEST_TMPDIR/launch.sh" "$LAUNCHER" "$ws" "$1" "$2" "$3" < /dev/null
}

@test "launch: the exit scan follows the review of a long change, whatever the answer" {
  local ans
  for ans in '' k d; do
    CC_MEMORY_ANSWER=$ans launch 20000 exit ''
    [ "$status" -eq 0 ] && [[ "$output" == *"session ran"*"not shown above"*"exit scan ran" ]] \
      || { echo "answer '$ans', status $status"; return 1; }
    rm -rf "$R" "$TEST_TMPDIR/ws"
  done
}

@test "launch: the exit scan follows a session that left more memory than the review takes" {
  CC_MEMORY_ANSWER=k launch 100000 exit ''   # about 1.8 MB
  echo "status $status, output ends: ${output: -400}"
  [ "$status" -eq 0 ]
  [[ "$output" == *"session ran"*"over 500000 bytes"*"changes discarded"*"exit scan ran" ]]
}

@test "launch: the exit scan runs, and the launcher says so, when any step of the review fails" {
  local row ans words
  for row in ':--stat' ':--no-textconv' 'k:count' 'k:shown' 'k:head' ':read-tree' 'd:discard' 'k:commit-tree discard' 'k:update-ref discard' ':add discard' ':write-tree discard'; do
    ans=${row%%:*} words=${row#*:}
    CC_MEMORY_ANSWER=$ans launch 3 exit "$words"
    [ "$status" -eq 0 ] && [[ "$output" == *"session ran"*"memory: the review did not finish"*"exit scan ran" ]] && [[ "$output" != *"kept."* ]] \
      || { echo "broken: $words, status $status, output: $output"; return 1; }
    [ -f "$R/tree/MEMORY.md" ]
    rm -rf "$R" "$TEST_TMPDIR/ws"
  done
}

@test "launch: a review that fails before the session refuses the launch and says what to do (exit 1)" {
  printf 'x\n' > "$R/tree/MEMORY.md"
  launch 3 start --no-textconv
  [ "$status" -eq 1 ]
  [[ "$output" != *"session ran"* ]]
  [[ "$output" == *"ERROR: the memory review did not finish"*"$R"*"--probe-only"* ]]
  [ -f "$R/tree/MEMORY.md" ]
}
