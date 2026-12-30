#!/usr/bin/env bats
# @category fast
# scripts/loop-spend.py (dev-cycle step 7): a tree's total, what makes it "at least", and
# each log shape its checks turn into "?" and not a low number. Nothing networked runs.

load ../lib/hermetic-env

fail() { printf '%s\n' "$*" >&2; return 1; }

setup() {
    pin_hermetic_locale
    LS="$BATS_TEST_DIRNAME/../../scripts/loop-spend.py"
    export CLAUDE_CONFIG_DIR="$BATS_TEST_TMPDIR/config"
    D="$CLAUDE_CONFIG_DIR/projects/-work/session-1/subagents"
    mkdir -p "$D"
    meta root '"spawnDepth":1,"finished":true'
    meta kid '"spawnDepth":2,"parentAgentId":"root","finished":true'
    meta grandkid '"spawnDepth":3,"parentAgentId":"kid","finished":true'
    meta other '"spawnDepth":1,"finished":true'
    # A message is logged once per content block; m1 counts once.
    { msg m1 1000000 0 0 0 0; msg m1 1000000 0 0 0 0; } > "$D/agent-root.jsonl"
    # A forked agent's log starts with its parent's lines; m1 still counts once.
    { msg m1 1000000 0 0 0 0; msg m2 0 1000000 1000000 0 0; } > "$D/agent-kid.jsonl"
    msg m3 0 0 0 10000000 1000000 > "$D/agent-grandkid.jsonl"
    msg m4 9000000 0 0 0 0 > "$D/agent-other.jsonl"
}

meta() { printf '{"agentType":"x","description":"SECRET",%s}\n' "$2" > "$D/agent-$1.meta.json"; }

# msg ID INPUT WRITE5M WRITE1H READ OUTPUT
msg() {
    printf '{"type":"user","message":{"content":"SECRET"}}\n'
    printf '{"type":"assistant","message":{"id":"%s","content":"SECRET","usage":{"input_tokens":%s,"cache_creation_input_tokens":%s,"cache_creation":{"ephemeral_5m_input_tokens":%s,"ephemeral_1h_input_tokens":%s},"cache_read_input_tokens":%s,"output_tokens":%s,"output_tokens_details":{"thinking_tokens":1},"iterations":[{"type":"message"}],"service_tier":"standard"}}}\n' \
        "$1" "$2" "$(($3 + $4))" "$3" "$4" "$5" "$6"
}

# compaction AGENT ID [USAGE]: a request (AGENT "" for the main session's own) and its answer
compaction() {
    mkdir -p "$D/model-calls"
    printf '{"uuid":"%s-s","parentUuid":null,"attachment":{"type":"model_call","source":"compact","sent":{"from":{"runs":[{"first":"x"%s},{"first":"y","agentId":"model-calls"}]}}}}\n{"uuid":"%s-p","parentUuid":"%s-s","type":"user","message":{"content":"SECRET"}}\n{"uuid":"%s-c","parentUuid":"%s-p","attachment":{"type":"model_call","source":"compact","came":{"isAborted":false%s}}}\n' \
        "$2" "${1:+,\"agentId\":\"$1\"}" "$2" "$2" "$2" "$2" "${3:+,\"usage\":$3}" >> "$D/model-calls/calls.jsonl.record"
}
USAGE='{"input_tokens":1000000,"cache_creation_input_tokens":0,"cache_creation":{"ephemeral_5m_input_tokens":0,"ephemeral_1h_input_tokens":0},"cache_read_input_tokens":0,"output_tokens":0}'

unknown() {
    run "$LS" root
    [[ "$output" != *SECRET* && "$output" != *"$CLAUDE_CONFIG_DIR"* ]] || fail "leaks: $output"
    [ "$status" -eq 1 ] && [ "${#lines[@]}" -eq 1 ] && [[ "$output" == "? "*"$1"* ]] || fail "want ? $1; got $status: $output"
}

