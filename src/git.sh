#!/bin/bash

fetch_base() {
    local base_ref="$1"
    local refspec="+refs/heads/$base_ref:refs/remotes/origin/$base_ref"
    local args=(--no-tags --quiet)

    if [ "$(git rev-parse --is-shallow-repository 2>/dev/null)" = "true" ]; then
        args+=(--unshallow)
    fi

    log_info "Fetching base branch $base_ref..."
    git fetch "${args[@]}" origin "$refspec"
}

get_changed_files() {
    local base_ref="$1"
    git diff --name-only --diff-filter=ACMRT "origin/$base_ref...HEAD"
}
