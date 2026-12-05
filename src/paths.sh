#!/bin/bash
# shellcheck disable=SC2034 # used by the other scripts after sourcing

TODO_TREE_WORK_DIR="${TODO_TREE_WORK_DIR:-${RUNNER_TEMP:-/tmp}/todo-tree}"
TODO_TREE_JSON="$TODO_TREE_WORK_DIR/todos.json"
TODO_TREE_SARIF="$TODO_TREE_WORK_DIR/todo-tree.sarif"
TODO_TREE_BIN="$TODO_TREE_WORK_DIR/bin/todo-tree"
mkdir -p "$TODO_TREE_WORK_DIR/bin"
