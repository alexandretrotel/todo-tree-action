#!/bin/bash
set -eo pipefail

TODO_TREE_VERSION=5.0.0

work_dir="${RUNNER_TEMP:-/tmp}/todo-tree"
json="$work_dir/todos.json"
sarif="$work_dir/todo-tree.sarif"
mkdir -p "$work_dir"

case "$(uname -s)/$(uname -m)" in
    Linux/x86_64) target=x86_64-unknown-linux-gnu ;;
    Linux/aarch64 | Linux/arm64) target=aarch64-unknown-linux-gnu ;;
    Darwin/x86_64) target=x86_64-apple-darwin ;;
    Darwin/arm64) target=aarch64-apple-darwin ;;
    *)
        echo "::error::Unsupported runner: $(uname -s)/$(uname -m)"
        exit 1
        ;;
esac
curl -fsSL "https://github.com/alexandretrotel/todo-tree/releases/download/v$TODO_TREE_VERSION/todo-tree-$target.tar.gz" |
    tar -xz -C "$work_dir"
bin_dir="$work_dir/todo-tree-$target"
echo "$bin_dir" >>"$GITHUB_PATH"

args=(scan --quiet)
if [ -n "${GITHUB_BASE_REF:-}" ]; then
    fetch=(--no-tags --quiet)
    [ "$(git rev-parse --is-shallow-repository)" = "true" ] && fetch+=(--unshallow)
    git fetch "${fetch[@]}" origin "+refs/heads/$GITHUB_BASE_REF:refs/remotes/origin/$GITHUB_BASE_REF"
    args+=(--since "origin/$GITHUB_BASE_REF")
fi

status=0
fail_on=()
[ -n "$INPUT_FAIL_ON" ] && fail_on=(--fail-on "$INPUT_FAIL_ON")
"$bin_dir/todo-tree" "${args[@]}" "${fail_on[@]}" --format json >"$json" || status=$?
if ! jq -e . "$json" >/dev/null 2>&1; then
    exit "$status"
fi
echo "json-file=$json" >>"$GITHUB_OUTPUT"
echo "fail-status=$status" >>"$GITHUB_OUTPUT"

if [ "$INPUT_SARIF" = "true" ]; then
    "$bin_dir/todo-tree" "${args[@]}" --format sarif >"$sarif"
    echo "sarif-file=$sarif" >>"$GITHUB_OUTPUT"
fi
