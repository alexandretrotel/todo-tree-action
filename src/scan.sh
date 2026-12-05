#!/bin/bash

EMPTY_RESULT='{"files":[],"summary":{"total_count":0,"files_with_todos":0,"files_scanned":0,"tag_counts":{}}}'

build_scan_args() {
    local tags="$1"
    local include_patterns="$2"
    local exclude_patterns="$3"

    TODO_TREE_SCAN_ARGS=(scan --json)
    [ -n "$tags" ] && TODO_TREE_SCAN_ARGS+=(--tags "$tags")
    [ -n "$include_patterns" ] && TODO_TREE_SCAN_ARGS+=(--include "$include_patterns")
    [ -n "$exclude_patterns" ] && TODO_TREE_SCAN_ARGS+=(--exclude "$exclude_patterns")
    return 0
}

scan_path_json() {
    local root="$1"
    local scan_path="${2:-.}"

    local output
    output=$(cd "$root" && "$TODO_TREE_BIN" "${TODO_TREE_SCAN_ARGS[@]}" "$scan_path")

    if [ -f "$root/$scan_path" ]; then
        jq --arg file "${scan_path#./}" '.files[]?.path = $file' <<< "$output"
    elif [ "$scan_path" != "." ]; then
        jq --arg prefix "${scan_path%/}" '.files[]?.path |= ($prefix + "/" + .)' <<< "$output"
    else
        printf '%s\n' "$output"
    fi
}

scan_todos() {
    local scan_path="$1"
    local tags="$2"
    local include_patterns="$3"
    local exclude_patterns="$4"
    local changed_only="$5"
    local base_ref="$6"
    local head_ref="$7"

    build_scan_args "$tags" "$include_patterns" "$exclude_patterns"

    if [ "$changed_only" = "true" ] && [ -n "$base_ref" ]; then
        log_info "Scanning only changed files..."

        local results=()
        local file
        while IFS= read -r file; do
            [ -f "$file" ] || continue
            log_info "Scanning: $file"
            results+=("$(scan_path_json . "$file")")
        done < <(get_changed_files "$base_ref" "$head_ref" "$include_patterns")

        if [ ${#results[@]} -eq 0 ]; then
            log_info "No changed files to scan"
            echo "$EMPTY_RESULT" > "$TODO_TREE_JSON"
        else
            printf '%s\n' "${results[@]}" | jq -s '
                {
                    files: (map(.files // []) | add),
                    summary: { total_count: (map(.summary.total_count // 0) | add) }
                }
            ' > "$TODO_TREE_JSON"
        fi
    else
        log_info "Scanning path: ${scan_path:-.}"
        scan_path_json . "${scan_path:-.}" > "$TODO_TREE_JSON"
    fi

    log_success "Scan complete"
}
