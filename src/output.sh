#!/bin/bash

set_outputs() {
    local sarif="$1"

    local total files
    total=$(jq -r '.summary.total_count // 0' "$TODO_TREE_JSON")
    files=$(jq -r '.files | length' "$TODO_TREE_JSON")

    if [ -n "$GITHUB_OUTPUT" ]; then
        {
            echo "total=$total"
            echo "files=$files"
            echo "scope=$TODO_TREE_SCOPE"
            echo "json-file=$TODO_TREE_JSON"
            if [ "$sarif" = "true" ]; then
                echo "sarif-file=$TODO_TREE_SARIF"
            fi
        } >>"$GITHUB_OUTPUT"
    fi

    log_info "Found $total TODO(s) in $files file(s)"
}

check_fail_conditions() {
    local fail_on="$1"
    local max_todos="$2"
    local failed=0

    if [ -n "$fail_on" ]; then
        local matches
        matches=$(jq -r --arg tags "$fail_on" '
            ($tags | ascii_upcase | split(",") | map(gsub("^\\s+|\\s+$"; "")) | map(select(length > 0))) as $fail
            | [.files[]?.items[]? | select(.tag | ascii_upcase | IN($fail[]))] | length
        ' "$TODO_TREE_JSON")
        if [ "$matches" -gt 0 ]; then
            log_error "Found $matches item(s) tagged $fail_on"
            failed=1
        fi
    fi

    if [ -n "$max_todos" ]; then
        if ! [[ "$max_todos" =~ ^[0-9]+$ ]]; then
            log_error "max-todos must be a non-negative integer, got '$max_todos'"
            return 1
        fi
        local total
        total=$(jq -r '.summary.total_count // 0' "$TODO_TREE_JSON")
        if [ "$total" -gt "$max_todos" ]; then
            log_error "Found $total TODO(s), more than max-todos ($max_todos)"
            failed=1
        fi
    fi

    return "$failed"
}