@test "adds up the agent and every agent below it, each message once, other agents left out, no message text" {
    run "$LS" root
    [ "$status" -eq 0 ] || fail "$output"
    # 1 + 1.25 + 2 + 10 x 0.1 + 5 = 10.25
    [ "${lines[0]}" = "spent 10.25M weighted (14.00M raw), 3 agents" ] || fail "$output"
    [ "${lines[1]}" = "parts: input 1,000,000, cache write 5m 1,000,000, cache write 1h 1,000,000, cache read 10,000,000, output 1,000,000" ] || fail "$output"
    [ "${#lines[@]}" -eq 2 ] || fail "$output"
    run "$LS" kid
    [[ "${lines[0]}" == *"(14.00M raw), 2 agents" ]] || fail "$output"
}

@test "an unfinished agent, one stopped before it wrote a log, and a compaction each make the total 'at least'" {
    meta kid '"spawnDepth":2,"parentAgentId":"root"'
    meta late '"spawnDepth":2,"parentAgentId":"root","stoppedByUser":true'
    echo '{"type":"system","subtype":"compact_boundary"}' >> "$D/agent-root.jsonl"
    run "$LS" root
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "spent 10.25M+ weighted (14.00M+ raw), 4 agents; at least: 2 not marked finished, 1 compaction not counted" ] || fail "$output"
}

@test "a compaction's own request counts, marked in the agent's log or not; other sessions' and agents' do not" {
    echo '{"type":"system","subtype":"compact_boundary"}' >> "$D/agent-root.jsonl"
    compaction root a "$USAGE"; compaction kid b "$USAGE"; compaction "" c "$USAGE"; compaction other d "$USAGE"
    run "$LS" root
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "spent 12.25M weighted (16.00M raw), 3 agents" ] || fail "$output"
    # One with no usage, unmarked: at least.
    compaction kid e
    run "$LS" root
    [ "${lines[0]}" = "spent 12.25M+ weighted (16.00M+ raw), 3 agents; at least: 1 compaction not counted" ] || fail "$output"
    # A second mark with no request logged.
    echo '{"type":"system","subtype":"compact_boundary"}' >> "$D/agent-root.jsonl"
    run "$LS" root
    [[ "${lines[0]}" == *"at least: 2 compactions not counted" ]] || fail "$output"
}

# stamp AGENT TIME: a row with a time, at the end of its log
stamp() { printf '{"type":"user","timestamp":"2026-01-01T0%s:00:00.000Z"}\n' "$2" >> "$D/agent-$1.jsonl"; }

@test "an agent copied to a second session folder counts once, its compactions too" {
    echo '{"type":"system","subtype":"compact_boundary","uuid":"mark-1"}' >> "$D/agent-root.jsonl"
    compaction root a "$USAGE"; stamp root 1; stamp kid 1
    want="spent 11.25M weighted (15.00M raw), 3 agents"
    run "$LS" root; [ "${lines[0]}" = "$want" ] || fail "one folder: $output"
    # As on disk: the copy is not marked finished.
    one="$D"; D="$CLAUDE_CONFIG_DIR/projects/-work/session-2/subagents"; mkdir -p "${D%/*}"; cp -r "$one" "$D"
    meta root '"spawnDepth":1'; meta kid '"spawnDepth":2,"parentAgentId":"root"'
    run "$LS" root
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "$want" ] || fail "a copy: $output"
    # A mark with no request logged is one gap, not one per folder.
    rm -r "$one/model-calls" "$D/model-calls"
    run "$LS" root
    [ "${lines[0]}" = "spent 10.25M+ weighted (14.00M+ raw), 3 agents; at least: 1 compaction not counted" ] || fail "a gap: $output"
    # The folder can also hold a stopped agent's record and no log of it.
    rm "$D/agent-root.jsonl"; cp "$D/agent-root.meta.json" "$one/"
    run "$LS" root
    [ "${lines[0]}" = "spent 10.25M+ weighted (14.00M+ raw), 3 agents; at least: 1 not marked finished, 1 compaction not counted" ] || fail "no log: $output"
}

