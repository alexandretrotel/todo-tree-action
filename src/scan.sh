#!/bin/bash

build_scan_args() {
    local tags="$1"
    local include="$2"
    local exclude="$3"
    local baseline="$4"
    local since="$5"

    TODO_TREE_SCAN_ARGS=(scan --quiet --no-color --no-input)
    [ -n "$tags" ] && TODO_TREE_SCAN_ARGS+=(--tags "$tags")
    [ -n "$include" ] && TODO_TREE_SCAN_ARGS+=(--include "$include")
    [ -n "$exclude" ] && TODO_TREE_SCAN_ARGS+=(--exclude "$exclude")
    [ -n "$baseline" ] && TODO_TREE_SCAN_ARGS+=(--baseline "$baseline")
    [ -n "$since" ] && TODO_TREE_SCAN_ARGS+=(--since "$since")
    return 0
}

prefix_paths() {
    local scan_path="$1"

    if [ -f "$scan_path" ]; then
        jq --arg file "${scan_path#./}" '.files[]?.path = $file'
    elif [ "$scan_path" != "." ] && [ "$scan_path" != "./" ]; then
        local prefix="${scan_path#./}"
        jq --arg prefix "${prefix%/}" '.files[]?.path |= ($prefix + "/" + .)'
    else
        cat
    fi
}

keep_changed_json() {
    local changed_files="$1"
    jq --arg changed "$changed_files" '
        ($changed | split("\n") | map(select(length > 0))) as $keep
        | .files = [.files[]? | select(.path as $p | $keep | index($p))]
        | .summary.total_count = ([.files[].items | length] | add // 0)
        | .summary.files_with_todos = (.files | length)
    '
}

keep_changed_sarif() {
    local changed_files="$1"
    jq --arg changed "$changed_files" '
        ($changed | split("\n") | map(select(length > 0))) as $keep
        | .runs[]?.results |= map(select(
            .locations[0].physicalLocation.artifactLocation.uri as $u | $keep | index($u)
        ))
    '
}

resolve_scope() {
    local scope="$1"
    local base_ref="$2"

    case "$scope" in
        new | changed | all) ;;
        *)
            log_error "Invalid scope '$scope' (expected new, changed or all)"
            return 1
            ;;
    esac

    if [ "$scope" != "all" ] && [ -z "$base_ref" ]; then
        log_info "Not a pull request; scanning everything"
        scope="all"
    fi

    # shellcheck disable=SC2034 # read by entrypoint.sh and output.sh
    TODO_TREE_SCOPE="$scope"
}

scan_todos() {
    local scan_path="$1"
    local scope="$2"
    local base_ref="$3"
    local sarif="$4"

    local since=""
    local changed_files=""

    if [ "$scope" != "all" ]; then
        fetch_base "$base_ref"
    fi
    if [ "$scope" = "new" ]; then
        since="origin/$base_ref"
        log_info "Reporting TODOs added since $since"
    fi
    if [ "$scope" = "changed" ]; then
        changed_files=$(get_changed_files "$base_ref")
        log_info "Reporting TODOs in $(grep -c . <<<"$changed_files") changed file(s)"
    fi

    build_scan_args "$INPUT_TAGS" "$INPUT_INCLUDE" "$INPUT_EXCLUDE" "$INPUT_BASELINE" "$since"

    log_info "Scanning $scan_path"
    "$TODO_TREE_BIN" "${TODO_TREE_SCAN_ARGS[@]}" --format json "$scan_path" |
        prefix_paths "$scan_path" >"$TODO_TREE_JSON"

    if [ "$scope" = "changed" ]; then
        keep_changed_json "$changed_files" <"$TODO_TREE_JSON" >"$TODO_TREE_JSON.tmp"
        mv "$TODO_TREE_JSON.tmp" "$TODO_TREE_JSON"
    fi

    if [ "$sarif" = "true" ]; then
        "$TODO_TREE_BIN" "${TODO_TREE_SCAN_ARGS[@]}" --format sarif "$scan_path" >"$TODO_TREE_SARIF"
        if [ "$scope" = "changed" ]; then
            keep_changed_sarif "$changed_files" <"$TODO_TREE_SARIF" >"$TODO_TREE_SARIF.tmp"
            mv "$TODO_TREE_SARIF.tmp" "$TODO_TREE_SARIF"
        fi
        log_info "SARIF written to $TODO_TREE_SARIF"
    fi
}
