#!/bin/bash

get_changed_files() {
    local base_ref="$1"
    local head_ref="$2"
    local include_patterns="$3"

    log_info "Fetching changed files between $base_ref and $head_ref..." >&2

    git fetch origin "$base_ref" --depth=1 2>/dev/null || true

    local changed_files
    changed_files=$(git diff --name-only --diff-filter=ACMRT "origin/$base_ref...$head_ref" 2>/dev/null ||
        git diff --name-only --diff-filter=ACMRT "origin/$base_ref" 2>/dev/null ||
        true)

    local patterns=()
    if [ -n "$include_patterns" ]; then
        IFS=',' read -ra patterns <<<"$include_patterns"
    fi

    local file pattern
    while IFS= read -r file; do
        [ -n "$file" ] || continue
        if [ ${#patterns[@]} -eq 0 ]; then
            printf '%s\n' "$file"
            continue
        fi
        for pattern in "${patterns[@]}"; do
            pattern=$(echo "$pattern" | xargs)
            # shellcheck disable=SC2254 # include patterns are globs
            case "$file" in
                $pattern | */$pattern)
                    printf '%s\n' "$file"
                    break
                    ;;
            esac
        done
    done <<<"$changed_files"
}

find_new_todos() {
    local base_ref="$1"
    local scan_path="${2:-.}"

    log_info "Comparing TODOs with base branch ($base_ref) to find new ones..."

    local worktree_dir
    worktree_dir=$(mktemp -d)
    rmdir "$worktree_dir"

    if ! git worktree add --quiet --detach "$worktree_dir" "origin/$base_ref" 2>/dev/null; then
        log_warning "Could not check out base branch, showing all TODOs"
        rm -rf "$worktree_dir"
        return 0
    fi

    local base_json="$TODO_TREE_WORK_DIR/todos_base.json"
    if [ -e "$worktree_dir/$scan_path" ]; then
        scan_path_json "$worktree_dir" "$scan_path" >"$base_json"
    else
        echo "$EMPTY_RESULT" >"$base_json"
    fi

    git worktree remove --force "$worktree_dir" 2>/dev/null || rm -rf "$worktree_dir"

    jq -s '
        def key($path): "\($path)\u0000\(.tag)\u0000\(.message)";
        ([.[1].files[]? | .path as $p | .items[] | key($p)] | map({(.): true}) | add // {}) as $base |
        .[0]
        | .files = [
            .files[]
            | .path as $p
            | .items = [.items[] | select($base[key($p)] | not)]
            | select(.items | length > 0)
          ]
        | .summary.total_count = ([.files[].items | length] | add // 0)
        | .summary.new_only = true
    ' "$TODO_TREE_JSON" "$base_json" >"$TODO_TREE_JSON.new"

    mv "$TODO_TREE_JSON.new" "$TODO_TREE_JSON"
    log_success "Filtered to new TODOs only"
}