@test "an agent that went on in other sessions gets one total from every folder; unclear folders print ?" {
    one="$D"; meta root '"spawnDepth":1'; stamp root 1; stamp kid 1
    compaction root a "$USAGE"
    D="$CLAUDE_CONFIG_DIR/projects/-work/session-2/subagents"; mkdir -p "$D"
    meta root '"spawnDepth":1,"finished":true'; msg m5 2000000 0 0 0 0 > "$D/agent-root.jsonl"; stamp root 2
    meta kid '"spawnDepth":2,"parentAgentId":"root","finished":true'; msg m6 3000000 0 0 0 0 > "$D/agent-kid.jsonl"
    meta kid2 '"spawnDepth":2,"parentAgentId":"root","finished":true'; msg m7 4000000 0 0 0 0 > "$D/agent-kid2.jsonl"
    compaction root b "$USAGE"
    two="$D"; D="$CLAUDE_CONFIG_DIR/projects/-work/session-3/subagents"; mkdir -p "$D"   # holds kid2 and no root
    meta kid2 '"spawnDepth":1,"finished":true'; msg m9 5000000 0 0 0 0 > "$D/agent-kid2.jsonl"
    unknown "two folders disagree on which agent started agent-kid2"
    meta kid2 '"spawnDepth":2,"parentAgentId":"root","finished":true'
    # 10.25, both compactions, then m5, m6, m7 and m9
    run "$LS" root
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "spent 26.25M weighted (30.00M raw), 4 agents" ] || fail "$output"
    # The newest log is the unfinished one: at least.
    D="$one"; stamp root 3
    run "$LS" root
    [ "${lines[0]}" = "spent 26.25M+ weighted (30.00M+ raw), 4 agents; at least: 1 not marked finished" ] || fail "$output"
    # A finished record beside an empty log: its requests are missing, whatever the others hold.
    meta root '"spawnDepth":1,"finished":true'; mv "$D/agent-root.jsonl" "$D/../kept"; : > "$D/agent-root.jsonl"
    unknown "no assistant messages in agent-root.jsonl"
    mv "$D/../kept" "$D/agent-root.jsonl"; meta root '"spawnDepth":1'
    # No times: nothing shows which is newest.
    D="$two"; msg m5 2000000 0 0 0 0 > "$D/agent-root.jsonl"
    unknown "no times to show which log of agent-root is newest"
    # Nor does a folder that holds the unfinished record and no log.
    stamp root 4; rm "$one/agent-root.jsonl"
    unknown "no times to show which log of agent-root is newest"
}

@test "a folder that holds only the agent's log, or only an agent it started, is not passed over" {
    D="$CLAUDE_CONFIG_DIR/projects/-work/session-2/subagents"; mkdir -p "$D"
    meta late '"spawnDepth":2,"parentAgentId":"root","finished":true'; msg m5 2000000 0 0 0 0 > "$D/agent-late.jsonl"
    echo '{"half' > "$D/../agent-x"; mkdir -p "$D/../../session-3/subagents"; echo '{"half' > "$D/../../session-3/subagents/agent-new.meta.json"
    run "$LS" root
    [ "$status" -eq 0 ] && [ "${lines[0]}" = "spent 12.25M weighted (16.00M raw), 4 agents" ] || fail "$output"
    msg m6 2000000 0 0 0 0 > "$D/agent-root.jsonl"
    unknown "agent-root.jsonl is not a file of a known agent"
}

@test "an unknown compaction record prints ?" {
    compaction root a "$USAGE"; R="$D/model-calls/calls.jsonl.record"; good="$(cat "$R")"
    rec() { [ "$1" != "$good" ] || fail "the edit changed nothing: $2"; printf '%s\n' "$1" > "$R"; unknown "$2"; }
    rec "${good/\"runs\"/\"spans\"}" "does not say whose"
    rec "${good/\"first\":\"y\",\"agentId\":\"model-calls\"/\"agentId\":\"kid\"}" "does not say whose"
    rec "${good/\"came\"/\"back\"}" "unknown kind of row"
    rec "${good/\"parentUuid\":\"a-p\"/\"parentUuid\":\"zz\"}" "unknown kind of row"
    rec "${good/\"parentUuid\":\"a-p\"/\"parentUuid\":[]}" "a log that cannot be read: TypeError"
    rec "${good/\"uuid\":\"a-p\"/\"id\":\"a-p\"}" "no ID"
    rec "${good/\"output_tokens\":0/\"output_tokens\":-1}" "no usable output_tokens"
    printf '%s\n' "$good" > "$R"; touch "$D/model-calls/more"; unknown "unknown file in model-calls"
}

