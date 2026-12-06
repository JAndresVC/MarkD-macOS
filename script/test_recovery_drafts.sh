#!/bin/zsh
set -euo pipefail
script_dir=${0:A:h}
project_dir=${script_dir:h}
test_dir=$(mktemp -d /tmp/markd-recovery-drafts.XXXXXX)
trap 'rm -rf "$test_dir"' EXIT
env DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}" xcrun swiftc \
    "$project_dir/MarkD/RecoveryDraft.swift" \
    "$project_dir/Tests/RecoveryDraftTests.swift" \
    -module-cache-path "$test_dir/module-cache" \
    -o "$test_dir/RecoveryDraftTests"
"$test_dir/RecoveryDraftTests"
