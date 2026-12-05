#!/bin/bash

generate_annotations() {
    local max_annotations="${1:-50}"

    log_info "Generating GitHub annotations..."

    jq -r --argjson max "$max_annotations" '
        def data: gsub("%"; "%25") | gsub("\r"; "%0D") | gsub("\n"; "%0A");
        def prop: data | gsub(":"; "%3A") | gsub(","; "%2C");
        limit($max;
            .files[]? | .path as $path | .items[]? |
            "::warning file=\($path | prop),line=\(.line)::\("\(.tag): \(.message)" | data)"
        )
    ' "$TODO_TREE_JSON"
}
