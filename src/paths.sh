#!/bin/bash

TODO_TREE_WORK_DIR="${TODO_TREE_WORK_DIR:-${RUNNER_TEMP:-/tmp}/todo-tree}"
TODO_TREE_JSON="$TODO_TREE_WORK_DIR/todos.json"
TODO_TREE_BIN="$TODO_TREE_WORK_DIR/bin/todo-tree"
mkdir -p "$TODO_TREE_WORK_DIR/bin"