@test "missing or unplaceable logs print ?" {
    rm "$D/agent-grandkid.jsonl"; unknown "agent-grandkid.jsonl"
    msg m3 0 0 0 1 1 > "$D/agent-grandkid.jsonl"
    msg m5 0 0 0 1 1 > "$D/agent-stray.jsonl"; unknown "agent-stray.jsonl is not a file of a known agent"
    rm "$D/agent-stray.jsonl"
    mkdir "$D/nested"; unknown "nested is not a file"; rmdir "$D/nested"
    meta kid '"spawnDepth":2,"parentAgentId":"gone","finished":true'; unknown "no .meta.json"
    meta kid '"spawnDepth":1,"parentAgentId":["root"],"finished":true'; unknown "does not say which agent started it"
    echo '"SECRET' > "$D/agent-kid.meta.json"; unknown "not a JSON object"
    meta kid '"spawnDepth":2,"finished":true'; unknown "does not say which agent started it"
    meta kid '"parentAgentId":"root","finished":true'; unknown "does not say which agent started it"
    rm "$D"/agent-{kid,grandkid,other}.*; meta root '"spawnDepth":1'; : > "$D/agent-root.jsonl"; unknown "no requests logged"
    rm -r "$CLAUDE_CONFIG_DIR/projects"; unknown "0 logs for agent root"
}

@test "a changed log shape prints ?" {
    good="$(msg m3 0 0 5 1 1)"
    shape() { [ "$1" != "$good" ] || fail "the edit changed nothing: $2"; printf '%s\n' "$1" > "$D/agent-grandkid.jsonl"; unknown "$2"; }
    shape "${good/\"type\":\"assistant\"/\"type\":\"model\"}" "unknown kind of row"
    shape "${good%%$'\n'*}" "no assistant messages"
    shape "${good/\"id\":\"m3\",/}" "no ID"
    shape "${good/\"usage\"/\"tokens\"}" "no usage record"
    shape "${good/\"output_tokens\":1/\"output_tokens\":null}" "no usable output_tokens"
    shape "${good/\"service_tier\"/\"audio_tokens\":5,\"service_tier\"}" "audio_tokens"
    shape "${good/\"service_tier\"/\"audio\":{\"n\":5\},\"service_tier\"}" "unknown count 'audio'"
    shape "$good"$'\n{"type":"summary","x":[{"usage":{}}]}' "unknown kind of row"
    shape "${good/\"output_tokens\":1/\"output_tokens\":-1}" "no usable output_tokens"
    shape "${good/\"iterations\":\[/\"iterations\":7,\"speed\":[}" "several model calls"
    shape "${good/\{\"type\":\"message\"\}/\{\"type\":\"compaction\"\}}" "several model calls"
    shape "$good"$'\n'"$(printf '%0.s[' {1..5000})" "RecursionError"
    shape "${good/\"ephemeral_5m/\"ephemeral_9m}" "cache writes not split"
    shape "${good/\"cache_creation_input_tokens\":5/\"cache_creation_input_tokens\":6}" "do not add up"
    shape "${good/\{\"type\":\"message\"\}/\{\"type\":\"compaction\"\},\{\"type\":\"message\"\}}" "several model calls"
    shape "$good"$'\n{"type":"assis' "not a JSON object"
}

@test "bad arguments, a wildcard or a path included, exit 2" {
    for a in "" "*" "../x" "-x"; do run "$LS" "$a"; [ "$status" -eq 2 ] || fail "'$a': $status $output"; done
    run "$LS"; [ "$status" -eq 2 ]
    run "$LS" root kid; [ "$status" -eq 2 ]
}
