#!/bin/bash
set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/src/logging.sh"
source "$SCRIPT_DIR/src/paths.sh"
source "$SCRIPT_DIR/src/install.sh"
source "$SCRIPT_DIR/src/git.sh"
source "$SCRIPT_DIR/src/scan.sh"
source "$SCRIPT_DIR/src/annotations.sh"
source "$SCRIPT_DIR/src/output.sh"

main() {
    local scan_path="${INPUT_PATH:-.}"
    local sarif="${INPUT_SARIF:-false}"
    local annotations="${INPUT_ANNOTATIONS:-10}"

    if ! [[ "$annotations" =~ ^[0-9]+$ ]]; then
        log_error "annotations must be a non-negative integer, got '$annotations'"
        exit 1
    fi

    resolve_scope "${INPUT_SCOPE:-new}" "${GITHUB_BASE_REF:-}"
    install_todo_tree "${INPUT_VERSION:-latest}"
    scan_todos "$scan_path" "$TODO_TREE_SCOPE" "${GITHUB_BASE_REF:-}" "$sarif"

    if [ "$annotations" -gt 0 ]; then
        generate_annotations "$annotations"
    fi

    set_outputs "$sarif"

    if ! check_fail_conditions "${INPUT_FAIL_ON:-}" "${INPUT_MAX_TODOS:-}"; then
        exit 1
    fi
}

main "$@"
