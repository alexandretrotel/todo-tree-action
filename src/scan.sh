#!/bin/bash

build_scan_args() {
    local tags="$1"
    local include_patterns="$2"
    local exclude_patterns="$3"
    local since="$4"

    TODO_TREE_SCAN_ARGS=(scan)
    [ -n "$tags" ] && TODO_TREE_SCAN_ARGS+=(--tags "$tags")
    [ -n "$include_patterns" ] && TODO_TREE_SCAN_ARGS+=(--include "$include_patterns")
    [ -n "$exclude_patterns" ] && TODO_TREE_SCAN_ARGS+=(--exclude "$exclude_patterns")
    [ -n "$since" ] && TODO_TREE_SCAN_ARGS+=(--since "$since")
    return 0
}

prefix_paths() {
    local scan_path="$1"

    if [ -f "$scan_path" ]; then
        jq --arg file "${scan_path#./}" '.files[]?.path = $file'
    elif [ "$scan_path" != "." ]; then
        jq --arg prefix "${scan_path%/}" '.files[]?.path |= ($prefix + "/" + .)'
    else
        cat
    fi
}

keep_changed_files() {
    local changed_files="$1"
    jq --arg changed "$changed_files" '
        ($changed | split("\n") | map(select(length > 0))) as $keep
        | .files = [.files[] | select(.path as $p | $keep | index($p))]
        | .summary.total_count = ([.files[].items | length] | add // 0)
        | .summary.files_with_todos = (.files | length)
    '
}

scan_todos() {
    local scan_path="${1:-.}"
    local tags="$2"
    local include_patterns="$3"
    local exclude_patterns="$4"
    local changed_only="$5"
    local new_only="$6"
    local base_ref="$7"
    local sarif="$8"

    local since=""
    local changed_files=""

    if [ "$changed_only" = "true" ] || [ "$new_only" = "true" ]; then
        if [ -z "$base_ref" ]; then
            log_warning "No base branch (not a pull request); scanning everything"
            changed_only="false"
            new_only="false"
        else
            fetch_base "$base_ref"
        fi
    fi

    if [ "$new_only" = "true" ]; then
        since="origin/$base_ref"
        log_info "Reporting only TODOs added since $since"
    fi

    build_scan_args "$tags" "$include_patterns" "$exclude_patterns" "$since"

    log_info "Scanning path: $scan_path"
    "$TODO_TREE_BIN" "${TODO_TREE_SCAN_ARGS[@]}" --format json "$scan_path" |
        prefix_paths "$scan_path" >"$TODO_TREE_JSON"

    if [ "$changed_only" = "true" ]; then
        changed_files=$(get_changed_files "$base_ref")
        log_info "Keeping TODOs in $(grep -c . <<<"$changed_files") changed file(s)"
        keep_changed_files "$changed_files" <"$TODO_TREE_JSON" >"$TODO_TREE_JSON.tmp"
        mv "$TODO_TREE_JSON.tmp" "$TODO_TREE_JSON"
    fi

    if [ "$sarif" = "true" ]; then
        "$TODO_TREE_BIN" "${TODO_TREE_SCAN_ARGS[@]}" --format sarif "$scan_path" >"$TODO_TREE_SARIF"
        log_info "SARIF written to $TODO_TREE_SARIF"
    fi

    log_success "Scan complete"
}
