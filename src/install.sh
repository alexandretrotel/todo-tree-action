#!/bin/bash

install_todo_tree() {
    local version="${1:-latest}"
    log_info "Installing todo-tree ($version)..."

    local arch os
    arch=$(uname -m)
    os=$(uname -s | tr '[:upper:]' '[:lower:]')
    case "$os" in
        mingw* | msys* | cygwin*) os="windows" ;;
    esac

    local target
    case "$os/$arch" in
        linux/x86_64) target="x86_64-unknown-linux-gnu" ;;
        linux/aarch64 | linux/arm64) target="aarch64-unknown-linux-gnu" ;;
        darwin/x86_64) target="x86_64-apple-darwin" ;;
        darwin/arm64 | darwin/aarch64) target="aarch64-apple-darwin" ;;
        windows/x86_64) target="x86_64-pc-windows-msvc" ;;
        *)
            log_error "Unsupported platform: $os/$arch"
            return 1
            ;;
    esac

    local archive="todo-tree-$target.tar.gz"
    [ "$os" = "windows" ] && archive="todo-tree-$target.zip"

    local base_url="https://github.com/alexandretrotel/todo-tree/releases"
    local url
    if [ "$version" = "latest" ]; then
        url="$base_url/latest/download/$archive"
    else
        url="$base_url/download/v${version#v}/$archive"
    fi

    local tmp_dir
    tmp_dir=$(mktemp -d)

    if [[ "$archive" == *.zip ]]; then
        curl -fsSL "$url" -o "$tmp_dir/archive.zip" && unzip -q "$tmp_dir/archive.zip" -d "$tmp_dir"
    else
        curl -fsSL "$url" | tar -xz -C "$tmp_dir"
    fi || {
        log_error "Failed to download or extract $url"
        rm -rf "$tmp_dir"
        return 1
    }

    local name="todo-tree"
    [ "$os" = "windows" ] && name="todo-tree.exe" && TODO_TREE_BIN="$TODO_TREE_BIN.exe"

    local found
    found=$(find "$tmp_dir" -type f -name "$name" | head -n 1)
    if [ -z "$found" ]; then
        log_error "todo-tree binary not found in $archive"
        rm -rf "$tmp_dir"
        return 1
    fi

    cp "$found" "$TODO_TREE_BIN"
    chmod +x "$TODO_TREE_BIN"
    rm -rf "$tmp_dir"

    if [ -n "$GITHUB_PATH" ]; then
        dirname "$TODO_TREE_BIN" >>"$GITHUB_PATH"
    fi

    log_success "Installed $("$TODO_TREE_BIN" --version)"
}
