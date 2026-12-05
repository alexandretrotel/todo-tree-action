#!/bin/bash

fetch_base() {
    local base_ref="$1"
    log_info "Fetching base branch $base_ref..." >&2
    git fetch --no-tags --quiet origin "$base_ref" 2>/dev/null || log_warning "Could not fetch origin/$base_ref" >&2
}

get_changed_files() {
    local base_ref="$1"
    git diff --name-only --diff-filter=ACMRT "origin/$base_ref...HEAD"
}
